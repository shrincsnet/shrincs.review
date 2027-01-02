#include <stddef.h>
int harness_main(int idx);
void *memset(void *d, int c, size_t n){unsigned char*p=d;while(n--)*p++=(unsigned char)c;return d;}
void *memcpy(void *d, const void *s, size_t n){unsigned char*p=d;const unsigned char*q=s;while(n--)*p++=*q++;return d;}
void *memmove(void *d, const void *s, size_t n){unsigned char*p=d;const unsigned char*q=s;if(p<q){while(n--)*p++=*q++;}else{p+=n;q+=n;while(n--)*--p=*--q;}return d;}
int memcmp(const void *a, const void *b, size_t n){const unsigned char*p=a,*q=b;for(;n;n--,p++,q++) if(*p!=*q) return *p-*q;return 0;}
static void sys_exit(int c){ register int g1 __asm__("g1")=1; register int o0 __asm__("o0")=c; __asm__ volatile("ta 0x10"::"r"(g1),"r"(o0)); for(;;); }
void abort(void){ sys_exit(99); }
void __stack_chk_fail(void){ sys_exit(98); }
void _start(void){ sys_exit(harness_main(IDX)); }
