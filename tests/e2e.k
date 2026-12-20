import std;
import transfer_presign from "..";

fn main() {
    // 01: valid presigned GET URL with deterministic signature
    var u1: u8[>..] = [];
    let r1 = transfer_presign::sign_url("GET", "my-bucket", "a/b.bin", "supersecretkey", 1000, 3600, u1);
    assert(r1.ok && r1.expires_at == 4600 && r1.signature != 0 && u1.len > 30);

    // 02: diagnostics for bad method, >7d expiry, bad bucket
    var keep = str("keep");
    let e1 = transfer_presign::sign_url("DELETE", "my-bucket", "a.bin", "supersecretkey", 1000, 300, keep);
    assert(!e1.ok && e1.rc == 1 && transfer_presign::presign_diagnostic(e1.rc) == "unsupported_presign_method" && keep[..] == "keep");
    let e2 = transfer_presign::sign_url("GET", "my-bucket", "a.bin", "supersecretkey", 1000, 604801, keep);
    assert(!e2.ok && e2.rc == 3 && transfer_presign::presign_diagnostic(e2.rc) == "invalid_expiry_duration");
    let e3 = transfer_presign::sign_url("GET", "Bad_B", "a.bin", "supersecretkey", 1000, 300, keep);
    assert(!e3.ok && e3.rc == 2 && transfer_presign::presign_diagnostic(e3.rc) == "invalid_bucket_key_or_secret");

    // 03: deterministic replay matches
    var u2: u8[>..] = [];
    let r2 = transfer_presign::sign_url("GET", "my-bucket", "a/b.bin", "supersecretkey", 1000, 3600, u2);
    assert(r2.ok && r2.signature == r1.signature && u1[..] == u2[..]);
    // diagnostic coverage
    assert(transfer_presign::presign_diagnostic(0) == "ok");
    assert(transfer_presign::presign_diagnostic(1) == "unsupported_presign_method");
    assert(transfer_presign::presign_diagnostic(2) == "invalid_bucket_key_or_secret");
    assert(transfer_presign::presign_diagnostic(3) == "invalid_expiry_duration");
    assert(transfer_presign::presign_diagnostic(99) == "unknown_presign_error");
    assert(transfer_presign::presign_diagnostic(-1) == "unknown_presign_error");
    print("E2E OK");
}
