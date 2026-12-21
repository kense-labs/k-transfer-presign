namespace transfer_presign_core;
import std;

inline fn valid_bucket(b: const u8[:]) -> bool {
    if b.len < 3 || b.len > 63 { return false; }
    for i in b.len {
        let c = b[i];
        let ok = (c >= 97 && c <= 122) || (c >= 48 && c <= 57) || c == 45;
        if !ok { return false; }
    }
    return b[0] != 45 && b[b.len - 1] != 45;
}

inline fn valid_method(m: const u8[:]) -> bool {
    return m == "GET" || m == "PUT" || m == "HEAD";
}

inline fn sign_token(secret: const u8[:], method: const u8[:], bucket: const u8[:], key: const u8[:], exp_at: i64) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in secret.len { h = (h ^ (secret[i] as u64)) * 1099511628211; }
    for i in method.len { h = (h ^ (method[i] as u64)) * 1099511628211; }
    for i in bucket.len { h = (h ^ (bucket[i] as u64)) * 1099511628211; }
    for i in key.len { h = (h ^ (key[i] as u64)) * 1099511628211; }
    h = (h ^ (exp_at as u64)) * 1099511628211;
    return h;
}

inline fn hex_lower(v: u64) -> u8 {
    let n = (v & 15) as i64;
    return if n < 10 { (48 + n) as u8 } else { (87 + n) as u8 };
}

inline fn append_hex64(v: u64, out: u8[>..]&) {
    var i: i64 = 15;
    while i >= 0 {
        out.push(hex_lower(v >> ((i * 4) as u64)));
        i -= 1;
    }
}
