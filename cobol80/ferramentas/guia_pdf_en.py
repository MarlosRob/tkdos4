# builds the English guide of COBOL-80 for TK-DOS 4 (PDF); English version of guia_pdf.py
import sys
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm
from reportlab.lib import colors
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, Preformatted, Image, PageBreak
out=sys.argv[1]; imgs=sys.argv[2:]
ss=getSampleStyleSheet()
H1=ss['Heading1']; H2=ss['Heading2']; B=ParagraphStyle('b',parent=ss['BodyText'],fontSize=10.5,leading=14)
C=ParagraphStyle('c',fontName='Courier',fontSize=8.5,leading=10.5)
def P(t): return Paragraph(t,B)
def tab(rows,w):
    t=Table(rows,colWidths=w)
    t.setStyle(TableStyle([('FONT',(0,0),(-1,-1),'Helvetica',9),('FONT',(0,0),(-1,0),'Helvetica-Bold',9),
      ('GRID',(0,0),(-1,-1),0.4,colors.grey),('VALIGN',(0,0),(-1,-1),'TOP'),('BACKGROUND',(0,0),(-1,0),colors.HexColor('#e8e8e8'))]))
    return t
def wrap(rows): return [[Paragraph(c,ParagraphStyle('t',fontSize=9,leading=11)) for c in r] for r in rows]
s=[]
s.append(Paragraph('COBOL-80 for TK-DOS 4 (TK2000): guide V2.0',ss['Title']))
s.append(P('Native 6502 compiler for the language of Microsoft COBOL-80 V3.0, written from scratch for the TK2000 with TK-DOS 4. '
 'It reads the source program (.CBL) from disk and writes a .COM program that runs directly under TK-DOS. It is 100% native: there is no translation '
 'of Z80 code and no hidden emulation. Everything in this guide was tested only in the TK-DOS 4 simulator, not on a real TK2000. '
 'This guide describes the English edition: the compiler and the runtime show their messages in English (files in bin/EN). The example programs still show their own texts in Portuguese. '
 'New in V1.1: the runtime routines live in a single file, COBRT.LIB, and no longer inside each program; that made each .COM about 5 KB smaller. '
 'New in V1.2: the disk comes with TK-DOS 4 version l; source code taken from the internet with columns 1 to 6 blank compiles; and if writing the .COM fails, the message shows the disk error code in parentheses. '
 'New in V1.3: EVALUATE, inline PERFORM with END-PERFORM, END-IF, END-READ, CONTINUE, &gt;= and &lt;=; SELECT ... ASSIGN TO \'name\'; LABEL RECORD may be missing in the FD; PERFORM up to 63 levels nested; larger programs fit, because the file, date and ACCEPT modules now run at $6800; the .COM of a program that uses those modules is a little larger on disk (example TELA: from 1,592 to 1,854 bytes). Programs compiled with V1.2 must be compiled again (COBRT.LIB changed). '
'New in V2.0: SORT and MERGE (up to 2 SD files and 6 keys, up to 40 bytes together; DESCENDING only on a numeric DISPLAY field of up to 9 digits; USING and GIVING a file, INPUT and OUTPUT PROCEDURE with RELEASE and RETURN; about 250 to 300 records per sort); ACCEPT ... FROM ENVIRONMENT (the field gets spaces, TK-DOS 4 has no environment variables); IDENTIFICATION DIVISION may be missing; * comment outside column 7 and $SET lines; RECORDING MODE, RECORD VARYING, LINAGE, SIGNED and UNSIGNED accepted and ignored; SELECT without FILE-CONTROL; level 78; BINARY-CHAR, BINARY-SHORT, BINARY-LONG and PACKED-DECIMAL; LABEL RECORDS OMITTED; ORGANISATION and INITIALISE; a subprogram on its own (PROCEDURE DIVISION USING) is checked and not saved: it goes into the .COM of the program that calls it. Not in V2.0: FUNCTION-ID, SORT of a table. COBOL.OVL is 42,496 bytes (4,608 more than V1.9), so each disk has about 4.5 KB less free. Programs built with V1.9 do not need to be recompiled. '
 'New in V1.9: uses the allocation table of TK-DOS 4 version o (a file can be in several pieces; DISK FULL only when the disk is really full); the compiler is a single file again, COBOL.OVL (37,888 bytes), with no COBOL.OV1 to OV4; COBFIL.LIB reads and writes data files through the table. Programs built with V1.8 or earlier must be recompiled. '
 'New in V1.8 (what made programs from other places fail on V1.7): AUTHOR before PROGRAM-ID; CONSTANT; free-format lines that start with a TAB or with a letter in columns 1 to 6; GREATER/LESS THAN OR EQUAL TO; WHEN a THRU b in an EVALUATE with a subject; FUNCTION TRIM of a quoted text; FUNCTION CURRENT-DATE; DISPLAY and ACCEPT with AT line and column (AT 1010 = line 10, column 10), LINE and COLUMN, BELL or BEEP, BLANK LINE, ERASE EOL and ERASE EOS; ACCEPT ... SECURE (shows * instead of the letters); colors, HIGHLIGHT, REVERSE-VIDEO, UNDERLINE and BLINK are accepted and change nothing (the TK2000 screen is black and white); CLASS name IS ... in SPECIAL-NAMES and IF field IS ALPHABETIC-UPPER and ALPHABETIC-LOWER. A CONSTANT with decimals (3.14) shows without the point in DISPLAY (314). Programs compiled with V1.7 must be compiled again (COBRT.LIB changed). '
 'New in V1.7: what was missing from Microsoft COBOL-80 (compared with the 1978 manual, read up to page 67): CALL "NAME" USING (BY REFERENCE and BY CONTENT, ON EXCEPTION and NOT ON EXCEPTION), LINKAGE SECTION, PROCEDURE DIVISION USING, EXIT PROGRAM and GOBACK in the subprogram (section 8); DECLARATIVES with USE AFTER ERROR PROCEDURE; PICTURE with P (scaling); SIGN LEADING/TRAILING SEPARATE; ALTER ... TO PROCEED TO; SEARCH ... VARYING; CURRENCY SIGN IS; debugging line with D in column 7 (only with WITH DEBUGGING MODE, otherwise a comment); paragraph names made only of digits; STOP "text" (shows it and waits for a key); CODE-SET in the FD (accepted). Fix: reading a file the program had just written (OPEN OUTPUT, WRITE, CLOSE, OPEN INPUT, READ) gave end of file on the first READ. SIGN SEPARATE, COMP-3, DECLARATIVES and CALL live in modules that only go into the programs that use them. Programs compiled with V1.6 must be compiled again (COBRT.LIB changed). '
 'New in V1.4: NOT AT END and NOT INVALID KEY; *> comments and accented letters in the source; IF ... THEN; END-WRITE; continuation line (-); COPY of a file from disk; INITIALIZE; DECIMAL-POINT IS COMMA; reference modification NAME(start:length); arithmetic inside IF and inside a subscript (N(I + 1)); INSPECT with LEADING and over several lines; FUNCTION LENGTH, MOD, ORD, REVERSE, INTEGER, INTEGER-OF-DATE and RANDOM; LENGTH OF; SEARCH and SEARCH ALL; SET condition TO TRUE; EXIT PERFORM and EXIT PARAGRAPH; ACCEPT FROM DATE YYYYMMDD; OCCURS at level 01. Programs compiled with V1.3 must be compiled again (COBRT.LIB changed). '
 'New in V1.5: syntax of the modern examples from the internet: &gt;&gt; lines (such as &gt;&gt;SOURCE FORMAT FREE) are ignored; the program may start directly at PROGRAM-ID; the period after the program name may be missing; AUTHOR and the other IDENTIFICATION paragraphs accept any text; LOCAL-STORAGE SECTION counts as WORKING-STORAGE; GOBACK counts as STOP RUN. Fix: in free format, a line with the level number in columns 5 and 6 (e.g. "    10 COD") no longer loses the number. Programs compiled with V1.4 do not need to be compiled again. '
 'New in V1.6: END PROGRAM; ID DIVISION and REMARKS; PERFORM WITH TEST BEFORE/AFTER; DIVIDE with REMAINDER; EVALUATE with ALSO and ANY (up to 3 subjects); VALUE "text" without PICTURE, also on a group with fields inside; USAGE BINARY, COMP-4 and COMP-5 (same as COMP); FUNCTION UPPER-CASE, LOWER-CASE and TRIM (with LEADING or TRAILING); END-ADD, END-SUBTRACT, END-MULTIPLY, END-DIVIDE, END-COMPUTE, END-DISPLAY, END-ACCEPT, END-STRING, END-UNSTRING, END-CALL, END-DELETE, END-REWRITE and END-START; ACCEPT FROM DAY-OF-WEEK (1 Monday to 7 Sunday); the same paragraph name in different sections. Fix: lowercase letters p to z and the signs { | } ~ in text no longer turn into numbers or other signs in DISPLAY and MOVE. The compiler now swaps pieces of its own code from disk while compiling (in the simulator, 5 programs with files took together 1.4 million more cycles to compile, about 1.4 seconds). Programs compiled with V1.5 must be compiled again (COBRT.LIB changed). A program that uses ACCEPT FROM DATE, DAY or TIME is 84 bytes larger.'))
