#include <stdio.h>
#include <string.h>
#include "shrincs.h"
static int hx(const char*s,uint8_t*o,int n){for(int i=0;i<n;i++){unsigned v;if(sscanf(s+2*i,"%2x",&v)!=1)return 0;o[i]=v;}return 1;}
int main(void){
  static char l[3000],sg[1100];
  while(fgets(l,sizeof l,stdin)){
    char b[100],c[100];unsigned h;unsigned long long idx;
    if(sscanf(l,"%99s %99s %u %llu %1099s",b,c,&h,&idx,sg)!=5)continue;
    uint8_t pk[16],dg[32],sig[514],out[16];
    hx(b,pk,16);hx(c,dg,32);hx(sg,sig,514);
    memset(out,0xee,16);
    int v=shrincs_wots_c_pubkey_from_sig(out,sig,dg,pk,h,idx);
    printf("%d ",v);
    if(v==0){for(int i=0;i<16;i++)printf("%02x",out[i]);}
    printf("\n");
  }
  return 0;}
