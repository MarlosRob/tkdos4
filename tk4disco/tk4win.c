/* tk4win.c - TK4DISCO: programa com janela para o Windows que abre imagens .dsk do TK-DOS 4,
   lista, tira arquivos para o PC, poe arquivos do PC, apaga e cria pastas.
   Usa o nucleo tk4fs.c (o mesmo testado com tk4cli). Sem bibliotecas externas: so a API do Windows. */
#ifndef UNICODE
#define UNICODE
#endif
#ifndef _UNICODE
#define _UNICODE
#endif
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <commctrl.h>
#include <commdlg.h>
#include <shellapi.h>
#include <shlobj.h>
#include <stdio.h>
#include <string.h>
#include <wchar.h>
#include "tk4fs.h"

#define APPNAME L"TK4DISCO - discos TK4FS do TK-DOS 4"
enum { ID_ABRIR=101, ID_POR, ID_TIRAR, ID_APAGAR, ID_PASTA, ID_CONV, ID_LISTA, ID_STATUS, ID_CAMINHO };

static HWND hMain, hList, hStatus, hCaminho, hConv, hBtn[5];
static HFONT hFont;
static TK4 D;
static int aberto = 0, fezBackup = 0;
static wchar_t dskPath[MAX_PATH];
static TK4Ent ents[TK4_ENTS]; static int nents = 0;
static unsigned char bufA[1 << 20], bufB[1 << 21];

/* ---------- utilidades ---------- */
/* mensagens de erro com acento (as do nucleo tk4fs.c sao ASCII, para o tk4cli) */
static const wchar_t *errw(int e) {
    switch (e) {
    case TK4_ERR_FMT: return L"Não é um disco TK4FS (do TK-DOS 4): o tamanho ou a assinatura TK4 estão errados.";
    case TK4_ERR_FULL: return L"Disco cheio: não há setores livres que bastem para o arquivo.";
    case TK4_ERR_JOURNAL: return L"O DEFRAG foi interrompido neste disco: rode o DEFRAG no TK antes de gravar nele.";
    case TK4_ERR_DIRFULL: return L"Diretório cheio (64 entradas).";
    case TK4_ERR_NAME: return L"Nome inválido (até 20 letras, sem espaço, sem \\ / : * ?).";
    case TK4_ERR_EXISTS: return L"Já existe um arquivo com esse nome.";
    case TK4_ERR_NOTFOUND: return L"Não encontrado.";
    case TK4_ERR_NOTEMPTY: return L"A pasta não está vazia.";
    case TK4_ERR_BIG: return L"Arquivo grande demais (o TK-DOS 4 aceita até 65280 bytes).";
    case TK4_ERR_IO: return L"Erro ao ler ou gravar o arquivo no PC.";
    case TK4_ERR_NESTED: return L"O TK-DOS 4 só tem um nível de pastas: crie a pasta na raiz.";
    }
    return L"Erro.";
}
static void erroc(int e) { MessageBoxW(hMain, errw(e), APPNAME, MB_OK | MB_ICONWARNING); }
static void a2w(const char *a, wchar_t *w, int n) { MultiByteToWideChar(CP_ACP, 0, a, -1, w, n); }

static void milhar(long v, wchar_t *out) {          /* 39168 -> 39.168 */
    wchar_t t[32]; int n, i, j = 0; swprintf(t, 32, L"%ld", v); n = (int)wcslen(t);
    for (i = 0; i < n; i++) { out[j++] = t[i]; if ((n - i - 1) % 3 == 0 && i < n - 1) out[j++] = L'.'; }
    out[j] = 0;
}

