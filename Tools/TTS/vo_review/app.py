"""Launch with Tools/TTS/.venv/Scripts/python.exe Tools/TTS/vo_review/app.py."""

import argparse
import msvcrt
import multiprocessing as mp
from pathlib import Path
from queue import Empty
import re
import sys
import tkinter as tk
from tkinter import filedialog, font, ttk

import sounddevice as sd
import soundfile as sf


TTS = Path(__file__).resolve().parents[1]
REPOSITORY_ROOT = TTS.parents[1]
sys.path.insert(0, str(REPOSITORY_ROOT))
sys.path.insert(0, str(TTS))

from Tools.Setup.gothic_installation import gothic_root
from model import dialogue_schema as schema
from model.tts_corrections import apply_tts_corrections, load_tts_corrections
from preview_audio import PreviewAudio
from review import Review, approval, approval_score, candidate_score, canonical_stem, sort_key


MODEL_ID = "Qwen/Qwen3-TTS-12Hz-1.7B-Base"
MOOD_OVERRIDES = tuple(dict.fromkeys(schema.MOOD_ALIASES.values()))


def item_id(path: Path) -> str:
    return str(path).casefold().encode("utf-8").hex()


def generate(requests, replies, staging):
    inference = None
    while True:
        frame, section, attempts, batch, threshold = requests.get()
        try:
            if inference is None:
                import torch
                from huggingface_hub import try_to_load_from_cache
                from qwen_tts import Qwen3TTSModel
                from model.tts_inference import TtsInference

                cached = try_to_load_from_cache(MODEL_ID, "model.safetensors")
                model_path = MODEL_ID
                if isinstance(cached, str):
                    snapshot = Path(cached).parent
                    if (snapshot / "speech_tokenizer" / "model.safetensors").is_file():
                        model_path = str(snapshot)
                model = Qwen3TTSModel.from_pretrained(
                    model_path,
                    device_map="cuda:0",
                    dtype=torch.bfloat16,
                )
                inference = TtsInference(model, str(TTS / "samples"), str(staging))
            if section:
                files = inference.generate_sections(
                    frame, f"^{re.escape(section)}$", n_attempts=attempts,
                    batch_size=batch, skip_approved=True, min_approved_score=threshold,
                )
            else:
                repeated = frame.loc[frame.index.repeat(attempts)]
                files = inference.generate(repeated, batch_size=batch)
            replies.put((files, None))
        except Exception as error:
            replies.put(([], str(error)))


class Pane(ttk.Frame):
    def __init__(self, parent, root, title, on_directory):
        super().__init__(parent, padding=8)
        self.root = self.folder = root
        self.paths = {}
        self.followed_selection = None
        self.label = tk.StringVar(value=str(root))
        ttk.Label(self, text=title, font=("Segoe UI", 12, "bold")).pack(anchor="w")
        ttk.Label(self, textvariable=self.label).pack(anchor="w", pady=(4, 6))
        navigation = ttk.Frame(self)
        navigation.pack(fill="x", pady=(0, 6))
        ttk.Button(
            navigation, text="↑ Parent Folder",
            command=lambda: on_directory(self, self.folder.parent) if self.folder != self.root else None,
        ).pack(side="left")
        ttk.Button(
            navigation, text="Choose Folder…", command=lambda: self.choose_folder(on_directory)
        ).pack(side="left", padx=(6, 0))
        table_frame = ttk.Frame(self)
        table_frame.pack(fill="both", expand=True)
        columns = ("file", "duration", "score", "spoken", "status")
        self.table = ttk.Treeview(
            table_frame, columns=columns, show="headings", selectmode="browse", style="Review.Treeview"
        )
        for key, label, width in zip(
            columns,
            ("Filename", "Duration", "Score", "TTS spoken text", "Status"),
            (270, 62, 62, 205, 95),
        ):
            self.table.heading(key, text=label)
            self.table.column(key, width=width, stretch=key in ("file", "spoken"))
        y_scroll = ttk.Scrollbar(table_frame, orient="vertical", command=self.table.yview)
        x_scroll = ttk.Scrollbar(table_frame, orient="horizontal", command=self.table.xview)
        self.table.configure(yscrollcommand=y_scroll.set, xscrollcommand=x_scroll.set)
        self.table.grid(row=0, column=0, sticky="nsew")
        y_scroll.grid(row=0, column=1, sticky="ns")
        x_scroll.grid(row=1, column=0, sticky="ew")
        table_frame.rowconfigure(0, weight=1)
        table_frame.columnconfigure(0, weight=1)
        self.table.tag_configure("good", background="#d7eedc", foreground="#183e26")
        self.table.tag_configure("bad", background="#e5e7e9", foreground="#424950")
        self.table.tag_configure("final_medium", background="#f9edbd", foreground="#594400")
        self.table.tag_configure("final_low", background="#f6d7d7", foreground="#752629")

    def choose_folder(self, on_directory):
        selected = filedialog.askdirectory(
            parent=self.winfo_toplevel(),
            initialdir=str(self.folder), mustexist=True,
        )
        if selected:
            on_directory(self, Path(selected))

    def selected(self):
        items = self.table.selection()
        return self.paths.get(items[0]) if items else None

    def select(self, path):
        item = item_id(path)
        if item in self.paths:
            self.table.selection_set(item)
            self.table.focus(item)
            self.table.see(item)


