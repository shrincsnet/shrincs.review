"""Own model (not project code) of the shrincsnet bitcoin-dev d8b78453 coins flush and replay,
showing that a crash between partial batches can lose the P2MR Tripwire marker for good.

Modelled from src/validation.cpp (ConnectBlock L2628-2648, ReplayBlocks L4852-4936,
RollforwardBlock L4830-4849, IsP2MRTripwireTripped L2264-2267) and src/txdb.cpp BatchWrite
(head blocks marker, partial batches, final batch). Every dirty entry of the cache is written
in some order, in batches; a crash can stop after any batch."""
import itertools

MARKER = ("tripwire-marker", 0)
TRIP = ("tripwire-utxo", 0)

def connect_block(view, block, height):
    """ConnectBlock: spend inputs, add outputs, add the marker if a Tripwire output was spent."""
    trips = False
    for txid, ins, nout in block:
        for i in ins:
            if i == TRIP: trips = True
            view[i] = None              # spent
        for o in range(nout): view[(txid, o)] = height
    if trips: view[MARKER] = height

def rollforward_block(view, block, height):
    """RollforwardBlock: spend inputs and add outputs only; no marker logic."""
    for txid, ins, nout in block:
        for i in ins: view[i] = None
        for o in range(nout): view[(txid, o)] = height

def tripped(db): return db.get(MARKER) is not None

# Disk state at tip 9: the Tripwire output is unspent, not tripped.
disk = {TRIP: 5, ("a", 0): 7}
block10 = [("t10", [TRIP, ("a", 0)], 2)]          # spends the Tripwire output
cache = {}
connect_block(cache, block10, 10)                   # dirty entries: TRIP, a:0, t10:0, t10:1, MARKER
dirty = list(cache.items())
assert MARKER in cache

lost = 0; total = 0
for order in itertools.permutations(dirty):
    for crash_after in range(1, len(order)):        # partial batches of one entry; crash between
        total += 1
        db = dict(disk)
        for k, v in order[:crash_after]:
            if v is None: db.pop(k, None)
            else: db[k] = v
        # Restart: head blocks = [10, 9] -> ReplayBlocks rolls forward block 10.
        replay = {}
        view = dict(db)
        rollforward_block(view, block10, 10)
        if not tripped(view): lost += 1
print(f"crash points modelled: {total}")
print(f"crash points after which replay leaves the Tripwire untripped: {lost}")
print(f"fraction: {lost/total:.3f}")
# Contrast: replaying with ConnectBlock-like logic would always restore it.
view = dict(disk); connect_block(view, block10, 10); print("ConnectBlock-style replay tripped:", tripped(view))
