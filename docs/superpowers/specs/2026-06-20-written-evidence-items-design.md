# Written Evidence Items

## Scope

Add five readable `C_Item` instances for the chapter-two written evidence:

- `ItWrReefSecrecyOrder` — приказ о неразглашении;
- `ItWrReefNavigatorWeatherLog` — запись штурмана о погоде;
- `ItWrReefSailorLetter` — неотправленное письмо матроса;
- `ItWrReefWinchFaultReport` — ведомость неисправности лебёдки;
- `ItWrReefCaptainChainLog` — запись капитана о цепи.

The displayed Russian text must match the corresponding notes in `Obsidian/Story/Documents`.

## Item and document presentation

Implement the instances in `Items/ReefItems.d`, following `ItWrPirateDiary` and nearby `ItWr*` conventions.

- category: `ITEM_KAT_DOCS`;
- flags: `ITEM_MISSION`;
- world visual: `ItWr_Scroll_01.3ds`;
- interaction scheme: `MAP`;
- document: one page with `LETTERS.TGA`;
- font: `font_15_book.tga` for the entire document;
- margins: generous, uniform margins suitable for the 512x512 sheet.

Do not use a two-page book background: every source is a single loose sheet, letter, report, or torn journal page.

## Read state

Declare one global integer flag per document in `Story/Story_Globals.d`:

- `Read_SecrecyOrder`;
- `Read_NavigatorWeatherLog`;
- `Read_SailorLetter`;
- `Read_WinchFaultReport`;
- `Read_CaptainChainLog`.

Each item has a dedicated `Use...()` function. Opening the item sets its corresponding flag to `TRUE` and then shows the document. Re-reading is harmless and leaves the flag set. Possession alone does not set the flag.

These globals are intended for later direct use in dialogue conditions.

## Verification

Add integration coverage that checks all five instances, their use callbacks, the readable text, the large book font, and the five read-state assignments. Run the full DaedalusMock integration suite after implementation. Preserve Win-1251 encoding and CRLF line endings in touched `.d` files.
