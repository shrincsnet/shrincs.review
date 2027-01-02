#include <stdio.h>
#include <string.h>
int main(void) {
  char rec[6720]; memset(rec, 'a', sizeof rec);
  size_t r1 = fwrite(rec, 8, 840, stdout);             /* first write: the stream becomes byte-oriented, _mode = -1 */
  int before = stdout->_mode;
  ((unsigned char *)stdout)[193] &= ~(1u << 2);        /* the bit that the btr of seed 230 clears: _IO_2_1_stdout_+193, bit 2 */
  int after = stdout->_mode;
  size_t r2 = fwrite(rec, 8, 840, stdout), r3 = fwrite(rec, 8, 840, stdout);
  fprintf(stderr, "offset of _mode in FILE: %zu; _mode before %d, after %d; fwrite returned %zu, then %zu and %zu\n",
          __builtin_offsetof(FILE, _mode), before, after, r1, r2, r3);
  return 0;
}
