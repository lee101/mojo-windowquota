# mojo-windowquota

Small, dependency-free sliding-window rate limiter for a **single serial
request loop** in Mojo. MIT licensed. Tested with Mojo 1.1.0.dev2026081105
on Linux x86-64. Copy `windowquota.mojo` into your source directory, or pass
its parent directory to Mojo using `-I`.

```mojo
from windowquota import WindowQuota

def main() raises:
    var quota = WindowQuota(limit=6, window_ns=60_000_000_000, capacity=1000)
    for i in range(7):
        print(quota.allow("client-17"))  # Six grants followed by one denial.
```

## Semantics

- `allow(key)` samples a monotonic nanosecond clock. `allow_at(key, now)`
  accepts a nonnegative, globally nondecreasing integer timestamp for tests
  and custom clocks. Use one clock per instance.
- A key is allowed fewer than or equal to `limit` grants in the half-open
  interval (now - window, now]. Denials do not extend the window. Limit
  zero always denies. A negative limit, nonpositive capacity or nonpositive
  window raises an error.
- Storage is bounded by the number of keys and grants per key. Supply short,
  bounded-length key strings. The default capacity is 50,000. Once full,
  new keys are denied until expired slots are collected. A sweep runs on
  the first call at least a window after the prior sweep. This conservative
  behavior avoids evicting active users when the key space fills.
- Expiry costs O(limit) worst case per key; periodic sweeps cost O(capacity).
  Use small limits. No background threads or scheduled tasks.
- State is local and lost on restart. Not synchronized, shared between
  processes, or distributed. Provide your own synchronization around access
  or use one serial owner. Identity verification and trusted client address
  selection are the caller's responsibility.

Run `mojo run test.mojo` for boundary, saturation, independent-client,
time-order, configuration and deterministic reference tests.