/* nome do PC (unicode) -> nome do TK: sem acento, espaco vira _, ate 20 letras (corta a base, mantem a extensao) */
static int nomeParaTK(const wchar_t *path, char out[TK4_NAMELEN + 1]) {
    static const char *acc = "AAAAAAACEEEEIIIIDNOOOOOxOUUUUYTsaaaaaaaceeeeiiiidnooooo/ouuuuyty";
    const wchar_t *p = path, *q; char t[MAX_PATH]; int n = 0; char *dot; size_t lb, le;
    for (q = path; *q; q++) if (*q == L'\\' || *q == L'/' || *q == L':') p = q + 1;
    for (; *p && n < MAX_PATH - 1; p++) {
        wchar_t c = *p; char a;
        if (c >= 0xC0 && c <= 0xFF) a = acc[c - 0xC0];
        else if (c == L' ') a = '_';
        else if (c < 33 || c > 126 || c == L'*' || c == L'?' || c == L'"' || c == L'<' || c == L'>' || c == L'|') a = '_';
        else a = (char)c;
        t[n++] = a;
    }
    t[n] = 0;
    dot = strrchr(t, '.');
    le = dot ? strlen(dot) : 0; lb = strlen(t) - le;
    if (le > 7) return TK4_ERR_NAME;
    if (lb + le > TK4_NAMELEN) {                 /* corta a base para caber */
        char r[TK4_NAMELEN + 1]; size_t keep = TK4_NAMELEN - le;
        memcpy(r, t, keep); r[keep] = 0; if (dot) strcat(r, dot); strcpy(t, r);
    }
    return tk4_normname(t, out);
}

/* ---------- arquivo .dsk ---------- */
static int lerArquivo(const wchar_t *p, unsigned char *b, long cap, long *n) {
    FILE *f = _wfopen(p, L"rb"); if (!f) return 0;
    *n = (long)fread(b, 1, (size_t)cap, f);
    if (*n == cap && fgetc(f) != EOF) { fclose(f); *n = -1; return 1; }
    fclose(f); return 1;
}
static int gravarArquivo(const wchar_t *p, const unsigned char *b, long n) {
    FILE *f = _wfopen(p, L"wb"); size_t w; if (!f) return 0;
    w = fwrite(b, 1, (size_t)n, f); if (fclose(f) != 0) return 0; return w == (size_t)n;
}

/* antes da primeira gravacao em cada disco aberto: copia de seguranca com data e hora */
static int backup(void) {
    SYSTEMTIME st; wchar_t bk[MAX_PATH + 40];
    if (fezBackup) return 1;
    GetLocalTime(&st);
    swprintf(bk, MAX_PATH + 40, L"%ls.%04d%02d%02d-%02d%02d%02d.bak", dskPath,
             st.wYear, st.wMonth, st.wDay, st.wHour, st.wMinute, st.wSecond);
    if (!CopyFileW(dskPath, bk, TRUE)) {
        MessageBoxW(hMain, L"Não consegui fazer a cópia de segurança do disco. Nada foi gravado.", APPNAME, MB_OK | MB_ICONERROR);
        return 0;
    }
    fezBackup = 1; return 1;
}

/* grava a imagem inteira num arquivo temporario e so depois troca o .dsk */
static int salvar(void) {
    wchar_t tmp[MAX_PATH + 8];
    swprintf(tmp, MAX_PATH + 8, L"%ls.tmp", dskPath);
    if (!gravarArquivo(tmp, D.img, TK4_IMG) || !MoveFileExW(tmp, dskPath, MOVEFILE_REPLACE_EXISTING)) {
        DeleteFileW(tmp);
        MessageBoxW(hMain, L"Não consegui gravar o arquivo .dsk (está aberto em outro programa ou só de leitura?).", APPNAME, MB_OK | MB_ICONERROR);
        return 0;
    }
    return 1;
}

static const wchar_t *nomeTipo(int t) {
    switch (t) { case 1: return L"Dados / texto"; case 2: return L"Programa (.COM)"; case 3: return L"Lote (.BAT)"; case 4: return L"Pasta"; }
    return L"?";
}

