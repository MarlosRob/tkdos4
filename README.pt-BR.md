# TK-DOS 4

[English](README.md) | *Português*

**Um sistema operacional de disco novo para o TK2000, escrito do zero em assembly 6502.**

O TK-DOS 4 traz uma linha de comando no estilo do MS-DOS para o TK2000 (Microdigital, CPU 6502) com o drive padrão
Disk II de 5¼". Ele substitui o jeito antigo do DOS 3.3 por pastas, curingas, arquivos de lote, suporte a dois drives e
um conjunto completo de utilitários de disco, sem mexer no hardware original.

![TK-DOS 4 rodando (simulador)](docs/screenshots.png)

## Destaques

- **Linha de comando no estilo MS-DOS**: `DIR`, `TYPE`, `COPY` (inclusive `COPY CON`), `DEL`, `REN`, `MD`, `RD`, `CD`, `PATH`, `CLS`, `VER`, `ECHO`, `PAUSE`, `REM`, `EXIT`.
- **Pastas e curingas**: um nível de pastas, padrões `*` e `?`, `DIR /W /P /S`.
- **Arquivos de lote** (`.BAT`) com argumentos no estilo `%1`, `GOTO`, `IF`, `CALL`, `SHIFT` e `AUTOEXEC.BAT` na partida.
- **Dois drives** (`A:` e `B:`), com aviso para trocar o disco quando só há um drive.
- **Utilitários de disco**: `FORMAT` (pede o nome do volume e copia as ferramentas do disco para o disco novo), `DISKCOPY`, `XCOPY`,
  `CHKDSK [/F]`, `SCANDISK` (com desfragmentação), `LABEL`, `FREE`, `MEM`, `EDIT` (editor de texto), `DATE` e `TIME`.
- **Disco rápido**: um RWTS novo que lê a trilha inteira de uma vez e decodifica depois.
- **Ir ao BASIC e voltar**: `EXIT` vai para o BASIC da ROM do TK2000; `CALL 976` ou `&` volta ao DOS.
- **Tabela de alocação** (versão o, só simulador): um arquivo pode ficar em pedaços e o `DISCO CHEIO` só aparece quando o disco está cheio de verdade. Na versão p a busca de setor livre começa na janela da tabela onde terminou a última gravação (gravação mais rápida, só simulador). Na versão q, `EDIT B:ARQUIVO` abre e grava o arquivo no drive B: (só simulador).
- **Comandos de disco no BASIC** (versão m, TK de 64K, só simulador): com o `BASICDOS.SYS` no disco, o `EXIT` carrega um DOS residente em `$7800-$9FFF` e o BASIC ganha `CATALOG`, `SAVE`, `LOAD`, `RUN`, `BSAVE`, `BLOAD`, `BRUN`, `DELETE`, `RENAME`, arquivos sequenciais (`OPEN`, `WRITE`, `READ`, `APPEND`, `CLOSE`) e `FORMAT` por `PRINT CHR$(4)"..."`. A versão n acrescenta `LOCK`/`UNLOCK`, `VERIFY`, `EXEC` e arquivos de acesso direto (`OPEN nome,L tam`, `READ`/`WRITE nome,R n`); o HIMEM passa a ser `$7800`.

## Formato do disco

O TK-DOS 4 usa um sistema de arquivos próprio, chamado **TK4FS**, no formato padrão do Disk II (35 trilhas × 16 setores × 256 bytes =
143.360 bytes, codificação GCR 6-e-2). Não é DOS 3.3 e não é FAT.

| Área | Onde fica | Conteúdo |
|---|---|---|
| Partida | trilha 0 | carregador de partida e núcleo do DOS (estágio 2) |
| Cabeçalho do volume | trilha 17, setor 0 | assinatura `TK4` e nome do volume (até 11 letras); o byte 0 vale `$D4` no disco com tabela de alocação (versão o) e `$54` no disco antigo, que é convertido na primeira gravação |
| Mapa antigo de espaço livre | trilha 17, setor 1 | um bit por setor (560 setores); mantido nos discos antigos |
| Pasta raiz | trilha 17, setores 2–9 | 64 entradas de 32 bytes; cada pasta tem a sua lista de 8 setores |
| Diário do DEFRAG | trilha 17, setores 10–11 | deixa o SCANDISK terminar ou desfazer um DEFRAG cortado por falta de energia |
| Tabela de alocação | trilha 17, setores 12–15 | 12 bits por setor: 0 livre, `$FFE` sistema, `$FFF` fim do arquivo, outro = próximo setor |
| Dados | todos os outros setores | arquivos gravados como cadeias de setores de 256 bytes, em quantos pedaços precisar |

