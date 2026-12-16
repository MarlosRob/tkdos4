# gera o guia do COBOL-80 para TK-DOS 4 (PDF)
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
s.append(Paragraph('COBOL-80 para TK-DOS 4 (TK2000): guia V2.0',ss['Title']))
s.append(P('Compilador nativo 6502 da linguagem do Microsoft COBOL-80 V3.0, escrito do zero para o TK2000 com TK-DOS 4. '
 'Ele lê o programa-fonte (.CBL) do disco e grava um programa .COM que roda direto no TK-DOS. É 100% nativo: não há tradução '
 'de código Z80 nem emulação escondida. Tudo o que está neste guia foi testado só no simulador do TK-DOS 4, não num TK2000 real. '
 'Novo na V1.1: as rotinas de execução ficam num arquivo só, o COBRT.LIB, e não mais dentro de cada programa; por isso cada .COM ficou uns 5 KB menor. '
 'Novo na V1.2: o disco vem com o TK-DOS 4 versão l; fonte trazido da internet com as colunas 1 a 6 em branco compila; e, se a gravação do .COM falhar, a mensagem mostra o código do erro do disco entre parênteses. '
 'Novo na V1.3: EVALUATE, PERFORM em linha com END-PERFORM, END-IF, END-READ, CONTINUE, &gt;= e &lt;=; SELECT ... ASSIGN TO \'nome\'; LABEL RECORD pode faltar no FD; PERFORM até 63 níveis um dentro do outro; programas maiores cabem, porque os módulos de arquivo, data e ACCEPT passam a rodar em $6800; o .COM de um programa que usa esses módulos fica um pouco maior no disco (exemplo TELA: de 1.592 para 1.854 bytes). Programas compilados na V1.2 precisam ser compilados de novo (o COBRT.LIB mudou). '
 'Novo na V1.5: sintaxe dos exemplos modernos da internet: linhas &gt;&gt; (como &gt;&gt;SOURCE FORMAT FREE) são ignoradas; o programa pode começar direto em PROGRAM-ID; o ponto depois do nome do programa pode faltar; AUTHOR e os outros parágrafos da IDENTIFICATION aceitam qualquer texto; LOCAL-STORAGE SECTION vale como WORKING-STORAGE; GOBACK vale como STOP RUN. Correção: em formato livre, uma linha com o número de nível nas colunas 5 e 6 (ex.: "    10 COD") não perde mais o número. Os programas da V1.4 não precisam ser compilados de novo. '
 'Novo na V1.6: END PROGRAM; ID DIVISION e REMARKS; PERFORM WITH TEST BEFORE/AFTER; DIVIDE com REMAINDER; EVALUATE com ALSO e ANY (até 3 assuntos); VALUE "texto" sem PICTURE, também em grupo com campos dentro; USAGE BINARY, COMP-4 e COMP-5 (iguais a COMP); FUNCTION UPPER-CASE, LOWER-CASE e TRIM (com LEADING ou TRAILING); END-ADD, END-SUBTRACT, END-MULTIPLY, END-DIVIDE, END-COMPUTE, END-DISPLAY, END-ACCEPT, END-STRING, END-UNSTRING, END-CALL, END-DELETE, END-REWRITE e END-START; ACCEPT FROM DAY-OF-WEEK (1 segunda a 7 domingo); o mesmo nome de parágrafo em seções diferentes. Correção: letras minúsculas de p a z e os sinais { | } ~ em texto não viram mais números ou outros sinais no DISPLAY e no MOVE. O compilador agora troca pedaços do próprio código no disco durante a compilação (no simulador, 5 programas com arquivo levaram juntos 1,4 milhão de ciclos a mais para compilar, cerca de 1,4 segundo). Programas compilados na V1.5 precisam ser compilados de novo (o COBRT.LIB mudou). Um programa que usa ACCEPT FROM DATE, DAY ou TIME fica 84 bytes maior. '
'Novo na V2.0: SORT e MERGE (até 2 arquivos SD e 6 chaves, juntas até 40 bytes; DESCENDING só em campo numérico DISPLAY de até 9 dígitos; USING e GIVING de arquivo, INPUT e OUTPUT PROCEDURE com RELEASE e RETURN; cerca de 250 a 300 registros por ordenação); ACCEPT ... FROM ENVIRONMENT (o campo recebe espaços, o TK-DOS 4 não tem variáveis de ambiente); IDENTIFICATION DIVISION pode faltar; comentário * fora da coluna 7 e linhas $SET; RECORDING MODE, RECORD VARYING, LINAGE, SIGNED e UNSIGNED aceitos e ignorados; SELECT sem FILE-CONTROL; nível 78; BINARY-CHAR, BINARY-SHORT, BINARY-LONG e PACKED-DECIMAL; LABEL RECORDS OMITTED; ORGANISATION e INITIALISE; um subprograma sozinho (PROCEDURE DIVISION USING) é conferido e não gravado: ele vai no .COM de quem o chama. Não tem na V2.0: FUNCTION-ID, SORT de tabela. O COBOL.OVL tem 42.496 bytes (4.608 a mais que na V1.9), por isso cada disco tem uns 4,5 KB a menos livres. Programas da V1.9 não precisam ser compilados de novo. '
 'Novo na V1.9: usa a tabela de alocação do TK-DOS 4 versão o (um arquivo pode ficar em vários pedaços; DISCO CHEIO só quando o disco está cheio de verdade); o compilador volta a ser um arquivo só, COBOL.OVL (37.888 bytes), sem COBOL.OV1 a OV4; COBFIL.LIB lê e grava os arquivos de dados pela tabela. Programas da V1.8 ou antes precisam ser compilados de novo. '
 'Novo na V1.8 (o que fazia falhar programas de outros lugares na V1.7): AUTHOR antes do PROGRAM-ID; CONSTANT; linha de formato livre que começa com TAB ou com letra nas colunas 1 a 6; GREATER/LESS THAN OR EQUAL TO; WHEN a THRU b no EVALUATE com assunto; FUNCTION TRIM de um texto entre aspas; FUNCTION CURRENT-DATE; DISPLAY e ACCEPT com AT linha e coluna (AT 1010 = linha 10, coluna 10), LINE e COLUMN, BELL ou BEEP, BLANK LINE, ERASE EOL e ERASE EOS; ACCEPT ... SECURE (mostra * no lugar das letras); cores, HIGHLIGHT, REVERSE-VIDEO, UNDERLINE e BLINK são aceitos e não mudam nada (a tela do TK2000 é branco e preto); CLASS nome IS ... no SPECIAL-NAMES e IF campo IS ALPHABETIC-UPPER e ALPHABETIC-LOWER. Uma CONSTANT com casas decimais (3.14) aparece sem o ponto no DISPLAY (314). Programas compilados na V1.7 precisam ser compilados de novo (o COBRT.LIB mudou). '
 'Novo na V1.7: o que faltava do Microsoft COBOL-80 (comparado com o manual de 1978, lido até a página 67): CALL "NOME" USING (BY REFERENCE e BY CONTENT, ON EXCEPTION e NOT ON EXCEPTION), LINKAGE SECTION, PROCEDURE DIVISION USING, EXIT PROGRAM e GOBACK no subprograma (seção 8); DECLARATIVES com USE AFTER ERROR PROCEDURE; PICTURE com P (escala); SIGN LEADING/TRAILING SEPARATE; ALTER ... TO PROCEED TO; SEARCH ... VARYING; CURRENCY SIGN IS; linha de depuração com D na coluna 7 (só vale com WITH DEBUGGING MODE, sem ele é comentário); nome de parágrafo só com dígitos; STOP "texto" (mostra e espera uma tecla); CODE-SET no FD (aceito). Correção: ler um arquivo que o próprio programa acabou de gravar (OPEN OUTPUT, WRITE, CLOSE, OPEN INPUT, READ) dava fim de arquivo logo no primeiro READ. SIGN SEPARATE, COMP-3, DECLARATIVES e CALL ficam em módulos que só entram no programa que os usa. Programas compilados na V1.6 precisam ser compilados de novo (o COBRT.LIB mudou). '
 'Novo na V1.4: NOT AT END e NOT INVALID KEY; comentário *> e acentos no fonte; IF ... THEN; END-WRITE; linha de continuação (-); COPY de arquivo do disco; INITIALIZE; DECIMAL-POINT IS COMMA; pedaço de campo NOME(início:tamanho); contas dentro do IF e dentro do índice (N(I + 1)); INSPECT com LEADING e em várias linhas; FUNCTION LENGTH, MOD, ORD, REVERSE, INTEGER, INTEGER-OF-DATE e RANDOM; LENGTH OF; SEARCH e SEARCH ALL; SET condição TO TRUE; EXIT PERFORM e EXIT PARAGRAPH; ACCEPT FROM DATE YYYYMMDD; OCCURS no nível 01. Programas compilados na V1.3 precisam ser compilados de novo (o COBRT.LIB mudou).'))
