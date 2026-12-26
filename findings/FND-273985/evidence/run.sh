#!/bin/sh
# Runs only the reviewer-side model; no project code is built or executed.
python3 "$(dirname "$0")/model.py"