class App:
    def __init__(self, window, review):
        self.window, self.review = window, review
        self.audio = PreviewAudio()
        self.listened = set()
        self.worker = None
        self.generating = False
        self.message = tk.StringVar()
        self.line_label = tk.StringVar(value="Select a take")
        window.title("TheReef · VO Review")
        window.geometry("1450x750")
        window.minsize(900, 500)
        style = ttk.Style(window)
        self.selection_font = font.Font(root=window, font=style.lookup("Treeview", "font"))
        self.selection_font.configure(weight="bold")
        # Remove native selection colors so the status tags supply the row colors.
        colors = {
            option: [
                rule for rule in style.map("Treeview", option) if "selected" not in rule[:-1]
            ]
            for option in ("background", "foreground")
        }
        style.map("Review.Treeview", font=[("selected", str(self.selection_font))], **colors)
        # Tk tiles each image slice. Use large tiles to avoid drawing every pixel separately.
        tile_width, tile_height = 1024, 64
        self.empty_outline = tk.PhotoImage(master=window, width=tile_width, height=tile_height)
        self.selection_outline = self.empty_outline.copy()
        for edge in (
            (0, 0, tile_width, 1),
            (0, tile_height - 1, tile_width, tile_height),
            (0, 1, 1, tile_height - 1),
            (tile_width - 1, 1, tile_width, tile_height - 1),
        ):
            self.selection_outline.put("black", to=edge)
        style.element_create(
            "Review.rowOutline", "image", self.empty_outline,
            ("selected", self.selection_outline), border=1,
        )
        style.layout(
            "Review.Treeview.Row",
            [*style.layout("Treeview.Row"), ("Review.rowOutline", {"sticky": "nswe"})],
        )
        panes = ttk.Panedwindow(window, orient="horizontal")
        panes.pack(fill="both", expand=True)
        self.left = Pane(panes, review.staging, "Staging", self.navigate)
        self.right = Pane(panes, review.final, "Approved", self.navigate)
        self.active_pane = self.left
        for pane in (self.left, self.right):
            panes.add(pane, weight=1)
            pane.table.bind("<space>", lambda _, panel=pane: self.run(self.preview, panel))
            pane.table.bind("<Double-1>", lambda event, panel=pane: self.double_click(event, panel))
            pane.table.bind("<Delete>", lambda _, panel=pane: self.run(self.delete, panel))
            pane.table.bind("<FocusIn>", lambda _, panel=pane: self.run(self.activate_pane, panel))
            pane.table.bind("<<TreeviewSelect>>", lambda _, panel=pane: self.run(self.track, panel))
            for score in range(1, 6):
                for key in (str(score), f"<KP_{score}>"):
                    pane.table.bind(key, lambda _, panel=pane, value=score: self.run(self.rate, panel, value))
        self.left.table.bind("<Return>", lambda _: self.run(self.approve))
        self.left.table.bind("<Right>", lambda _: self.run(self.focus_pane, self.right))
        self.right.table.bind("<Left>", lambda _: self.run(self.focus_pane, self.left))
        ttk.Label(window, textvariable=self.line_label, wraplength=850).pack(fill="x", padx=10)
        commands = ttk.Frame(window, padding=8)
        commands.pack(fill="x")
        for label, action in (
            ("Approve", self.approve), ("Return to Staging", self.unapprove),
            ("More Takes", lambda: self.start_generation("normal")),
            ("TTS override", lambda: self.open_editor("override")),
            ("New Subtitle", lambda: self.open_editor("new")),
            ("Generate Section", lambda: self.open_editor("section")),
        ):
            button = ttk.Button(commands, text=label, command=lambda call=action: self.run(call))
            button.pack(side="left", padx=(0, 6))
            if action == self.approve:
                self.approve_button = button
        for label, default, width in (("Attempts", "4", 4), ("Batch Size", "4", 4), ("Min. VO Score", "3", 5)):
            ttk.Label(commands, text=label).pack(side="left", padx=(5, 2))
            value = ttk.Entry(commands, width=width)
            value.insert(0, default)
            value.pack(side="left")
            if label == "Attempts":
                self.attempts = value
            elif label == "Batch Size":
                self.batch = value
            else:
                self.threshold = value
        self.editor = ttk.Frame(window, padding=(8, 0, 8, 5))
        self.editor.pack(fill="x")
        ttk.Label(window, textvariable=self.message, wraplength=850, padding=8).pack(fill="x")
        window.bind("<F5>", lambda _: self.run(self.refresh))
        window.bind("<FocusIn>", self.focus_in)
        window.protocol("WM_DELETE_WINDOW", self.close)
        window.after_idle(self.run, self.audio.open)
        self.run(self.refresh)
        self.left.table.focus_set()

    def run(self, action, *args):
        try:
            action(*args)
        except (OSError, ValueError, RuntimeError, KeyError, sd.PortAudioError, sf.SoundFileError) as error:
            self.message.set(str(error))
        return "break"

    def focus_in(self, event):
        if event.widget is self.window:
            self.run(self.reload_dialogues)

    def reload_dialogues(self):
        self.review.reload_dialogues()
        self.paint(self.left)
        self.paint(self.right)
        self.describe_focused()
        self.update_approve()

    def refresh(self, *, reload_staging=True):
        self.review.recover()
        if reload_staging:
            self.review.reload_staging()
        self.review.reload_final()
        self.reload_dialogues()

    def navigate(self, pane, folder):
        def go():
            resolved = folder.resolve()
            if not resolved.is_relative_to(pane.root):
                raise ValueError(f"Choose a folder inside {pane.root}")
            pane.folder = resolved
            self.paint(pane)
            if pane is self.left:
                self.review.reload_final()
                items = pane.table.get_children()
                if items:
                    pane.select(pane.paths[items[0]])
                self.track(pane, force=True)
            else:
                self.paint(self.left)
                self.update_approve()
            pane.table.focus_set()
        self.run(go)

    def focus_pane(self, pane):
        pane.table.focus_set()
        if pane.selected() is None:
            items = pane.table.get_children()
            if items:
                pane.select(pane.paths[items[0]])

    def row_for(self, path):
        return self.review.rows.get(canonical_stem(path).casefold()) if path else None

    def display_wav(self, pane, path):
        duration, fingerprint, metadata = self.review.audio(path)
        row = self.row_for(path)
        score = candidate_score(metadata)
        tag = ""
        if pane is self.right:
            score = approval(row)
            status = "Approved" if score else ""
            final_score = approval_score(row)
            if final_score is not None:
                if final_score >= 4:
                    tag = "good"
                elif final_score >= 3:
                    tag = "final_medium"
                else:
                    tag = "final_low"
        else:
            final = self.review.target(self.right.folder, canonical_stem(path))
            existing = final.is_file()
            final_score = approval_score(row) if existing else None
            if existing and approval(row) and self.review.audio(final)[1] == fingerprint:
                status = "Approved"
            elif score is not None:
                good = score > 2 and (final_score is None or score >= final_score)
                status, tag = ("Good Score", "good") if good else ("Bad Score", "bad")
            else:
                status = "Listened" if (path, fingerprint) in self.listened else "New"
        return (path.name, f"{duration:.2f} s", score or "—",
                metadata.get("tts_spoken_text") or "—", status), tag

    def wav_row(self, pane, path):
        try:
            return self.display_wav(pane, path)
        except (OSError, ValueError):
            return (path.name, "—", "—", "—", "WAV Error"), ""

    def paint(self, pane, preferred=None):
        selected = preferred or pane.selected()
        children = sorted(pane.folder.iterdir(), key=lambda path: path.name.casefold())
        pane.label.set(str(pane.folder))
        paths = sorted(
            (path for path in children if path.suffix.lower() == ".wav" and path.is_file()),
            key=sort_key,
        )
        if pane is self.left:
            self.review.index_staging(paths)
        # Update existing items in place to preserve keyboard focus and avoid selection events.
        visible = set(paths)
        for item in pane.table.get_children():
            if pane.paths[item] not in visible:
                pane.table.delete(item)
                del pane.paths[item]
        for index, path in enumerate(paths):
            values, tag = self.wav_row(pane, path)
            item = item_id(path)
            if item in pane.paths:
                pane.table.item(item, values=values, tags=(tag,))
                pane.table.move(item, "", index)
            else:
                pane.paths[item] = path
                pane.table.insert("", index, iid=item, values=values, tags=(tag,))
        if selected and pane.selected() != selected:
            pane.select(selected)

    def track(self, pane, *, force=False):
        selected = pane.selected()
        if selected and (force or selected != pane.followed_selection):
            pane.followed_selection = selected
            name = canonical_stem(selected)
            if pane is self.left:
                matches = self.review.final_index.get(name.casefold(), [])
                if matches:
                    self.follow(self.right, matches[0])
                else:
                    self.right.table.selection_remove(*self.right.table.selection())
                    self.right.followed_selection = None
            else:
                match = self.review.staging_match(name, self.left.folder)
                if match:
                    self.follow(self.left, match)
        elif selected is None:
            pane.followed_selection = None
        self.describe_focused()
        self.update_approve()

    def follow(self, pane, path):
        # Treeview delivers programmatic selection events after this callback returns.
        pane.followed_selection = path
        if pane.folder == path.parent and item_id(path) in pane.paths:
            if pane.selected() != path:
                pane.select(path)
            return
        if pane is self.right:
            affected_names = {wav.stem.casefold() for wav in pane.paths.values()}
        pane.folder = path.parent
        self.paint(pane, path)
        if pane is self.right:
            # Staging compares each take with its counterpart in the current Approved folder.
            affected_names.update(wav.stem.casefold() for wav in pane.paths.values())
            for item, wav in self.left.paths.items():
                if canonical_stem(wav).casefold() in affected_names:
                    values, tag = self.wav_row(self.left, wav)
                    self.left.table.item(item, values=values, tags=(tag,))

    def activate_pane(self, pane):
        self.active_pane = pane
        self.describe(pane)

    def update_approve(self):
        path = self.left.selected()
        row = self.row_for(path)
        enabled = False
        if path and row:
            try:
                metadata = self.review.audio(path)[2]
                score = candidate_score(metadata)
                target = self.review.target(self.right.folder, row[schema.VO_NAME])
                current = approval_score(row) if target.is_file() else None
                enabled = score is not None and (current is None or score >= current)
            except (OSError, ValueError):
                pass
        self.approve_button.state(("!disabled" if enabled else "disabled",))

    def describe_focused(self):
        pane = self.right if self.window.focus_get() is self.right.table else self.left
        self.describe(pane)

    def describe(self, pane=None):
        path = (pane or self.left).selected()
        row = self.row_for(path)
        details = [f"{row[schema.CHARACTER]} · {row[schema.LINE]}" if row else "Select a line"]
        if path:
            try:
                metadata = self.review.audio(path)[2]
            except (OSError, ValueError):
                metadata = {}
            subtitle = metadata.get("subtitle")
            if subtitle and (not row or subtitle != row[schema.LINE]):
                details.append(f"Take subtitle · {subtitle}")
            if metadata.get("text_override"):
                details.append(f"TTS override · {metadata['text_override']}")
            if metadata.get("mood_override"):
                details.append(f"TTS mood · {metadata['mood_override']}")
        self.line_label.set("\n".join(details))

    def double_click(self, event, pane):
        item = pane.table.identify_row(event.y)
        if item:
            pane.table.selection_set(item)
            return self.run(self.preview, pane)

    def stop(self):
        self.audio.stop()

    def preview(self, pane):
        path = pane.selected()
        if not path:
            return
        if self.audio.is_playing(path):
            self.stop()
            self.message.set("Playback stopped")
            return
        self.stop()
        _, fingerprint, _ = self.review.audio(path)
        self.audio.play(path)
        self.listened.add((path, fingerprint))
        self.paint(self.left)
        self.message.set(f"▶ {path.name}")

    def rate(self, pane, score):
        path = pane.selected()
        if path:
            self.stop()
            if pane is self.right:
                self.review.rate_final(path, score)
                self.reload_dialogues()
            else:
                self.review.rate(path, score)
                self.paint(self.left)
                self.update_approve()
            self.message.set(f"{path.name} · {score}/5")

    def approve(self):
        path = self.left.selected()
        if path:
            self.stop()
            target = self.review.approve(path, self.right.folder)
            self.refresh(reload_staging=False)
            self.follow(self.right, target)
            self.message.set(f"Approved · {target}")

    def unapprove(self):
        path = self.right.selected()
        if path:
            self.stop()
            destination = self.review.remove_final(path, return_to_staging=True)
            self.left.folder = destination.parent
            self.refresh(reload_staging=False)
            self.left.select(destination)
            self.left.table.focus_set()
            self.message.set(f"Returned to staging · {destination.name}")

    def delete(self, pane):
        path = pane.selected()
        if not path:
            return
        index = pane.table.index(item_id(path))
        self.stop()
        if pane is self.left:
            path.unlink()
            self.review.audio_cache.pop(path, None)
            self.paint(pane)
        else:
            self.review.remove_final(path, return_to_staging=False)
            self.refresh(reload_staging=False)
        items = pane.table.get_children()
        if items:
            pane.select(pane.paths[items[min(index, len(items) - 1)]])
        self.message.set(f"Deleted · {path.name}")

    def open_editor(self, mode):
        selection = self.left.selected()
        if mode == "override":
            selection = self.active_pane.selected() or selection
        row = self.review.current_row(canonical_stem(selection)) if selection and mode != "section" else None
        if not row and mode != "section":
            raise ValueError("Select a take for the line you want to generate")
        self.review.reload_dialogues()
        for widget in self.editor.winfo_children():
            widget.destroy()
        label = {"section": "Section", "override": "TTS Text", "new": "New Subtitle"}[mode]
        ttk.Label(self.editor, text=label).pack(side="left", padx=(0, 6))
        metadata = {}
        mood = None
        if mode == "section":
            field = ttk.Combobox(self.editor, values=sorted(self.review.frame[schema.SECTION].unique()))
            current = self.row_for(selection)
            if current:
                field.set(current[schema.SECTION])
        else:
            field = ttk.Entry(self.editor)
            default = row[schema.LINE]
            if mode == "override":
                default = row[schema.LINE_TTS]
                try:
                    metadata = self.review.audio(selection)[2]
                except (OSError, ValueError):
                    pass
                override = metadata.get("text_override")
                if isinstance(override, str) and override:
                    default = override
            field.insert(0, default)
        field.pack(side="left", fill="x", expand=True)
        if mode == "override":
            ttk.Label(self.editor, text="Mood").pack(side="left", padx=6)
            line_mood = row[schema.MOOD]
            default_mood = f"From line ({line_mood})"
            overrides = tuple(value for value in MOOD_OVERRIDES if value != line_mood)
            mood = ttk.Combobox(
                self.editor, values=(default_mood, *overrides), state="readonly", width=23
            )
            saved_mood = metadata.get("mood_override")
            mood.set(saved_mood if saved_mood in overrides else default_mood)
            mood.pack(side="left")

        def submit():
            mood_override = mood.get() if mood is not None and mood.current() > 0 else None
            return self.run(self.start_generation, mode, field.get(), row, mood_override)

        field.bind("<Return>", lambda _: submit())
        if mood is not None:
            mood.bind("<Return>", lambda _: submit())
        ttk.Button(self.editor, text="Generate", command=submit).pack(side="left", padx=(6, 0))
        field.focus_set()

    def start_generation(self, mode, value=None, opened_row=None, mood_override=None):
        if self.generating:
            raise ValueError("Generation is already in progress")
        attempts, batch = int(self.attempts.get()), int(self.batch.get())
        threshold_text = self.threshold.get().strip()
        threshold = float(threshold_text.replace(",", ".")) if threshold_text else None
        if attempts < 1 or batch < 1 or (threshold is not None and not 1 <= threshold <= 5):
            raise ValueError("Attempts and batch size must be positive. Min. VO score must be between 1 and 5.")
        section = None
        if mode == "section":
            self.review.reload_dialogues()
            frame = self.review.frame
            section = value.strip()
            if section not in set(frame[schema.SECTION]):
                raise ValueError("Choose a section from the list")
        else:
            path = self.left.selected()
            if not opened_row and not path:
                raise ValueError("Select a take for the line you want to generate")
            name = opened_row[schema.VO_NAME] if opened_row else canonical_stem(path)
            row = self.review.current_row(name)
            if opened_row and any(
                opened_row[key] != row[key]
                for key in (schema.LINE, schema.LINE_TTS, schema.MOOD, schema.CHARACTER, schema.SOURCE_PATH)
            ):
                raise ValueError("The dialogue line changed after you opened the editor")
            frame = self.review.frame.loc[self.review.frame[schema.VO_NAME] == row[schema.VO_NAME]].copy()
            if mode != "normal" and not value.strip():
                raise ValueError("Enter text")
            if mode == "override":
                frame[schema.LINE_TTS] = value
                frame["text_override"] = value
                if mood_override is not None:
                    frame[schema.MOOD] = mood_override
                    frame["mood_override"] = mood_override
            elif mode == "new":
                value = value.strip()
                frame["original_subtitle"] = row[schema.LINE]
                frame[schema.LINE] = value
                frame[schema.LINE_TTS] = apply_tts_corrections(value, load_tts_corrections(self.review.corrections))
        if self.worker is None or not self.worker.is_alive():
            self.requests, self.replies = mp.Queue(), mp.Queue()
            self.worker = mp.Process(
                target=generate, args=(self.requests, self.replies, self.review.staging), daemon=True
            )
            self.worker.start()
        self.requests.put((frame, section, attempts, batch, threshold))
        self.generating = True
        self.message.set("Generating WAV files…")
        self.window.after(200, self.poll_generation)

    def poll_generation(self):
        try:
            files, error = self.replies.get_nowait()
        except Empty:
            if self.worker.is_alive():
                self.window.after(200, self.poll_generation)
                return
            files, error = [], "The generation process exited"
        self.generating = False
        if files:
            paths = [Path(file) for file in files]
            self.review.index_staging(paths)
            first = paths[0]
            self.left.folder = first.parent
            self.run(self.paint, self.left, first)
        if error:
            self.message.set(error)
        elif files:
            self.message.set(f"WAV files generated · {len(files)}")
        else:
            self.message.set("No WAV files were saved. See the console for details.")

    def close(self):
        self.run(self.audio.close)
        if self.worker is not None and self.worker.is_alive():
            self.worker.terminate()
        self.window.destroy()


def main():
    parser = argparse.ArgumentParser(description="TheReef VO Review")
    parser.add_argument("--staging", type=Path, default=TTS / "vo")
    parser.add_argument("--final", type=Path)
    parser.add_argument("--story", type=Path, default=REPOSITORY_ROOT / "Obsidian" / "Story")
    args = parser.parse_args()
    if args.final is None:
        try:
            args.final = gothic_root(REPOSITORY_ROOT) / "_work" / "DATA" / "SOUND" / "SPEECH_THEREEF"
        except (ValueError, OSError) as error:
            parser.error(str(error))
    args.staging.mkdir(parents=True, exist_ok=True)
    with (args.staging / ".vo-review.lock").open("a+b") as lock:
        try:
            msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
        except OSError:
            parser.exit(1, "This staging folder is already open in VO Review.\n")
        window = tk.Tk()
        App(window, Review(args.staging, args.final, args.story))
        window.mainloop()


if __name__ == "__main__":
    mp.freeze_support()
    main()
