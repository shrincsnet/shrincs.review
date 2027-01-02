#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "secp521r1.h"
#include "secp521r1_extrakeys.h"
#include "secp521r1_schnorrsig.h"
static unsigned long long st;
static unsigned char rb(void){ st^=st<<13; st^=st>>7; st^=st<<17; return (unsigned char)(st>>24); }
int main(int argc,char**argv){
  int op=atoi(argv[1]); unsigned long long seed=strtoull(argv[2],0,10);
  unsigned char sk[66], fk[66], msg[32], aux[32], sig[132]; int i, r=0;
  secp521r1_context *ctx=secp521r1_context_create(SECP521R1_CONTEXT_NONE);
  secp521r1_pubkey pk; secp521r1_keypair kp;
  st=0x9e3779b97f4a7c15ULL; for(i=0;i<66;i++) fk[i]=rb(); fk[0]=0; for(i=0;i<32;i++){msg[i]=rb();aux[i]=rb();}
  st=seed*0x2545F4914F6CDD1DULL+1; for(i=0;i<66;i++) sk[i]=rb(); sk[0]=0;
  if(argc>3) { sk[0]=0; for(i=1;i<66;i++) sk[i]=(unsigned char)atoi(argv[3]); if (argc>4) sk[65]=(unsigned char)atoi(argv[4]); }
  switch(op){
  case 1: r=secp521r1_ec_pubkey_create(ctx,&pk,sk); break;
  case 2: r=secp521r1_keypair_create(ctx,&kp,sk); fprintf(stderr,"MARK\n"); r&=secp521r1_schnorrsig_sign(ctx,sig,msg,32,&kp,aux); break;
  case 3: r=secp521r1_ec_pubkey_create(ctx,&pk,fk); fprintf(stderr,"MARK\n"); r&=secp521r1_ec_pubkey_tweak_mul(ctx,&pk,sk); break;
  case 4: memcpy(sig,fk,66); r=secp521r1_ec_seckey_tweak_mul(ctx,sig,sk); break;
  case 5: memcpy(sig,fk,66); r=secp521r1_ec_seckey_tweak_add(ctx,sig,sk); break;
  case 6: r=secp521r1_ec_seckey_negate(ctx,sk); break;
  case 7: r=secp521r1_ec_pubkey_create(ctx,&pk,sk); fprintf(stderr,"MARK\n"); r&=secp521r1_ec_pubkey_tweak_mul(ctx,&pk,fk); break;
  }
  printf("r=%d\n",r); return 0;
}
