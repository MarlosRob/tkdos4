# TK-DOS 4

**A new disk operating system for the TK2000, written from scratch in 6502 assembly.**

TK-DOS 4 brings an MS-DOS style command line to the Brazilian TK2000 (Microdigital, 6502 CPU) with the standard
5¼" Disk II drive. It replaces the old DOS 3.3 workflow with folders, wildcards, batch files, two-drive support and
a complete set of disk utilities, while keeping the original hardware untouched.

![TK-DOS 4 running (simulator)](docs/screenshots.png)

## Highlights

- **MS-DOS style shell**: `DIR`, `TYPE`, `COPY`, `DEL`, `REN`, `MD`, `RD`, `CD`, `PATH`, `CLS`, `VER`, `ECHO`, `PAUSE`, `REM`, `EXIT`.
- **Folders and wildcards**: one level of folders, `*` and `?` patterns, `DIR /W /P /S`.
- **Batch files** (`.BAT`) with `%1` style arguments, `GOTO`, `IF`, `CALL`, `SHIFT` and an `AUTOEXEC.BAT` at boot.
- **Two drives** (`A:` and `B:`), with disk-swap prompts when only one drive is present.
- **Disk utilities**: `FORMAT` (asks for the volume name and copies the disk tools to the new disk), `DISKCOPY`, `XCOPY`,
  `CHKDSK [/F]`, `SCANDISK` (with defragmentation), `LABEL`, `FREE`, `MEM`, `EDIT` (text editor), `DATE` and `TIME`.
- **Fast disk access**: a new RWTS that reads a whole track at once and decodes it afterwards.
- **Return to BASIC and back**: `EXIT` goes to the TK2000 ROM BASIC; `CALL 976` or `&` returns to the DOS.

## Disk format

TK-DOS 4 uses its own file system on the standard Disk II layout (35 tracks × 16 sectors × 256 bytes = 143,360 bytes,
6-and-2 GCR encoding). It is not DOS 3.3 and it is not FAT.

| Area | Location | Content |
|---|---|---|
| Boot | track 0 | boot loader and DOS kernel (stage 2) |
| Volume header | track 17, sector 0 | `TK4` signature and volume name (up to 11 characters) |
| Free-space map | track 17, sector 1 | one bit per sector (560 sectors) |
| Root directory | track 17, sectors 2–9 | 64 entries of 32 bytes; each folder has its own 8-sector directory |
| Data | all other sectors | files stored as contiguous runs of 256-byte sectors |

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
| `guia/` | user guide (PDF, Portuguese) and its generator |
| `LEIA-ME.txt` | release notes for every version (Portuguese) |

## Building

Requirements: Python 3.

The boot sector is based on the first sector of a TK2000 DOS 3.3 disk, which is not included in this repository.
Place a TK2000 DOS 3.3 disk image named `tk33.dsk` in the repository root, then run from the root:

```sh
BOOT=1 SYS=sys_shell.asm OUT=TKDOS4.dsk python3 build.py
```

Add `DEFTEST=extras_t11.py` to build the test disk with a large set of sample files.

## Testing

The test scripts run the real disk image on a 6502 simulator (py65) with a model of the Disk II controller.
They need the TK2000 ROM (`rom/tk2000.rom`) and the Disk II 16-sector boot PROM (`rom/diskii_p5.bin`), which are not
included. Some scripts in `testes/` still use the author's working folders and may need their paths adjusted.

## Status

Current version: **e** (13 Dec 2026). All features were tested end to end in the simulator.
Testing on real TK2000 hardware is in progress.

## Author

Marlos Roberto Vasconcelos — Curitiba, Brazil.
