/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

-- All attempts ordered by most recent
SELECT audit_id,
       db_username,
       TO_CHAR(event_timestamp, 'YYYY-MM-DD HH24:MI:SS.FF2') AS event_time,
       table_name,
       dml_operation,
       status,
       reason
FROM operation_audit_log
ORDER BY audit_id DESC;

-- Summary of ALLOWED vs DENIED by table and operation
SELECT table_name,
       dml_operation,
       status,
       COUNT(*) AS attempt_count
FROM operation_audit_log
GROUP BY table_name, dml_operation, status
ORDER BY table_name, dml_operation, status;