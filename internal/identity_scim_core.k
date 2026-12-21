namespace identity_scim_core;
import std;

inline fn hash_str(s: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in s.len { h = (h ^ (s[i] as u64)) * 1099511628211; }
    return h;
}

inline fn valid_username(u: const u8[:]) -> bool {
    if u.len < 3 || u.len > 64 { return false; }
    for i in u.len {
        let c = u[i];
        if c <= 32 || c >= 127 { return false; }
    }
    return true;
}
