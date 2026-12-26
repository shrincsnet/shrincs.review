# Evidence for FND-273985

- `cited_lines.txt`: the lines the finding relies on, copied from shrincsnet/bitcoin-dev at d8b78453.
- `model.py`: the reviewer's own few-line model of the two UTXO accountings (database walk versus
  per-block transaction outputs) with the marker added the way ConnectBlock adds it. It uses a
  stand-in multiset hash only to test set equality. `run.sh` runs it; `output.txt` is its output.
- No project code was built or run. Nothing touched the shared signet.