static void atualizar(void) {
    LVITEMW it; wchar_t w[64], m[32]; int i, row = 0; char cur[TK4_NAMELEN + 1], vol[12];
    ListView_DeleteAllItems(hList);
    if (!aberto) { SetWindowTextW(hCaminho, L"Nenhum disco aberto. Use \"Abrir disco\" ou arraste um .dsk para cá."); SendMessageW(hStatus, SB_SETTEXTW, 0, (LPARAM)L""); return; }
    nents = tk4_list(&D, ents);
    memset(&it, 0, sizeof it); it.mask = LVIF_TEXT | LVIF_PARAM;
    if (D.cur >= 0) {
        it.iItem = row++; it.pszText = L".."; it.lParam = -1; ListView_InsertItem(hList, &it);
        ListView_SetItemText(hList, it.iItem, 1, L"Voltar para a raiz");
    }
    for (i = 0; i < nents; i++) {
        a2w(ents[i].name, w, 64);
        it.iItem = row++; it.pszText = w; it.lParam = i; ListView_InsertItem(hList, &it);
        ListView_SetItemText(hList, it.iItem, 1, (wchar_t *)nomeTipo(ents[i].type));
        if (ents[i].type != 4) { milhar(ents[i].size, m); ListView_SetItemText(hList, it.iItem, 2, m); }
        swprintf(w, 64, L"%d (%d setores)", ents[i].start, ents[i].nsec); ListView_SetItemText(hList, it.iItem, 3, w);
    }
    tk4_curname(&D, cur); tk4_volname(&D, vol);
    {
        wchar_t c[MAX_PATH + 64], wc[32], wv[16], st[192];
        a2w(cur, wc, 32); a2w(vol, wv, 16);
        swprintf(c, MAX_PATH + 64, L"%ls   >   \\%ls", dskPath, wc); SetWindowTextW(hCaminho, c);
        milhar((long)tk4_free_sectors(&D) * 256, m);
        swprintf(st, 192, L"  Formato: TK4FS     Volume: %ls     Arquivos aqui: %d     Livre: %ls bytes (%d setores)", wv, nents, m, tk4_free_sectors(&D));
        SendMessageW(hStatus, SB_SETTEXTW, 0, (LPARAM)st);
    }
}

static void abrirDisco(const wchar_t *p) {
    long n; int r;
    if (!lerArquivo(p, bufA, sizeof bufA, &n)) { MessageBoxW(hMain, L"Não consegui abrir o arquivo.", APPNAME, MB_OK | MB_ICONERROR); return; }
    if ((r = tk4_open_mem(&D, bufA, n < 0 ? (size_t)sizeof bufA + 1 : (size_t)n))) { erroc(r); return; }
    wcsncpy(dskPath, p, MAX_PATH - 1); dskPath[MAX_PATH - 1] = 0;
    aberto = 1; fezBackup = 0; D.cur = -1;
    atualizar();
}

static void dlgAbrir(void) {
    OPENFILENAMEW o; wchar_t f[MAX_PATH] = L"";
    memset(&o, 0, sizeof o); o.lStructSize = sizeof o; o.hwndOwner = hMain;
    o.lpstrFilter = L"Discos do TK (*.dsk)\0*.dsk;*.do\0Todos os arquivos\0*.*\0";
    o.lpstrFile = f; o.nMaxFile = MAX_PATH; o.Flags = OFN_FILEMUSTEXIST | OFN_PATHMUSTEXIST;
    if (GetOpenFileNameW(&o)) abrirDisco(f);
}

