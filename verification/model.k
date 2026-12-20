import std;
import transfer_presign from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let methods = ["GET", "PUT", "DELETE"];
    let exps = [0, 1, 3600, 604800, 604801];
    let bkts = ["ok-bkt", "no"];
    for mi in 3 {
        for ei in 5 {
            for bi in 2 {
                var u = str("keep");
                let r = transfer_presign::sign_url(methods[mi], bkts[bi], "k.dat", "secret_1234", 100, exps[ei], u);
                let exp = mi < 2 && bi == 0 && exps[ei] >= 1 && exps[ei] <= 604800;
                let post = if exp {
                    r.rc == 0 && r.expires_at == 100 + exps[ei] && u[..] != "keep"
                } else {
                    r.rc != 0 && u[..] == "keep"
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
