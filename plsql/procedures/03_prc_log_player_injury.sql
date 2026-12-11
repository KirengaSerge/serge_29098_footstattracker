/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE PROCEDURE prc_log_player_injury (
    p_in_player_id     IN  injury_records.player_id%TYPE,
    p_in_match_id      IN  injury_records.match_id%TYPE,
    p_in_injury_date   IN  injury_records.injury_date%TYPE,
    p_in_injury_type   IN  injury_records.injury_type%TYPE,
    p_in_recovery_days IN  injury_records.expected_recovery_days%TYPE,
    p_out_injury_id    OUT injury_records.injury_id%TYPE
) IS
    v_player_cnt NUMBER := 0;
BEGIN
    IF p_in_player_id IS NULL OR TRIM(p_in_injury_type) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20060, 'Player ID and injury type are required.');
    END IF;

    IF NVL(p_in_recovery_days, -1) < 0 THEN
        RAISE_APPLICATION_ERROR(-20061, 'Expected recovery days cannot be negative.');
    END IF;

    SELECT COUNT(*) INTO v_player_cnt FROM players WHERE player_id = p_in_player_id;
    IF v_player_cnt = 0 THEN
        RAISE_APPLICATION_ERROR(-20062, 'Player ID ' || p_in_player_id || ' does not exist.');
    END IF;

    SAVEPOINT sp_injury_log;

    INSERT INTO injury_records (
        player_id, match_id, injury_date, injury_type,
        expected_recovery_days, status
    )
    VALUES (
        p_in_player_id,
        p_in_match_id,
        NVL(p_in_injury_date, TRUNC(SYSDATE)),
        TRIM(p_in_injury_type),
        NVL(p_in_recovery_days, 0),
        'Active/Injured'
    )
    RETURNING injury_id INTO p_out_injury_id;

    INSERT INTO audit_log (player_id, action_type, table_name, db_username, details)
    VALUES (
        p_in_player_id,
        'LOG_INJURY',
        'INJURY_RECORDS',
        USER,
        'Injury ID ' || p_out_injury_id || ' (' || TRIM(p_in_injury_type) || '); recovery=' || NVL(p_in_recovery_days, 0) || 'd'
    );

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_injury_log;
        RAISE_APPLICATION_ERROR(-20069, 'Failed to log injury record: ' || SQLERRM);
END prc_log_player_injury;
/