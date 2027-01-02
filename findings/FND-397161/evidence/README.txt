Tree: anthropics/crypto-notes a9d52cd5, unchanged, copied to ./tree/notes/000002-fast-p521-p384 and ./tree/tools/ct. fake_ctgo.py is copied to build/0..7/ctgo (chmod +x). Then: bash run.sh
No C, Rust, Go or assembly is built: the sampler is a stand-in that writes simulated times in the sampler's raw format. SECONDS_EACH=1, FINE=1.
output.txt: key lines of the output (Python traceback frames of the 'crash' case left out).
For contrast tools/ct/run.py L176-177 (C and Rust): same state (finer tried, z not finite) -> verdict "noisy" -> INCOMPLETE.