/* ---------- por arquivos ---------- */
static int sempreSubst = 0;   /* "Sim para todos" dentro de uma mesma operacao */
static int porUm(const wchar_t *path, int multiplos) {
    char nm[TK4_NAMELEN + 1]; long n; int r, ty; unsigned ld; wchar_t wn[32], msg[600];
    if (GetFileAttributesW(path) & FILE_ATTRIBUTE_DIRECTORY) {
        swprintf(msg, 600, L"%ls\n\né uma pasta do PC. Ponha os arquivos de dentro dela.", path);
        MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONINFORMATION); return 1;
    }
    if ((r = nomeParaTK(path, nm))) { swprintf(msg, 600, L"%ls\n\nNome inválido para o TK-DOS 4 (extensão com mais de 6 letras?).", path); MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONWARNING); return 1; }
    if (!lerArquivo(path, bufA, sizeof bufA, &n)) { swprintf(msg, 600, L"Não consegui ler\n%ls", path); MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONWARNING); return 1; }
    if (n < 0) { erroc(TK4_ERR_BIG); return 1; }
    tk4_type_for(nm, &ty, &ld);
    if (ty != 2 && SendMessageW(hConv, BM_GETCHECK, 0, 0) == BST_CHECKED && tk4_is_text_name(nm)) {
        long m = tk4_text_to_tk(bufA, n, bufB, sizeof bufB);
        if (m < 0 || m > TK4_MAXFILE) n = TK4_MAXFILE + 1; else { memcpy(bufA, bufB, (size_t)m); n = m; }
    }
    a2w(nm, wn, 32);
    {
        TK4Ent e;
        if (tk4_find(&D, nm, &e) == TK4_OK) {
            int a;
            if (e.type == 4) { swprintf(msg, 600, L"Já existe uma pasta chamada %ls aqui.", wn); MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONWARNING); return 1; }
            if (!sempreSubst) {
                swprintf(msg, 600, L"%ls já existe no disco.\n\nSubstituir?%ls", wn, multiplos ? L"\n\n(Cancelar = substituir este e todos os próximos)" : L"");
                a = MessageBoxW(hMain, msg, APPNAME, (multiplos ? MB_YESNOCANCEL : MB_YESNO) | MB_ICONQUESTION);
                if (a == IDNO) return 1;
                if (a == IDCANCEL) sempreSubst = 1;
            }
        }
    }
    if (!backup()) return 0;
    if ((r = tk4_put(&D, nm, bufA, n, ty, ld, 1))) {
        const wchar_t *w2 = errw(r);
        swprintf(msg, 600, L"%ls não foi posto:\n\n%ls", wn, w2); MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONWARNING); return 1;
    }
    return salvar();
}

static void porLista(wchar_t **paths, int k) {
    int i; sempreSubst = 0;
    if (!aberto) return;
    for (i = 0; i < k; i++) if (!porUm(paths[i], k > 1)) break;
    atualizar();
}

static void dlgPor(void) {
    static wchar_t f[32768]; OPENFILENAMEW o; wchar_t *paths[256], full[256][MAX_PATH]; int k = 0;
    if (!aberto) { dlgAbrir(); if (!aberto) return; }
    f[0] = 0; memset(&o, 0, sizeof o); o.lStructSize = sizeof o; o.hwndOwner = hMain;
    o.lpstrFilter = L"Todos os arquivos\0*.*\0Programas COBOL (*.cbl;*.cob)\0*.cbl;*.cob\0";
    o.lpstrFile = f; o.nMaxFile = 32768; o.lpstrTitle = L"Escolha os arquivos para pôr no disco do TK";
    o.Flags = OFN_FILEMUSTEXIST | OFN_ALLOWMULTISELECT | OFN_EXPLORER;
    if (!GetOpenFileNameW(&o)) return;
    if (f[wcslen(f) + 1] == 0) { paths[0] = f; k = 1; }          /* um arquivo so: caminho completo */
    else {
        wchar_t *dir = f, *p = f + wcslen(f) + 1;
        while (*p && k < 256) { swprintf(full[k], MAX_PATH, L"%ls\\%ls", dir, p); paths[k] = full[k]; k++; p += wcslen(p) + 1; }
    }
    porLista(paths, k);
}

/* ---------- tirar arquivos ---------- */
static int escolherPasta(wchar_t *out) {
    BROWSEINFOW b; LPITEMIDLIST pl; memset(&b, 0, sizeof b);
    b.hwndOwner = hMain; b.lpszTitle = L"Escolha a pasta do PC onde os arquivos vão ser gravados";
    b.ulFlags = BIF_RETURNONLYFSDIRS | BIF_NEWDIALOGSTYLE;
    pl = SHBrowseForFolderW(&b); if (!pl) return 0;
    SHGetPathFromIDListW(pl, out); CoTaskMemFree(pl); return 1;
}