s.append(Paragraph('1. Files',H2))
s.append(tab(wrap([['File','What it is for'],
 ['COBOL.COM','The compiler. Usage: COBOL NAME (reads NAME.CBL, writes NAME.COM). If NAME.CBL calls subprograms with CALL, they are read from the same disk and go into the same NAME.COM.'],
 ['COBOL.OVL','Rest of the compiler, read from disk while compiling (37,888 bytes, may be in pieces on the disk). It must be on the disk.'],
 ['COBRT.LIB','Runtime routines used by every compiled program. Must be on the disk for the program to run.'],
 ['COBFIL.LIB','Disk file routines. The compiled program reads it only if it uses a disk file.'],
 ['*.CBL','The examples (section 7).']]),[3.2*cm,13*cm]))
s.append(P('COBOL.OVL, COBRT.LIB and COBFIL.LIB are searched the way TK-DOS searches for commands: current folder, root and PATH. '
 'To take a compiled program to another disk, copy COBRT.LIB along with it (and COBFIL.LIB, if it uses a disk file). '
 'Without COBRT.LIB the program shows "ERROR: COBRT.LIB FILE MISSING". If COBRT.LIB comes from another compiler version or from the other language edition, it shows "ERROR: COBRT.LIB FROM ANOTHER VERSION": compile the program again. '
 'A program compiled by the English compiler needs the English COBRT.LIB, and a program compiled by the Portuguese compiler needs the Portuguese one. '
 'Programs compiled with V1.0 do not use COBRT.LIB and still run on their own.'))
