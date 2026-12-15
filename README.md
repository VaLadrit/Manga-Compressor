# Manga Compressor

A simple Windows PowerShell tool that combines multiple manga chapter files into CBZ archives for e-readers.

Choose between combining all chapters into one large CBZ archive or automatically splitting them into separate archives by volume.

## Features

- **Merge all chapters** into one CBZ archive.
- **Split by volumes** into separate CBZ archives.
- **Review and manually override volume assignments** for one export.
- **Preview volume assignments** without creating or changing files.
- Supports CBZ and ZIP chapter archives.
- Supports folders containing manga page images.
- Natural sorting of chapters and pages.
- Built-in progress bar.
- Automatic output folder creation.
- Prevents overwriting existing archives.

## Requirements

- Windows 10 / Windows 11.
- Windows PowerShell 5.1 or PowerShell 7+.
- No Python or additional dependencies required.

## How to use

1. Download and extract the ZIP package.
2. Run the `.bat` launcher.
3. Select the folder containing your manga chapters.
4. Choose an export mode:
   - `1` - Merge everything into one CBZ archive.
   - `2` - Check volume assignments, then split chapters into separate CBZ archives.
   - `3` - List chapters, chapter counts, and page counts by volume without writing files.
   - `4` - Start with automatic detection, then review and edit individual volume assignments before export.
5. Enter the manga title (after confirming the plan in mode 4; not needed in mode 3).
6. Wait for the process to finish.

All generated archives will be saved in a `CBZ_Export` folder.

## Volume Detection

The script detects volume numbers from archive filenames and parent folder names.

Supported naming formats:

- `Tom 1`
- `Том 2`
- `Volume 3`
- `Vol. 4`
- `v05`

An archive's filename and its parent folders inside the selected folder must agree when they contain volume labels. Repeated labels for the same volume are fine. If there are no labels inside the selected folder for a chapter, the selected folder's name is checked as a fallback.

Modes `2` and `3` report missing, invalid, or conflicting labels with the affected chapter paths. They do not guess a volume or write output in those cases. Use mode `4` to resolve these assignments without renaming files, or use mode `1` for an export that ignores volume labels.

Mode `4` lists numbered chapters and their detected volumes. Enter a chapter number followed by a positive whole volume number, for example `3 2` assigns chapter 3 in the displayed list to volume 2. You can override an existing assignment as well as fill a missing or conflicting one. Press Enter to confirm once every chapter has a volume, or enter `Q` to cancel. Overrides apply only to this export and do not change source files.

**Note:** Volume detection relies on filenames and folder names. The script does not determine volume boundaries from chapter numbers or manga content.

## Supported Formats

Input archives:
- `.cbz`
- `.zip`

Image formats:
- `.jpg`
- `.jpeg`
- `.png`
- `.webp`
- `.gif`
- `.bmp`
- `.avif`
- `.tif`
- `.tiff`

## Output Example

```text
CBZ_Export/
├── Manga-tom-1.cbz
├── Manga-tom-2.cbz
└── Manga-tom-3.cbz
```

The resulting CBZ files can be transferred to any e-reader that supports the CBZ format.

## Disclaimer

This is an independent community project and is not affiliated with any manga reader or content provider.
