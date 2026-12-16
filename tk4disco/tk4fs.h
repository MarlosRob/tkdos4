/* tk4fs.h - leitura e gravacao de imagens .dsk do TK-DOS 4 (TK2000)
   Formato (lido de stage2.asm e build.py do TK-DOS 4):
   - imagem .dsk de 143360 bytes, ordem DOS 3.3 (35 trilhas x 16 setores x 256 bytes)
   - setor do sistema S (0..559): trilha S/16, setor fisico S%16, guardado no indice logico INV[setor]
   - setor 272 (trilha 17, setor 0): assinatura "TK4" e nome do volume (bytes 16..26, bit 7 ligado)
   - setor 273: mapa de setores livres, 1 bit por setor, bit = 1 livre, bit 0 = setor 8*n
   - setores 274..281: diretorio raiz, 64 entradas de 32 bytes
   - entrada: 0..19 nome (bit 7 ligado, completado com $A0), 20 tipo (1 dados/texto, 2 .COM, 3 .BAT, 4 pasta),
     22..23 primeiro setor, 24 quantidade de setores, 26..28 tamanho em bytes, 29..30 endereco de carga.
     Entrada livre: primeiro byte 0. Pasta: 8 setores seguidos com o mesmo formato de diretorio.
   - disco antigo (setor 272 byte 0 = 'T' $54): arquivo em setores seguidos a partir do primeiro setor.
   - disco novo (byte 0 = $D4, TK-DOS 4 versao o): tabela de alocacao de 12 bits nos setores 284..287;
     o arquivo segue a cadeia da tabela (0 livre, $FFE sistema, $FFF fim). O mapa do setor 273 nao vale mais.
     A primeira gravacao num disco antigo converte para a tabela, como o TK-DOS 4. */
#ifndef TK4FS_H
#define TK4FS_H
#include <stddef.h>
#define TK4_IMG 143360
#define TK4_NSEC 560
#define TK4_ENTS 64
#define TK4_NAMELEN 20
#define TK4_MAXFILE 65280

typedef struct {
    unsigned char img[TK4_IMG];
    int cur;            /* -1 = raiz; senao indice da pasta na raiz */
} TK4;

typedef struct {
    int slot;           /* posicao no diretorio (0..63) */
    char name[TK4_NAMELEN+1];
    int type, start, nsec;
    long size;
    unsigned load;
} TK4Ent;

enum { TK4_OK=0, TK4_ERR_FMT=-1, TK4_ERR_FULL=-2, TK4_ERR_DIRFULL=-3, TK4_ERR_NAME=-4,
       TK4_ERR_EXISTS=-5, TK4_ERR_NOTFOUND=-6, TK4_ERR_NOTEMPTY=-7, TK4_ERR_BIG=-8, TK4_ERR_IO=-9,
       TK4_ERR_NESTED=-10, TK4_ERR_JOURNAL=-11 };

const char *tk4_errmsg(int e);
int  tk4_open_mem(TK4 *d, const unsigned char *buf, size_t len); /* confere tamanho e assinatura */
int  tk4_load(TK4 *d, const char *path);
int  tk4_save(TK4 *d, const char *path);
void tk4_volname(const TK4 *d, char out[12]);
int  tk4_free_sectors(const TK4 *d);
int  tk4_list(const TK4 *d, TK4Ent out[TK4_ENTS]);              /* devolve a quantidade */
int  tk4_find(const TK4 *d, const char *name, TK4Ent *e);         /* na pasta atual */
int  tk4_chdir(TK4 *d, const char *name);                         /* NULL ou "" = raiz */
void tk4_curname(const TK4 *d, char out[TK4_NAMELEN+1]);
int  tk4_normname(const char *in, char out[TK4_NAMELEN+1]);       /* maiusculas, sem caminho */
int  tk4_put(TK4 *d, const char *name, const unsigned char *data, long len, int type, unsigned load, int replace);
int  tk4_get(const TK4 *d, const TK4Ent *e, unsigned char *out);  /* devolve o tamanho */
int  tk4_del(TK4 *d, const char *name);                           /* arquivo ou pasta vazia */
int  tk4_mkdir(TK4 *d, const char *name);
/* conversoes de texto (Windows <-> TK) e regras por extensao */
int  tk4_is_text_name(const char *name);
void tk4_type_for(const char *name, int *type, unsigned *load);
long tk4_text_to_tk(const unsigned char *in, long n, unsigned char *out, long cap); /* -1 se nao couber */
long tk4_text_from_tk(const unsigned char *in, long n, unsigned char *out);          /* out com 2n bytes */
#endif
