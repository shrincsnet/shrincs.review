# Evidence for FND-276940

- `cited_lines.txt`: the lines the finding relies on, copied from shrincsnet/bitcoin-dev at d8b78453
  (src/validation.cpp from the pin; src/txdb.cpp from the same commit, outside the pin).
- `model.py`: the reviewer's own model of a coins flush in partial batches, a crash between batches,
  and the restart's ReplayBlocks/RollforwardBlock, with the marker added the way ConnectBlock adds it.
  `run.sh` runs it; `output.txt` is its output (240 of 480 modelled crash points leave the Tripwire
  untripped after replay).
- No project code was built or run. Nothing touched the shared signet. A project-side reproduction
  would use the node's existing `-dbcrashratio` option (as feature_dbcrash.py does) on regtest with a
  tripping block; that was not run here.
