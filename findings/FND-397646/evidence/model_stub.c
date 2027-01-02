/* No-op model for the pristine build (same driver, unmodified pinned sources). */
#include <stdio.h>
void model_reset(void){} void model_trace(int on){(void)on;} void model_write(FILE*f,const char*l){ fprintf(f,"RUN %s\nEND\n",l);} 
void model_dump_open(const char*p){(void)p;} void model_dump_close(void){}
