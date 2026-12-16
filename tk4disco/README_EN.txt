VERSION o (2026-12-16): ALLOCATION TABLE
  TK4DISCO and tk4cli now use the allocation table of TK-DOS 4 version o (track 17, sectors 12 to 15).
  - A file can be written in pieces: "disk full" only when sectors really run out.
  - An old disk (no table) is converted on its first write, like TK-DOS 4 does. If the DEFRAG journal is pending,
    the write is refused until SCANDISK is run on the TK.
  - Tested only on Linux (tk4cli): disk in pieces read identical (13 of 13), a 20,000-byte file in 29 pieces written
    and read back identical, old disk converted (23 of 23 identical), the resulting disk read by TK-DOS 4 in the
    simulator. The Windows .exe was NOT tested in this version.

TK4DISCO - TK-DOS 4 TK4FS DISKS ON WINDOWS (14/12/2026; English edition 15/12/2026)
(English version of LEIA-ME.txt)

WHAT IT IS
  TK4FS is the name of the TK-DOS 4 file system (it is not FAT and not DOS 3.3).
  A PC cannot read the physical TK2000 floppy (the Disk II writes GCR and the PC controller reads MFM),
  but it can read the .dsk image. TK4DISCO opens that image in a Windows window.
  TK4DISCO_EN.exe is the English edition; TK4DISCO.exe is the Portuguese one. Both run the same code.

WHAT IT DOES
  Open disk       opens a TK-DOS 4 .dsk image (143,360 bytes, TK4 signature).
  Add files       puts PC files on the disk (or in the open folder). You can also drag files onto the window.
                  If the name already exists on the disk, it asks whether to replace it.
  Copy to PC      copies the selected files to a PC folder.
  Delete          deletes the selected files from the disk (a folder only if it is empty).
  New folder      creates a folder in the root (TK-DOS 4 has one level of folders).
  Double-click a folder to enter it; ".." goes back to the root.
  Bottom bar: format (TK4FS), volume name, number of files and free space.

TEXT FILES (.CBL .COB .CPY .TXT .BAT .LST .LOG .ASM .INC .DOC .CSV .ME)
  With "Convert text files" checked:
  - from PC to TK: PC line endings become TK line endings; lowercase letters become uppercase (the TK2000 ROM has no
    lowercase: TYPE and EDIT would show symbols); accented letters become plain letters.
  - from TK to PC: TK line endings become Windows line endings; the file opens in Notepad.
  .COM programs and other binary files are copied unchanged.

NAMES
  On the TK a name has up to 20 characters, with no spaces. A PC name with spaces or accents is converted
  (e.g. "Relatorio de vendas 2026.cbl" becomes RELATORIO_DE_VEN.CBL).

SAFETY
  Before the first change, the program writes a copy of the whole .dsk next to it,
  with the date and time in the name (e.g. COBOL80_TKDOS4.dsk.20261214-165120.bak).

LIMITS (of TK4FS)
  64 items per folder, files up to 65,280 bytes, contiguous files (a free run of sectors as long as the file is
  needed; if there is none, run SCANDISK on the TK to join the free space).

REQUIREMENTS
  Windows 10 or 11, 64-bit. A single file (TK4DISCO_EN.exe or TK4DISCO.exe), no installation.
  tk4cli_en.exe (tk4cli.exe in Portuguese) is the same engine on the command line:
    tk4cli_en DISK.dsk dir | put | get | del | md

BUILDING
  build.sh builds both editions with Zig (pip install ziglang) and gcc. lang_en.py swaps the screen texts of
  tk4win.c, tk4fs.c and tk4cli.c into build_en/ and stops if any text in its table is not found; the Portuguese
  sources are not changed. In English, thousands use a comma (39,424) instead of a dot.

TESTED (Wine on Linux, NOT on a real Windows PC)
  Portuguese edition (14/12): open disk; add a file whose name has spaces and accents; ask and replace an existing
  file; copy a .CBL to the PC (opens with Windows line endings); delete; create a folder; errors for a non-empty
  folder and for a disk that is not TK4FS; enter a folder and go back with ".."; .bak backup copy. In the TK
  simulator: a .CBL added by the program compiles and runs in COBOL-80, CHKDSK with no errors.
  English edition (15/12): window opened with a COBOL-80 V1.6 disk (all labels, types and the bottom bar in English,
  thousands with a comma); tk4cli_en dir, put and error messages in English.
NOT TESTED
  Real Windows; dragging files onto the window; a real TK2000 reading a disk changed by the program.
  The Yes/No buttons appear in the Windows language (under Wine they were in English).
