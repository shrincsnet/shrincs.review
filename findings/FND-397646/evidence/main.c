/* Driver for the s1 host model (see model.c). Reads commands from stdin, one per line:
     sign <sk hex56> <digest hex32> <aux hex32|-> <label>     full schnorr448 sign (checks verify)
     pub  <sk hex56> <label>                                    derivePublicKey (key generation step)
     smt  <k hex56> <label>                                     scalarMulBase with per-iteration trace
     smd  <k hex56> <label> <dumpfile>                          scalarMulBase with raw event dump
   and writes model records to the file named in argv[1]. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
int h_sign(const uint8_t*,const uint8_t*,const uint8_t*,uint8_t*);
int h_smbase(const uint8_t*,uint8_t*);
int h_smbase_noenc(const uint8_t*);
int h_pubkey(const uint8_t*,uint8_t*);
int h_verify(const uint8_t*,const uint8_t*,const uint8_t*);
void model_reset(void); void model_trace(int); void model_write(FILE*,const char*);
void model_dump_open(const char*); void model_dump_close(void);
static int hex(const char*s,uint8_t*o,int n){ if((int)strlen(s)!=2*n) return -1; for(int i=0;i<n;i++){ unsigned v; if(sscanf(s+2*i,"%2x",&v)!=1) return -1; o[i]=(uint8_t)v;} return 0; }
static void ph(const char*p,const uint8_t*b,int n){ printf("%s",p); for(int i=0;i<n;i++) printf("%02x",b[i]); printf("\n"); }
int main(int argc,char**argv){
    if(argc<2) return 2;
    FILE *out=fopen(argv[1],"w"); if(!out) return 2;
    char line[1024], cmd[16], a1[256], a2[256], a3[256], a4[256];
    while(fgets(line,sizeof line,stdin)){
        int n=sscanf(line,"%15s %255s %255s %255s %255s",cmd,a1,a2,a3,a4);
        if(n<1) continue;
        if(!strcmp(cmd,"sign") && n==5){
            uint8_t sk[56],d[32],a[32],sig[112],pk[56]; if(hex(a1,sk,56)||hex(a2,d,32)){ printf("ERR hex\n"); continue; }
            int ha=strcmp(a3,"-")!=0; if(ha && hex(a3,a,32)){ printf("ERR hex\n"); continue; }
            model_reset(); int r=h_sign(sk,d,ha?a:NULL,sig); model_write(out,a4);
            if(r){ printf("ERR sign %s\n",a4); continue; }
            model_reset(); h_pubkey(sk,pk); int v=h_verify(pk,d,sig);
            printf("OK %s verify=%d ",a4,v); ph("sig=",sig,112);
        } else if(!strcmp(cmd,"pub") && n==3){
            uint8_t sk[56],pk[56]; if(hex(a1,sk,56)){ printf("ERR hex\n"); continue; }
            model_reset(); int r=h_pubkey(sk,pk); model_write(out,a2);
            if(r){ printf("ERR pub %s\n",a2); continue; }
            printf("OK %s ",a2); ph("pk=",pk,56);
        } else if(!strcmp(cmd,"smt") && n==3){
            uint8_t k[56]; if(hex(a1,k,56)){ printf("ERR hex\n"); continue; }
            model_reset(); model_trace(1); int r=h_smbase_noenc(k); model_write(out,a2); model_trace(0);
            printf("%s %s\n",r<0?"ERR":"OK",a2);
        } else if(!strcmp(cmd,"smd") && n==4){
            uint8_t k[56]; if(hex(a1,k,56)){ printf("ERR hex\n"); continue; }
            model_reset(); model_dump_open(a3); int r=h_smbase_noenc(k); model_dump_close(); model_write(out,a2);
            printf("%s %s\n",r<0?"ERR":"OK",a2);
        } else printf("ERR cmd\n");
        fflush(stdout);
    }
    fclose(out); return 0;
}
