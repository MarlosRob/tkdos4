/* tk4cli.c - versao de linha de comando do nucleo, usada nos testes (e util no PC tambem).
   tk4cli DISCO.dsk dir [PASTA]
   tk4cli DISCO.dsk put ARQ_PC [PASTA]        (texto convertido pela extensao)
   tk4cli DISCO.dsk get NOME ARQ_PC [PASTA]
   tk4cli DISCO.dsk del NOME [PASTA]
   tk4cli DISCO.dsk md NOME */
#include "tk4fs.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static TK4 D; static unsigned char B[1<<20],C[1<<21];
static int die(int r){ fprintf(stderr,"ERRO: %s\n",tk4_errmsg(r)); return 1; }
int main(int c,char **v){
    int r; TK4Ent L[TK4_ENTS]; char vn[12];
    if(c<3){ fprintf(stderr,"uso: tk4cli DISCO.dsk dir|put|get|del|md ...\n"); return 2; }
    if((r=tk4_load(&D,v[1]))) return die(r);
    if(!strcmp(v[2],"dir")){
        int n,i; if(c>3&&(r=tk4_chdir(&D,v[3]))) return die(r);
        tk4_volname(&D,vn); n=tk4_list(&D,L);
        printf("VOLUME %s\n",vn);
        for(i=0;i<n;i++) printf("%-20s %s %6ld bytes setor %3d x%3d carga $%04X\n",L[i].name,L[i].type==4?"<PASTA>":"       ",L[i].size,L[i].start,L[i].nsec,L[i].load);
        printf("%d setores livres (%d bytes)\n",tk4_free_sectors(&D),tk4_free_sectors(&D)*256);
        return 0;
    }
    if(!strcmp(v[2],"put")&&c>3){
        FILE *f=fopen(v[3],"rb"); long n; int ty; unsigned ld;
        if(!f) return die(TK4_ERR_IO);
        n=(long)fread(B,1,sizeof B,f); fclose(f);
        if(c>4&&(r=tk4_chdir(&D,v[4]))) return die(r);
        tk4_type_for(v[3],&ty,&ld);
        if(tk4_is_text_name(v[3])){ n=tk4_text_to_tk(B,n,C,sizeof C); if(n<0) return die(TK4_ERR_BIG); memcpy(B,C,(size_t)n); }
        if((r=tk4_put(&D,v[3],B,n,ty,ld,1))) return die(r);
        return tk4_save(&D,v[1])?die(TK4_ERR_IO):0;
    }
    if(!strcmp(v[2],"get")&&c>4){
        TK4Ent e; long n; FILE *f;
        if(c>5&&(r=tk4_chdir(&D,v[5]))) return die(r);
        if((r=tk4_find(&D,v[3],&e))) return die(r);
        n=tk4_get(&D,&e,B);
        if(e.type!=2&&tk4_is_text_name(e.name)){ n=tk4_text_from_tk(B,n,C); memcpy(B,C,(size_t)n); }
        f=fopen(v[4],"wb"); if(!f) return die(TK4_ERR_IO); fwrite(B,1,(size_t)n,f); fclose(f); return 0;
    }
    if(!strcmp(v[2],"del")&&c>3){
        if(c>4&&(r=tk4_chdir(&D,v[4]))) return die(r);
        if((r=tk4_del(&D,v[3]))) return die(r);
        return tk4_save(&D,v[1])?die(TK4_ERR_IO):0;
    }
    if(!strcmp(v[2],"md")&&c>3){
        if((r=tk4_mkdir(&D,v[3]))) return die(r);
        return tk4_save(&D,v[1])?die(TK4_ERR_IO):0;
    }
    fprintf(stderr,"comando desconhecido\n"); return 2;
}
