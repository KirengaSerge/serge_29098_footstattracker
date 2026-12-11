/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

-- 1. Check compilation status (expect 0 rows for both)
SELECT object_name, object_type, status
FROM user_objects
WHERE status <> 'VALID';

SELECT name, type, line, position, text
FROM user_errors;

-- 2. Function normal & boundary checks
SELECT fn_calc_workload_index(90, 10.5, 18) AS normal_idx,
       fn_calc_workload_index(0, 0, 0) AS zero_boundary_idx,
       fn_calc_workload_index(120, 14.0, 30) AS max_mins_boundary_idx
FROM dual;

-- 3. Partial transaction rollback proof
SELECT COUNT(*) AS audit_before FROM audit_log;

SAVEPOINT sp_test_rollback;
INSERT INTO audit_log (player_id, action_type, table_name, db_username, details)
VALUES (NULL, 'TEST_ROLLBACK', 'AUDIT_LOG', USER, 'Temporary row for rollback test');
ROLLBACK TO sp_test_rollback;

SELECT COUNT(*) AS audit_after_rollback FROM audit_log;
ROLLBACK;