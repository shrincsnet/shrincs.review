#!/usr/bin/env python3
"""Evidence for GRV-067806: binomial probability of zero prime-order hits in the
first 40 seeds under the task's stated 1/722 per-trial rate, plus the comparable
marginal given the campaign's 584-QR census.
Python 3 stdlib; sub-second."""
pr = 1 / 722
n = 40
p_zero = (1 - pr) ** n
print(f"P(0 hits in 40 trials at 1/722 per trial) = {p_zero:.4f}")
assert p_zero > 0.94

# Same with the finer conditioning: if the candidate pool were the 584 QR-qualified
# (of which one is prime at S_1135). On the S_0..S_39 subset alone there are 21
# QR-qualified candidates; expected primes = 21/361.
n_valid_first40 = 21
exp_primes = n_valid_first40 / 361
print(f"P(no primes in 21 Euler-valid) ~= { (1 - 1/361) ** n_valid_first40:.4f}")
print(f"expected primes among the first 40's Valids = {exp_primes:.4f}")
assert exp_primes < 0.07
print("OK: zero prime-order hits in S_0..S_39 is the modal outcome; not evidence of filtering.")
