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
 Paragraph('Guia de uso',PS('t2',parent=H1,fontSize=22,textColor=INK)),
 Paragraph('Sistema operacional de disco para o TK2000, escrito do zero em assembly 6502.',B),Spacer(1,10*mm),
 Paragraph('Versão descrita: versão o de 16/12/2026 (tabela de alocação no TK4FS, arquivo em pedaços, FORMAT mostra bytes, DIR com a extensão em coluna; só simulador), sobre a entrega de 13/12/2026 (versão h: COPY CON e FORMAT corrigido para o SDisk II; versão g: MOVE, REN com curinga, COPY pergunta antes de substituir; versão e: FORMAT pede o nome do disco e grava no disco novo CHKDSK, SCANDISK, DISKCOPY e FORMAT; CHKDSK e SCANDISK aceitam A: e B:. Versão d: FORMAT com outro disco no mesmo drive e resumo no fim, COPY para dentro de pasta, CD.. e CD/ sem espaço, .. como raiz no COPY, contrabarra aceita, DIR /S; antes: B:, FORMAT, COPY, um drive só, letra do drive em DEL, TYPE e REN). Autor do projeto: Marlos Vasconcelos.',B),
 N('<b>Estado de testes.</b> Tudo o que está neste guia foi verificado em simulador (CPU 6502 mais modelo de drive Disk II). Nada foi testado ainda no MiSTer nem no TK2000 real com SDisk 2. Onde o comportamento real pode diferir, o guia avisa.'),PageBreak()]
