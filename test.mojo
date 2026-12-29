from std.testing import assert_equal
from windowquota import WindowQuota


def main() raises:
    var q = WindowQuota(2, 100, 2)
    assert_equal(q.allow_at("a", 0), True)
    assert_equal(q.allow_at("a", 10), True)
    assert_equal(q.allow_at("a", 99), False)
    assert_equal(q.allow_at("b", 99), True)
    assert_equal(q.allow_at("c", 99), False)
    assert_equal(q.allow_at("a", 100), True)
    assert_equal(q.allow_at("a", 109), False)
    assert_equal(q.allow_at("a", 110), True)
    assert_equal(q.allow_at("c", 200), True)
    var backwards = False
    try:
        _ = q.allow_at("c", 199)
    except:
        backwards = True
    assert_equal(backwards, True)
    var closed = WindowQuota(0)
    assert_equal(closed.allow("nobody"), False)
    var repeated = WindowQuota(3, 30)
    for i in range(1000):
        assert_equal(repeated.allow_at("client", i), i % 30 < 3)
    var multi = WindowQuota(4, 79, 8)
    var allowed_at = List[Int]()
    var clients = List[Int]()
    for i in range(4096):
        var key = (i * i + 3 * i + i // 7) % 8
        var now = i // 5
        var count = 0
        var j = len(allowed_at)
        while j > 0 and allowed_at[j - 1] > now - 79:
            j -= 1
            if clients[j] == key:
                count += 1
        assert_equal(multi.allow_at(String(key), now), count < 4)
        if count < 4:
            allowed_at.append(now)
            clients.append(key)
    var rejected = False
    try:
        _ = WindowQuota(1, 0)
    except:
        rejected = True
    assert_equal(rejected, True)
    print("windowquota tests passed")
