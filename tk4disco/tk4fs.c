/* tk4fs.c - nucleo do TK4DISCO: le e grava imagens .dsk do TK-DOS 4. Ver tk4fs.h. */
#include "tk4fs.h"
#include <stdio.h>
#include <string.h>
#include <ctype.h>

static const int SKEW[16]={0,13,11,9,7,5,3,1,14,12,10,8,6,4,2,15}; /* logico DOS -> fisico */
static int INV[16];
static int inv_ok=0;
static void mkinv(void){ int L; if(inv_ok) return; for(L=0;L<16;L++) INV[SKEW[L]]=L; inv_ok=1; }

static unsigned char *sec(TK4 *d,int s){ mkinv(); return d->img+((s/16)*16+INV[s%16])*256; }
static const unsigned char *csec(const TK4 *d,int s){ mkinv(); return d->img+((s/16)*16+INV[s%16])*256; }

#define VOLS 272
#define BMS 273
#define ROOTS 274

const char *tk4_errmsg(int e){
    switch(e){
    case TK4_OK: return "OK";
    case TK4_ERR_FMT: return "Nao e um disco TK4FS (do TK-DOS 4): tamanho ou assinatura TK4 errados.";
    case TK4_ERR_FULL: return "Disco cheio: nao ha setores livres seguidos para o arquivo (rode o SCANDISK no TK para juntar o espaco).";
    case TK4_ERR_DIRFULL: return "Diretorio cheio (64 entradas).";
    case TK4_ERR_NAME: return "Nome invalido (ate 20 letras, sem espaco, sem \\ / : * ?).";
    case TK4_ERR_EXISTS: return "Ja existe um arquivo com esse nome.";
    case TK4_ERR_NOTFOUND: return "Nao encontrado.";
    case TK4_ERR_NOTEMPTY: return "A pasta nao esta vazia.";
    case TK4_ERR_BIG: return "Arquivo grande demais (o TK-DOS 4 aceita ate 65280 bytes).";
    case TK4_ERR_IO: return "Erro ao ler ou gravar o arquivo no PC.";
    case TK4_ERR_NESTED: return "O TK-DOS 4 so tem um nivel de pastas: crie a pasta na raiz.";
    }
    return "Erro";
}

int tk4_open_mem(TK4 *d,const unsigned char *buf,size_t len){
    const unsigned char *v;
    if(len!=TK4_IMG) return TK4_ERR_FMT;
    memcpy(d->img,buf,TK4_IMG); d->cur=-1;
    v=csec(d,VOLS);
    if(v[0]!='T'||v[1]!='K'||v[2]!='4') return TK4_ERR_FMT;
    return TK4_OK;
}

int tk4_load(TK4 *d,const char *path){
    static unsigned char buf[TK4_IMG+1]; size_t n; FILE *f=fopen(path,"rb");
    if(!f) return TK4_ERR_IO;
    n=fread(buf,1,sizeof buf,f); fclose(f);
    return tk4_open_mem(d,buf,n);
}

int tk4_save(TK4 *d,const char *path){
    FILE *f=fopen(path,"wb"); size_t n;
    if(!f) return TK4_ERR_IO;
    n=fwrite(d->img,1,TK4_IMG,f);
    if(fclose(f)!=0||n!=TK4_IMG) return TK4_ERR_IO;
    return TK4_OK;
}

void tk4_volname(const TK4 *d,char out[12]){
    const unsigned char *v=csec(d,VOLS); int i,n=0;
    for(i=0;i<11;i++){ int c=v[16+i]&0x7F; if(c<32) break; out[n++]=(char)c; }
    while(n>0&&out[n-1]==' ') n--;
    out[n]=0;
}

static int isfree(const TK4 *d,int s){ return (csec(d,BMS)[s>>3]>>(s&7))&1; }
static void setfree(TK4 *d,int s,int f){ unsigned char *b=sec(d,BMS); if(f) b[s>>3]|=(unsigned char)(1<<(s&7)); else b[s>>3]&=(unsigned char)~(1<<(s&7)); }

