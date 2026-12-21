# TK-DOS 4

**A new disk operating system for the TK2000, written from scratch in 6502 assembly.**

TK-DOS 4 brings an MS-DOS style command line to the Brazilian TK2000 (Microdigital, 6502 CPU) with the standard
5¼" Disk II drive. It replaces the old DOS 3.3 workflow with folders, wildcards, batch files, two-drive support and
a complete set of disk utilities, while keeping the original hardware untouched.

![TK-DOS 4 running (simulator)](docs/screenshots.png)

## Highlights

- **MS-DOS style shell**: `DIR`, `TYPE`, `COPY` (including `COPY CON`), `DEL`, `REN`, `MD`, `RD`, `CD`, `PATH`, `CLS`, `VER`, `ECHO`, `PAUSE`, `REM`, `EXIT`.
- **Folders and wildcards**: one level of folders, `*` and `?` patterns, `DIR /W /P /S`.
- **Batch files** (`.BAT`) with `%1` style arguments, `GOTO`, `IF`, `CALL`, `SHIFT` and an `AUTOEXEC.BAT` at boot.
- **Two drives** (`A:` and `B:`), with disk-swap prompts when only one drive is present.
- **Disk utilities**: `FORMAT` (asks for the volume name and copies the disk tools to the new disk), `DISKCOPY`, `XCOPY`,
  `CHKDSK [/F]`, `SCANDISK` (with defragmentation), `LABEL`, `FREE`, `MEM`, `EDIT` (text editor), `DATE` and `TIME`.
- **Fast disk access**: a new RWTS that reads a whole track at once and decodes it afterwards.
- **Return to BASIC and back**: `EXIT` goes to the TK2000 ROM BASIC; `CALL 976` or `&` returns to the DOS.
- **Allocation table** (version o, simulator only): TK4FS keeps a 12-bit allocation table on track 17, so a file can be stored in pieces and `DISK FULL` only appears when the disk is really full. Old disks are converted on their first write. Version p starts the free-sector search in the table window where the last write ended (faster writes, simulator only). Version q: `EDIT B:FILE` opens and saves the file on drive B: (simulator only).
- **Disk commands in BASIC** (version m, 64K TK, simulator only): with `BASICDOS.SYS` on the disk, `EXIT` loads a resident DOS at `$7800-$9FFF` and BASIC gets `CATALOG`, `SAVE`, `LOAD`, `RUN`, `BSAVE`, `BLOAD`, `BRUN`, `DELETE`, `RENAME`, sequential files (`OPEN`, `WRITE`, `READ`, `APPEND`, `CLOSE`) and `FORMAT` via `PRINT CHR$(4)"..."`. Version n adds `LOCK`/`UNLOCK`, `VERIFY`, `EXEC` and random-access files (`OPEN name,L len`, `READ`/`WRITE name,R n`); HIMEM is now `$7800`.

## Disk format

TK-DOS 4 uses its own file system, named **TK4FS**, on the standard Disk II layout (35 tracks × 16 sectors × 256 bytes =
143,360 bytes, 6-and-2 GCR encoding). It is not DOS 3.3 and it is not FAT.

| Area | Location | Content |
|---|---|---|
| Boot | track 0 | boot loader and DOS kernel (stage 2) |
| Volume header | track 17, sector 0 | `TK4` signature and volume name (up to 11 characters) |
| Volume header | track 17, sector 0, byte 0 | `$D4` = disk with allocation table (version o); `$54` = old disk, converted on its first write |
| Old free-space map | track 17, sector 1 | one bit per sector (560 sectors); still kept on old disks |
| Root directory | track 17, sectors 2–9 | 64 entries of 32 bytes; each folder has its own 8-sector directory, stored as a chain |
| DEFRAG journal | track 17, sectors 10–11 | lets SCANDISK finish or undo a DEFRAG cut by a power failure |
| Allocation table | track 17, sectors 12–15 | 12 bits per sector: 0 free, `$FFE` system, `$FFF` end of file, other = next sector |
| Data | all other sectors | files stored as chains of 256-byte sectors (any order, any number of pieces) |

## COBOL-80 for TK-DOS 4

