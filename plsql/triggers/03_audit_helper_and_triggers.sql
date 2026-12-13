/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE PROCEDURE prc_log_dml_attempt (
    p_in_table_name IN operation_audit_log.table_name%TYPE,
    p_in_dml_op     IN operation_audit_log.dml_operation%TYPE,
    p_in_status     IN operation_audit_log.status%TYPE,
    p_in_reason     IN operation_audit_log.reason%TYPE
) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO operation_audit_log (
        db_username, event_timestamp, table_name, dml_operation, status, reason
    )
    VALUES (
        USER, SYSTIMESTAMP, p_in_table_name, p_in_dml_op, p_in_status, SUBSTR(p_in_reason, 1, 300)
    );
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20101, 'Audit log write error: ' || SQLERRM);
END prc_log_dml_attempt;
/

-- Simple statement-level trigger on MATCHES
CREATE OR REPLACE TRIGGER trg_matches_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON matches
DECLARE
    v_op         operation_audit_log.dml_operation%TYPE;
    v_restricted VARCHAR2(1);
    v_reason     VARCHAR2(300);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    v_restricted := fn_is_restricted_day(SYSDATE, v_reason);
    IF v_restricted = 'Y' THEN
        prc_log_dml_attempt('MATCHES', v_op, 'DENIED', v_reason);
        RAISE_APPLICATION_ERROR(-20110, v_reason);
    END IF;

    prc_log_dml_attempt('MATCHES', v_op, 'ALLOWED', v_reason);
END trg_matches_dml_guard;
/

-- Simple statement-level trigger on INJURY_RECORDS
CREATE OR REPLACE TRIGGER trg_injury_records_dml_guard
BEFORE INSERT OR UPDATE OR DELETE ON injury_records
DECLARE
    v_op         operation_audit_log.dml_operation%TYPE;
    v_restricted VARCHAR2(1);
    v_reason     VARCHAR2(300);
BEGIN
    IF INSERTING THEN v_op := 'INSERT';
    ELSIF UPDATING THEN v_op := 'UPDATE';
    ELSE v_op := 'DELETE';
    END IF;

    v_restricted := fn_is_restricted_day(SYSDATE, v_reason);
    IF v_restricted = 'Y' THEN
        prc_log_dml_attempt('INJURY_RECORDS', v_op, 'DENIED', v_reason);
        RAISE_APPLICATION_ERROR(-20111, v_reason);
    END IF;

    prc_log_dml_attempt('INJURY_RECORDS', v_op, 'ALLOWED', v_reason);
END trg_injury_records_dml_guard;
/

-- Compound trigger on PLAYER_MATCH_STATS (avoids ORA-04091 mutating table & aggregates per statement)
CREATE OR REPLACE TRIGGER trg_player_match_stats_cmpd
FOR INSERT OR UPDATE OR DELETE ON player_match_stats
COMPOUND TRIGGER
    TYPE t_stat_rec IS RECORD (
        player_id player_match_stats.player_id%TYPE,
        mins      player_match_stats.minutes_played%TYPE
    );
    TYPE t_stat_arr IS TABLE OF t_stat_rec INDEX BY PLS_INTEGER;
    v_rows       t_stat_arr;
    v_op         operation_audit_log.dml_operation%TYPE;
    v_restricted VARCHAR2(1);
    v_reason     VARCHAR2(300);

    BEFORE STATEMENT IS
    BEGIN
        v_rows.DELETE;
        IF INSERTING THEN v_op := 'INSERT';
        ELSIF UPDATING THEN v_op := 'UPDATE';
        ELSE v_op := 'DELETE';
        END IF;

        v_restricted := fn_is_restricted_day(SYSDATE, v_reason);
        IF v_restricted = 'Y' THEN
            prc_log_dml_attempt('PLAYER_MATCH_STATS', v_op, 'DENIED', v_reason);
            RAISE_APPLICATION_ERROR(-20112, v_reason);
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
        v_idx PLS_INTEGER := v_rows.COUNT + 1;
    BEGIN
        IF INSERTING OR UPDATING THEN
            v_rows(v_idx).player_id := :NEW.player_id;
            v_rows(v_idx).mins      := :NEW.minutes_played;
        ELSE
            v_rows(v_idx).player_id := :OLD.player_id;
            v_rows(v_idx).mins      := :OLD.minutes_played;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        prc_log_dml_attempt(
            'PLAYER_MATCH_STATS',
            v_op,
            'ALLOWED',
            v_reason || ' | Rows affected: ' || v_rows.COUNT
        );
    END AFTER STATEMENT;
END trg_player_match_stats_cmpd;
/