int tk4_free_sectors(const TK4 *d){ int s,n=0; for(s=0;s<TK4_NSEC;s++) n+=isfree(d,s); return n; }

/* diretorio atual: 8 setores a partir de dirstart */
static int dirstart(const TK4 *d){
    if(d->cur<0) return ROOTS;
    { const unsigned char *e=csec(d,ROOTS+d->cur/8)+32*(d->cur%8); return e[22]|(e[23]<<8); }
}
static unsigned char *ent(TK4 *d,int ds,int k){ return sec(d,ds+k/8)+32*(k%8); }
static const unsigned char *cent(const TK4 *d,int ds,int k){ return csec(d,ds+k/8)+32*(k%8); }

static void decode(const unsigned char *e,int k,TK4Ent *o){
    int i,n=0;
    o->slot=k;
    for(i=0;i<TK4_NAMELEN;i++) o->name[n++]=(char)(e[i]&0x7F);
    while(n>0&&o->name[n-1]==' ') n--;
    o->name[n]=0;
    o->type=e[20]; o->start=e[22]|(e[23]<<8); o->nsec=e[24];
    o->size=(long)e[26]|((long)e[27]<<8)|((long)e[28]<<16);
    o->load=(unsigned)(e[29]|(e[30]<<8));
}

int tk4_list(const TK4 *d,TK4Ent out[TK4_ENTS]){
    int k,n=0,ds=dirstart(d);
    for(k=0;k<TK4_ENTS;k++){ const unsigned char *e=cent(d,ds,k); if(e[0]==0) continue; decode(e,k,&out[n++]); }
    return n;
}

int tk4_normname(const char *in,char out[TK4_NAMELEN+1]){
    const char *p=in,*q; int n=0;
    for(q=in;*q;q++) if(*q=='\\'||*q=='/'||*q==':') p=q+1;
    for(;*p;p++){
        unsigned char c=(unsigned char)*p;
        if(c<33||c>126||c=='*'||c=='?'||c=='"'||c=='<'||c=='>'||c=='|') return TK4_ERR_NAME;
        if(n>=TK4_NAMELEN) return TK4_ERR_NAME;
        out[n++]=(char)toupper(c);
    }
    if(n==0) return TK4_ERR_NAME;
    out[n]=0; return TK4_OK;
}

static void encname(const char *nm,unsigned char *e){ int i,n=(int)strlen(nm); for(i=0;i<TK4_NAMELEN;i++) e[i]=(unsigned char)((i<n?nm[i]:' ')|0x80); }

static int findslot(const TK4 *d,int ds,const char *nm){
    unsigned char key[TK4_NAMELEN]; int k; encname(nm,key);
    for(k=0;k<TK4_ENTS;k++){ const unsigned char *e=cent(d,ds,k); if(e[0]&&memcmp(e,key,TK4_NAMELEN)==0) return k; }
    return -1;
}

int tk4_find(const TK4 *d,const char *name,TK4Ent *o){
    char nm[TK4_NAMELEN+1]; int k,ds=dirstart(d);
    if(tk4_normname(name,nm)) return TK4_ERR_NAME;
    k=findslot(d,ds,nm); if(k<0) return TK4_ERR_NOTFOUND;
    decode(cent(d,ds,k),k,o); return TK4_OK;
}

int tk4_chdir(TK4 *d,const char *name){
    char nm[TK4_NAMELEN+1]; int k;
    if(!name||!*name){ d->cur=-1; return TK4_OK; }
    if(tk4_normname(name,nm)) return TK4_ERR_NAME;
    k=findslot(d,ROOTS,nm); if(k<0) return TK4_ERR_NOTFOUND;
    if(cent(d,ROOTS,k)[20]!=4) return TK4_ERR_NOTFOUND;
    d->cur=k; return TK4_OK;
}

void tk4_curname(const TK4 *d,char out[TK4_NAMELEN+1]){
    TK4Ent e; if(d->cur<0){ out[0]=0; return; }
    decode(cent(d,ROOTS,d->cur),d->cur,&e); strcpy(out,e.name);
}