s.append(Paragraph('2. Memory needed',H2))
s.append(P('<b>Compiling:</b> TK2000 with 64K (the compiler uses the RAM under the ROM). '
 '<b>Running a program without disk files:</b> the program does not use the RAM under the ROM, so it should run with 48K (not tested on a 48K TK). <b>Running a program with disk files:</b> 64K (COBFIL.LIB stays in the RAM under the ROM). '
 'If COBFIL.LIB is not on the disk, the program shows "ERROR: COBFIL.LIB FILE MISSING".'))
s.append(P('The compiled program takes $9000 to $AAFF (up to 6,592 bytes of code and data, by the assembler\'s count). The file, date and ACCEPT modules the program uses (up to 8 pages together) run from $6800 to $6FFF: the loader copies them there when the program opens. The text module (INSPECT, STRING, UNSTRING) stays with the program. $6000 to $67FF holds the buffers of open files. COBRT.LIB is loaded from $AB00 to $BFFF when the program opens, which takes 0.5 to 1 second more (measured in the simulator).'))
s.append(Paragraph('Disk space',H2))
s.append(P('V2.0 comes on 4 disks, each with the full TK-DOS 4 version p (with BASICDOS.SYS, the disk commands in BASIC) and COBOL: DISCO1_BASICO (OLA, CALC, TABUADA, TELA, starts with 19,200 free bytes), DISCO2_ARQUIVOS (AGENDA, ESTOQUE, CLIENTES, RELAT, 15,616 free bytes) and DISCO3_V20 (NOTAS, DATAS, TEXTO, MODERNO, NOVOS16, CHAMADA and SOMAR, 16,640 free bytes) and DISCO4_V20 (NOVOS17, NOVOS18 and NOVOS20, 17,152 free bytes), measured from each disk\'s allocation table. These figures are for the Portuguese disks. '
 'Each compiled example takes 0.5 to 3.2 KB. Delete with DEL the .COM files you will not use; if you do not use the disk commands in BASIC, BASICDOS.SYS (8,131 bytes) can go too. '
 'If space runs out, the compiler says "DISK FULL: THE PROGRAM DOES NOT FIT".'))
