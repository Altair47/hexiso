# Changelog

Each `## <version>` section becomes the notes of that GitHub release. CI publishes the release when the
tag `v<version>` is pushed, and refuses to if the section is missing.

## 0.2.1 - 2026-11-29

A bug-fix release. No new features.

### Fixes
- **Command line no longer crashes on non-English file names**: the progress line could crash when a long file name held Greek, accented or other non-Latin letters.
- **Command line no longer freezes after an internal error**: if a command hit an unexpected error, `hexiso` could hang with its progress line still showing. It now stops and reports the error.
- **Damaged UDF images give an error instead of crashing**: a UDF image with an invalid partition number now shows "UDF partition reference invalid".

## 0.2.0 - 2026-11-18

### What's new
- **Faster mounting, no PowerShell**: mount, unmount, the list of mounted images and eject now call Windows directly (about 0.1 s instead of seconds). Mounted VHDs are listed too.
- **Remount is instant**: it used to wait about 10 seconds and report the drive as `?:`.
- **Already-mounted dialog**: every drive has its own **open** and **eject** button.
- **Removed "mount another copy"** (and `mount --again`): Windows treats a second drive of the same file as the first one, so it recorded the wrong letter and could not eject one copy.
- **Clear message for standard (non-admin) accounts**: mounting needs an administrator account, and HEXISO now says so plainly.
- New command: `hexiso eject --drive E`.
- Extract and USB copy list each file that failed and why.

### Safety
- Extracting can no longer write outside the chosen folder (names like `..`, `CON`, `a/../b` are made safe; duplicate names get ` (2)`).
- Damaged or malicious CSO / HXZ / GPT / ZIP headers give an error instead of crashing or using all memory.
- The USB format option only accepts FAT32, NTFS or exFAT.
- Converting no longer deletes the old file before the new one is in place.

## 0.1.0 - 2026-11-12

First release.