static void tirar(void) {
    wchar_t pasta[MAX_PATH], dst[MAX_PATH + 32], wn[32], msg[600]; int i, sel = -1, feitos = 0, conv;
    if (!aberto) return;
    if (ListView_GetSelectedCount(hList) == 0) { MessageBoxW(hMain, L"Selecione na lista os arquivos que vão para o PC.", APPNAME, MB_OK | MB_ICONINFORMATION); return; }
    if (!escolherPasta(pasta)) return;
    conv = SendMessageW(hConv, BM_GETCHECK, 0, 0) == BST_CHECKED;
    while ((sel = ListView_GetNextItem(hList, sel, LVNI_SELECTED)) >= 0) {
        LVITEMW it; long n; memset(&it, 0, sizeof it); it.mask = LVIF_PARAM; it.iItem = sel; ListView_GetItem(hList, &it);
        i = (int)it.lParam; if (i < 0 || ents[i].type == 4) continue;
        a2w(ents[i].name, wn, 32);
        swprintf(dst, MAX_PATH + 32, L"%ls\\%ls", pasta, wn);
        if (GetFileAttributesW(dst) != INVALID_FILE_ATTRIBUTES) {
            swprintf(msg, 600, L"%ls já existe no PC.\n\nSubstituir?", dst);
            if (MessageBoxW(hMain, msg, APPNAME, MB_YESNO | MB_ICONQUESTION) != IDYES) continue;
        }
        n = tk4_get(&D, &ents[i], bufA);
        if (conv && ents[i].type != 2 && tk4_is_text_name(ents[i].name)) { n = tk4_text_from_tk(bufA, n, bufB); memcpy(bufA, bufB, (size_t)n); }
        if (!gravarArquivo(dst, bufA, n)) { swprintf(msg, 600, L"Não consegui gravar\n%ls", dst); MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONWARNING); continue; }
        feitos++;
    }
    swprintf(msg, 600, L"%d arquivo(s) gravado(s) em\n%ls", feitos, pasta);
    MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONINFORMATION);
}

/* ---------- apagar ---------- */
static void apagar(void) {
    int sel = -1, k = 0, r; char nomes[TK4_ENTS][TK4_NAMELEN + 1]; wchar_t msg[1600], wn[32];
    if (!aberto) return;
    while ((sel = ListView_GetNextItem(hList, sel, LVNI_SELECTED)) >= 0) {
        LVITEMW it; memset(&it, 0, sizeof it); it.mask = LVIF_PARAM; it.iItem = sel; ListView_GetItem(hList, &it);
        if (it.lParam >= 0) strcpy(nomes[k++], ents[it.lParam].name);
    }
    if (!k) { MessageBoxW(hMain, L"Selecione na lista o que vai ser apagado.", APPNAME, MB_OK | MB_ICONINFORMATION); return; }
    wcscpy(msg, L"Apagar do disco do TK?\n\n");
    for (r = 0; r < k && r < 20; r++) { a2w(nomes[r], wn, 32); wcscat(msg, wn); wcscat(msg, L"\n"); }
    if (k > 20) wcscat(msg, L"...\n");
    wcscat(msg, L"\n(Uma cópia de segurança do .dsk inteiro é feita antes da primeira mudança.)");
    if (MessageBoxW(hMain, msg, APPNAME, MB_YESNO | MB_ICONQUESTION | MB_DEFBUTTON2) != IDYES) return;
    if (!backup()) return;
    for (r = 0; r < k; r++) {
        int e = tk4_del(&D, nomes[r]);
        if (e) { const wchar_t *w2 = errw(e); a2w(nomes[r], wn, 32); swprintf(msg, 1600, L"%ls: %ls", wn, w2); MessageBoxW(hMain, msg, APPNAME, MB_OK | MB_ICONWARNING); }
    }
    salvar(); atualizar();
}