s.append(Paragraph('3. How to use',H2))
s.append(Preformatted('A>EDIT OLA.CBL        (write or change the source)\nA>COBOL OLA           (compile; shows SAVED: OLA.COM)\nA>OLA                 (run)',C))
s.append(P('Source in free format (as in the examples) or in fixed format: a line whose columns 1 to 6 hold digits or spaces uses column 7 as the indicator and ignores anything past column 72. '
 'A line that starts with * or /, or has * or / in column 7, is a comment. The TK2000 has no [ and ]: use ( ) for subscripts. EDIT breaks lines longer than 38 columns, '
 'so the examples use at most 38.'))
s.append(Paragraph('4. What the language has',H2))
s.append(tab(wrap([['Part','What exists in this version'],
 ['Data','Levels 01-49 and 77, PICTURE (9 X A S V, editing Z * , . / - + CR DB B 0 $), VALUE (also on a group), USAGE DISPLAY, COMP (up to 9 digits; BINARY, COMP-4 and COMP-5 count as COMP) and COMP-3, SIGN LEADING/TRAILING SEPARATE, PICTURE with P (scaling) and with the CURRENCY SIGN character, up to 18 digits, OCCURS up to 3 levels, REDEFINES, INDEXED BY, FILLER, level 88 (condition), figurative constants (ZERO, SPACE, HIGH-VALUES, LOW-VALUES, QUOTE, ALL).'],
 ['Arithmetic','ADD, SUBTRACT, MULTIPLY, DIVIDE (INTO, BY, GIVING, ROUNDED, ON SIZE ERROR, REMAINDER), COMPUTE with + - * / ** and parentheses; FUNCTION LENGTH, MOD, ORD, REVERSE, INTEGER, INTEGER-OF-DATE and RANDOM; FUNCTION UPPER-CASE, LOWER-CASE and TRIM.'],
 ['Control','IF/ELSE with AND, OR, NOT, classes NUMERIC/ALPHABETIC, sign POSITIVE/NEGATIVE; comparison with &gt;= and &lt;=; END-IF; EVALUATE (with subject or TRUE, ALSO, ANY, WHEN OTHER, END-EVALUATE); GO TO and GO TO DEPENDING ON; PERFORM (simple, THRU, TIMES, UNTIL, VARYING with AFTER, WITH TEST BEFORE/AFTER) and inline PERFORM (UNTIL, VARYING, TIMES) with END-PERFORM; SECTION; paragraph names made only of digits; ALTER; EXIT, EXIT PERFORM and EXIT PARAGRAPH; CONTINUE; SEARCH (with VARYING) and SEARCH ALL (AT END, WHEN, END-SEARCH); CALL with LINKAGE SECTION (section 8); DECLARATIVES with USE AFTER ERROR PROCEDURE; D debugging lines; arithmetic inside the condition (IF A + B &gt; C, N(I) &gt; N(I + 1)); NEXT SENTENCE; STOP RUN and STOP "text".'],
 ['Text','MOVE, INITIALIZE, INSPECT (TALLYING, REPLACING, ALL, LEADING), STRING, UNSTRING, SET (TO, UP BY, DOWN BY, condition TO TRUE), reference modification NAME(start:length), qualification OF/IN, COPY of a file from disk, continuation line (-), DECIMAL-POINT IS COMMA.'],
 ['Screen','DISPLAY and ACCEPT, with position (line, column; AT, LINE and COLUMN), ERASE, ERASE EOL and EOS, BLANK LINE, BELL, SECURE, NO ADVANCING, PROMPT, AUTO-SKIP, UPDATE, LENGTH-CHECK; ACCEPT FROM DATE, DAY, TIME and DAY-OF-WEEK.'],
 ['Files','SEQUENTIAL, LINE SEQUENTIAL, RELATIVE and INDEXED; file name in the SELECT (ASSIGN TO \'ESTOQUE.DAT\') or in the FD (VALUE OF FILE-ID); ACCESS SEQUENTIAL, RANDOM and DYNAMIC; FILE STATUS; OPEN INPUT, OUTPUT, I-O and EXTEND; CLOSE; READ (NEXT, AT END, NOT AT END, INVALID KEY, NOT INVALID KEY, END-READ); WRITE (FROM, BEFORE/AFTER ADVANCING, INVALID KEY, END-WRITE); REWRITE; DELETE; START (=, &gt;, NOT &lt;); printer (ASSIGN TO PRINTER).']]),[2.4*cm,13.8*cm]))
