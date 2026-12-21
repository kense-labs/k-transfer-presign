namespace transfer_presign;
import std;
import .internal.transfer_presign_core;

struct PresignResult {
    ok:         bool = false,
    rc:         i64  = 0,
    expires_at: i64  = 0,
    signature:  u64  = 0,
}

inline fn presign_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported_presign_method"; }
    if rc == 2 { return "invalid_bucket_key_or_secret"; }
    if rc == 3 { return "invalid_expiry_duration"; }
    return "unknown_presign_error";
}

inline fn sign_url(
    method:      const u8[:],
    bucket:      const u8[:],
    key:         const u8[:],
    secret:      const u8[:],
    now_sec:     i64,
    expires_sec: i64,
    url_out:     u8[>..]&,
) -> PresignResult {
    if !transfer_presign_core::valid_method(method) {
        return PresignResult { ok: false, rc: 1, .. };
    }
    if !transfer_presign_core::valid_bucket(bucket) || key.len == 0 || secret.len < 8 || now_sec < 0 {
        return PresignResult { ok: false, rc: 2, .. };
    }
    if expires_sec < 1 || expires_sec > 604800 {
        return PresignResult { ok: false, rc: 3, .. };
    }
    let exp_at = now_sec + expires_sec;
    let sig = transfer_presign_core::sign_token(secret, method, bucket, key, exp_at);
    url_out.clear();
    url_out.append("https://");
    url_out.append(bucket);
    url_out.append(".obj.local/");
    url_out.append(key);
    url_out.append("?sig=");
    transfer_presign_core::append_hex64(sig, url_out);
    return PresignResult { ok: true, rc: 0, expires_at: exp_at, signature: sig };
}
