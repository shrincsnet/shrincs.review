#include <stdio.h>
#include <stdlib.h>
#include <sys/resource.h>
static FILE *job;
static long num(void) { long v; if (fscanf(job, "%ld", &v) != 1) abort(); return v; }
static int *list(int *n, int each) { *n = num(); int *p = malloc((*n * each + 1) * sizeof *p); for (int i = 0; i < *n * each; i++) p[i] = num(); return p; }
int main(int argc,char**argv){ struct rlimit r={1UL<<30,1UL<<30}; if(argc>2) setrlimit(RLIMIT_AS,&r);
  job=fopen(argv[1],"r"); int n; int *p=list(&n, atoi(getenv("EACH")?getenv("EACH"):"1"));
  printf("n=%d p=%p first=%d\n", n, (void*)p, (p&&n>0)?p[0]:-999); return 0; }
