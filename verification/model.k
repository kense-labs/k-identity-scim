import std;
import identity_scim from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for exists in 2 {
        for exp_ver in 4 {
            for act in 2 {
                var dir = identity_scim::new_directory();
                if exists == 1 {
                    assert(identity_scim::sync_user(dir, "u1", "alice", true, 0).ok);
                    assert(identity_scim::sync_user(dir, "u1", "alice", true, 1).ok); // now version == 2
                }
                let r = identity_scim::sync_user(dir, "u1", "alice", act == 1, exp_ver);
                let exp = if exists == 0 { exp_ver == 0 } else { exp_ver == 2 };
                let post = if exp {
                    r.rc == 0 && r.created == (exists == 0) && r.version == (if exists == 0 { 1 } else { 3 }) && r.active == (act == 1)
                } else {
                    r.rc == 2 && dir.count == exists
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
