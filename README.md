<div align="center">

# Unpack-Subfolders

**Flatten a folder tree in one double-click — every file from every subfolder, moved up to the top.**

Drop `Unpack-Subfolders.bat` into a folder, run it, and all files nested in its subdirectories are moved into that folder. Name collisions are renamed safely (`name (1).ext`, `name (2).ext`, …) instead of overwriting — and names containing `!` or `%` survive intact.

[![offline 100%](https://img.shields.io/badge/offline-100%25-0b7d72)](#privacy)
[![zero dependencies](https://img.shields.io/badge/dependencies-0-2ea44f)](#requirements)
[![no telemetry](https://img.shields.io/badge/telemetry-none-0b7d72)](#privacy)
[![Apache 2.0 license](https://img.shields.io/badge/license-Apache--2.0-blue)](#license)

English | [فارسی](README.FA.md)

</div>

---

**Download (V6):** [release page](https://github.com/Polaris-Void/Unpack-Subfolders/releases/tag/V6) · [Unpack-Subfolders.bat](https://github.com/Polaris-Void/Unpack-Subfolders/releases/download/V6/Unpack-Subfolders.bat)


## What it does

Downloaded archives, exported projects and camera dumps love to bury files
five folders deep. This script walks the whole tree under its own folder
and **moves** every file it finds up into the folder the script lives in —
one flat pile, ready to sort, rename or archive.

## Features

- **Recursive** — every subfolder, however deep
- **Collision-safe** — a duplicate name becomes `name (1).ext`, then `(2)`, …
  the first free number; nothing is ever overwritten
- **`!`/`%`-proof names** — delayed expansion stays off for the whole
  script and names travel through variables, not call arguments, so file
  names containing exclamation marks or percent signs are moved literally,
  including on the collision-renaming path
- **Self-aware** — the script never moves itself
- **Confirmation first** — shows the folder and the no-undo warning, and
  only proceeds on `Y`
- **Honest counts** — every move is checked; the final message reports
  moved / renamed / failed, and failures are shown as `[FAIL]`
- **No admin, no install, no network** — only built-in Windows tools
  (`cmd.exe` plus the `choice`/`timeout` utilities that ship with Windows)
- Closes itself after 5 seconds (or any key press)
- Exit codes: `0` completed (including nothing to move), `1` refused/error or at least one file failed, `2` cancelled (nothing moved)

<a name="requirements"></a>
## Requirements

Windows 10/11 (the script uses `choice` and `timeout`, so older Windows
versions are not supported). No administrator rights needed —
only write permission on the folder you run it in.

## Usage

1. Copy `Unpack-Subfolders.bat` into the folder you want to flatten.
2. Double-click it, read the warning, and confirm with `Y` (`N` cancels
   with nothing moved). Each moved file is echoed; renames are marked
   `[duplicate avoided]` and failures `[FAIL]`.
3. Read the final moved/renamed/failed count — every file that could be
   moved now sits in that folder.

> ⚠️ **This is a move, not a copy, and there is no undo.** The original
> folder structure is not recorded anywhere. If the structure matters,
> copy the folder first and run the script on the copy. Empty subfolders
> are left behind (delete them yourself once you are sure), and files the
> script cannot access (locked or permission-denied) stay where they are.
> Hidden/system files and the contents of junctions or symlinks may not
> be traversed, so check the subfolders afterwards. As a safety net the
> script refuses to run in a drive root, a UNC share root
> (`\\server\share\`), a system/profile root folder, or anywhere inside
> the Windows, Program Files, ProgramData or profile `AppData` folders.
> Very long paths (over 260 characters) and file names outside the
> console code page may also fail or be skipped — check afterwards.

## Exactly what changes

<table width="100%">
<thead><tr><th align="left">Item</th><th align="left">Effect</th></tr></thead>
<tbody>
<tr><td align="left">Files in subfolders</td><td align="left"><strong>Moved</strong> into the script folder; renamed <code>name (N).ext</code> on collision</td></tr>
<tr><td align="left">Files already in the folder</td><td align="left">Untouched</td></tr>
<tr><td align="left">Subfolders themselves</td><td align="left">Left in place (possibly empty afterwards)</td></tr>
<tr><td align="left">The script</td><td align="left">Never moves itself</td></tr>
<tr><td align="left">Registry / system</td><td align="left">Nothing is touched</td></tr>
</tbody></table>

## FAQ

**Can I undo it?** No — the script keeps no log of where files came from.
Run it on a copy if you might want the tree back.

**Why are empty folders still there?** By design: the script only moves
files. Deleting folders is left to you, after a quick look.

**Does it need administrator rights?** No.

<a name="privacy"></a>
## Privacy

Fully offline. No network requests, no telemetry, no files written besides
the moves you asked for.

## License

Released under the [Apache License 2.0](LICENSE). See [SECURITY.md](SECURITY.md)
for the security policy and legal disclaimer; report issues through the
repository's Issues tab.