## COBOL-80 para TK-DOS 4

A pasta `cobol80/` tem um compilador COBOL-80 nativo que roda no TK2000 com o TK-DOS 4 (versão **2.5**, 21/12/2026,
montado com o TK-DOS 4 versão p; precisa de TK2000 com 64K). Ele compila fontes `.CBL` no próprio TK e gera programas `.COM`,
com arquivos sequenciais, relativos e indexados, tabelas, `INSPECT`/`STRING`/`UNSTRING`, `EVALUATE`, subprogramas com `CALL`, `SORT`/`MERGE`, `DECLARATIVES`, funções e
controle de tela. Desde a V2.5: chaves alternativas (`ALTERNATE RECORD KEY`, até 2, com `DUPLICATES`), programas aninhados no mesmo fonte (`IS INITIAL`, `END PROGRAM`), `LINE`/`COLUMN` vindos de campos e `VALUE ZEROS/SPACES` em grupo. Aceita fonte em formato fixo e em formato livre trazido da internet.
O compilador chama o DOS em endereços fixos, por isso use o compilador e o DOS da mesma entrega.

- Edição em português: programas e guia em `cobol80/bin/` (`COBOL80_TKDOS4_guia.pdf`), notas em `cobol80/LEIAME.txt`, `cobol80/LEIA-ME_V22.txt`, `cobol80/LEIA-ME_V23.txt`, `cobol80/LEIA-ME_V24.txt`, `cobol80/LEIA-ME_V25.txt` e `cobol80/discos/LEIA-ME_15DISCOS.txt` (15 discos: exemplos, curso de COBOL em 8 lições, banco simples, disco de trabalho, ferramentas do DOS e o exemplo da V2.4; os discos ainda são os da V2.4, os programas da V2.5 estão em `cobol80/bin/`; 40.960 bytes livres ou mais em todos os discos; desde a V2.3 o XCOPY fica só no disco 14). Os 15 discos prontos (.dsk) estão em `cobol80/discos/`; os discos do TK-DOS 4 puro (português e inglês) estão em `discos/`. Testado no simulador.
- Edição em inglês: mensagens do compilador e da execução em inglês em `cobol80/bin/EN/`, guia `cobol80/bin/COBOL80_TKDOS4_guide_EN.pdf`, notas em `cobol80/README_EN.txt`, `cobol80/README_V22_EN.txt` e `cobol80/README_14DISKS_EN.txt`. Monta-se com `LANG_CB=EN` (tabela `cobol80/cobol/lang_en_cb.py`, saída em `cobol80/cobol/en/`). Programa compilado por uma edição precisa do `COBRT.LIB` da mesma edição. Os programas de exemplo mostram os textos em português nas duas edições.
- Fontes em `cobol80/cobol/`, geradores dos guias em `cobol80/ferramentas/` (`guia_pdf.py`, `guia_pdf_en.py`).

Testado só no simulador; o teste no TK2000 real está em andamento.

## TK4DISCO: imagens de disco TK4FS no Windows

O PC não lê um disquete do TK-DOS 4 (o Disk II grava em GCR, a controladora de disquete do PC lê MFM), mas a imagem `.dsk`
abre no Windows com o **TK4DISCO** (`tk4disco/`). É um `.exe` único, com janela: lista o disco e as pastas, copia arquivos
para o PC, põe arquivos do PC no disco (por exemplo um fonte `.CBL` baixado da internet), apaga arquivos e cria pastas.
Arquivos de texto (`.CBL`, `.TXT`, `.BAT`, ...) são convertidos entre o fim de linha do PC e o formato do TK2000; letras
minúsculas viram maiúsculas porque a ROM do TK2000 não tem minúsculas. Antes da primeira mudança ele grava uma cópia de
segurança datada do `.dsk`. O `tk4cli` é o mesmo motor na linha de comando.
A edição em inglês (`TK4DISCO_EN.exe`, `tk4cli_en.exe`, montada a partir da tabela `tk4disco/lang_en.py`) fica em
`tk4disco/bin/`; notas em `tk4disco/LEIA-ME.txt` (português) e `tk4disco/README_EN.txt` (inglês).
Testado só no Wine no Linux, ainda não num PC com Windows.