s+=[Paragraph('Sumário',H1)]
for x in ['1. Primeiros passos','2. O disco: organização e limites','3. Linha de comando e teclas','4. Comandos internos','5. Pastas e curingas','6. Dois drives','7. Arquivos de lote (.BAT)','8. Programas da pasta DOS','9. Data e hora','10. Mensagens de erro','11. Limites conhecidos e o que não foi testado']: s.append(P(x))
s.append(PageBreak())
s+=[Paragraph('1. Primeiros passos',H1),
P('Ligue o TK2000 com o disco do TK-DOS 4 no drive A. O sistema carrega, executa o <b>AUTOEXEC.BAT</b> e mostra:'),
C('TK-DOS 4\nBEM-VINDO AO NOVO TK-DOS PARA TK2000\n\nPRESSIONE UMA TECLA...'),
P('Depois da tecla o sistema pergunta a data e a hora (ENTER mantém o valor mostrado) e chega ao prompt:'),
C('A>_'),
P('A letra é o drive atual. Dentro de uma pasta o prompt mostra o nome: <font face="M">A/DOS&gt;</font>. Digite o comando e aperte ENTER. Maiúsculas e minúsculas valem igual.'),
P('O disco traz dois arquivos de imagem: <b>TKDOS4_2drives.dsk</b> (disco de uso) e <b>TKDOS4_2drives_TESTE_grandes.dsk</b> (disco de teste, com arquivos grandes e lotes de exemplo; não use como disco do dia a dia).'),
Paragraph('2. O disco: organização e limites',H1),
T(hdr([['Item','Valor'],['Capacidade','143.360 bytes (35 trilhas × 16 setores × 256 bytes)'],['Nome de arquivo','até 20 caracteres, com extensão (.COM programa, .BAT lote, outros = dados)'],['Pastas','um nível só; cada pasta ocupa 2.048 bytes (8 setores) e guarda até 64 arquivos'],['Tamanho de arquivo','até 255 setores (cerca de 65 KB)'],['Raiz','até 64 itens (arquivos + pastas)'],['Sistema','TKDOS4.SYS na raiz (nunca é apagado por DEL *.*)']]),[40,125]),Spacer(1,6),
P('<b>Organização do disco de uso:</b> na raiz ficam TKDOS4.SYS, AUTOEXEC.BAT, WILD.COM, XCOPY.COM e os arquivos de exemplo. Na pasta <b>DOS</b> ficam as ferramentas: FORMAT, LABEL, FREE, MEM, DISKCOPY, CHKDSK, EDIT, SCANDISK, DATE e TIME. O AUTOEXEC começa com <font face="M">PATH DOS</font>, então basta digitar o nome da ferramenta.'),
N('WILD.COM e XCOPY.COM precisam ficar na raiz: o shell só os procura lá. Eles fazem DIR, DEL, MD, CD, PATH e as cópias com curinga ou pasta.'),
N('<b>Formato do disco: TK4FS.</b> O disco usa o sistema de arquivos próprio do TK-DOS 4, chamado TK4FS (tabela de alocação, diretório e diário do DEFRAG na trilha 17, setores de 256 bytes; desde a versão o, um arquivo pode ficar em vários pedaços e o DISCO CHEIO só aparece quando faltam setores de verdade; disco antigo é convertido na primeira gravação). Não é FAT nem DOS 3.3. O PC não lê o disquete físico (o Disk II grava GCR 6-e-2 e a controladora do PC lê MFM), mas a imagem .dsk pode ser aberta no Windows com o <b>TK4DISCO</b>, que tira arquivos para o PC e põe arquivos do PC no disco (por exemplo um .CBL baixado da internet).'),PageBreak()]
s+=[Paragraph('3. Linha de comando e teclas',H1),
T(hdr([['Tecla','Ação'],['ENTER','executa a linha'],['seta esquerda (CTRL-H)','apaga o último caractere digitado'],['CTRL-C','cancela a operação em curso (COPY, DISKCOPY, FORMAT, pausas, EDIT...)'],['qualquer tecla','continua quando aparece "PRESSIONE UMA TECLA..."']]),[50,115]),Spacer(1,5),
P('O TK2000 não tem tecla ESC nem barra invertida. Por isso o cancelamento é CTRL-C e o separador de pastas é a <b>barra normal /</b>. Num emulador com teclado de PC, a contrabarra \\ é aceita: o DOS troca por / ao digitar (CD\\DOS aparece na tela como CD/DOS).'),
P('Como o DOS acha um programa digitado: 1) pasta atual, 2) raiz, 3) pastas do PATH, na ordem. Aceita .COM e .BAT; a extensão pode ser omitida. Depois de rodar, volta à pasta em que você estava.'),
Paragraph('4. Comandos internos',H1),
P('Comandos que o próprio DOS entende (alguns delegam o trabalho ao WILD.COM ou XCOPY.COM na raiz).'),
T(hdr([['Comando','O que faz'],
['DIR [A:|B:][padrão] [/W] [/P] [/S]','lista arquivos. /W: três colunas só com nomes. /P: pausa a cada 20 linhas. /S (na raiz): lista a raiz e depois cada pasta, com o nome da pasta antes; CTRL-C na pausa encerra. CATALOG é sinônimo. Pastas aparecem como &lt;PASTA&gt;. O cabeçalho mostra o volume e os bytes livres.'],
['TYPE [B:]arquivo','mostra o conteúdo de um arquivo de texto. Com A: ou B: na frente, lê daquele drive só neste comando'],
['COPY origem [destino]','copia arquivos; sem destino, copia para a pasta atual com o mesmo nome. Destino com nome de pasta copia para dentro dela; .. é a raiz. Veja as seções 5 e 6'],['COPY CON arquivo','digita um texto e grava como arquivo: ENTER muda de linha, seta esquerda apaga, CTRL-Z grava, CTRL-C cancela (até 6.656 letras)'],
['DEL / DELETE padrão','apaga. Com curinga pergunta "APAGAR TODOS OS ARQUIVOS? (S/N)" se o padrão for *.*; preserva TKDOS4.SYS e pastas. Sem curinga aceita A: ou B: na frente (DEL B:VELHO.TXT apaga no B:)'],
['REN / RENAME antigo novo','renomeia (sem curinga). REN B:ANTIGO NOVO renomeia no B:'],
['MD nome','cria pasta (um nível)'],
['RD nome','remove pasta vazia'],
['CD nome | CD .. | CD / | CD /nome','entra numa pasta; .. ou / volta à raiz; /nome vai à pasta nome a partir de qualquer pasta. O espaço é opcional: CD.., CD/, CD/DOS'],
['PATH [pasta[;pasta]]','mostra ou define até 3 pastas de busca de programas. PATH ; limpa. Some ao reiniciar (ponha no AUTOEXEC)'],
['A: | B:','troca o drive atual'],
['CLS','limpa a tela'],
['HOME','limpa a tela (igual a CLS)'],
['VER','mostra a versão'],
['EXIT','sai do DOS para o BASIC do TK2000; com o BASICDOS.SYS no disco, o BASIC ganha os comandos de disco (seção 4.2). Para voltar ao DOS: <font face="M">CALL 976</font> ou o comando <font face="M">&amp;</font> (seção 4.1)'],
['REM texto','comentário (útil em lotes)'],
['ECHO texto | ECHO OFF | ECHO ON','mostra texto; OFF/ON controlam o eco dentro de um lote'],
['PAUSE','"PRESSIONE UMA TECLA..." e espera'],
['GOTO rótulo, IF','desvio e condição dentro de lotes (seção 7)'],
['CALL, SHIFT','chamada de lote e deslocamento de argumentos (seção 7)']]),[52,113]),
Spacer(1,6),Paragraph('4.1 Voltar ao BASIC e ao DOS',H2),
P('<b>DOS para BASIC:</b> o comando EXIT instala uma pequena rotina na página 3 e salta à ROM. <b>BASIC para DOS:</b> digite <font face="M">CALL 976</font> (o mesmo endereço de reentrada do DOS 3.3, $03D0) ou <font face="M">&amp;</font>. A rotina invalida a verificação de partida a quente e aciona a partida a frio da ROM, que carrega o DOS do disco de novo, como se você tivesse religado.'),
N('<b>Atenção:</b> voltar ao DOS recarrega o sistema por cima da RAM. O programa BASIC que estiver na memória se perde: grave antes. A data e a hora também voltam ao início (o AUTOEXEC pergunta de novo). Visto só no simulador: o salto do EXIT chega a um prompt ">" da ROM e o CALL 976 recarrega o DOS. Não foi confirmado no TK real que esse prompt é o do BASIC, que o BASIC deixa a página 3 intacta, nem que o comando & se comporta assim.'),Spacer(1,6),Paragraph('4.2 Comandos de disco no BASIC (BASICDOS.SYS)',H2),
P('Com o arquivo <font face="M">BASICDOS.SYS</font> na raiz do disco A:, o EXIT carrega um DOS residente em $7800-$9FFF e o BASIC passa a gravar e ler o disco com <font face="M">PRINT CHR$(4)"comando"</font>, como no DOS 3.3. Precisa de TK2000 de 64K: os buffers do disco ficam na RAM sob a ROM. O limite do BASIC (HIMEM) passa a $7800, cerca de 28 KB para programa e variáveis. Sem o BASICDOS.SYS, o EXIT age como antes (seção 4.1).'),
T(hdr([['Comando','O que faz'],
['CATALOG [A:|B:][pasta]','lista a raiz do disco, ou a pasta pedida (ex.: CATALOG DOS), com tipo e setores. B = programa BASIC, M = linguagem de máquina, T = texto ou dados, C = .COM, L = lote, P = pasta; * na frente = travado'],
['SAVE nome','grava o programa BASIC da memória'],
['LOAD nome','carrega um programa BASIC'],
['RUN nome','carrega e executa um programa BASIC'],
['BSAVE nome,A end,L tam','grava a memória (linguagem de máquina, tela, dados) a partir de end, tam bytes'],
['BLOAD nome[,A end]','carrega no endereço gravado ou em end'],
['BRUN nome[,A end]','carrega e chama a rotina (ela volta ao BASIC com RTS)'],
['DELETE nome','apaga o arquivo'],
['RENAME velho,novo','troca o nome'],
['OPEN nome[,L tam]','abre um arquivo (cria se não existe); com ,L é de acesso direto, com registros de tam bytes'],
['WRITE nome[,R n]','o PRINT seguinte vai para o arquivo; com ,R grava no registro n (o primeiro é o 0)'],
['READ nome[,R n]','o INPUT seguinte lê do arquivo; com ,R lê do registro n'],
['APPEND nome','abre para escrever no fim'],
['CLOSE [nome]','grava e fecha o arquivo'],
['FORMAT [A:|B:]','executa o FORMAT do DOS (o mesmo da linha de comando) e volta ao BASIC com o programa'],
['LOCK nome / UNLOCK nome','trava e destrava o arquivo: travado, DELETE, RENAME e SAVE ou BSAVE por cima dele dão ARQUIVO TRAVADO'],
['VERIFY nome','lê o arquivo inteiro e confere cada setor; com setor estragado dá ERRO DE DISCO'],
['EXEC nome','executa as linhas de um arquivo de texto como se fossem digitadas, até o fim do arquivo']]),[45,120]),
Spacer(1,4),C('10 D$=CHR$(4)\n20 PRINT D$"OPEN NOTAS"\n30 PRINT D$"WRITE NOTAS"\n40 PRINT "PRIMEIRA LINHA"\n50 PRINT D$"CLOSE NOTAS"\n60 PRINT D$"OPEN NOTAS"\n70 PRINT D$"READ NOTAS"\n80 INPUT A$: PRINT A$\n90 PRINT D$"CLOSE NOTAS"'),
P('<b>Regras:</b> o nome pode ter <font face="M">A:</font> ou <font face="M">B:</font> na frente e o drive fica escolhido para os comandos seguintes; também aceita <font face="M">PASTA/NOME</font>. Endereços e tamanhos em decimal ou com $ (hexadecimal). Um arquivo sequencial aberto por vez, até 8 KB; enquanto ele está aberto, o texto fica em $A000-$BFFF (a 2ª página de alta resolução). Qualquer comando de disco ou um <font face="M">PRINT D$</font> sozinho encerra o WRITE ou o READ. Na leitura, o INPUT não mostra o "?" nem o que leu, como no DOS 3.3. No acesso direto, ao gravar um registro além do fim do arquivo, o espaço até ele é completado com linhas vazias; ler além do fim dá FIM DOS DADOS; e o registro que passa de 8 KB dá ARQUIVO MAIOR QUE 8K. O EXEC usa o mesmo buffer do OPEN: enquanto ele roda, OPEN dá OUTRO ARQUIVO JA ESTA ABERTO; um erro, CLOSE ou FORMAT encerram o EXEC, e RUN nome ou LOAD nome não. A trava vale para os comandos do BASIC; DEL e REN da linha de comando do DOS não olham a trava. Não há MON.'),
P('<b>Erros:</b> sem ONERR, aparece a mensagem; com <font face="M">ONERR GOTO</font>, o código fica em <font face="M">PEEK(222)</font>: 5 FIM DOS DADOS, 6 ARQUIVO NAO ENCONTRADO, 8 ERRO DE DISCO, 9 DISCO CHEIO, 10 ARQUIVO TRAVADO, 11 COMANDO DE DISCO INVALIDO, 12 NOME JA EXISTE, 13 TIPO DE ARQUIVO ERRADO, 14 MEMORIA INSUFICIENTE, 15 ARQUIVO NAO ESTA ABERTO, 16 OUTRO ARQUIVO JA ESTA ABERTO, 17 ARQUIVO MAIOR QUE 8K.'),
P('<b>FORMAT pelo BASIC:</b> o programa BASIC vai para a RAM sob a ROM, o TK reinicia o DOS, que roda o FORMAT normal (pergunta a confirmação e o nome do disco) e depois volta ao BASIC com o programa de volta. O FORMAT mantém o BASICDOS.SYS no disco novo, junto com o sistema e as ferramentas. Programa maior que cerca de 15 KB não cabe: erro 14.'),
N('<b>Atenção:</b> testado só no simulador, não no TK2000 real nem no MiSTer. Num TK de 48K o BASICDOS.SYS não funciona.'),
PageBreak()]
s+=[Paragraph('5. Pastas e curingas',H1),
Paragraph('Pastas',H2),
C('MD DOCS\nCOPY HELLO.COM DOCS/H.COM\nDIR DOCS/\nCD DOCS\nA/DOCS>CD ..\nRD DOCS'),
P('Só existe um nível: MD dentro de pasta é recusado. "/NOME" significa NOME na raiz e "../NOME" também. <font face="M">COPY HELLO.COM DOCS</font> copia para dentro da pasta DOCS com o mesmo nome; de dentro de DOCS, <font face="M">COPY ../LEIA.TXT</font> traz o arquivo da raiz e <font face="M">COPY X.TXT ..</font> manda para a raiz. Com drive: <font face="M">COPY X B:DOCS/Y</font>. Trocar de drive volta o diretório atual para a raiz. RD recusa pasta com arquivos ("PASTA NAO ESTA VAZIA").'),
Paragraph('Curingas',H2),
P('<b>*</b> vale o resto do nome ou da extensão; <b>?</b> vale uma letra. Um padrão com curinga e sem ponto vale como ".*" (ou seja, * = *.*).'),
C('DIR *.COM\nDIR LO*.*\nDIR B:*.BIN\nDEL *.BAK\nCOPY *.TXT B:'),
P('COPY com curinga copia todos os que casam; o destino é o drive e/ou uma pasta (<font face="M">COPY *.TXT DOCS</font>) e o nome é o da origem. Arquivo que já existe no destino é <b>pulado</b> e contado no fim. COPY *.* não copia pastas (o disco B copiado assim fica sem a pasta DOS; use DISKCOPY para copiar tudo).'),
Paragraph('6. Dois drives',H1),
T(hdr([['Operação','Exemplo']]+[['Copiar entre drives','COPY ARQ.TXT B: &nbsp; | &nbsp; COPY A:ORIG B:DEST &nbsp; | &nbsp; COPY B:X A:'],['Formatar o outro drive','FORMAT B: (a partir do A:; grava o sistema, o disco de B: dá partida sozinho)'],['Formatar o drive atual','FORMAT (mantém o sistema e as ferramentas de disco e pede o nome do disco). Para formatar outro disquete no mesmo drive, troque o disco quando aparecer a pergunta CONFIRMA'],['Cópia de disco inteiro','DISKCOPY A: B: &nbsp; ou &nbsp; DISKCOPY B: A:'],['Nome do volume','LABEL &nbsp; | &nbsp; LABEL NOME &nbsp; | &nbsp; LABEL B:NOME (até 11 letras)']]),[45,120]),Spacer(1,6),
P('COPY e DISKCOPY pedem "COLOQUE O DISCO DE ORIGEM / DESTINO EM X:" e esperam uma tecla antes de mexer nos discos (CTRL-C cancela). No COPY o aviso aparece logo abaixo da linha digitada. Se o destino não está formatado, perguntam "FORMATAR AGORA? (S/N)". Se o drive de destino não existe ou está sem disco, mostram "DRIVE SEM DISCO OU NAO EXISTE" e não oferecem formatar.'),P('<b>Com um drive só</b> (TK com um drive): B:, COPY para B:, FORMAT B: e DISKCOPY A: B: mostram a mensagem de drive ausente e voltam ao A: (DIR B:, FREE B: e LABEL B: mostram "DISCO ILEGIVEL NESTE DRIVE"). Para usar outro disquete no mesmo drive, veja o parágrafo abaixo.'),
P('<b>Um só drive:</b> COPY X A: e DISKCOPY A: A: usam a RAM e pedem a troca de disco por pedaço (COPY: blocos de 26 setores; DISKCOPY: passadas de 3 trilhas); no fim pedem o disco do sistema de volta. Nesse modo o DOS não confere se o disco recolocado é o mesmo: <b>disco errado seria gravado</b>.'),
P('Programas .COM são lidos do drive <b>atual</b>: para rodar FORMAT em B:, o disco de B precisa ter FORMAT.COM.'),
N('Cópia de arquivo: o diretório do destino só é gravado no fim, depois de todos os dados. Se der erro no meio, nada aparece no destino. Limite de 255 setores por arquivo.'),PageBreak()]
s+=[Paragraph('7. Arquivos de lote (.BAT)',H1),
P('Um lote é um arquivo de texto (type 3, extensão .BAT) com um comando por linha. Digite o nome para executar. O AUTOEXEC.BAT roda sozinho na partida. Crie e edite lotes com o EDIT.'),
Paragraph('Eco',H2),
P('Cada lote começa com o eco <b>ligado</b> (mostra "A&gt;comando" antes do efeito). <font face="M">ECHO OFF</font> esconde os comandos; <font face="M">ECHO ON</font> volta a mostrar. Um <font face="M">@</font> na frente de uma linha esconde só aquela linha. ECHO OFF/ON digitado no prompt não faz nada.'),
C('@ECHO OFF\nPATH DOS\nECHO BEM-VINDO\nPAUSE'),
Paragraph('Argumentos: %1 a %9 e SHIFT',H2),
P('Palavras digitadas depois do nome do lote entram em %1 a %9. SHIFT descarta o primeiro (o %2 vira %1). %0 não é tratado.'),
C('REM  CHAM.BAT\n@ECHO OFF\nECHO ARG1=%1 ARG2=%2\nSHIFT\nECHO AGORA %1\n\nA>CHAM.BAT AA BB\nARG1=AA ARG2=BB\nAGORA BB'),
Paragraph('CALL',H2),
P('<font face="M">CALL OUTRO.BAT args</font> executa outro lote e <b>volta</b> ao que chamou, com os argumentos dele de volta. Profundidade 1: um CALL dentro de um lote já chamado por CALL mostra "CALL MUITO FUNDO" e não executa. O lote chamador é relido do disco, na pasta atual: se ele estava numa pasta do PATH e você está em outra, aparece "LOTE CHAMADOR NAO ACHADO" e o lote termina.'),
Paragraph('GOTO e IF',H2),
P('GOTO vai a um rótulo do lote ("ROTULO NAO ENCONTRADO" se não existir). IF testa uma condição e executa o comando da mesma linha (por exemplo IF EXIST arquivo comando).'),
N('<b>Tamanho máximo de um .BAT: 512 bytes.</b> Acima disso: "LOTE GRANDE DEMAIS". (Já foi 1.536 e 1.280 bytes em versões anteriores; o espaço foi usado pelo próprio shell.)'),PageBreak()]
s+=[Paragraph('8. Programas da pasta DOS',H1),
Paragraph('FORMAT',H2),P('<font face="M">FORMAT [A:|B:]</font> — formata o disco (formatação de baixo nível: grava os campos de endereço e de dados nas 35 trilhas; serve para disco virgem), grava a trilha 0 e o TKDOS4.SYS, cria o volume "TKDOS4". Grava também as ferramentas de disco: WILD.COM e XCOPY.COM (sem eles DIR, CD, MD, DEL com curinga e COPY não funcionam) e CHKDSK, SCANDISK, DISKCOPY e FORMAT, para o disco novo ter diagnóstico e cópia sem precisar do disco do sistema. Elas vêm da raiz ou da pasta DOS do disco do sistema e ficam na raiz do disco formatado. No formato local elas ficam onde estavam (as da pasta DOS passam para a raiz) e o resto é apagado; com B: a partir do A: elas são copiadas do A: e o disco B dá partida sozinho. <b>Outro disco no mesmo drive:</b> troque o disquete quando aparecer "PARA OUTRO DISCO, TROQUE-O AGORA" e responda S. O FORMAT percebe a troca, formata o disco inteiro (serve para disco virgem, DOS 3.3 ou outro TK-DOS) e grava o sistema que ficou na memória. Depois pede "COLOQUE O DISCO DO SISTEMA" e "COLOQUE O DISCO DE DESTINO" três vezes: as seis ferramentas não cabem juntas na memória livre e vão em três levas (com dois drives não há troca). CTRL-C numa dessas perguntas deixa o disco formatado e com partida, mas sem as ferramentas que faltavam (mensagem "CANCELADO: FALTAM FERRAMENTAS"); o DOS passa a usar o disco que estiver no drive. <b>Nome do disco:</b> no fim aparece "NOME DO DISCO (ATE 11 LETRAS)"; ENTER mantém o nome mostrado (TKDOS4 num disco novo), como o LABEL. <b>Resumo no fim:</b> bytes no disco (143.360), bytes ocupados pelo sistema (trilha 0, diretório, TKDOS4.SYS e as ferramentas), bytes livres e o nome do disco.'),
Paragraph('DISKCOPY',H2),P('<font face="M">DISKCOPY A: B:</font> — copia os 560 setores sem usar o sistema de arquivos (serve também para discos TK-DOS 3.3 / DOS 3.3 de 16 setores). Pede S/N. Setor ilegível na origem vira zeros no destino e é contado na mensagem final. Não copia disco com proteção.'),
Paragraph('CHKDSK',H2),P('<font face="M">CHKDSK [A:|B:] [/F]</font> — confere o disco, inclusive o conteúdo de cada pasta: nomes, tamanhos, setores fora do disco, setores usados por dois arquivos, setores perdidos. Termina com "NENHUM ERRO ENCONTRADO" ou lista o que achou; <font face="M">/F</font> corrige a tabela de alocação e libera setores marcados como usados sem arquivo nenhum.'),P('<b>A: e B: no CHKDSK e no SCANDISK:</b> com a letra de outro drive, verificam aquele disco e voltam ao drive atual (ex.: <font face="M">CHKDSK B:</font>). Com a letra do próprio drive (TK com um drive só), pedem "COLOQUE O DISCO A VERIFICAR", verificam o disco trocado e no fim pedem "COLOQUE O DISCO DO SISTEMA". CTRL-C na primeira pergunta desiste sem mexer em nada.'),
Paragraph('FREE e MEM',H2),P('<font face="M">FREE [A:|B:]</font> mostra volume, total (143.360), usado, livre (em disco antigo, também o <b>maior bloco</b> contíguo) e quantos arquivos e pastas há na raiz. <font face="M">MEM</font> mostra o mapa de memória do DOS (um mapa fixo, escrito conforme o projeto: <b>não mede</b> o uso real). A RAM de 16K sob a ROM não é usada pelo DOS: não existe HIMEM, porque o DOS precisa da ROM ligada para teclado e tela.'),
Paragraph('LABEL',H2),P('<font face="M">LABEL</font> mostra o nome do volume; <font face="M">LABEL NOME</font> grava (até 11 letras); <font face="M">LABEL B:NOME</font> grava no outro drive.'),
Paragraph('SCANDISK e DEFRAG',H2),
P('<font face="M">SCANDISK [A:|B:]</font> lê a superfície do disco inteira, mostra o progresso por trilha e lista setores ilegíveis ("SUPERFICIE SEM ERROS" no fim). Em seguida oferece <b>DESFRAGMENTAR O DISCO? (S/N)</b>.'),
P('DEFRAG move setor por setor e junta os pedaços de cada arquivo da raiz e de todas as pastas, para que cada arquivo fique seguido e o espaço livre fique junto no fim. O diário fica nos setores 10 e 11 da trilha 17. Limite: 255 itens. Se faltar energia no meio, o SCANDISK recupera na próxima execução ("DEFRAG INTERROMPIDO. RECUPERANDO"). SCANDISK.COM e a pasta onde ele está nunca são movidos; se houver espaço livre antes deles, esse buraco fica. CTRL-C para depois do arquivo em movimento.'),
Paragraph('EDIT',H2),
P('Editor de texto de tela cheia (40 colunas, linhas de até 38; texto de até 4.864 bytes). Menu: CTRL-C abre a barra ARQUIVO / EDITAR / AJUDA.'),
T(hdr([['Tecla','Ação'],['setas direita/cima/baixo; CTRL-G','movem o cursor (CTRL-G = esquerda)'],['seta esquerda ou CTRL-B','apaga o caractere antes do cursor'],['CTRL-D','apaga sob o cursor'],['CTRL-Y','apaga a linha'],['CTRL-A / CTRL-L','início / fim da linha'],['CTRL-T / CTRL-F','início / fim do texto'],['CTRL-K, CTRL-E / CTRL-J, CTRL-X','cima / baixo'],['CTRL-W / CTRL-Z','página'],['CTRL-N / CTRL-O','novo / abrir'],['CTRL-S','salvar (por arquivo temporário ~EDIT.TMP; sem espaço, nada é alterado)'],['CTRL-Q','sair (pergunta se quer salvar)']]),[62,103]),
PageBreak()]
s+=[Paragraph('9. Data e hora',H1),
P('<font face="M">DATE</font> mostra "DATA ATUAL: dia-da-semana DD/MM/AAAA" e pergunta a nova data (ENTER mantém). <font face="M">DATE 25/12/2026</font> ajusta direto. <font face="M">TIME</font> mostra "HORA ATUAL: HH:MM:SS"; <font face="M">TIME 9:15</font> ou <font face="M">TIME 09:15:30</font> ajusta direto. Aceita / - . : como separador. Anos de 1980 a 2099. Data ou hora inválida mostra "DATA INVALIDA" / "HORA INVALIDA" e pergunta de novo.'),
N('<b>O relógio é aproximado.</b> O TK2000 não tem relógio de hora real. O DOS conta segundos <b>só enquanto espera uma tecla</b> (prompt, PAUSE, perguntas). Durante COPY, DEFRAG, EDIT e outros programas o tempo não é contado, então a hora atrasa. Ao desligar, data e hora se perdem (o AUTOEXEC pergunta de novo). A data não é gravada nos arquivos (DIR não mostra data). Depois de 31/12/2099 o relógio sai da faixa. A calibração (1 segundo = 1.023 passadas de espera) foi medida no simulador com clock de 1,021 MHz; o erro real no seu aparelho não foi medido.'),
Paragraph('10. Mensagens de erro',H1),
T(hdr([['Mensagem','Significado'],['COMANDO INVALIDO','nome não é comando nem programa (pasta atual, raiz, PATH)'],['ARQUIVO NAO ENCONTRADO','nenhum arquivo casa com o nome ou padrão'],['LOTE GRANDE DEMAIS','.BAT acima de 512 bytes'],['CALL MUITO FUNDO','CALL dentro de lote já chamado por CALL'],['LOTE CHAMADOR NAO ACHADO','CALL não conseguiu reler o lote que chamou (outra pasta)'],['ROTULO NAO ENCONTRADO','GOTO para rótulo que não existe'],['PASTA NAO ESTA VAZIA','RD em pasta com arquivos'],['TKDOS4.SYS NAO ENCONTRADO','FORMAT B: sem o sistema no drive atual'],['DRIVE SEM DISCO OU NAO EXISTE','o drive pedido não entrega dados: não existe (TK com um drive só) ou está sem disco; o DOS volta ao drive A:'],['MUITOS ARQUIVOS: DEFRAG NAO FEITO','mais de 255 itens; nada foi alterado'],['ERRO NO DEFRAG. USE SCANDISK','falha durante a desfragmentação; rode o SCANDISK'],['ERRO DE DISCO nn','falha de leitura ou escrita; nn é o código. 17 = o drive não entrega dados (ex.: TYPE B:X num TK com um drive só); nada no A: é alterado']]),[62,103]),
Paragraph('11. Limites conhecidos e o que não foi testado',H1),
P('<b>Limites de projeto:</b> pastas de um nível; 64 arquivos por pasta e na raiz; 255 setores por arquivo; .BAT até 512 bytes; PATH com até 3 pastas; DEFRAG até 255 itens; clock só avança esperando tecla; sem datas nos arquivos; o diretório atual não é guardado por drive; COPY com curinga não copia pastas.'),
P('<b>Não testado em MiSTer ou TK2000 real (nada foi):</b> toda a formatação de baixo nível e o layout de trilha formatada pelo FORMAT/DISKCOPY/COPY (temporização real de bit, encaixe da trilha na volta); seleção do segundo drive pelo núcleo MiSTer e dois drives no SDisk 2; teclado real (ESQ gerando $88, CTRL-C, ";" no PATH); velocidade (cada operação com pasta ou curinga remonta o volume e pode levar vários segundos, não medido); EXIT e a volta ao BASIC; precisão do relógio; DEFRAG em disco cheio, em modo de 1 drive e com setor ruim; EDIT dentro de pasta; queda de energia fora do DEFRAG.'),
P('<b>Folga de memória:</b> o stage2 usa 3.831 de 3.840 bytes. O shell (TKDOS4.SYS) usa 3.324 de 3.328 bytes (4 livres). O BASICDOS.SYS ocupa 8.131 bytes em $8000-$9FC2. Medido no build da versão o.')]
def pg(c,d):
    c.saveState();c.setFont('S',8);c.setFillColor(colors.HexColor('#667788'));c.drawString(20*mm,12*mm,'TK-DOS 4 · Guia de uso');c.drawRightString(190*mm,12*mm,'%d'%d.page);c.restoreState()
doc=SimpleDocTemplate('TKDOS4_Guia_de_uso.pdf',pagesize=A4,leftMargin=20*mm,rightMargin=20*mm,topMargin=18*mm,bottomMargin=20*mm,title='TK-DOS 4 - Guia de uso',author='Marlos Vasconcelos')
doc.build(s,onFirstPage=lambda c,d:None,onLaterPages=pg)