s.append(Paragraph('5. Limits and differences of this version',H2))
for t in ['The printer goes to the screen. AFTER ADVANCING PAGE clears the screen. BEFORE ADVANCING starts a new line if the current line already has text (so two lines do not stick together).',
 'Data files live only in the current folder and have at most 255 sectors (65,280 bytes).',
 'ADVANCING on a disk file is ignored.',
 'KEY IS in READ and START is ignored: the key of the SELECT is used.',
 'OPEN ... NO REWIND is not accepted.',
 'A condition that starts with arithmetic in parentheses (for example IF (A + B) * 2 = 26) gives INVALID CONDITION: write IF 2 * (A + B) = 26.',
 'SEARCH ALL searches in sequence from the 1st item (same result when keys do not repeat). SEARCH uses the table\'s first INDEXED BY.',
 'SET condition TO TRUE does not accept a subscript on the condition.',
 'Numeric FUNCTIONs (MOD, INTEGER, ORD, INTEGER-OF-DATE, RANDOM) work only inside arithmetic (COMPUTE, IF). FUNCTION REVERSE, UPPER-CASE, LOWER-CASE and TRIM only on a field without OCCURS of up to 255 bytes (TRIM inside DISPLAY or MOVE). EVALUATE with a condition as subject (EVALUATE N &gt; 5) is not accepted: use EVALUATE TRUE. FUNCTION RANDOM starts from the TK-DOS clock.',
 'Not in this version: EXHIBIT, READY/RESET TRACE, SORT, SCREEN SECTION, CORRESPONDING, nor LINAGE in the FD.',
 'Opening for input a file that does not exist gives status 91. Without FILE STATUS, the program stops with "ERROR IN FILE name: STATUS 91".',
 'An edited PICTURE (with Z, *, comma and the like) together with P is not accepted; P works on a plain numeric field.',
 'CODE-SET is accepted and changes nothing: the TK2000 always writes in its own code.',
 'In EVALUATE, THRU only works with a subject (WHEN 1 THRU 5), not with TRUE; two WHEN in a row with no statement between them are not accepted either (ALSO is accepted since V1.6).',
 'PERFORM accepts up to 63 levels nested (at the 64th the program stops with "ERROR: PERFORM NESTED TOO DEEP").',
 'The TK2000 does not draw | (it shows as &lt;), { } ~ nor lowercase letters.',
 'Writing in the last column of the last line does not scroll the screen. The screen has 40 columns: a longer line continues on the next line (in V1.2, on the last screen line, anything past column 40 was lost).']:
    s.append(P('• '+t))
s.append(Paragraph('6. Messages',H2))
s.append(P('A compile error appears as "ERROR IN LINE n: message" and no .COM is written. Examples: MISSING PERIOD, UNDEFINED NAME, '
 'UNDEFINED PARAGRAPH, INVALID PICTURE, INVALID CONDITION, STATEMENT EXPECTED, PROGRAM TOO LARGE, NOT SUPPORTED YET. '
 'File errors while compiling follow the text of the original COBOL-80 (e.g. VALUE OF FILE-ID REQUIRED). '
 'Disk without room for the .COM: "DISK FULL: THE PROGRAM DOES NOT FIT". '
 'If the disk refuses to write the .COM, "ERROR WRITING THE PROGRAM (cc tt ss hh nn nn dd)" appears: error code, track, sector, headers read, read counter and drive, in hexadecimal.'))
s.append(P('File status values (FILE STATUS): 00 OK; 10 end of file; 21 key out of order in sequential access or key changed on REWRITE; '
 '22 duplicate key; 23 record does not exist; 24 relative or indexed file out of space; 30 disk error; 34 sequential file out of space; '
 '44 sequential REWRITE larger than the record read; 91 file does not exist; 92 operation out of order (e.g. read without open); '
 '93 too many open files or index too large for memory; 94 file whose header is not that of a relative or indexed file.'))
