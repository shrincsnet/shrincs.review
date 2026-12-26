#include <stdio.h>
#include <string.h>
#include "shrincs.h"
static int hx(const char*s,uint8_t*o,int n){for(int i=0;i<n;i++){unsigned v;if(sscanf(s+2*i,"%2x",&v)!=1)return 0;o[i]=v;}return 1;}
int main(void){
  char l[1000],a[100],b[100],c[100];unsigned h,bal,dep;unsigned long long idx;
  while(fgets(l,sizeof l,stdin)){
    if(sscanf(l,"%99s %99s %99s %u %llu %u %u",a,b,c,&h,&idx,&bal,&dep)!=7)continue;
    uint8_t sk[16],pk[16],dg[32],sig[514];
    hx(a,sk,16);hx(b,pk,16);hx(c,dg,32);
    int r=shrincs_wots_c_sign(sig,dg,sk,pk,h,idx,bal,dep);
    printf("%d ",r);
    if(r==0)for(int i=0;i<514;i++)printf("%02x",sig[i]);
    printf("\n");
  }
  return 0;}
