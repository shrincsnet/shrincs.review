# Own clean-room POSIX model of FileStateStore reserve order (state.rs L264-346):
# lock create_new, read .state, write .tmp+fsync, rename, fsync dir, unlink lock.
# No contributor/upstream code executed.
import os, tempfile, pathlib
KEY="ab"*48
def reserve(store):
    lock=store/f"{KEY}.lock"; fd=os.open(lock, os.O_WRONLY|os.O_CREAT|os.O_EXCL); os.close(fd)
    try:
        content=(store/f"{KEY}.state").read_text().strip()
        counter=int(content.removeprefix("next="))
        tmp=store/f"{KEY}.tmp"
        with open(tmp,"w") as f: f.write(f"next={counter+1}\n"); f.flush(); os.fsync(f.fileno())
        os.rename(tmp, store/f"{KEY}.state")
        dfd=os.open(store, os.O_RDONLY); os.fsync(dfd); os.close(dfd)
        return counter
    finally:
        lock.unlink(missing_ok=True)
with tempfile.TemporaryDirectory() as td:
    base=pathlib.Path(td); parent=base/"parent"; real=base/"real"; other=base/"other"
    for d in (parent,real,other): d.mkdir()
    # Real state: counters 0..4 already spent. Other dir: stale copy at next=2.
    (real/f"{KEY}.state").write_text("next=5\n")
    (other/f"{KEY}.state").write_text("next=2\n")
    store=parent/"store"; store.symlink_to(real, target_is_directory=True)
    print("control read via store:", (store/f"{KEY}.state").read_text().strip())
    # Swap uses only entries in parent plus the other directory; real/ is never opened by the swap.
    store.unlink(); store.symlink_to(other, target_is_directory=True)
    got=reserve(store)
    print("reserve after swap returned:", got)
    print("real .state afterwards:", (real/f"{KEY}.state").read_text().strip())
    print("other .state afterwards:", (other/f"{KEY}.state").read_text().strip())
    assert got==2 and (real/f"{KEY}.state").read_text().strip()=="next=5"
    print("RESULT: stale counter 2 returned again; real directory untouched")