`cobol80/` holds a native COBOL-80 compiler that runs on the TK2000 under TK-DOS 4 (version **2.5**, 21 Dec 2026,
built against TK-DOS 4 version p; needs a 64K TK2000). It compiles `.CBL` sources on the TK into `.COM` programs, with
sequential, relative and indexed files, tables, `INSPECT`/`STRING`/`UNSTRING`, `EVALUATE`, subprograms with `CALL`,
`SORT`/`MERGE`, `DECLARATIVES`, functions and screen handling. Since V2.5: alternate record keys (`ALTERNATE RECORD KEY`, up to 2, with `DUPLICATES`), nested programs in the same source (`IS INITIAL`, `END PROGRAM`), `LINE`/`COLUMN` taken from fields and group `VALUE ZEROS/SPACES`. Fixed-format and free-format sources from the internet are accepted.
The compiler calls the DOS at fixed addresses, so use the compiler and the DOS from the same release.
Binaries and guides in `cobol80/bin/` (English edition in `cobol80/bin/EN/`, guide `COBOL80_TKDOS4_guide_EN.pdf`),
sources in `cobol80/cobol/`, notes in `cobol80/README_EN.txt`, `cobol80/README_V22_EN.txt`, `cobol80/README_V23_EN.txt`, `cobol80/README_V24_EN.txt`, `cobol80/README_V25_EN.txt` and `cobol80/discos/README_15DISKS_EN.txt` (15 disks: examples, an 8-lesson COBOL course, a simple bank, a work disk, the DOS tools and the V2.4 example; the disks are still the V2.4 ones, the V2.5 binaries are in `cobol80/bin/`; at least 40,960 bytes free on every disk; since V2.3 XCOPY is only on disk 14). The 15 ready-made disk images (.dsk) are in `cobol80/discos/`; the plain TK-DOS 4 disks (Portuguese and English) are in `discos/`.
Tested in the simulator; real-TK2000 testing is in progress.

## TK4DISCO: TK4FS disk images on Windows

A PC cannot read a TK-DOS 4 floppy (the Disk II writes GCR, a PC floppy controller reads MFM), but the `.dsk` image can be
opened on Windows with **TK4DISCO** (`tk4disco/`). It is a single self-contained `.exe` with a window: it lists the disk
and its folders, copies files out to the PC, puts PC files on the disk (for example a `.CBL` source downloaded from the
internet), deletes files and creates folders. Text files (`.CBL`, `.TXT`, `.BAT`, ...) are converted between PC line
endings and the TK2000 format; lowercase becomes uppercase because the TK2000 ROM has no lowercase characters.
Before the first change it saves a dated backup copy of the `.dsk`. `tk4cli` is the same engine on the command line.
Tested only under Wine on Linux, not on a real Windows PC yet.

## Repository layout

| Path | Content |
|---|---|
| `stage2.asm` | DOS kernel: RWTS, file system, program loader |
| `sys_shell.asm` | command shell (`TKDOS4.SYS`) |
| `*.asm`, `*.inc` | utilities (`FORMAT`, `CHKDSK`, `SCANDISK`, `XCOPY`, `DISKCOPY`, `EDIT`, ...) and shared routines |
| `asm6502.py` | the 6502 assembler used by the build |
| `build.py`, `extras.py` | builds the bootable `.dsk` image |
| `m/` | Disk II model and test runner used by the simulator tests |
| `testes/` | regression and end-to-end test scripts |
| `lang_en.py` | English screen texts used by the English build |
| `guia/` | user guides in English (`TKDOS4_User_Guide.pdf`, `gen_en.py`) and Portuguese (`TKDOS4_Guia_de_uso.pdf`, `gen.py`) |
| `cobol80/` | COBOL-80 compiler for TK-DOS 4 (sources, binaries, guide) |
| `tk4disco/` | TK4DISCO (Windows program for TK4FS `.dsk` images) and `tk4cli`, in C; `build.sh` builds them with `zig cc` |
| `CHANGELOG.txt` | release notes for every version (English) |
| `LEIA-ME.txt` | release notes for every version (Portuguese) |

## Building

Requirements: Python 3.

The boot sector is based on the first sector of a TK2000 DOS 3.3 disk, which is not included in this repository.
Place a TK2000 DOS 3.3 disk image named `tk33.dsk` in the repository root, then run from the root:

```sh
BOOT=1 SYS=sys_shell.asm OUT=TKDOS4.dsk python3 build.py
```

Add `DEFTEST=extras_t11.py` to build the test disk with a large set of sample files.

### English edition

The same sources build an English disk: every screen message is translated at build time from the table in
`lang_en.py`, so both editions run the same code.

```sh
LANG_TK=EN BOOT=1 SYS=sys_shell.asm OUT=TKDOS4_EN.dsk python3 build.py
```

On the English disk, yes is `Y`, thousands use a comma, folders show as `<DIR>`, and the sample files are
`README.TXT`, `BATCH.BAT`, `TEST.BAT`, `DATA.BIN` and `LONG.COM`. Without `LANG_TK=EN` the build produces the
Portuguese disk, byte-identical to the one built before the English table existed.

## Testing

The test scripts run the real disk image on a 6502 simulator (py65) with a model of the Disk II controller.
They need the TK2000 ROM (`rom/tk2000.rom`) and the Disk II 16-sector boot PROM (`rom/diskii_p5.bin`), which are not
included. Some scripts in `testes/` still use the author's working folders and may need their paths adjusted.

## Status

Current version: **l** (14 Dec 2026), in Portuguese and English. All features were tested end to end in the simulator only, not on a real TK2000.
Testing on real TK2000 hardware is in progress.

## Author

Marlos Roberto Vasconcelos — Curitiba, Brazil.
