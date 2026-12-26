#include <stdint.h>
int h(uint64_t hi) { return (int)(hi != 0); }
int o(uint64_t hi, int g) { return (int)(hi != 0) | g; }
