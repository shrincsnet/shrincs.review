/* run.c: load a static ELF, call one C-ABI function per random input in Unicorn, print per-block execution counts */
#include <unicorn/unicorn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <elf.h>
#include <endian.h>
typedef unsigned char u8; typedef uint64_t u64; typedef uint32_t u32; typedef uint16_t u16;
static u8*F; static int be,c64;
static u64 rd(const void*p,int n){const u8*q=p;u64 r=0;for(int i=0;i<n;i++)r|=(u64)q[be?n-1-i:i]<<(8*i);return r;}
#define HN (1<<18)
static struct{u64 a;u32 s;u64 n;}H[HN]; static u64 blocks;
static void hb(uc_engine*u,u64 a,u32 s,void*x){u32 h=(a*0x9E3779B97F4A7C15ull>>46);while(H[h].n&&(H[h].a!=a||H[h].s!=s))h=(h+1)&(HN-1);H[h].a=a;H[h].s=s;H[h].n++;blocks++;}
static bool hm(uc_engine*u,uc_mem_type t,u64 a,int s,int64_t v,void*x){fprintf(stderr,"BADMEM type%d addr %llx size %d\n",t,(unsigned long long)a,s);return false;}
typedef struct{u64 a;int r1,r2,kind;u64 n,c;}MI;static MI*mi;static int nmi;static uc_engine*UE;
static int bl(u64 x){return x?64-__builtin_clzll(x):0;}
static int sx(u64 x,int w,int b){int64_t v=w==32?(int64_t)(int32_t)x:(int64_t)x;return v>=-(1ll<<(b-1))&&v<(1ll<<(b-1));}
static int cost(int k,u64 a,u64 b){ /* a = operand the core looks at, b = the other */
 switch(k){case 1:/*ibex slow MUL*/a=(u32)a;return (bl(a)>1?bl(a):1)+1;case 2:return 0;
 case 3:/*e902*/a=(u32)a;return bl(a)?bl(a)-1:0;case 4:/*arm7/9 unsigned long*/a=(u32)a;return a<256?1:a<65536?2:a<(1<<24)?3:4;
 case 5:/*arm7/9 MUL,MLA,SMULL: zeros or ones*/a=(u32)a;if((int32_t)a<0)a=(u32)~a;return a<256?1:a<65536?2:a<(1<<24)?3:4;
 case 6:/*rocket MUL unroll 8*/{int n=(bl(a)+7)/8;if(n<1)n=1;return n>=7?8:n+1;}
 case 7:/*c906: both operands sign-fit 32*/return sx(a,64,32)&&sx(b,64,32)?1:4;
 case 8:/*us3 16-bit steps*/{int n=(bl(a)+15)/16;return 5+(n<1?1:n);}
 case 9:/*e6500 rB >31 bits*/return sx(a,64,32)?4:7;
 case 10:/*halfword sign-ext*/return sx(a,32,16)?1:2;
 case 11:/*386: m bits*/a=(u32)a;{int l=a?bl(a-1):0;return (l>3?l:3)+6;}
 case 12:/*xscale rs[31:27] / [31:15]*/a=(u32)a;{int64_t v=(int32_t)a;u32 h=a>>15;if(h==0||h==0x1ffff)return 1;h=a>>27;return h==0||h==31?2:3;}
 case 13:/*750/603e by magnitude, unsigned view*/{a=(u32)a;int n=bl((int32_t)a<0?(u32)~a:a);return n<8?2:n<16?3:n<24?4:5;}
 }return 0;}