## Organização do repositório

| Caminho | Conteúdo |
|---|---|
| `stage2.asm` | núcleo do DOS: RWTS, sistema de arquivos, carregador de programas |
| `sys_shell.asm` | linha de comando (`TKDOS4.SYS`) |
| `*.asm`, `*.inc` | utilitários (`FORMAT`, `CHKDSK`, `SCANDISK`, `XCOPY`, `DISKCOPY`, `EDIT`, ...) e rotinas comuns |
| `asm6502.py` | o montador 6502 usado na montagem |
| `build.py`, `extras.py` | montam a imagem `.dsk` de partida |
| `m/` | modelo do Disk II e executor usados nos testes no simulador |
| `testes/` | roteiros de regressão e de teste de ponta a ponta |
| `lang_en.py` | textos de tela em inglês usados na montagem em inglês |
| `guia/` | guias de uso em inglês (`TKDOS4_User_Guide.pdf`, `gen_en.py`) e em português (`TKDOS4_Guia_de_uso.pdf`, `gen.py`) |
| `cobol80/` | compilador COBOL-80 para TK-DOS 4 (fontes, programas, guias) |
| `tk4disco/` | TK4DISCO (programa Windows para imagens `.dsk` TK4FS) e `tk4cli`, em C; o `build.sh` monta com `zig cc` |
| `CHANGELOG.txt` | notas de cada versão (inglês) |
| `LEIA-ME.txt` | notas de cada versão (português) |
| `README.md`, `README.pt-BR.md` | esta página em inglês e em português |

## Como montar

Requisito: Python 3.

O setor de partida é baseado no primeiro setor de um disco DOS 3.3 do TK2000, que não vem neste repositório.
Ponha uma imagem de disco DOS 3.3 do TK2000 chamada `tk33.dsk` na raiz do repositório e rode, na raiz:

```sh
BOOT=1 SYS=sys_shell.asm OUT=TKDOS4.dsk python3 build.py
```

Acrescente `DEFTEST=extras_t11.py` para montar o disco de teste com vários arquivos de exemplo.

### Edição em inglês

Os mesmos fontes montam um disco em inglês: cada mensagem de tela é traduzida na montagem a partir da tabela em
`lang_en.py`, por isso as duas edições rodam o mesmo código.

```sh
LANG_TK=EN BOOT=1 SYS=sys_shell.asm OUT=TKDOS4_EN.dsk python3 build.py
```

No disco em inglês, sim é `Y`, o milhar usa vírgula, pastas aparecem como `<DIR>` e os arquivos de exemplo são
`README.TXT`, `BATCH.BAT`, `TEST.BAT`, `DATA.BIN` e `LONG.COM`. Sem `LANG_TK=EN` a montagem gera o disco em
português, igual byte a byte ao que era montado antes da tabela em inglês existir.

## Testes

Os roteiros de teste rodam a imagem de disco de verdade num simulador 6502 (py65) com um modelo da controladora do Disk II.
Eles precisam da ROM do TK2000 (`rom/tk2000.rom`) e da PROM de partida do Disk II de 16 setores (`rom/diskii_p5.bin`), que
não vêm no repositório. Alguns roteiros em `testes/` ainda usam as pastas de trabalho do autor e podem precisar de ajuste nos caminhos.

## Situação

Versão atual: **o** (16/12/2026), em português e inglês. Todas as funções foram testadas de ponta a ponta só no simulador.
No TK2000 real, só o `FORMAT B:` no drive mecânico (versão k) e a formatação com um único drive SDisk foram relatados funcionando; o resto ainda está em teste.

## Autor

Marlos Roberto Vasconcelos — Curitiba, Brasil.