/* primeiro trecho livre de ns setores, como o falloc do TK-DOS 4 (setores 0..559) */
static int falloc(const TK4 *d,int ns){
    int s,run=0,st=0;
    for(s=0;s<TK4_NSEC;s++){
        if(isfree(d,s)){ if(!run) st=s; run++; if(run==ns) return st; }
        else run=0;
    }
    return -1;
}

static int freeslot(const TK4 *d,int ds){ int k; for(k=0;k<TK4_ENTS;k++) if(cent(d,ds,k)[0]==0) return k; return -1; }

static void delete_slot(TK4 *d,int ds,int k){
    unsigned char *e=ent(d,ds,k); int s,st=e[22]|(e[23]<<8),ns=e[24];
    for(s=st;s<st+ns&&s<TK4_NSEC;s++) setfree(d,s,1);
    e[0]=0;
}

static int put_raw(TK4 *d,const char *nm,const unsigned char *data,long len,int type,unsigned load){
    int ds=dirstart(d),ns=(int)((len+255)/256),st,k,s; unsigned char *e;
    if(ns==0) ns=1;
    k=freeslot(d,ds); if(k<0) return TK4_ERR_DIRFULL;
    st=falloc(d,ns); if(st<0) return TK4_ERR_FULL;
    for(s=0;s<ns;s++){
        unsigned char *p=sec(d,st+s); long o=(long)s*256,m=len-o;
        memset(p,0,256); if(m>256) m=256; if(m>0) memcpy(p,data+o,(size_t)m);
        setfree(d,st+s,0);
    }
    e=ent(d,ds,k); memset(e,0,32); encname(nm,e);
    e[20]=(unsigned char)type; e[22]=(unsigned char)(st&255); e[23]=(unsigned char)(st>>8); e[24]=(unsigned char)ns;
    e[26]=(unsigned char)(len&255); e[27]=(unsigned char)((len>>8)&255); e[28]=0;
    e[29]=(unsigned char)(load&255); e[30]=(unsigned char)(load>>8);
    return TK4_OK;
}

int tk4_put(TK4 *d,const char *name,const unsigned char *data,long len,int type,unsigned load,int replace){
    static TK4 bak; char nm[TK4_NAMELEN+1]; int ds=dirstart(d),k,r;
    if(tk4_normname(name,nm)) return TK4_ERR_NAME;
    if(len>TK4_MAXFILE) return TK4_ERR_BIG;
    k=findslot(d,ds,nm);
    if(k>=0){
        if(!replace) return TK4_ERR_EXISTS;
        if(cent(d,ds,k)[20]==4) return TK4_ERR_EXISTS;   /* nunca troca uma pasta por arquivo */
    }
    bak=*d;                       /* se nao couber, o disco volta exatamente como estava */
    if(k>=0) delete_slot(d,ds,k);
    r=put_raw(d,nm,data,len,type,load);
    if(r){ *d=bak; return r; }
    return TK4_OK;
}

int tk4_get(const TK4 *d,const TK4Ent *e,unsigned char *out){
    long n=e->size,o; int s;
    if(e->type==4) return 0;
    for(s=0,o=0;o<n;s++,o+=256){ long m=n-o; if(m>256) m=256; memcpy(out+o,csec(d,e->start+s),(size_t)m); }
    return (int)n;
}

int tk4_del(TK4 *d,const char *name){
    char nm[TK4_NAMELEN+1]; int ds=dirstart(d),k;
    if(tk4_normname(name,nm)) return TK4_ERR_NAME;
    k=findslot(d,ds,nm); if(k<0) return TK4_ERR_NOTFOUND;
    if(cent(d,ds,k)[20]==4){
        const unsigned char *e=cent(d,ds,k); int fs=e[22]|(e[23]<<8),j;
        for(j=0;j<TK4_ENTS;j++) if(cent(d,fs,j)[0]) return TK4_ERR_NOTEMPTY;
    }
    delete_slot(d,ds,k);
    return TK4_OK;
}

