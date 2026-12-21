namespace identity_scim;
import std;
import .internal.identity_scim_core;

struct ScimDirectory {
    ext_hashes: u64[16]  = [0; 16],
    versions:   i64[16]  = [0; 16],
    active:     bool[16] = [false; 16],
    count:      i64      = 0,
}

struct SyncResult {
    ok:      bool = false,
    rc:      i64  = 0,
    created: bool = false,
    version: i64  = 0,
    active:  bool = false,
}

fn new_directory() -> ScimDirectory {
    return ScimDirectory { .. };
}

fn scim_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_external_id_or_username"; }
    if rc == 2 { return "version_conflict_precondition_failed"; }
    if rc == 3 { return "scim_directory_full"; }
    return "unknown_scim_error";
}

// expected_ver == 0 creates new user (or rejects if exists); >0 updates matching version.
fn sync_user(
    st:           ScimDirectory&,
    external_id:  const u8[:],
    username:     const u8[:],
    set_active:   bool,
    expected_ver: i64,
) -> SyncResult {
    if external_id.len == 0 || !identity_scim_core::valid_username(username) || expected_ver < 0 {
        return SyncResult { ok: false, rc: 1, .. };
    }
    let eh = identity_scim_core::hash_str(external_id);
    var idx: i64 = -1;
    for i in st.count {
        if st.ext_hashes[(i) & 15] == eh { idx = i; break; }
    }
    if idx < 0 {
        if expected_ver != 0 {
            return SyncResult { ok: false, rc: 2, .. };
        }
        if st.count >= 16 {
            return SyncResult { ok: false, rc: 3, .. };
        }
        st.ext_hashes[(st.count) & 15] = eh;
        st.versions[(st.count) & 15] = 1;
        st.active[(st.count) & 15] = set_active;
        st.count += 1;
        return SyncResult { ok: true, rc: 0, created: true, version: 1, active: set_active };
    }
    if st.versions[idx] != expected_ver {
        return SyncResult { ok: false, rc: 2, version: st.versions[(idx) & 15], active: st.active[(idx) & 15], .. };
    }
    st.versions[(idx) & 15] += 1;
    st.active[(idx) & 15] = set_active;
    return SyncResult { ok: true, rc: 0, created: false, version: st.versions[(idx) & 15], active: set_active };
}
