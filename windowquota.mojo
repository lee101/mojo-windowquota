"""Bounded exact sliding window limiter for one serial request loop."""

from std.collections import Dict
from std.time import perf_counter_ns


struct WindowQuota(Movable):
    var _limit: Int
    var _window: Int
    var _capacity: Int
    var _last: Int
    var _sweep: Int
    var _hits: Dict[String, List[Int]]

    def __init__(out self, limit: Int, window_ns: Int = 60_000_000_000, capacity: Int = 50000) raises:
        if limit < 0 or window_ns <= 0 or capacity <= 0:
            raise Error("invalid quota configuration")
        self._limit = limit
        self._window = window_ns
        self._capacity = capacity
        self._last = 0
        self._sweep = 0
        self._hits = Dict[String, List[Int]]()

    def allow(mut self, key: String) raises -> Bool:
        return self.allow_at(key, Int(perf_counter_ns()))

    def allow_at(mut self, key: String, now: Int) raises -> Bool:
        if now < self._last:
            raise Error("timestamp moved backwards")
        self._last = now
        if self._limit == 0:
            return False
        var cutoff = now - self._window
        if cutoff >= self._sweep:
            self._sweep = now
            var expired = List[String]()
            for stored in self._hits:
                ref timestamps = self._hits[stored]
                if timestamps[len(timestamps) - 1] <= cutoff:
                    expired.append(stored)
            for old in expired:
                _ = self._hits.pop(old)
        if key not in self._hits:
            if len(self._hits) >= self._capacity:
                return False
            self._hits[key] = List[Int]()
        ref hits = self._hits[key]
        var first = 0
        while first < len(hits) and hits[first] <= cutoff:
            first += 1
        if first:
            for i in range(first, len(hits)):
                hits[i - first] = hits[i]
            for _ in range(first):
                _ = hits.pop()
        if len(hits) >= self._limit:
            return False
        hits.append(now)
        return True