s.append(Paragraph('1. Arquivos',H2))
s.append(tab(wrap([['Arquivo','Para que serve'],
 ['COBOL.COM','O compilador. Uso: COBOL NOME (lê NOME.CBL, grava NOME.COM). Se NOME.CBL chama subprogramas com CALL, eles são lidos do mesmo disco e entram no mesmo NOME.COM.'],
 ['COBOL.OVL','Resto do compilador, lido do disco durante a compilação (37.888 bytes, pode ficar em pedaços no disco). Tem de estar no disco.'],
 ['COBRT.LIB','Rotinas de execução usadas por todo programa compilado. Tem de estar no disco para o programa rodar.'],
 ['COBFIL.LIB','Rotinas de arquivo em disco. O programa compilado só a lê se usar arquivo em disco.'],
 ['*.CBL','Os exemplos (seção 7).']]),[3.2*cm,13*cm]))
s.append(P('COBOL.OVL, COBRT.LIB e COBFIL.LIB são procurados como o TK-DOS procura comandos: pasta atual, raiz e PATH. '
 'Para levar um programa compilado para outro disco, copie junto o COBRT.LIB (e o COBFIL.LIB, se ele usar arquivo em disco). '
 'Sem o COBRT.LIB o programa mostra "ERRO: FALTA O ARQUIVO COBRT.LIB". Se o COBRT.LIB for de outra versão do compilador, mostra "ERRO: COBRT.LIB DE OUTRA VERSAO": compile o programa de novo. '
 'Programas compilados na V1.0 não usam o COBRT.LIB e continuam rodando sozinhos.'))