/* ---------- nova pasta: janelinha de pedir o nome ---------- */
static wchar_t nomeDigitado[64]; static int pedirOk;
static LRESULT CALLBACK PedirProc(HWND h, UINT m, WPARAM w, LPARAM l) {
    switch (m) {
    case WM_COMMAND:
        if (LOWORD(w) == IDOK) { GetWindowTextW(GetDlgItem(h, 10), nomeDigitado, 64); pedirOk = 1; DestroyWindow(h); return 0; }
        if (LOWORD(w) == IDCANCEL) { DestroyWindow(h); return 0; }
        break;
    case WM_CLOSE: DestroyWindow(h); return 0;
    }
    return DefWindowProcW(h, m, w, l);
}
static int pedirNome(void) {
    HWND h, e, b1, b2, t; MSG msg; RECT r; int x, y;
    pedirOk = 0; nomeDigitado[0] = 0;
    GetWindowRect(hMain, &r); x = (r.left + r.right) / 2 - 170; y = (r.top + r.bottom) / 2 - 70;
    h = CreateWindowExW(WS_EX_DLGMODALFRAME, L"TK4Pedir", L"Nova pasta", WS_POPUP | WS_CAPTION | WS_SYSMENU | WS_VISIBLE, x, y, 340, 140, hMain, NULL, GetModuleHandleW(NULL), NULL);
    t = CreateWindowW(L"STATIC", L"Nome da pasta (até 20 letras, sem espaço):", WS_CHILD | WS_VISIBLE, 12, 10, 310, 20, h, NULL, NULL, NULL);
    e = CreateWindowExW(WS_EX_CLIENTEDGE, L"EDIT", L"", WS_CHILD | WS_VISIBLE | WS_TABSTOP | ES_UPPERCASE | ES_AUTOHSCROLL, 12, 32, 310, 24, h, (HMENU)10, NULL, NULL);
    b1 = CreateWindowW(L"BUTTON", L"Criar", WS_CHILD | WS_VISIBLE | WS_TABSTOP | BS_DEFPUSHBUTTON, 146, 66, 84, 28, h, (HMENU)IDOK, NULL, NULL);
    b2 = CreateWindowW(L"BUTTON", L"Cancelar", WS_CHILD | WS_VISIBLE | WS_TABSTOP, 238, 66, 84, 28, h, (HMENU)IDCANCEL, NULL, NULL);
    SendMessageW(e, EM_LIMITTEXT, TK4_NAMELEN, 0);
    SendMessageW(t, WM_SETFONT, (WPARAM)hFont, TRUE); SendMessageW(e, WM_SETFONT, (WPARAM)hFont, TRUE);
    SendMessageW(b1, WM_SETFONT, (WPARAM)hFont, TRUE); SendMessageW(b2, WM_SETFONT, (WPARAM)hFont, TRUE);
    EnableWindow(hMain, FALSE); SetFocus(e);
    while (IsWindow(h) && GetMessageW(&msg, NULL, 0, 0) > 0) {
        if (msg.message == WM_KEYDOWN && msg.wParam == VK_RETURN) { SendMessageW(h, WM_COMMAND, IDOK, 0); continue; }
        if (msg.message == WM_KEYDOWN && msg.wParam == VK_ESCAPE) { SendMessageW(h, WM_COMMAND, IDCANCEL, 0); continue; }
        if (!IsDialogMessageW(h, &msg)) { TranslateMessage(&msg); DispatchMessageW(&msg); }
    }
    EnableWindow(hMain, TRUE); SetForegroundWindow(hMain);
    return pedirOk && nomeDigitado[0];
}
static void novaPasta(void) {
    char a[64]; int r;
    if (!aberto) return;
    if (D.cur >= 0) { erroc(TK4_ERR_NESTED); return; }
    if (!pedirNome()) return;
    WideCharToMultiByte(CP_ACP, 0, nomeDigitado, -1, a, 64, NULL, NULL);
    { char nm[TK4_NAMELEN + 1]; if ((r = tk4_normname(a, nm))) { erroc(r); return; } }
    if (!backup()) return;
    if ((r = tk4_mkdir(&D, a))) { erroc(r); return; }
    salvar(); atualizar();
}

/* ---------- janela principal ---------- */
static void entrar(int item) {
    LVITEMW it; memset(&it, 0, sizeof it); it.mask = LVIF_PARAM; it.iItem = item;
    if (!ListView_GetItem(hList, &it)) return;
    if (it.lParam < 0) { tk4_chdir(&D, NULL); atualizar(); return; }
    if (ents[it.lParam].type == 4) { tk4_chdir(&D, ents[it.lParam].name); atualizar(); }
}

static void layout(int w, int h) {
    int i, sb; RECT r;
    for (i = 0; i < 5; i++) MoveWindow(hBtn[i], 8 + i * 112, 8, 106, 30, TRUE);
    MoveWindow(hConv, 8 + 5 * 112 + 6, 8, w - (8 + 5 * 112 + 6) - 8, 30, TRUE);
    MoveWindow(hCaminho, 8, 44, w - 16, 20, TRUE);
    SendMessageW(hStatus, WM_SIZE, 0, 0); GetWindowRect(hStatus, &r); sb = r.bottom - r.top;
    MoveWindow(hList, 8, 68, w - 16, h - 68 - sb - 6, TRUE);
}

