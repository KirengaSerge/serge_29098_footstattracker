/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE PROCEDURE prc_record_match_result (
    p_in_match_id   IN     matches.match_id%TYPE,
    p_io_home_score IN OUT matches.home_score%TYPE,
    p_io_away_score IN OUT matches.away_score%TYPE,
    p_out_outcome   OUT    VARCHAR2
) IS
    v_home_id   matches.home_team_id%TYPE;
    v_away_id   matches.away_team_id%TYPE;
    e_bad_score EXCEPTION;
BEGIN
    IF p_in_match_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20040, 'Match ID cannot be NULL.');
    END IF;

    IF p_io_home_score IS NULL OR p_io_away_score IS NULL
       OR p_io_home_score < 0 OR p_io_away_score < 0 THEN
        RAISE e_bad_score;
    END IF;

    SAVEPOINT sp_match_update;

    SELECT home_team_id, away_team_id
    INTO v_home_id, v_away_id
    FROM matches
    WHERE match_id = p_in_match_id;

    UPDATE matches
    SET home_score = p_io_home_score,
        away_score = p_io_away_score
    WHERE match_id = p_in_match_id;

    IF p_io_home_score > p_io_away_score THEN
        p_out_outcome := 'HOME_WIN';
    ELSIF p_io_away_score > p_io_home_score THEN
        p_out_outcome := 'AWAY_WIN';
    ELSE
        p_out_outcome := 'DRAW';
    END IF;

    INSERT INTO audit_log (player_id, action_type, table_name, db_username, details)
    VALUES (
        NULL,
        'UPDATE_RESULT',
        'MATCHES',
        USER,
        'Match ' || p_in_match_id || ' -> ' || p_io_home_score || '-' || p_io_away_score || ' (' || p_out_outcome || ')'
    );

    COMMIT;
EXCEPTION
    WHEN e_bad_score THEN
        p_out_outcome := 'REJECTED';
        RAISE_APPLICATION_ERROR(-20041, 'Home and away scores must be non-negative numbers.');
    WHEN NO_DATA_FOUND THEN
        p_out_outcome := 'NOT_FOUND';
        RAISE_APPLICATION_ERROR(-20042, 'Match ID ' || p_in_match_id || ' was not found.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_match_update;
        p_out_outcome := 'ERROR';
        RAISE_APPLICATION_ERROR(-20049, 'Failed to record match result: ' || SQLERRM);
END prc_record_match_result;
/