s.append(Paragraph('2. Memória necessária',H2))
s.append(P('<b>Compilar:</b> TK2000 com 64K (o compilador usa a RAM sob a ROM). '
 '<b>Rodar programa sem arquivo em disco:</b> o programa não usa a RAM sob a ROM, por isso deve rodar com 48K (não testado num TK de 48K). <b>Rodar programa com arquivo em disco:</b> 64K (a COBFIL.LIB fica na RAM sob a ROM). '
 'Se a COBFIL.LIB não estiver no disco, o programa mostra "ERRO: FALTA O ARQUIVO COBFIL.LIB".'))
s.append(P('O programa compilado ocupa de $9000 a $AAFF (até 6.592 bytes de código e dados, pela conta do montador). Os módulos de arquivo, data e ACCEPT que o programa usa (até 8 páginas juntos) rodam de $6800 a $6FFF: o carregador copia para lá ao abrir o programa. O módulo de texto (INSPECT, STRING, UNSTRING) fica junto do programa. De $6000 a $67FF ficam os buffers dos arquivos abertos. O COBRT.LIB é carregado de $AB00 a $BFFF ao abrir o programa, o que leva de 0,5 a 1 segundo a mais (medido no simulador).'))
s.append(Paragraph('Espaço no disco',H2))
s.append(P('A V2.0 vem em 4 discos, cada um com o TK-DOS 4 versão p completo (com o BASICDOS.SYS, dos comandos de disco no BASIC) e o COBOL: DISCO1_BASICO (OLA, CALC, TABUADA, TELA, começa com 19.200 bytes livres), DISCO2_ARQUIVOS (AGENDA, ESTOQUE, CLIENTES, RELAT, 15.616 bytes livres) e DISCO3_V20 (NOTAS, DATAS, TEXTO, MODERNO, NOVOS16, CHAMADA e SOMAR, 16.640 bytes livres) e DISCO4_V20 (NOVOS17, NOVOS18 e NOVOS20, 17.152 bytes livres), medidos na tabela de alocação de cada disco. '
 'Cada exemplo compilado ocupa de 0,5 a 3,2 KB. Apague com DEL os .COM que não for usar; se não for usar os comandos de disco no BASIC, o BASICDOS.SYS (8.131 bytes) também pode sair. '
 'Se faltar espaço, o compilador avisa "DISCO CHEIO: NAO CABE O PROGRAMA".'))
s.append(Paragraph('3. Como usar',H2))
s.append(Preformatted('A>EDIT OLA.CBL        (escreve ou altera o fonte)\nA>COBOL OLA           (compila; mostra GRAVADO: OLA.COM)\nA>OLA                 (roda)',C))
s.append(P('Fonte em formato livre (como nos exemplos) ou em formato fixo: linha cujas colunas 1 a 6 têm dígitos ou espaços usa a coluna 7 como indicador e ignora o que passa da coluna 72. '
 'Linha que começa com * ou /, ou que tem * ou / na coluna 7, é comentário. O TK2000 não tem [ e ]: use ( ) nos índices. O EDIT quebra linhas acima de 38 colunas, '
 'por isso os exemplos usam no máximo 38.'))
