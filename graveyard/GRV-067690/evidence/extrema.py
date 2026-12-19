#!/usr/bin/env python3
"""Evidence for GRV-067690."""
MUL, ADD, MASK = 0x5DEECE66D, 0xB, (1 << 48) - 1
T = 871002724


def main():
    X = (T << 16) | 0x330E
    max_x = max_step = min_x = min_step = None
    for k in range(22_720):
        X = (MUL * X + ADD) & MASK
        if max_x is None or X > max_x:
            max_x, max_step = X, k + 1
        if min_x is None or X < min_x:
            min_x, min_step = X, k + 1
    print(f"max = 0x{max_x:x} at step {max_step}")
    print(f"min = 0x{min_x:x} at step {min_step}")
    assert max_x == 0xFFFC2A11BCE1 and max_step == 21857
    assert min_x == 0x000007CEF0EA75 and min_step == 9957


if __name__ == "__main__":
    main()
