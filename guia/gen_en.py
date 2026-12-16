from reportlab.lib.pagesizes import A4
from reportlab.platypus import *
from reportlab.lib.styles import ParagraphStyle as PS
from reportlab.lib import colors
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import glob
reg=[f for f in glob.glob('/usr/share/fonts/**/DejaVuSans.ttf',recursive=True)][0]
bold=reg.replace('DejaVuSans.ttf','DejaVuSans-Bold.ttf')
mono=reg.replace('DejaVuSans.ttf','DejaVuSansMono.ttf')
pdfmetrics.registerFont(TTFont('S',reg));pdfmetrics.registerFont(TTFont('SB',bold));pdfmetrics.registerFont(TTFont('M',mono))
pdfmetrics.registerFontFamily('S',normal='S',bold='SB',italic='S',boldItalic='SB')
INK=colors.HexColor('#1b2a3a');ACC=colors.HexColor('#1f5f8b');BG=colors.HexColor('#eef3f7')
B=PS('b',fontName='S',fontSize=10,leading=14.5,textColor=INK,spaceAfter=5)
H1=PS('h1',parent=B,fontName='SB',fontSize=17,leading=21,textColor=ACC,spaceBefore=10,spaceAfter=7)
H2=PS('h2',parent=B,fontName='SB',fontSize=12,leading=16,textColor=INK,spaceBefore=8,spaceAfter=4)
CODE=PS('c',parent=B,fontName='M',fontSize=8.8,leading=12,backColor=BG,borderPadding=(4,5,4,5),spaceBefore=3,spaceAfter=8,leftIndent=4)
NOTE=PS('n',parent=B,fontSize=9.2,leading=13,backColor=colors.HexColor('#fff4dc'),borderPadding=(5,6,5,6),spaceBefore=4,spaceAfter=9)
TC=PS('tc',parent=B,fontSize=9,leading=12.2,spaceAfter=0)
TCM=PS('tcm',parent=TC,fontName='M',fontSize=8.6)
def P(t):return Paragraph(t,B)
def C(t):return Preformatted(t,CODE)
def N(t):return Paragraph(t,NOTE)
def T(rows,w):
    d=[[Paragraph(a,TCM if i and j==0 else TC) for j,a in enumerate(r)] for i,r in enumerate(rows)]
    t=Table(d,colWidths=[x*mm for x in w],repeatRows=1)
    t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),ACC),('TEXTCOLOR',(0,0),(-1,0),colors.white),('VALIGN',(0,0),(-1,-1),'TOP'),('GRID',(0,0),(-1,-1),0.4,colors.HexColor('#b9c7d3')),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,BG]),('TOPPADDING',(0,0),(-1,-1),3),('BOTTOMPADDING',(0,0),(-1,-1),3)]))
    for r in d[:1]:
        for c in r: c.style=PS('hh',parent=TC,textColor=colors.white,fontName='SB')
    return t
def hdr(rows):
    rows[0]=['<font color="white"><b>%s</b></font>'%x for x in rows[0]];return rows
s=[]
s+= [Spacer(1,40*mm),Paragraph('TK-DOS 4',PS('t',parent=H1,fontSize=40,leading=46,textColor=ACC)),
 Paragraph('User Guide',PS('t2',parent=H1,fontSize=22,textColor=INK)),
 Paragraph('A disk operating system for the TK2000, written from scratch in 6502 assembly.',B),Spacer(1,10*mm),
 Paragraph('Version described: version o of 16 Dec 2026 (allocation table in TK4FS, files in pieces, FORMAT shows bytes, DIR with the extension in a column; simulator only), built on the release of 13 Dec 2026, English edition of version h (h: COPY CON and FORMAT fixed for the SDisk II; g: MOVE, REN with wildcards, COPY asks before overwriting; e, with English screen messages: FORMAT asks for the volume label and writes CHKDSK, SCANDISK, DISKCOPY and FORMAT to the new disk; CHKDSK and SCANDISK accept A: and B:. Version d: FORMAT with another disk in the same drive and a summary at the end, COPY into a folder, CD.. and CD/ without a space, .. as the root in COPY, backslash accepted, DIR /S; earlier: B:, FORMAT, COPY, single drive, drive letter in DEL, TYPE and REN). Project author: Marlos Vasconcelos.',B),
 N('<b>Test status.</b> Everything in this guide was checked in a simulator (6502 CPU plus a Disk II drive model). Nothing has been tested yet on MiSTer or on a real TK2000 with an SDisk 2. Where real behaviour may differ, the guide says so.'),PageBreak()]