s.append(Paragraph('4. O que a linguagem tem',H2))
s.append(tab(wrap([['Parte','O que existe nesta versão'],
 ['Dados','Níveis 01-49 e 77, PICTURE (9 X A S V, edição Z * , . / - + CR DB B 0 $), VALUE (também em grupo), USAGE DISPLAY, COMP (até 9 dígitos; BINARY, COMP-4 e COMP-5 valem como COMP) e COMP-3, SIGN LEADING/TRAILING SEPARATE, PICTURE com P (escala) e com o sinal do CURRENCY SIGN, até 18 dígitos, OCCURS até 3 níveis, REDEFINES, INDEXED BY, FILLER, nível 88 (condição), constantes figurativas (ZERO, SPACE, HIGH-VALUES, LOW-VALUES, QUOTE, ALL).'],
 ['Contas','ADD, SUBTRACT, MULTIPLY, DIVIDE (INTO, BY, GIVING, ROUNDED, ON SIZE ERROR, REMAINDER), COMPUTE com + - * / ** e parênteses; FUNCTION LENGTH, MOD, ORD, REVERSE, INTEGER, INTEGER-OF-DATE e RANDOM; FUNCTION UPPER-CASE, LOWER-CASE e TRIM.'],
 ['Controle','IF/ELSE com AND, OR, NOT, classes NUMERIC/ALPHABETIC, sinal POSITIVE/NEGATIVE; comparação com &gt;= e &lt;=; END-IF; EVALUATE (com assunto ou TRUE, ALSO, ANY, WHEN OTHER, END-EVALUATE); GO TO e GO TO DEPENDING ON; PERFORM (simples, THRU, TIMES, UNTIL, VARYING com AFTER, WITH TEST BEFORE/AFTER) e PERFORM em linha (UNTIL, VARYING, TIMES) com END-PERFORM; SECTION; nome de parágrafo só com dígitos; ALTER; EXIT, EXIT PERFORM e EXIT PARAGRAPH; CONTINUE; SEARCH (com VARYING) e SEARCH ALL (AT END, WHEN, END-SEARCH); CALL com LINKAGE SECTION (seção 8); DECLARATIVES com USE AFTER ERROR PROCEDURE; linha de depuração D; contas dentro da condição (IF A + B &gt; C, N(I) &gt; N(I + 1)); NEXT SENTENCE; STOP RUN e STOP "texto".'],
 ['Texto','MOVE, INITIALIZE, INSPECT (TALLYING, REPLACING, ALL, LEADING), STRING, UNSTRING, SET (TO, UP BY, DOWN BY, condição TO TRUE), pedaço de campo NOME(início:tamanho), qualificação OF/IN, COPY de arquivo do disco, linha de continuação (-), DECIMAL-POINT IS COMMA.'],
 ['Tela','DISPLAY e ACCEPT, com posição (linha, coluna; AT, LINE e COLUMN), ERASE, ERASE EOL e EOS, BLANK LINE, BELL, SECURE, NO ADVANCING, PROMPT, AUTO-SKIP, UPDATE, LENGTH-CHECK; ACCEPT FROM DATE, DAY, TIME e DAY-OF-WEEK.'],
 ['Arquivos','SEQUENTIAL, LINE SEQUENTIAL, RELATIVE e INDEXED; nome do arquivo no SELECT (ASSIGN TO \'ESTOQUE.DAT\') ou no FD (VALUE OF FILE-ID); ACCESS SEQUENTIAL, RANDOM e DYNAMIC; FILE STATUS; OPEN INPUT, OUTPUT, I-O e EXTEND; CLOSE; READ (NEXT, AT END, NOT AT END, INVALID KEY, NOT INVALID KEY, END-READ); WRITE (FROM, BEFORE/AFTER ADVANCING, INVALID KEY, END-WRITE); REWRITE; DELETE; START (=, &gt;, NOT &lt;); impressora (ASSIGN TO PRINTER).']]),[2.4*cm,13.8*cm]))