int tk4_mkdir(TK4 *d,const char *name){
    char nm[TK4_NAMELEN+1]; static unsigned char z[2048]; int r;
    if(d->cur>=0) return TK4_ERR_NESTED;
    if(tk4_normname(name,nm)) return TK4_ERR_NAME;
    if(findslot(d,ROOTS,nm)>=0) return TK4_ERR_EXISTS;
    memset(z,0,sizeof z);
    r=put_raw(d,nm,z,2048,4,0);  /* como o build.py: tipo 4, 8 setores, tamanho $0800, carga 0 */
    return r;
}

static int extis(const char *name,const char *list){
    const char *dot=strrchr(name,'.'); char ext[8]; int i;
    if(!dot||strlen(dot+1)>6) return 0;
    for(i=0;dot[1+i];i++) ext[i]=(char)toupper((unsigned char)dot[1+i]);
    ext[i]=0;
    { char key[10]; sprintf(key,",%s,",ext); return strstr(list,key)!=NULL; }
}

int tk4_is_text_name(const char *name){ return extis(name,",CBL,COB,CPY,TXT,BAT,LST,LOG,ASM,INC,DOC,CSV,ME,"); }

void tk4_type_for(const char *name,int *type,unsigned *load){
    if(extis(name,",COM,")){ *type=2; *load=0x9000; }
    else if(extis(name,",BAT,")){ *type=3; *load=0x0800; }
    else { *type=1; *load=0x0800; }
}

/* UTF-8 ou Latin-1 -> ASCII do TK, fim de linha $0D, TAB em espacos (de 8 em 8) */
static int deacc(unsigned cp){
    static const char *a="AAAAAAACEEEEIIIIDNOOOOOxOUUUUYTsaaaaaaaceeeeiiiidnooooo/ouuuuyty";
    if(cp>=0xC0&&cp<=0xFF) return a[cp-0xC0];
    if(cp==0xAA) return 'a';
    if(cp==0xBA) return 'o';
    return '?';
}
/* a ROM do TK2000 (COUT $FDED) so desenha $20..$5F: minusculas viram maiusculas,
   e $60 e $7B..$7E viram o simbolo mais proximo que ela desenha */
static unsigned tkchar(unsigned c){
    if(c>='a'&&c<='z') return c-32;
    switch(c){ case '`': return '\''; case '{': return '('; case '}': return ')';
               case '|': return '!'; case '~': return '-'; case 0x7F: return ' '; }
    return c;
}

long tk4_text_to_tk(const unsigned char *in,long n,unsigned char *out,long cap){
    long i=0,o=0; int col=0;
#define PUT(c) do{ if(o>=cap) return -1; out[o++]=(unsigned char)(c); }while(0)
    if(n>=3&&in[0]==0xEF&&in[1]==0xBB&&in[2]==0xBF) i=3;
    while(i<n){
        unsigned c=in[i++],cp=c;
        if(c=='\r'){ if(i<n&&in[i]=='\n') i++; PUT(0x0D); col=0; continue; }
        if(c=='\n'){ PUT(0x0D); col=0; continue; }
        if(c=='\t'){ do{ PUT(' '); col++; }while(col%8); continue; }
        if(c==0x1A&&i==n) break;                    /* fim de arquivo do DOS */
        if(c>=0x80){
            if((c&0xE0)==0xC0&&i<n&&(in[i]&0xC0)==0x80){ cp=((c&0x1F)<<6)|(in[i]&0x3F); i++; }
            else if((c&0xF0)==0xE0&&i+1<n&&(in[i]&0xC0)==0x80&&(in[i+1]&0xC0)==0x80){ cp=0xFFFF; i+=2; }
            else if((c&0xF8)==0xF0&&i+2<n){ cp=0xFFFF; i+=3; }
            PUT(tkchar(deacc(cp))); col++; continue;
        }
        if(c<32) continue;
        PUT(tkchar(c)); col++;
    }
    return o;
#undef PUT
}

long tk4_text_from_tk(const unsigned char *in,long n,unsigned char *out){
    long i,o=0;
    for(i=0;i<n;i++){
        int c=in[i]&0x7F;
        if(c==0x0D){ out[o++]='\r'; out[o++]='\n'; }
        else if(c==0) continue;
        else out[o++]=(unsigned char)c;
    }
    return o;
}