static LRESULT CALLBACK MainProc(HWND h, UINT m, WPARAM w, LPARAM l) {
    switch (m) {
    case WM_CREATE: {
        static const wchar_t *rot[5] = { L"Abrir disco", L"Pôr arquivos", L"Tirar para o PC", L"Apagar", L"Nova pasta" };
        LVCOLUMNW c; int i; static const wchar_t *col[4] = { L"Nome", L"Tipo", L"Tamanho (bytes)", L"Setor inicial" }; static const int cw[4] = { 210, 150, 120, 150 };
        for (i = 0; i < 5; i++) { hBtn[i] = CreateWindowW(L"BUTTON", rot[i], WS_CHILD | WS_VISIBLE | WS_TABSTOP, 0, 0, 10, 10, h, (HMENU)(INT_PTR)(ID_ABRIR + i), NULL, NULL); SendMessageW(hBtn[i], WM_SETFONT, (WPARAM)hFont, TRUE); }
        hConv = CreateWindowW(L"BUTTON", L"Converter textos (.CBL .TXT .BAT...) entre PC e TK", WS_CHILD | WS_VISIBLE | WS_TABSTOP | BS_AUTOCHECKBOX, 0, 0, 10, 10, h, (HMENU)ID_CONV, NULL, NULL);
        SendMessageW(hConv, WM_SETFONT, (WPARAM)hFont, TRUE); SendMessageW(hConv, BM_SETCHECK, BST_CHECKED, 0);
        hCaminho = CreateWindowW(L"STATIC", L"", WS_CHILD | WS_VISIBLE | SS_PATHELLIPSIS, 0, 0, 10, 10, h, (HMENU)ID_CAMINHO, NULL, NULL);
        SendMessageW(hCaminho, WM_SETFONT, (WPARAM)hFont, TRUE);
        hList = CreateWindowExW(WS_EX_CLIENTEDGE, WC_LISTVIEWW, L"", WS_CHILD | WS_VISIBLE | WS_TABSTOP | LVS_REPORT | LVS_SHOWSELALWAYS, 0, 0, 10, 10, h, (HMENU)ID_LISTA, NULL, NULL);
        ListView_SetExtendedListViewStyle(hList, LVS_EX_FULLROWSELECT | LVS_EX_GRIDLINES);
        SendMessageW(hList, WM_SETFONT, (WPARAM)hFont, TRUE);
        memset(&c, 0, sizeof c); c.mask = LVCF_TEXT | LVCF_WIDTH | LVCF_SUBITEM | LVCF_FMT;
        for (i = 0; i < 4; i++) { c.pszText = (wchar_t *)col[i]; c.cx = cw[i]; c.iSubItem = i; c.fmt = i == 2 ? LVCFMT_RIGHT : LVCFMT_LEFT; ListView_InsertColumn(hList, i, &c); }
        hStatus = CreateWindowW(STATUSCLASSNAMEW, L"", WS_CHILD | WS_VISIBLE | SBARS_SIZEGRIP, 0, 0, 0, 0, h, (HMENU)ID_STATUS, NULL, NULL);
        SendMessageW(hStatus, WM_SETFONT, (WPARAM)hFont, TRUE);
        DragAcceptFiles(h, TRUE);
        return 0; }
    case WM_SIZE: layout(LOWORD(l), HIWORD(l)); return 0;
    case WM_GETMINMAXINFO: ((MINMAXINFO *)l)->ptMinTrackSize.x = 720; ((MINMAXINFO *)l)->ptMinTrackSize.y = 300; return 0;
    case WM_COMMAND:
        switch (LOWORD(w)) {
        case ID_ABRIR: dlgAbrir(); break;
        case ID_POR: dlgPor(); break;
        case ID_TIRAR: tirar(); break;
        case ID_APAGAR: apagar(); break;
        case ID_PASTA: novaPasta(); break;
        }
        return 0;
    case WM_NOTIFY: {
        NMHDR *n = (NMHDR *)l;
        if (n->idFrom == ID_LISTA && n->code == NM_DBLCLK) { NMITEMACTIVATE *a = (NMITEMACTIVATE *)l; if (a->iItem >= 0) entrar(a->iItem); }
        if (n->idFrom == ID_LISTA && n->code == LVN_KEYDOWN) {
            NMLVKEYDOWN *k = (NMLVKEYDOWN *)l;
            if (k->wVKey == VK_DELETE) apagar();
            else if (k->wVKey == VK_BACK && aberto && D.cur >= 0) { tk4_chdir(&D, NULL); atualizar(); }
            else if (k->wVKey == VK_RETURN) { int s = ListView_GetNextItem(hList, -1, LVNI_FOCUSED); if (s >= 0) entrar(s); }
        }
        return 0; }
    case WM_DROPFILES: {
        HDROP d = (HDROP)w; UINT k = DragQueryFileW(d, 0xFFFFFFFF, NULL, 0), i; static wchar_t full[256][MAX_PATH]; wchar_t *paths[256]; int np = 0;
        for (i = 0; i < k && i < 256; i++) { DragQueryFileW(d, i, full[i], MAX_PATH); paths[np++] = full[i]; }
        DragFinish(d);
        /* um .dsk sozinho abre o disco; o resto vai para dentro do disco aberto */
        if (np == 1) { const wchar_t *e = wcsrchr(paths[0], L'.'); if (e && (!_wcsicmp(e, L".dsk") || !_wcsicmp(e, L".do"))) { abrirDisco(paths[0]); return 0; } }
        if (!aberto) { MessageBoxW(h, L"Abra primeiro o disco do TK (arraste o .dsk para cá ou use \"Abrir disco\").", APPNAME, MB_OK | MB_ICONINFORMATION); return 0; }
        porLista(paths, np);
        return 0; }
    case WM_DESTROY: PostQuitMessage(0); return 0;
    }
    return DefWindowProcW(h, m, w, l);
}