s+=[Paragraph('Contents',H1)]
for x in ['1. Getting started','2. The disk: layout and limits','3. Command line and keys','4. Built-in commands','5. Folders and wildcards','6. Two drives','7. Batch files (.BAT)','8. Programs in the DOS folder','9. Date and time','10. Error messages','11. Known limits and what was not tested']: s.append(P(x))
s.append(PageBreak())
s+=[Paragraph('1. Getting started',H1),
P('Turn on the TK2000 with the TK-DOS 4 disk in drive A. The system loads, runs <b>AUTOEXEC.BAT</b> and shows:'),
C('TK-DOS 4\nWELCOME TO THE NEW TK-DOS FOR THE TK2000\n\nPRESS ANY KEY...'),
P('After the key press the system asks for the date and the time (ENTER keeps the value shown) and reaches the prompt:'),
C('A>_'),
P('The letter is the current drive. Inside a folder the prompt shows its name: <font face="M">A/DOS&gt;</font>. Type the command and press ENTER. Upper and lower case are the same.'),
P('Two disk images are provided: <b>TKDOS4_2drives_EN.dsk</b> (everyday disk) and <b>TKDOS4_2drives_EN_TEST_large.dsk</b> (test disk, with large files and sample batch files; do not use it as your everyday disk).'),
Paragraph('2. The disk: layout and limits',H1),
T(hdr([['Item','Value'],['Capacity','143,360 bytes (35 tracks × 16 sectors × 256 bytes)'],['File name','up to 20 characters, with extension (.COM program, .BAT batch, others = data)'],['Folders','one level only; each folder takes 2,048 bytes (8 sectors) and holds up to 64 files'],['File size','up to 255 sectors (about 65 KB)'],['Root','up to 64 items (files + folders)'],['System','TKDOS4.SYS in the root (never removed by DEL *.*)']]),[40,125]),Spacer(1,6),
P('<b>Layout of the everyday disk:</b> the root holds TKDOS4.SYS, AUTOEXEC.BAT, WILD.COM, XCOPY.COM and the sample files. The <b>DOS</b> folder holds the tools: FORMAT, LABEL, FREE, MEM, DISKCOPY, CHKDSK, EDIT, SCANDISK, DATE and TIME. AUTOEXEC starts with <font face="M">PATH DOS</font>, so typing the tool name is enough.'),
N('WILD.COM and XCOPY.COM must stay in the root: the shell only looks for them there. They do DIR, DEL, MD, CD, PATH and copies with wildcards or folders.'),
N('<b>Disk format: TK4FS.</b> The disk uses TK-DOS 4\'s own file system, named TK4FS (an allocation table, the directory and the DEFRAG journal on track 17, 256-byte sectors; since version o a file can be stored in several pieces and DISK FULL only appears when sectors really run out; an old disk is converted on its first write). It is not FAT nor DOS 3.3. A PC cannot read the physical floppy (the Disk II writes GCR 6-and-2, and a PC floppy controller reads MFM), but the .dsk image can be opened on Windows with <b>TK4DISCO</b>, which copies files out to the PC and puts PC files on the disk (for example a .CBL downloaded from the internet). DOS 3.3 reports an I/O error on these disks.'),PageBreak()]
s+=[Paragraph('3. Command line and keys',H1),
T(hdr([['Key','Action'],['ENTER','runs the line'],['left arrow (CTRL-H)','erases the last character typed'],['CTRL-C','cancels the operation in progress (COPY, DISKCOPY, FORMAT, pauses, EDIT...)'],['any key','continues when "PRESS ANY KEY..." appears']]),[50,115]),Spacer(1,5),
P('The TK2000 has no ESC key and no backslash. That is why cancel is CTRL-C and the folder separator is the <b>forward slash /</b>. In an emulator with a PC keyboard, the backslash \\ is accepted: DOS turns it into / as you type (CD\\DOS shows on screen as CD/DOS).'),
P('How DOS finds a program you type: 1) current folder, 2) root, 3) PATH folders, in order. It accepts .COM and .BAT; the extension may be left out. After the program runs, you are back in the folder you were in.'),
Paragraph('4. Built-in commands',H1),
P('Commands that DOS itself understands (some hand the work to WILD.COM or XCOPY.COM in the root).'),
T(hdr([['Command','What it does'],
['DIR [A:|B:][pattern] [/W] [/P] [/S]','lists files. /W: three columns of names only. /P: pauses every 20 lines. /S (in the root): lists the root and then each folder, with the folder name first; CTRL-C at the pause stops. CATALOG is a synonym. Folders show as &lt;DIR&gt;. The header shows the volume and the free bytes.'],
['TYPE [B:]file','shows the contents of a text file. With A: or B: in front, reads from that drive for this command only'],
['COPY source [target]','copies files; with no target, copies into the current folder under the same name. A target that names a folder copies into it; .. is the root. See sections 5 and 6'],['COPY CON file','type text and save it as a file: ENTER for a new line, left arrow erases, CTRL-Z saves, CTRL-C cancels (up to 6,656 characters)'],
['DEL / DELETE pattern','deletes. With wildcards it asks "DELETE ALL FILES? (Y/N)" if the pattern is *.*; keeps TKDOS4.SYS and folders. Without wildcards it accepts A: or B: in front (DEL B:OLD.TXT deletes on B:)'],
['REN / RENAME old new','renames (no wildcards). REN B:OLD NEW renames on B:'],
['MD name','makes a folder (one level)'],
['RD name','removes an empty folder'],
['CD name | CD .. | CD / | CD /name','enters a folder; .. or / goes back to the root; /name goes to folder name from any folder. The space is optional: CD.., CD/, CD/DOS'],
['PATH [folder[;folder]]','shows or sets up to 3 program search folders. PATH ; clears it. It is lost on restart (put it in AUTOEXEC)'],
['A: | B:','changes the current drive'],
['CLS','clears the screen'],
['HOME','clears the screen (same as CLS)'],
['VER','shows the version'],
['EXIT','leaves DOS for TK2000 BASIC; with BASICDOS.SYS on the disk, BASIC gets the disk commands (section 4.2). To come back to DOS: <font face="M">CALL 976</font> or the <font face="M">&amp;</font> command (section 4.1)'],
['REM text','comment (useful in batch files)'],
['ECHO text | ECHO OFF | ECHO ON','shows text; OFF/ON control echo inside a batch file'],
['PAUSE','"PRESS ANY KEY..." and waits'],
['GOTO label, IF','jump and condition inside batch files (section 7)'],
['CALL, SHIFT','batch call and argument shift (section 7)']]),[52,113]),
Spacer(1,6),Paragraph('4.1 Going to BASIC and back to DOS',H2),
P('<b>DOS to BASIC:</b> the EXIT command installs a small routine in page 3 and jumps to the ROM. <b>BASIC to DOS:</b> type <font face="M">CALL 976</font> (the same re-entry address as DOS 3.3, $03D0) or <font face="M">&amp;</font>. The routine invalidates the warm-start check and triggers the ROM cold start, which loads DOS from disk again, as if you had switched the machine on.'),
N('<b>Warning:</b> going back to DOS reloads the system over RAM. The BASIC program in memory is lost: save it first. Date and time also start over (AUTOEXEC asks again). Seen only in the simulator: the EXIT jump reaches a ROM ">" prompt and CALL 976 reloads DOS. It was not confirmed on a real TK that this prompt is BASIC\'s, that BASIC leaves page 3 alone, or that the & command behaves this way.'),Spacer(1,6),Paragraph('4.2 Disk commands in BASIC (BASICDOS.SYS)',H2),
P('With <font face="M">BASICDOS.SYS</font> in the root of disk A:, EXIT loads a resident DOS at $7800-$9FFF and BASIC can write and read the disk with <font face="M">PRINT CHR$(4)"command"</font>, as in DOS 3.3. It needs a 64K TK2000: the disk buffers live in the RAM under the ROM. The BASIC limit (HIMEM) becomes $7800, about 28 KB for program and variables. Without BASICDOS.SYS, EXIT works as before (section 4.1).'),
T(hdr([['Command','What it does'],
['CATALOG [A:|B:][folder]','lists the disk root, or the given folder (e.g. CATALOG DOS), with type and sectors. B = BASIC program, M = machine code, T = text or data, C = .COM, L = batch, P = folder; * in front = locked'],
['SAVE name','saves the BASIC program in memory'],
['LOAD name','loads a BASIC program'],
['RUN name','loads and runs a BASIC program'],
['BSAVE name,A addr,L len','saves memory (machine code, screen, data) from addr, len bytes'],
['BLOAD name[,A addr]','loads at the saved address or at addr'],
['BRUN name[,A addr]','loads and calls the routine (it returns to BASIC with RTS)'],
['DELETE name','deletes the file'],
['RENAME old,new','renames'],
['OPEN name[,L len]','opens a file (creates it if missing); with ,L it is random-access, with records of len bytes'],
['WRITE name[,R n]','the next PRINTs go to the file; with ,R they go to record n (the first is 0)'],
['READ name[,R n]','the next INPUTs read from the file; with ,R from record n'],
['APPEND name','opens for writing at the end'],
['CLOSE [name]','writes and closes the file'],
['FORMAT [A:|B:]','runs the DOS FORMAT (the same as the command line) and goes back to BASIC with the program'],
['LOCK name / UNLOCK name','locks and unlocks the file: when locked, DELETE, RENAME and SAVE or BSAVE over it give FILE LOCKED'],
['VERIFY name','reads the whole file and checks each sector; a damaged sector gives DISK ERROR'],
['EXEC name','runs the lines of a text file as if they were typed, up to the end of the file']]),[45,120]),
Spacer(1,4),C('10 D$=CHR$(4)\n20 PRINT D$"OPEN NOTES"\n30 PRINT D$"WRITE NOTES"\n40 PRINT "FIRST LINE"\n50 PRINT D$"CLOSE NOTES"\n60 PRINT D$"OPEN NOTES"\n70 PRINT D$"READ NOTES"\n80 INPUT A$: PRINT A$\n90 PRINT D$"CLOSE NOTES"'),
P('<b>Rules:</b> a name may start with <font face="M">A:</font> or <font face="M">B:</font> and that drive stays selected for the next commands; <font face="M">FOLDER/NAME</font> is accepted too. Addresses and lengths in decimal or with $ (hex). One sequential file open at a time, up to 8 KB; while it is open its text sits at $A000-$BFFF (hi-res page 2). Any disk command or a bare <font face="M">PRINT D$</font> ends WRITE or READ. While reading, INPUT shows neither the "?" nor what it read, as in DOS 3.3. In random access, writing a record past the end of the file fills the gap with empty lines; reading past the end gives END OF DATA; and a record past 8 KB gives FILE LARGER THAN 8K. EXEC uses the same buffer as OPEN: while it runs, OPEN gives ANOTHER FILE IS OPEN; an error, CLOSE or FORMAT end the EXEC, RUN name and LOAD name do not. The lock applies to the BASIC commands; DEL and REN on the DOS command line ignore it. There is no MON.'),
P('<b>Errors:</b> without ONERR the message is shown; with <font face="M">ONERR GOTO</font> the code is in <font face="M">PEEK(222)</font>: 5 END OF DATA, 6 FILE NOT FOUND, 8 DISK ERROR, 9 DISK FULL, 10 FILE LOCKED, 11 INVALID DISK COMMAND, 12 NAME ALREADY EXISTS, 13 WRONG FILE TYPE, 14 NOT ENOUGH MEMORY, 15 FILE NOT OPEN, 16 ANOTHER FILE IS OPEN, 17 FILE LARGER THAN 8K. The ROM\'s own BASIC messages stay in Portuguese.'),
P('<b>FORMAT from BASIC:</b> the BASIC program goes to the RAM under the ROM, the TK restarts DOS, which runs the normal FORMAT (asks for confirmation and the disk name) and then goes back to BASIC with the program restored. FORMAT keeps BASICDOS.SYS on the new disk, with the system and the tools. A program larger than about 15 KB does not fit: error 14.'),
N('<b>Warning:</b> tested only in the simulator, not on a real TK2000 nor on MiSTer. BASICDOS.SYS does not work on a 48K TK.'),
PageBreak()]
s+=[Paragraph('5. Folders and wildcards',H1),
Paragraph('Folders',H2),
C('MD DOCS\nCOPY HELLO.COM DOCS/H.COM\nDIR DOCS/\nCD DOCS\nA/DOCS>CD ..\nRD DOCS'),
P('There is only one level: MD inside a folder is refused. "/NAME" means NAME in the root, and so does "../NAME". <font face="M">COPY HELLO.COM DOCS</font> copies into folder DOCS under the same name; from inside DOCS, <font face="M">COPY ../README.TXT</font> brings the file from the root and <font face="M">COPY X.TXT ..</font> sends it to the root. With a drive: <font face="M">COPY X B:DOCS/Y</font>. Changing drive sets the current directory back to the root. RD refuses a folder that holds files ("FOLDER IS NOT EMPTY").'),
Paragraph('Wildcards',H2),
P('<b>*</b> matches the rest of the name or extension; <b>?</b> matches one letter. A pattern with a wildcard and no dot counts as ".*" (so * = *.*).'),
C('DIR *.COM\nDIR LO*.*\nDIR B:*.BIN\nDEL *.BAK\nCOPY *.TXT B:'),
P('COPY with a wildcard copies every match; the target is the drive and/or a folder (<font face="M">COPY *.TXT DOCS</font>) and the name is the source name. A file that already exists on the target is <b>skipped</b> and counted at the end. COPY *.* does not copy folders (a B disk copied this way has no DOS folder; use DISKCOPY to copy everything).'),
Paragraph('6. Two drives',H1),
T(hdr([['Operation','Example']]+[['Copy between drives','COPY FILE.TXT B: &nbsp; | &nbsp; COPY A:SRC B:DEST &nbsp; | &nbsp; COPY B:X A:'],['Format the other drive','FORMAT B: (from A:; writes the system, so the B: disk boots by itself)'],['Format the current drive','FORMAT (keeps the system and the disk tools and asks for the volume label). To format another floppy in the same drive, swap the disk when the CONFIRM question appears'],['Whole-disk copy','DISKCOPY A: B: &nbsp; or &nbsp; DISKCOPY B: A:'],['Volume label','LABEL &nbsp; | &nbsp; LABEL NAME &nbsp; | &nbsp; LABEL B:NAME (up to 11 characters)']]),[45,120]),Spacer(1,6),
P('COPY and DISKCOPY ask "INSERT SOURCE / TARGET DISK IN X:" and wait for a key before touching the disks (CTRL-C cancels). In COPY the prompt appears right below the typed line. If the target is not formatted, they ask "FORMAT NOW? (Y/N)". If the target drive does not exist or has no disk, they show "NO DISK IN DRIVE OR NO DRIVE" and do not offer to format.'),P('<b>With one drive only</b> (a TK with one drive): B:, COPY to B:, FORMAT B: and DISKCOPY A: B: show the missing-drive message and return to A: (DIR B:, FREE B: and LABEL B: show "UNREADABLE DISK IN THIS DRIVE"). To use another floppy in the same drive, see the paragraph below.'),
P('<b>Single drive:</b> COPY X A: and DISKCOPY A: A: use RAM and ask for a disk swap per chunk (COPY: blocks of 26 sectors; DISKCOPY: passes of 3 tracks); at the end they ask for the system disk back. In this mode DOS does not check that the disk put back is the same one: <b>a wrong disk would be written</b>.'),
P('.COM programs are read from the <b>current</b> drive: to run FORMAT on B:, the B disk must hold FORMAT.COM.'),
N('File copy: the target directory is only written at the end, after all the data. If an error happens midway, nothing appears on the target. Limit of 255 sectors per file.'),PageBreak()]
s+=[Paragraph('7. Batch files (.BAT)',H1),
P('A batch file is a text file (type 3, .BAT extension) with one command per line. Type its name to run it. AUTOEXEC.BAT runs by itself at startup. Create and edit batch files with EDIT.'),
Paragraph('Echo',H2),
P('Each batch file starts with echo <b>on</b> (shows "A&gt;command" before its effect). <font face="M">ECHO OFF</font> hides the commands; <font face="M">ECHO ON</font> shows them again. An <font face="M">@</font> in front of a line hides that line only. ECHO OFF/ON typed at the prompt does nothing.'),
C('@ECHO OFF\nPATH DOS\nECHO WELCOME\nPAUSE'),
Paragraph('Arguments: %1 to %9 and SHIFT',H2),
P('Words typed after the batch file name go into %1 to %9. SHIFT drops the first one (%2 becomes %1). %0 is not handled.'),
C('REM  ARGS.BAT\n@ECHO OFF\nECHO ARG1=%1 ARG2=%2\nSHIFT\nECHO NOW %1\n\nA>ARGS.BAT AA BB\nARG1=AA ARG2=BB\nNOW BB'),
Paragraph('CALL',H2),
P('<font face="M">CALL OTHER.BAT args</font> runs another batch file and <b>returns</b> to the caller, with the caller\'s arguments restored. Depth 1: a CALL inside a batch file already started by CALL shows "CALL NESTED TOO DEEP" and does not run. The calling batch file is read again from disk, in the current folder: if it was in a PATH folder and you are in another one, "CALLING BATCH FILE NOT FOUND" appears and the batch file ends.'),
Paragraph('GOTO and IF',H2),
P('GOTO jumps to a label in the batch file ("LABEL NOT FOUND" if it does not exist). IF tests a condition and runs the command on the same line (for example IF EXIST file command).'),
N('<b>Maximum size of a .BAT: 512 bytes.</b> Above that: "BATCH FILE TOO LARGE". (It was 1,536 and 1,280 bytes in earlier versions; the space was taken by the shell itself.)'),PageBreak()]
s+=[Paragraph('8. Programs in the DOS folder',H1),
Paragraph('FORMAT',H2),P('<font face="M">FORMAT [A:|B:]</font> formats the disk (low-level format: writes the address and data fields on all 35 tracks, so it works on a blank disk), writes track 0 and TKDOS4.SYS and creates the volume "TKDOS4". It also writes the disk tools: WILD.COM and XCOPY.COM (without them DIR, CD, MD, DEL with wildcards and COPY do not work) plus CHKDSK, SCANDISK, DISKCOPY and FORMAT, so the new disk has diagnostics and copying without the system disk. They come from the root or the DOS folder of the system disk and go to the root of the formatted disk. When formatting in place they stay where they were (those in the DOS folder move to the root) and everything else is erased; with B: from A: they are copied from A: and the B disk boots by itself. <b>Another disk in the same drive:</b> swap the floppy when "FOR ANOTHER DISK, SWAP IT NOW" appears and answer Y. FORMAT notices the swap, formats the whole disk (blank, DOS 3.3 or another TK-DOS disk) and writes the system kept in memory. Then it asks "INSERT SYSTEM DISK" and "INSERT TARGET DISK" three times: the six tools do not fit in free memory together and go in three batches (with two drives there is no swapping). CTRL-C at one of these prompts leaves the disk formatted and bootable, but without the remaining tools (message "CANCELLED: DISK TOOLS MISSING"); DOS then uses whatever disk is in the drive. <b>Volume label:</b> at the end "VOLUME LABEL (UP TO 11 CHARACTERS)" appears; ENTER keeps the name shown (TKDOS4 on a new disk), as with LABEL. <b>Summary at the end:</b> bytes on disk (143,360), bytes used by the system (track 0, directory, TKDOS4.SYS and the tools), free bytes and the volume label.'),
Paragraph('DISKCOPY',H2),P('<font face="M">DISKCOPY A: B:</font> copies the 560 sectors without using the file system (it also works for TK-DOS 3.3 / DOS 3.3 16-sector disks). Asks Y/N. An unreadable sector on the source becomes zeros on the target and is counted in the final message. It does not copy copy-protected disks.'),
Paragraph('CHKDSK',H2),P('<font face="M">CHKDSK [A:|B:] [/F]</font> checks the disk, including the contents of every folder: names, sizes, sectors outside the disk, sectors used by two files, lost sectors. It ends with "NO ERRORS FOUND" or lists what it found; <font face="M">/F</font> fixes the allocation table and frees sectors marked as used with no file.'),P('<b>A: and B: in CHKDSK and SCANDISK:</b> with the letter of another drive, they check that disk and return to the current drive (e.g. <font face="M">CHKDSK B:</font>). With the letter of their own drive (a TK with one drive), they ask "INSERT DISK TO CHECK", check the swapped disk and at the end ask "INSERT SYSTEM DISK". CTRL-C at the first prompt gives up without touching anything.'),
Paragraph('FREE and MEM',H2),P('<font face="M">FREE [A:|B:]</font> shows the volume, total (143,360), used, free (on an old disk also the <b>largest</b> contiguous run) and how many files and folders are in the root. <font face="M">MEM</font> shows the DOS memory map (a fixed map, written from the design: it <b>does not measure</b> real use). The 16K RAM under the ROM is not used by DOS: there is no HIMEM, because DOS needs the ROM switched in for keyboard and screen.'),
Paragraph('LABEL',H2),P('<font face="M">LABEL</font> shows the volume label; <font face="M">LABEL NAME</font> writes it (up to 11 characters); <font face="M">LABEL B:NAME</font> writes it on the other drive.'),
Paragraph('SCANDISK and DEFRAG',H2),
P('<font face="M">SCANDISK [A:|B:]</font> reads the whole disk surface, shows progress per track and lists unreadable sectors ("SURFACE HAS NO ERRORS" at the end). Then it offers <b>DEFRAGMENT THE DISK? (Y/N)</b>.'),
P('DEFRAG moves one sector at a time and joins the pieces of every file of the root and of every folder, so that each file is in one run and the free space ends up together at the end. Its journal is in sectors 10 and 11 of track 17. Limit: 255 items. If power fails midway, SCANDISK recovers on its next run ("DEFRAG INTERRUPTED. RECOVERING"). SCANDISK.COM and the folder it is in are never moved; if there is free space before them, that hole stays. CTRL-C stops after the file being moved.'),
Paragraph('EDIT',H2),
P('Full-screen text editor (40 columns, lines up to 38 characters; text up to 4,864 bytes). Menu: CTRL-C opens the FILE / EDIT / HELP bar.'),
T(hdr([['Key','Action'],['right/up/down arrows; CTRL-G','move the cursor (CTRL-G = left)'],['left arrow or CTRL-B','deletes the character before the cursor'],['CTRL-D','deletes under the cursor'],['CTRL-Y','deletes the line'],['CTRL-A / CTRL-L','start / end of line'],['CTRL-T / CTRL-F','start / end of text'],['CTRL-K, CTRL-E / CTRL-J, CTRL-X','up / down'],['CTRL-W / CTRL-Z','page'],['CTRL-N / CTRL-O','new / open'],['CTRL-S','save (through the temporary file ~EDIT.TMP; if the disk is full, nothing is changed)'],['CTRL-Q','quit (asks whether to save)']]),[62,103]),
PageBreak()]
s+=[Paragraph('9. Date and time',H1),
P('<font face="M">DATE</font> shows "CURRENT DATE: weekday DD/MM/YYYY" and asks for the new date (ENTER keeps it). <font face="M">DATE 25/12/2026</font> sets it directly. The date order is day/month/year. <font face="M">TIME</font> shows "CURRENT TIME: HH:MM:SS"; <font face="M">TIME 9:15</font> or <font face="M">TIME 09:15:30</font> sets it directly. Accepts / - . : as separators. Years 1980 to 2099. An invalid date or time shows "INVALID DATE" / "INVALID TIME" and asks again.'),
N('<b>The clock is approximate.</b> The TK2000 has no real-time clock. DOS counts seconds <b>only while it waits for a key</b> (prompt, PAUSE, questions). During COPY, DEFRAG, EDIT and other programs time is not counted, so the clock falls behind. When you switch off, date and time are lost (AUTOEXEC asks again). The date is not written to files (DIR shows no date). After 31/12/2099 the clock goes out of range. The calibration (1 second = 1,023 wait passes) was measured in the simulator with a 1.021 MHz clock; the real error on your machine was not measured.'),
Paragraph('10. Error messages',H1),
T(hdr([['Message','Meaning'],['BAD COMMAND','the name is neither a command nor a program (current folder, root, PATH)'],['FILE NOT FOUND','no file matches the name or pattern'],['BATCH FILE TOO LARGE','.BAT above 512 bytes'],['CALL NESTED TOO DEEP','CALL inside a batch file already started by CALL'],['CALLING BATCH FILE NOT FOUND','CALL could not re-read the calling batch file (another folder)'],['LABEL NOT FOUND','GOTO to a label that does not exist'],['FOLDER IS NOT EMPTY','RD on a folder with files'],['TKDOS4.SYS NOT FOUND','FORMAT B: without the system on the current drive'],['NO DISK IN DRIVE OR NO DRIVE','the requested drive delivers no data: it does not exist (a TK with one drive) or has no disk; DOS returns to drive A:'],['TOO MANY FILES: DEFRAG NOT DONE','more than 255 items; nothing was changed'],['DEFRAG ERROR. RUN SCANDISK','failure during defragmentation; run SCANDISK'],['DISK ERROR nn','read or write failure; nn is the code. 17 = the drive delivers no data (e.g. TYPE B:X on a TK with one drive); nothing on A: is changed']]),[62,103]),
Paragraph('11. Known limits and what was not tested',H1),
P('<b>Design limits:</b> one level of folders; 64 files per folder and in the root; 255 sectors per file; .BAT up to 512 bytes; PATH with up to 3 folders; DEFRAG up to 255 items; the clock only advances while waiting for a key; no dates on files; the current directory is not kept per drive; COPY with wildcards does not copy folders.'),
P('<b>Not tested on MiSTer or a real TK2000 (none of it was):</b> all of the low-level formatting and the track layout written by FORMAT/DISKCOPY/COPY (real bit timing, the track fitting in one revolution); second-drive selection by the MiSTer core and two drives on the SDisk 2; the real keyboard (left arrow producing $88, CTRL-C, ";" in PATH); speed (every operation with a folder or wildcard remounts the volume and may take several seconds, not measured); EXIT and going back to BASIC; clock accuracy; DEFRAG on a full disk, in single-drive mode and with a bad sector; EDIT inside a folder; power loss outside DEFRAG.'),
P('<b>English edition:</b> it is the same code as the Portuguese disk with the screen texts swapped at build time (LANG_TK=EN). Yes is Y instead of S, and thousands use a comma (91,392) instead of a dot. Sample file names changed: BATCH.BAT, TEST.BAT, README.TXT, DATA.BIN, LONG.COM.'),
P('<b>Memory headroom:</b> stage2 uses 3,831 of 3,840 bytes. The shell (TKDOS4.SYS) uses 3,289 of 3,328 bytes in this edition (3,324 in the Portuguese one). BASICDOS.SYS takes 8,131 bytes at $8000-$9FC2. Measured from the version o build.')]
def pg(c,d):
    c.saveState();c.setFont('S',8);c.setFillColor(colors.HexColor('#667788'));c.drawString(20*mm,12*mm,'TK-DOS 4 · User Guide');c.drawRightString(190*mm,12*mm,'%d'%d.page);c.restoreState()
doc=SimpleDocTemplate('TKDOS4_User_Guide.pdf',pagesize=A4,leftMargin=20*mm,rightMargin=20*mm,topMargin=18*mm,bottomMargin=20*mm,title='TK-DOS 4 - User Guide',author='Marlos Vasconcelos')
doc.build(s,onFirstPage=lambda c,d:None,onLaterPages=pg)