s.append(Paragraph('5. Limites e diferenças desta versão',H2))
for t in ['A impressora sai na tela. AFTER ADVANCING PAGE limpa a tela. BEFORE ADVANCING começa linha nova se a linha atual já tem texto (para não colar duas linhas).',
 'Arquivos de dados ficam só na pasta atual e têm no máximo 255 setores (65.280 bytes).',
 'ADVANCING em arquivo de disco é ignorado.',
 'KEY IS em READ e START é ignorado: vale a chave do SELECT.',
 'OPEN ... NO REWIND não é aceito.',
 'Condição que começa com conta entre parênteses (por exemplo IF (A + B) * 2 = 26) dá CONDICAO INVALIDA: escreva IF 2 * (A + B) = 26.',
 'SEARCH ALL procura em sequência a partir do 1º item (dá o mesmo resultado quando as chaves não se repetem). SEARCH usa o primeiro INDEXED BY da tabela.',
 'SET condição TO TRUE não aceita índice na condição.',
 'FUNCTION de número (MOD, INTEGER, ORD, INTEGER-OF-DATE, RANDOM) só vale dentro de conta (COMPUTE, IF). FUNCTION REVERSE, UPPER-CASE, LOWER-CASE e TRIM só em campo sem OCCURS de até 255 bytes (TRIM dentro de DISPLAY ou MOVE). EVALUATE com condição como assunto (EVALUATE N &gt; 5) não é aceito: use EVALUATE TRUE. FUNCTION RANDOM começa pelo relógio do TK-DOS.',
 'Não existem nesta versão: EXHIBIT, READY/RESET TRACE, SORT, SCREEN SECTION, CORRESPONDING, nem LINAGE no FD.',
 'Abrir para leitura um arquivo que não existe dá estado 91. Sem FILE STATUS, o programa para com "ERRO NO ARQUIVO nome: ESTADO 91".',
 'PICTURE editada (com Z, *, vírgula e outros) junto com P não é aceita; P vale em campo numérico sem edição.',
 'CODE-SET é aceito e não muda nada: o TK2000 grava sempre no código dele.',
 'No EVALUATE, THRU só vale com assunto (WHEN 1 THRU 5), não com TRUE; não são aceitos dois WHEN seguidos sem comando entre eles (ALSO é aceito desde a V1.6).',
 'PERFORM aceita até 63 níveis um dentro do outro (no 64º o programa para com "ERRO: PERFORM ANINHADO DEMAIS").',
 'O TK2000 não desenha | (aparece como &lt;), { } ~ nem letras minúsculas.',
 'Escrever na última coluna da última linha não rola a tela. A tela tem 40 colunas: linha maior continua na linha de baixo (na V1.2, na última linha da tela, o que passava da coluna 40 se perdia).']:
    s.append(P('• '+t))
s.append(Paragraph('6. Mensagens',H2))
s.append(P('Erro de compilação aparece como "ERRO NA LINHA n: mensagem" e nenhum .COM é gravado. Exemplos: FALTA O PONTO, NOME NAO DEFINIDO, '
 'PARAGRAFO NAO DEFINIDO, PICTURE INVALIDA, CONDICAO INVALIDA, COMANDO ESPERADO, PROGRAMA GRANDE DEMAIS, AINDA NAO SUPORTADO. '
 'Erros de arquivo na compilação seguem o texto do COBOL-80 original (ex.: VALUE OF FILE-ID REQUIRED). '
 'Disco sem espaço para o .COM: "DISCO CHEIO: NAO CABE O PROGRAMA". '
 'Se o disco recusar a gravação do .COM aparece "ERRO AO GRAVAR O PROGRAMA (cc tt ss hh nn nn dd)": código do erro, trilha, setor, cabeçalhos lidos, contador de leitura e drive, em hexadecimal.'))
s.append(P('Estados de arquivo (FILE STATUS): 00 certo; 10 fim do arquivo; 21 chave fora de ordem no acesso sequencial ou chave trocada no REWRITE; '
 '22 chave repetida; 23 registro não existe; 24 arquivo relativo ou indexado sem espaço; 30 erro de disco; 34 arquivo sequencial sem espaço; '
 '44 REWRITE sequencial maior que o registro lido; 91 arquivo não existe; 92 operação fora de ordem (ex.: ler sem abrir); '
 '93 arquivos abertos demais ou índice grande demais para a memória; 94 arquivo com cabeçalho que não é de arquivo relativo ou indexado.'))
