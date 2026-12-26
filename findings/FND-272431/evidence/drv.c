/* own driver (not upstream code): calls shrincs_sha256 on (a) an untouched anonymous mapping (all zero bytes,
   reads map the shared zero page so no RSS) of the given length, or (b) sweep mode. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <sys/mman.h>
#include "sha256.h"
static void hex(const uint8_t *d){for(int i=0;i<32;i++)printf("%02x",d[i]);}
int main(int argc,char**argv){
  uint8_t out[32];
  if(argc==3 && !strcmp(argv[1],"zero")){
    unsigned long long L=strtoull(argv[2],0,10);
    uint8_t *p=mmap(0,L?L:1,PROT_READ,MAP_PRIVATE|MAP_ANONYMOUS|MAP_NORESERVE,-1,0);
    if(p==MAP_FAILED){perror("mmap");return 2;}
    shrincs_sha256(out,p,(size_t)L); hex(out); printf("  %llu\n",L); return 0;
  }
  if(argc==3 && !strcmp(argv[1],"sweep")){
    int M=atoi(argv[2]); uint8_t *buf=malloc(M+1);
    for(int i=0;i<M;i++)buf[i]=(uint8_t)(i*131+7+(i>>8));
    for(int L=0;L<=M;L++){shrincs_sha256(out,buf,(size_t)L);printf("%d ",L);hex(out);printf("\n");}
    return 0;
  }
  return 1;
}
