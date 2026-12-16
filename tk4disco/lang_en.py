# -*- coding: utf-8 -*-
# Edicao em ingles do TK4DISCO e do tk4cli.
# Le tk4win.c, tk4fs.c e tk4cli.c, troca os textos da tela pela tabela abaixo e grava
# build_en/tk4win.c, build_en/tk4fs.c e build_en/tk4cli.c. Os fontes em portugues nao mudam.
# Para se algum texto da tabela nao foi achado (para nao sair um .exe meio traduzido).
# Uso: python3 -I lang_en.py   (o build.sh chama)
import os, sys

T = {
'tk4win.c': [
 ('L"TK4DISCO - discos TK4FS do TK-DOS 4"', 'L"TK4DISCO - TK-DOS 4 TK4FS disks"'),
 ('L"Não é um disco TK4FS (do TK-DOS 4): o tamanho ou a assinatura TK4 estão errados."', 'L"Not a TK4FS (TK-DOS 4) disk: the size or the TK4 signature is wrong."'),
 ('L"Disco cheio: não há setores livres que bastem para o arquivo."', 'L"Disk full: there are not enough free sectors for the file."'),
 ('L"O DEFRAG foi interrompido neste disco: rode o DEFRAG no TK antes de gravar nele."', 'L"DEFRAG was interrupted on this disk: run DEFRAG on the TK before writing to it."'),
 ('L"Diretório cheio (64 entradas)."', 'L"Directory full (64 entries)."'),
 ('L"Nome inválido (até 20 letras, sem espaço, sem \\\\ / : * ?)."', 'L"Invalid name (up to 20 characters, no spaces, no \\\\ / : * ?)."'),
 ('L"Já existe um arquivo com esse nome."', 'L"A file with this name already exists."'),
 ('L"Não encontrado."', 'L"Not found."'),
 ('L"A pasta não está vazia."', 'L"The folder is not empty."'),
 ('L"Arquivo grande demais (o TK-DOS 4 aceita até 65280 bytes)."', 'L"File too large (TK-DOS 4 accepts up to 65280 bytes)."'),
 ('L"Erro ao ler ou gravar o arquivo no PC."', 'L"Error reading or writing the file on the PC."'),
 ('L"O TK-DOS 4 só tem um nível de pastas: crie a pasta na raiz."', 'L"TK-DOS 4 has only one level of folders: create the folder in the root."'),
 ('return L"Erro.";', 'return L"Error.";'),
 ("out[j++] = L'.';", "out[j++] = L',';"),
 ('L"Não consegui fazer a cópia de segurança do disco. Nada foi gravado."', 'L"Could not make the backup copy of the disk. Nothing was written."'),
 ('L"Não consegui gravar o arquivo .dsk (está aberto em outro programa ou só de leitura?)."', 'L"Could not write the .dsk file (is it open in another program or read-only?)."'),
 ('L"Dados / texto"', 'L"Data / text"'),
 ('L"Programa (.COM)"', 'L"Program (.COM)"'),
 ('L"Lote (.BAT)"', 'L"Batch (.BAT)"'),
 ('return L"Pasta";', 'return L"Folder";'),
 ('L"Nenhum disco aberto. Use \\"Abrir disco\\" ou arraste um .dsk para cá."', 'L"No disk open. Use \\"Open disk\\" or drag a .dsk here."'),
 ('L"Voltar para a raiz"', 'L"Back to the root"'),
 ('L"%d (%d setores)"', 'L"%d (%d sectors)"'),
 ('L"  Formato: TK4FS     Volume: %ls     Arquivos aqui: %d     Livre: %ls bytes (%d setores)"', 'L"  Format: TK4FS     Volume: %ls     Files here: %d     Free: %ls bytes (%d sectors)"'),
 ('L"Não consegui abrir o arquivo."', 'L"Could not open the file."'),
 ('L"Discos do TK (*.dsk)\\0*.dsk;*.do\\0Todos os arquivos\\0*.*\\0"', 'L"TK disks (*.dsk)\\0*.dsk;*.do\\0All files\\0*.*\\0"'),
 ('L"%ls\\n\\né uma pasta do PC. Ponha os arquivos de dentro dela."', 'L"%ls\\n\\nis a PC folder. Put the files inside it instead."'),
 ('L"%ls\\n\\nNome inválido para o TK-DOS 4 (extensão com mais de 6 letras?)."', 'L"%ls\\n\\nInvalid name for TK-DOS 4 (extension longer than 6 characters?)."'),
 ('L"Não consegui ler\\n%ls"', 'L"Could not read\\n%ls"'),
 ('L"Já existe uma pasta chamada %ls aqui."', 'L"There is already a folder named %ls here."'),
 ('L"%ls já existe no disco.\\n\\nSubstituir?%ls"', 'L"%ls already exists on the disk.\\n\\nReplace it?%ls"'),
 ('L"\\n\\n(Cancelar = substituir este e todos os próximos)"', 'L"\\n\\n(Cancel = replace this one and all the next ones)"'),
 ('L"%ls não foi posto:\\n\\n%ls"', 'L"%ls was not added:\\n\\n%ls"'),
 ('L"Todos os arquivos\\0*.*\\0Programas COBOL (*.cbl;*.cob)\\0*.cbl;*.cob\\0"', 'L"All files\\0*.*\\0COBOL programs (*.cbl;*.cob)\\0*.cbl;*.cob\\0"'),
 ('L"Escolha os arquivos para pôr no disco do TK"', 'L"Choose the files to put on the TK disk"'),
 ('L"Escolha a pasta do PC onde os arquivos vão ser gravados"', 'L"Choose the PC folder where the files will be saved"'),
 ('L"Selecione na lista os arquivos que vão para o PC."', 'L"Select in the list the files that go to the PC."'),
 ('L"%ls já existe no PC.\\n\\nSubstituir?"', 'L"%ls already exists on the PC.\\n\\nReplace it?"'),
 ('L"Não consegui gravar\\n%ls"', 'L"Could not write\\n%ls"'),
 ('L"%d arquivo(s) gravado(s) em\\n%ls"', 'L"%d file(s) saved in\\n%ls"'),
 ('L"Selecione na lista o que vai ser apagado."', 'L"Select in the list what will be deleted."'),
 ('L"Apagar do disco do TK?\\n\\n"', 'L"Delete from the TK disk?\\n\\n"'),
 ('L"\\n(Uma cópia de segurança do .dsk inteiro é feita antes da primeira mudança.)"', 'L"\\n(A backup copy of the whole .dsk is made before the first change.)"'),
 ('L"Nome da pasta (até 20 letras, sem espaço):"', 'L"Folder name (up to 20 characters, no spaces):"'),
 ('L"Criar"', 'L"Create"'),
 ('L"Cancelar"', 'L"Cancel"'),
 ('L"Abrir disco", L"Pôr arquivos", L"Tirar para o PC", L"Apagar", L"Nova pasta"', 'L"Open disk", L"Add files", L"Copy to PC", L"Delete", L"New folder"'),
 ('L"Nova pasta"', 'L"New folder"'),
 ('L"Nome", L"Tipo", L"Tamanho (bytes)", L"Setor inicial"', 'L"Name", L"Type", L"Size (bytes)", L"First sector"'),
 ('L"Converter textos (.CBL .TXT .BAT...) entre PC e TK"', 'L"Convert text files (.CBL .TXT .BAT...) between PC and TK"'),
 ('L"Abra primeiro o disco do TK (arraste o .dsk para cá ou use \\"Abrir disco\\")."', 'L"Open the TK disk first (drag the .dsk here or use \\"Open disk\\")."'),
],
'tk4fs.c': [
 ('"Nao e um disco TK4FS (do TK-DOS 4): tamanho ou assinatura TK4 errados."', '"Not a TK4FS (TK-DOS 4) disk: wrong size or TK4 signature."'),
 ('"Disco cheio: nao ha setores livres que bastem para o arquivo."', '"Disk full: not enough free sectors for the file."'),
 ('"O DEFRAG foi interrompido neste disco: rode o DEFRAG no TK antes de gravar nele."', '"DEFRAG was interrupted on this disk: run DEFRAG on the TK before writing to it."'),
 ('"Diretorio cheio (64 entradas)."', '"Directory full (64 entries)."'),
 ('"Nome invalido (ate 20 letras, sem espaco, sem \\\\ / : * ?)."', '"Invalid name (up to 20 characters, no spaces, no \\\\ / : * ?)."'),
 ('"Ja existe um arquivo com esse nome."', '"A file with this name already exists."'),
 ('"Nao encontrado."', '"Not found."'),
 ('"A pasta nao esta vazia."', '"The folder is not empty."'),
 ('"Arquivo grande demais (o TK-DOS 4 aceita ate 65280 bytes)."', '"File too large (TK-DOS 4 accepts up to 65280 bytes)."'),
 ('"Erro ao ler ou gravar o arquivo no PC."', '"Error reading or writing the file on the PC."'),
 ('"O TK-DOS 4 so tem um nivel de pastas: crie a pasta na raiz."', '"TK-DOS 4 has only one level of folders: create the folder in the root."'),
 ('return "Erro";', 'return "Error";'),
],
'tk4cli.c': [
 ('"ERRO: %s\\n"', '"ERROR: %s\\n"'),
 ('"uso: tk4cli DISCO.dsk dir|put|get|del|md ...\\n"', '"usage: tk4cli DISK.dsk dir|put|get|del|md ...\\n"'),
 ('"<PASTA>"', '"<DIR>  "'),
 ('bytes setor %3d x%3d carga $%04X', 'bytes sector %3d x%3d load $%04X'),
 ('"%d setores livres (%d bytes)\\n"', '"%d free sectors (%d bytes)\\n"'),
 ('"comando desconhecido\\n"', '"unknown command\\n"'),
],
}

here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, 'build_en'); os.makedirs(out, exist_ok=True)
falta = []
for fn, pares in T.items():
    s = open(os.path.join(here, fn), encoding='utf-8').read()
    for pt, en in pares:
        n = s.count(pt)
        if n == 0: falta.append((fn, pt))
        s = s.replace(pt, en)
    open(os.path.join(out, fn), 'w', encoding='utf-8').write(s)
for f in ('tk4fs.h',):
    open(os.path.join(out, f), 'w', encoding='utf-8').write(open(os.path.join(here, f), encoding='utf-8').read())
print('EN: textos nao achados:', falta)
if falta: sys.exit(1)