static void hc(uc_engine*u,u64 a,u32 s,void*x){MI*m=x;u64 p=0,q=0;uc_reg_read(u,m->r1,&p);if(m->r2)uc_reg_read(u,m->r2,&q);m->n++;m->c+=cost(m->kind,p,q);}
struct S{char n[96];u64 a;}; static struct S*sy;static int nsy;
static u64 sym(const char*n){for(int i=0;i<nsy;i++)if(!strcmp(sy[i].n,n))return sy[i].a;fprintf(stderr,"no symbol %s\n",n);exit(3);}
#define STK 0x70000000ull
#define DAT 0x60000000ull
#define RET 0x50000000ull
static void w(uc_engine*u,int r,u64 v){uc_err e=uc_reg_write(u,r,&v);if(e)fprintf(stderr,"reg %d %s\n",r,uc_strerror(e));}
int main(int c,char**v){ /* elf arch model symbol inputs.bin nbuf(sizes comma) outlen  */
  char*arch=v[2];int model=atoi(v[3]);char*fn=v[4];FILE*f=fopen(v[1],"rb");fseek(f,0,2);long n=ftell(f);rewind(f);F=malloc(n);fread(F,1,n,f);fclose(f);
  be=F[5]==2;c64=F[4]==2;
  uc_engine*u;uc_arch A;int M=0;
  if(!strcmp(arch,"arm"))A=UC_ARCH_ARM,M=UC_MODE_ARM;else if(!strcmp(arch,"thumb"))A=UC_ARCH_ARM,M=UC_MODE_THUMB;
  else if(!strcmp(arch,"thumbm"))A=UC_ARCH_ARM,M=UC_MODE_THUMB|UC_MODE_MCLASS;
  else if(!strcmp(arch,"mips"))A=UC_ARCH_MIPS,M=UC_MODE_MIPS32|(be?UC_MODE_BIG_ENDIAN:0);else if(!strcmp(arch,"mips64"))A=UC_ARCH_MIPS,M=UC_MODE_MIPS64|(be?UC_MODE_BIG_ENDIAN:0);
  else if(!strcmp(arch,"ppc"))A=UC_ARCH_PPC,M=UC_MODE_PPC32|UC_MODE_BIG_ENDIAN;else if(!strcmp(arch,"ppc64"))A=UC_ARCH_PPC,M=UC_MODE_PPC64|UC_MODE_BIG_ENDIAN;
  else if(!strcmp(arch,"sparc"))A=UC_ARCH_SPARC,M=UC_MODE_SPARC32|UC_MODE_BIG_ENDIAN;else if(!strcmp(arch,"sparc64"))A=UC_ARCH_SPARC,M=UC_MODE_SPARC64|UC_MODE_BIG_ENDIAN;
  else if(!strcmp(arch,"riscv32"))A=UC_ARCH_RISCV,M=UC_MODE_RISCV32;else if(!strcmp(arch,"riscv64"))A=UC_ARCH_RISCV,M=UC_MODE_RISCV64;
  else if(!strcmp(arch,"x86"))A=UC_ARCH_X86,M=UC_MODE_32;else if(!strcmp(arch,"x64"))A=UC_ARCH_X86,M=UC_MODE_64;else if(!strcmp(arch,"m68k"))A=UC_ARCH_M68K,M=UC_MODE_BIG_ENDIAN;
  else if(!strcmp(arch,"a64"))A=UC_ARCH_ARM64,M=0; else if(!strcmp(arch,"s390x"))A=UC_ARCH_S390X,M=UC_MODE_BIG_ENDIAN; else return 9;
  uc_err e=uc_open(A,M,&u);if(e){puts(uc_strerror(e));return 1;}
  if(model>=0){e=uc_ctl_set_cpu_model(u,model);if(e)fprintf(stderr,"model %s\n",uc_strerror(e));}
  u64 shoff=c64?rd(F+40,8):rd(F+32,4);int phn=rd(F+(c64?56:44),2),phs=rd(F+(c64?54:42),2),shn=rd(F+(c64?60:48),2),shs=rd(F+(c64?58:46),2);u64 phoff=c64?rd(F+32,8):rd(F+28,4);
  for(int i=0;i<phn;i++){u8*p=F+phoff+i*phs;if(rd(p,4)!=1)continue;u64 off,va,fs,ms;if(c64)off=rd(p+8,8),va=rd(p+16,8),fs=rd(p+32,8),ms=rd(p+40,8);else off=rd(p+4,4),va=rd(p+8,4),fs=rd(p+16,4),ms=rd(p+20,4);
    u64 lo=va&~0xfffull,hi=(va+ms+0xfff)&~0xfffull;for(u64 a=lo;a<hi;a+=4096)uc_mem_map(u,a,4096,UC_PROT_ALL);uc_mem_write(u,va,F+off,fs);}
  for(int i=0;i<shn;i++){u8*s=F+shoff+i*shs;if(rd(s+4,4)!=2)continue;u64 off,sz;int lk;if(c64)off=rd(s+24,8),sz=rd(s+32,8),lk=rd(s+40,4);else off=rd(s+16,4),sz=rd(s+20,4),lk=rd(s+24,4);
    u8*l=F+shoff+lk*shs;u64 so=c64?rd(l+24,8):rd(l+16,4);int es=c64?24:16;nsy=sz/es;sy=calloc(nsy,sizeof*sy);
    for(int k=0;k<nsy;k++){u8*q=F+off+k*es;snprintf(sy[k].n,96,"%s",F+so+rd(q,4));sy[k].a=c64?rd(q+8,8):rd(q+4,4);}}
  uc_mem_map(u,STK,0x100000,UC_PROT_ALL);uc_mem_map(u,DAT,0x10000,UC_PROT_ALL);uc_mem_map(u,RET,0x1000,UC_PROT_ALL);
  uc_hook h1,h2;uc_hook_add(u,&h1,UC_HOOK_BLOCK,hb,0,1,0);uc_hook_add(u,&h2,UC_HOOK_MEM_INVALID,hm,0,1,0);
  if(c>8){FILE*g=fopen(v[8],"r");mi=calloc(20000,sizeof*mi);while(fscanf(g,"%llx %d %d %d",(unsigned long long*)&mi[nmi].a,&mi[nmi].r1,&mi[nmi].r2,&mi[nmi].kind)==4){uc_hook h;uc_hook_add(u,&h,UC_HOOK_CODE,hc,mi+nmi,mi[nmi].a,mi[nmi].a);nmi++;}}
  int sz[8],nb=0;for(char*p=strtok(v[6],",");p;p=strtok(0,","))sz[nb++]=atoi(p);int ol=atoi(v[7]);int tot=0;for(int i=0;i<nb;i++)tot+=sz[i];
  FILE*in=fopen(v[5],"rb");u8*buf=malloc(tot);u64 fa=sym(fn);
  while(fread(buf,1,tot,in)==(size_t)tot){
    memset(H,0,sizeof H);for(int i=0;i<nmi;i++)mi[i].n=mi[i].c=0;blocks=0;
    u8 zero[4096]={0};uc_mem_write(u,DAT,zero,4096);u64 arg[9];arg[0]=DAT;int o=0;for(int i=0;i<nb;i++){arg[i+1]=DAT+0x400*(i+1);if(sz[i])uc_mem_write(u,arg[i+1],buf+o,sz[i]);o+=sz[i];}
    int na=nb+1;u64 sp=STK+0xf0000,ret=RET;
#define P4(x) do{u8 t[8];for(int q=0;q<4;q++)t[be?3-q:q]=(x)>>(8*q);uc_mem_write(u,sp,t,4);}while(0)
    if(A==UC_ARCH_ARM){for(int i=0;i<4&&i<na;i++)w(u,UC_ARM_REG_R0+i,arg[i]);w(u,UC_ARM_REG_SP,sp);w(u,UC_ARM_REG_LR,ret|(M&UC_MODE_THUMB?1:0));if(M&UC_MODE_THUMB)fa|=1;}
    else if(A==UC_ARCH_ARM64){for(int i=0;i<na;i++)w(u,UC_ARM64_REG_X0+i,arg[i]);w(u,UC_ARM64_REG_SP,sp);w(u,UC_ARM64_REG_LR,ret);u64 fp=3<<20;w(u,UC_ARM64_REG_CPACR_EL1,fp);}
    else if(A==UC_ARCH_MIPS){for(int i=0;i<na;i++)w(u,UC_MIPS_REG_4+i,arg[i]);w(u,UC_MIPS_REG_29,sp);w(u,UC_MIPS_REG_31,ret);w(u,UC_MIPS_REG_25,fa);}
    else if(A==UC_ARCH_PPC){for(int i=0;i<na;i++)w(u,UC_PPC_REG_3+i,arg[i]);w(u,UC_PPC_REG_1,sp);w(u,UC_PPC_REG_LR,ret);}
    else if(A==UC_ARCH_SPARC){for(int i=0;i<na;i++)w(u,UC_SPARC_REG_O0+i,arg[i]);w(u,UC_SPARC_REG_SP,sp-(M&UC_MODE_SPARC64?2047:0));w(u,UC_SPARC_REG_O7,ret-8);}
    else if(A==UC_ARCH_RISCV){for(int i=0;i<na;i++)w(u,UC_RISCV_REG_X10+i,arg[i]);w(u,UC_RISCV_REG_X2,sp);w(u,UC_RISCV_REG_X1,ret);}
    else if(A==UC_ARCH_S390X){for(int i=0;i<na;i++)w(u,UC_S390X_REG_R2+i,arg[i]);w(u,UC_S390X_REG_R15,sp-160);w(u,UC_S390X_REG_R14,ret);}
    else if(A==UC_ARCH_X86&&M==UC_MODE_32){sp-=4*(na+1);u64 s0=sp;P4(ret);for(int i=0;i<na;i++){sp+=4;P4(arg[i]);}w(u,UC_X86_REG_ESP,s0);}
    else if(A==UC_ARCH_X86){int R[]={UC_X86_REG_RDI,UC_X86_REG_RSI,UC_X86_REG_RDX,UC_X86_REG_RCX,UC_X86_REG_R8,UC_X86_REG_R9};for(int i=0;i<na;i++)w(u,R[i],arg[i]);sp-=8;uc_mem_write(u,sp,&ret,8);w(u,UC_X86_REG_RSP,sp);}
    else if(A==UC_ARCH_M68K){sp-=4*(na+1);u64 s0=sp;P4(ret);for(int i=0;i<na;i++){sp+=4;P4(arg[i]);}w(u,UC_M68K_REG_A7,s0);}
    e=uc_emu_start(u,fa,ret,0,0);u64 pc=0;
    u8 out[1024];uc_mem_read(u,DAT,out,ol);printf("R %d ",(int)e);for(int i=0;i<ol;i++)printf("%02x",out[i]);printf(" %llu\n",(unsigned long long)blocks);if(e){if(e!=UC_ERR_EXCEPTION)fprintf(stderr,"%s\n",uc_strerror(e));}
    for(int i=0;i<HN;i++)if(H[i].n)printf("%llx %x %llu\n",(unsigned long long)H[i].a,H[i].s,(unsigned long long)H[i].n);
    for(int i=0;i<nmi;i++)if(mi[i].n)printf("M %llx %llu %llu\n",(unsigned long long)mi[i].a,(unsigned long long)mi[i].n,(unsigned long long)mi[i].c);
    fflush(stdout);}
}