s.append(Paragraph('7. Exemplos',H2))
s.append(tab(wrap([['Exemplo','O que mostra','Como testar'],
 ['OLA','DISPLAY, ACCEPT, COMPUTE','Digite nome e idade.'],
 ['CALC','Contas com decimais, ROUNDED, ON SIZE ERROR, edição de número','10 / 3 dá 3.33; 100 / 0 avisa; 999999 * 999999 avisa resultado grande.'],
 ['TABUADA','Tabela (OCCURS), PERFORM VARYING, item editado','Digite um número de 1 a 99.'],
 ['TELA','Formulário com posição, ERASE, PROMPT, validação','Idade 0 é recusada; confirme com S.'],
 ['AGENDA','Arquivo LINE SEQUENTIAL, OPEN EXTEND','Inclua nomes e liste. Grava AGENDA.TXT.'],
 ['ESTOQUE','Arquivo RELATIVE com acesso DYNAMIC, START, READ NEXT','Itens por número; o arquivo ESTOQUE.DAT continua entre execuções.'],
 ['CLIENTES','Arquivo INDEXED: incluir, consultar, lançar, excluir, listar em ordem','Grava CLIENTES.DAT.'],
 ['RELAT','Relatório na impressora (tela) com cabeçalho e total','Rode depois de CLIENTES.'],
 ['NOVOS16','Novidades da V1.6: TRIM, UPPER-CASE, WITH TEST AFTER, REMAINDER, EVALUATE ALSO, VALUE em grupo, DAY-OF-WEEK','Disco 3. Mostra o dia da semana pela data do TK-DOS.'],
 ['NOVOS17','Novidades da V1.7: CURRENCY SIGN, SIGN SEPARATE, PICTURE P, SEARCH VARYING, linha D, ALTER, DECLARATIVES, STOP "texto"','Disco 4. Termina esperando uma tecla.'],
 ['NOVOS18','Novidades da V1.8: DISPLAY e ACCEPT com LINE e COLUMN, CLASS, SECURE, BELL','Disco 4. Digite uma letra e uma senha.'],
 ['NOVOS20','Novidade da V2.0: SORT com INPUT e OUTPUT PROCEDURE (RELEASE e RETURN)','Disco 4. Mostra nomes e valores em ordem.'],
 ['CHAMADA e SOMAR','CALL: o CHAMADA chama o subprograma SOMAR duas vezes','Disco 3. Compile só o CHAMADA (COBOL CHAMADA) e digite dois números.']]),[2.2*cm,7.4*cm,6.6*cm]))
s.append(Paragraph('8. Subprogramas (CALL)',H2))
s.append(P('Como no Microsoft COBOL-80 com o L80: cada subprograma fica no seu próprio arquivo, com o nome do CALL (CALL "SOMAR" procura SOMAR.CBL no mesmo disco). Compile só o programa principal: COBOL CHAMADA compila o CHAMADA.CBL e depois cada subprograma chamado, e grava tudo num só CHAMADA.COM. O subprograma usa LINKAGE SECTION, PROCEDURE DIVISION USING e volta com EXIT PROGRAM, GOBACK ou no fim do texto; STOP RUN dentro dele termina o programa todo.'))
s.append(Preformatted('A>COBOL CHAMADA\nCOMPILANDO CHAMADA.CBL\nCOMPILANDO SOMAR.CBL\nGRAVADO: CHAMADA.COM\nA>CHAMADA',C))
for t in ['Só CALL com o nome entre aspas (não com nome guardado num campo). Até 8 subprogramas por programa. Um subprograma pode chamar outro.',
 'Os parâmetros são copiados: na entrada, todos; na volta, só os BY REFERENCE (o padrão). Copia o menor dos dois tamanhos. O resultado é o mesmo da passagem por referência, menos quando o mesmo campo é passado duas vezes no mesmo CALL.',
 'Os campos da WORKING-STORAGE do subprograma guardam o valor de uma chamada para a outra.',
 'ON EXCEPTION nunca acontece (o subprograma já está dentro do .COM); NOT ON EXCEPTION sempre roda.',
 'Compilar o subprograma sozinho dá erro no USING: ele só entra pelo programa principal. Não existem CANCEL, CALL com nome num campo, RETURN-CODE, nem vários programas no mesmo arquivo .CBL.']:
    s.append(P('• '+t))
for im in imgs:
    s.append(Spacer(1,8)); i=Image(im); w=16*cm; i.drawHeight=i.drawHeight*w/i.drawWidth; i.drawWidth=w; s.append(i)
SimpleDocTemplate(out,pagesize=A4,leftMargin=2*cm,rightMargin=2*cm,topMargin=1.8*cm,bottomMargin=1.8*cm,title='COBOL-80 para TK-DOS 4').build(s)
print('ok',out)
