import os

def merge_files(root_dir, ext: str, output_file):
    with open(output_file, 'w', encoding='utf-8') as outfile:
        for dirpath, dirnames, filenames in os.walk(root_dir):
            for filename in filenames:
                if filename.lower().endswith(ext):
                    print(f"Process {filename}")
                    full_path = os.path.join(dirpath, filename)
                    rel_path = os.path.relpath(full_path, root_dir)

                    outfile.write(f"\n\n---\n## File: {rel_path}\n---\n\n")

                    with open(full_path, 'r', encoding='utf-8') as infile:
                        content = infile.read()
                        outfile.write(content)

    print(f"Ready: {output_file}")


if __name__ == "__main__":
    merge_files(root_dir=r"H:\My Drive\Gothic\The Reef (github)\Story", r"./Story.md", ext=".md")