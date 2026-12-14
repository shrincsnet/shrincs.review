#!/usr/bin/env python3
"""Clean-room POSIX reproduction of shrincsnet/bdk-dev (88a2202a)
FileStateStore::reserve leaking <key>.lock when writing KeyState::Exhausted fails
past capacity (counter == None), and mark_exhausted leaving <key>.lock behind.

Mirrors src/shrincs/state.rs L260-352.
"""
import os, tempfile

class LockedError(Exception): pass
class IoError(Exception): pass

class FileStateStore:
    def __init__(self, d: str):
        self.dir = d
    def path(self, key: str, ext: str) -> str:
        return os.path.join(self.dir, f"{key}.{ext}")
    def lock(self, key: str) -> str:
        lp = self.path(key, "lock")
        try:
            fd = os.open(lp, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
            os.close(fd)
            return lp
        except FileExistsError:
            raise LockedError(lp)
    def read(self, key: str):
        sp = self.path(key, "state")
        if not os.path.exists(sp):
            return None
        txt = open(sp, "r").read().strip()
        if txt == "exhausted":
            return ("Exhausted", None)
        assert txt.startswith("next=")
        return ("Next", int(txt[5:]))
    def write(self, key: str, state, fail_write: bool = False):
        if fail_write:
            raise IoError("simulated ENOSPC / EROFS / dir-sync failure")
        tp = self.path(key, "tmp")
        sp = self.path(key, "state")
        body = "exhausted\n" if state[0] == "Exhausted" else f"next={state[1]}\n"
        with open(tp, "w") as f:
            f.write(body)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tp, sp)
    def reserve(self, key: str, capacity: int, fail_write: bool = False):
        lock_path = self.lock(key)
        keep_lock = False
        try:
            st = self.read(key)
            if st is None or st[0] == "Exhausted":
                return None
            n = st[1]
            if n < capacity:
                next_state = ("Exhausted", None) if n + 1 >= capacity else ("Next", n + 1)
                counter = n
            else:
                next_state = ("Exhausted", None)
                counter = None
            try:
                self.write(key, next_state, fail_write=fail_write)
            except IoError:
                keep_lock = True
                raise
            return counter
        finally:
            if not keep_lock and os.path.exists(lock_path):
                os.unlink(lock_path)
    def mark_exhausted(self, key: str):
        self.write(key, ("Exhausted", None), fail_write=False)

def main():
    key = "aa" * 48
    with tempfile.TemporaryDirectory(prefix="bdk_lock_trap_") as td:
        store = FileStateStore(td)
        store.write(key, ("Next", 4))
        try:
            store.reserve(key, capacity=4, fail_write=True)
            raise AssertionError("expected IoError")
        except IoError:
            pass
        assert os.path.exists(store.path(key, "lock"))
        try:
            store.reserve(key, capacity=4, fail_write=False)
            raise AssertionError("expected LockedError")
        except LockedError:
            pass
        store.mark_exhausted(key)
        assert store.read(key) == ("Exhausted", None)
        try:
            store.reserve(key, capacity=4, fail_write=False)
            raise AssertionError("expected LockedError even after mark_exhausted()")
        except LockedError:
            pass
        print("PASS: reserve() leaked .lock on failed Exhausted write with counter==None,")
        print("      trapping stateless fallback in Locked even after mark_exhausted().")

if __name__ == "__main__":
    main()