s.append(Paragraph('7. Examples',H2))
s.append(P('The examples are the same files as in the Portuguese edition, and the texts they show on screen are in Portuguese.'))
s.append(tab(wrap([['Example','What it shows','How to test'],
 ['OLA','DISPLAY, ACCEPT, COMPUTE','Type a name and an age.'],
 ['CALC','Decimal arithmetic, ROUNDED, ON SIZE ERROR, number editing','10 / 3 gives 3.33; 100 / 0 warns; 999999 * 999999 warns the result is too large.'],
 ['TABUADA','Table (OCCURS), PERFORM VARYING, edited item','Type a number from 1 to 99.'],
 ['TELA','Form with positions, ERASE, PROMPT, validation','Age 0 is refused; confirm with S.'],
 ['AGENDA','LINE SEQUENTIAL file, OPEN EXTEND','Add names and list them. Writes AGENDA.TXT.'],
 ['ESTOQUE','RELATIVE file with DYNAMIC access, START, READ NEXT','Items by number; the file ESTOQUE.DAT stays between runs.'],
 ['CLIENTES','INDEXED file: add, look up, post, delete, list in order','Writes CLIENTES.DAT.'],
 ['RELAT','Report on the printer (screen) with header and total','Run it after CLIENTES.'],
 ['NOVOS16','What is new in V1.6: TRIM, UPPER-CASE, WITH TEST AFTER, REMAINDER, EVALUATE ALSO, VALUE on a group, DAY-OF-WEEK','Disk 3. Shows the day of the week from the TK-DOS date.'],
 ['NOVOS17','What is new in V1.7: CURRENCY SIGN, SIGN SEPARATE, PICTURE P, SEARCH VARYING, D line, ALTER, DECLARATIVES, STOP "text"','Disk 4. Ends waiting for a key.'],
 ['NOVOS18','What is new in V1.8: DISPLAY and ACCEPT with LINE and COLUMN, CLASS, SECURE, BELL','Disk 4. Type a letter and a password.'],
 ['NOVOS20','What is new in V2.0: SORT with INPUT and OUTPUT PROCEDURE (RELEASE and RETURN)','Disk 4. Shows names and values in order.'],
 ['CHAMADA and SOMAR','CALL: CHAMADA calls the subprogram SOMAR twice','Disk 3. Compile only CHAMADA (COBOL CHAMADA) and type two numbers.']]),[2.2*cm,7.4*cm,6.6*cm]))
s.append(Paragraph('8. Subprograms (CALL)',H2))
s.append(P('As in Microsoft COBOL-80 with L80: each subprogram is in its own file, named after the CALL (CALL "SOMAR" looks for SOMAR.CBL on the same disk). Compile only the main program: COBOL CHAMADA compiles CHAMADA.CBL and then each subprogram it calls, and writes everything into a single CHAMADA.COM. The subprogram uses LINKAGE SECTION, PROCEDURE DIVISION USING and returns with EXIT PROGRAM, GOBACK or at the end of its text; STOP RUN inside it ends the whole program.'))
s.append(Preformatted('A>COBOL CHAMADA\nCOMPILING CHAMADA.CBL\nCOMPILING SOMAR.CBL\nSAVED: CHAMADA.COM\nA>CHAMADA',C))
for t in ['Only CALL with the name in quotes (not with a name kept in a field). Up to 8 subprograms per program. A subprogram can call another one.',
 'Parameters are copied: all of them on the way in; on the way back, only BY REFERENCE ones (the default). The smaller of the two sizes is copied. The result is the same as passing by reference, except when the same field is passed twice in the same CALL.',
 'The WORKING-STORAGE fields of a subprogram keep their values from one call to the next.',
 'ON EXCEPTION never happens (the subprogram is already inside the .COM); NOT ON EXCEPTION always runs.',
 'Compiling a subprogram on its own gives an error at USING: it only goes in through the main program. There is no CANCEL, no CALL with a name in a field, no RETURN-CODE, and no several programs in the same .CBL file.']:
    s.append(P('• '+t))
for im in imgs:
    s.append(Spacer(1,8)); i=Image(im); w=16*cm; i.drawHeight=i.drawHeight*w/i.drawWidth; i.drawWidth=w; s.append(i)
SimpleDocTemplate(out,pagesize=A4,leftMargin=2*cm,rightMargin=2*cm,topMargin=1.8*cm,bottomMargin=1.8*cm,title='COBOL-80 for TK-DOS 4').build(s)
print('ok',out)
