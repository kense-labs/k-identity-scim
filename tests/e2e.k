import std;
import identity_scim from "..";

fn main() {
    // 01: create user then deactivate with optimistic ETag version=1
    var dir = identity_scim::new_directory();
    let r1 = identity_scim::sync_user(dir, "ext-1", "alice@k.io", true, 0);
    assert(r1.ok && r1.created && r1.version == 1 && r1.active);
    let r2 = identity_scim::sync_user(dir, "ext-1", "alice@k.io", false, 1);
    assert(r2.ok && !r2.created && r2.version == 2 && !r2.active);

    // 02: diagnostics for stale version, duplicate create, bad username
    let e1 = identity_scim::sync_user(dir, "ext-1", "alice@k.io", true, 1);
    assert(!e1.ok && e1.rc == 2 && identity_scim::scim_diagnostic(e1.rc) == "version_conflict_precondition_failed");
    let e2 = identity_scim::sync_user(dir, "ext-1", "alice@k.io", true, 0);
    assert(!e2.ok && e2.rc == 2);
    let e3 = identity_scim::sync_user(dir, "ext-2", "ab", true, 0);
    assert(!e3.ok && e3.rc == 1 && identity_scim::scim_diagnostic(e3.rc) == "invalid_external_id_or_username");

    // 03: isolated replay
    let r3 = identity_scim::sync_user(dir, "ext-1", "alice@k.io", true, 2);
    assert(r3.ok && r3.version == 3 && r3.active);
    // diagnostic coverage
    assert(identity_scim::scim_diagnostic(0) == "ok");
    assert(identity_scim::scim_diagnostic(1) == "invalid_external_id_or_username");
    assert(identity_scim::scim_diagnostic(2) == "version_conflict_precondition_failed");
    assert(identity_scim::scim_diagnostic(3) == "scim_directory_full");
    assert(identity_scim::scim_diagnostic(99) == "unknown_scim_error");
    assert(identity_scim::scim_diagnostic(-1) == "unknown_scim_error");
    // edge coverage
    let e4 = identity_scim::sync_user(dir, "ext-new", "bob@k.io", true, 1);
    assert(!e4.ok && e4.rc == 2);
    var full_dir = identity_scim::new_directory();
    full_dir.count = 16;
    let e5 = identity_scim::sync_user(full_dir, "ext-17", "bob@k.io", true, 0);
    assert(!e5.ok && e5.rc == 3 && identity_scim::scim_diagnostic(e5.rc) == "scim_directory_full");
    print("E2E OK");
}
