# Phase V — PL/SQL Development Design (`footstatTracker`)
**Author:** Kirenga Ngamije Serge | **Student ID:** 29098 | **Group:** I | **Course:** INSY 8311 (AUCA)  
**Project:** Football Match Performance & Player Injury Risk Management System (`footstatTracker`)  
**Target PDB & Schema:** `I_29098_SERGE_FOOTSTATTRACKER_DB` / `SERGE_ADMIN`

## Naming Conventions
* **Procedures:** `prc_<action>_<entity>` (e.g., `prc_record_player_stat`)
* **Functions:** `fn_<calc|chk|get>_<subject>` (e.g., `fn_calc_workload_index`, `fn_chk_player_eligible`, `fn_get_active_injury_days`)
* **Packages:** `pkg_<domain>_management` (e.g., `pkg_football_management`)
* **Explicit Cursors:** `c_<purpose>` (e.g., `c_high_workload`)
* **Exceptions:** `e_<condition>` (e.g., `e_bad_minutes`, `e_bad_score`)
* **Parameters:** `p_in_<name>`, `p_out_<name>`, `p_io_<name>`
* **Local Variables:** `v_<name>` (anchored with `%TYPE` / `%ROWTYPE`)

*Why a convention matters:* Consistent prefixes make object type, parameter direction (`IN`, `OUT`, `IN OUT`), and variable scope immediately clear during development, debugging, and grading.

---

## Design Questions & Answers

1. **Business problems solved & why logic lives in the database:**
   * `prc_record_match_result`: Records match scores, computes match outcome (`HOME_WIN`, `AWAY_WIN`, `DRAW`), and logs an audit entry.
   * `prc_record_player_stat`: Validates match performance metrics, inserts player stats, updates cumulative workload (`IN OUT`), and logs an audit entry.
   * `prc_log_player_injury`: Logs a new injury record (`INJURY_RECORDS`) and writes an audit entry (`AUDIT_LOG`).
   * `prc_recalc_batch_workload`: Uses an explicit cursor with `BULK COLLECT` and `FORALL` to flag high-workload match appearances in bulk.
   * `fn_calc_workload_index`: Calculates a weighted workload score from minutes played, distance covered, and sprints.
   * `fn_chk_player_eligible`: Checks whether a player is currently `ELIGIBLE` or `INELIGIBLE` based on active/observation injuries.
   * `fn_get_active_injury_days`: Returns total expected recovery days for a player's active/observation injuries.
   * Keeping these rules in PL/SQL enforces data integrity centrally across clients, minimizes network round-trips during bulk processing, and keeps multi-step writes atomic.

2. **Surviving column data type or size changes:**
   * Variables, cursors, and parameters use `%TYPE` and `%ROWTYPE` anchored to the underlying table columns instead of hardcoded types or lengths.

3. **Avoiding hardcoded magic values:**
   * Thresholds and limits (such as max match minutes `120`, bulk fetch size `200`, and workload weights) are stored in named constants (`CONSTANT`) rather than repeated literals.

4. **Oracle errors & user-friendly messages:**
   * Subprograms handle predefined exceptions (`NO_DATA_FOUND`, `VALUE_ERROR`, `DUP_VAL_ON_INDEX`, `OTHERS`) and user-defined exceptions, raising clear messages via `RAISE_APPLICATION_ERROR (-20010 .. -20099, ...)`.

5. **Where `COMMIT` happens (`COMMIT`, `ROLLBACK`, `SAVEPOINT`):**
   * Each write procedure sets a `SAVEPOINT` before child/audit inserts, rolls back `TO <savepoint>` if an error occurs, and commits only when the full unit of work succeeds. Test scripts end with `ROLLBACK` so test data does not pollute the database.

6. **Window functions—business meaning & decisions:**
   * Cumulative minutes and distance per player (`SUM(...) OVER (PARTITION BY player_id ORDER BY match_date ...)`): tracks fatigue accumulation to guide rotation and rest.
   * Previous-match minutes and delta (`LAG(...) OVER (PARTITION BY player_id ORDER BY match_date)`): flags sharp workload jumps between fixtures.
   * Within-team minute ranking (`DENSE_RANK() OVER (PARTITION BY team_name ORDER BY total_minutes DESC)`): identifies heaviest-used squad members per club.
   * Chronological match goal trend (`LAG`, `LEAD`, and rolling average): monitors scoring tempo across matches.

7. **Proving all objects compiled without errors:**
   * Run `SELECT object_name, object_type, status FROM user_objects WHERE status <> 'VALID';` and `SELECT name, type, line, position, text FROM user_errors;`—both must return no rows.

8. **Recording tests & proving rollback on partial failure:**
   * Each test records ID, inputs, expected result/error code, actual result/error code, and pass/fail status. A `SAVEPOINT` + forced error + `ROLLBACK TO` + count check proves partial changes are undone.