int WINAPI wWinMain(HINSTANCE hi, HINSTANCE hp, PWSTR cmd, int show) {
    WNDCLASSW wc; MSG msg; INITCOMMONCONTROLSEX ic; NONCLIENTMETRICSW nm; int argc; wchar_t **argv;
    (void)hp; (void)cmd;
    ic.dwSize = sizeof ic; ic.dwICC = ICC_LISTVIEW_CLASSES | ICC_BAR_CLASSES; InitCommonControlsEx(&ic);
    CoInitializeEx(NULL, COINIT_APARTMENTTHREADED);
    nm.cbSize = sizeof nm;
    if (SystemParametersInfoW(SPI_GETNONCLIENTMETRICS, sizeof nm, &nm, 0)) hFont = CreateFontIndirectW(&nm.lfMessageFont);
    else hFont = (HFONT)GetStockObject(DEFAULT_GUI_FONT);
    memset(&wc, 0, sizeof wc);
    wc.lpfnWndProc = MainProc; wc.hInstance = hi; wc.lpszClassName = L"TK4Disco";
    wc.hCursor = LoadCursorW(NULL, IDC_ARROW); wc.hbrBackground = (HBRUSH)(COLOR_BTNFACE + 1);
    wc.hIcon = LoadIconW(NULL, IDI_APPLICATION);
    RegisterClassW(&wc);
    wc.lpfnWndProc = PedirProc; wc.lpszClassName = L"TK4Pedir"; RegisterClassW(&wc);
    hMain = CreateWindowW(L"TK4Disco", APPNAME, WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, 940, 560, NULL, NULL, hi, NULL);
    ShowWindow(hMain, show); UpdateWindow(hMain);
    atualizar();
    argv = CommandLineToArgvW(GetCommandLineW(), &argc);   /* .dsk arrastado em cima do .exe */
    if (argv && argc > 1) abrirDisco(argv[1]);
    while (GetMessageW(&msg, NULL, 0, 0) > 0) { TranslateMessage(&msg); DispatchMessageW(&msg); }
    CoUninitialize();
    return 0;
}
