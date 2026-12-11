/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE PROCEDURE prc_record_player_stat (
    p_in_match_id       IN     player_match_stats.match_id%TYPE,
    p_in_player_id      IN     player_match_stats.player_id%TYPE,
    p_in_minutes        IN     player_match_stats.minutes_played%TYPE,
    p_in_goals          IN     player_match_stats.goals%TYPE,
    p_in_assists        IN     player_match_stats.assists%TYPE,
    p_in_distance_km    IN     player_match_stats.distance_covered_km%TYPE,
    p_in_sprints        IN     player_match_stats.sprints_count%TYPE,
    p_io_workload_score IN OUT NUMBER,
    p_out_stat_id       OUT    player_match_stats.stat_id%TYPE
) IS
    v_chk_match   NUMBER := 0;
    v_chk_player  NUMBER := 0;
    e_bad_minutes EXCEPTION;
    e_bad_stats   EXCEPTION;
BEGIN
    IF p_in_minutes IS NULL OR p_in_minutes < 0 OR p_in_minutes > 120 THEN
        RAISE e_bad_minutes;
    END IF;

    IF NVL(p_in_goals, 0) < 0 OR NVL(p_in_assists, 0) < 0
       OR NVL(p_in_distance_km, 0) < 0 OR NVL(p_in_sprints, 0) < 0 THEN
        RAISE e_bad_stats;
    END IF;

    SELECT COUNT(*) INTO v_chk_match FROM matches WHERE match_id = p_in_match_id;
    IF v_chk_match = 0 THEN
        RAISE_APPLICATION_ERROR(-20050, 'Match ID ' || p_in_match_id || ' does not exist.');
    END IF;

    SELECT COUNT(*) INTO v_chk_player FROM players WHERE player_id = p_in_player_id;
    IF v_chk_player = 0 THEN
        RAISE_APPLICATION_ERROR(-20051, 'Player ID ' || p_in_player_id || ' does not exist.');
    END IF;

    SAVEPOINT sp_stat_insert;

    INSERT INTO player_match_stats (
        match_id, player_id, minutes_played, goals, assists,
        distance_covered_km, sprints_count
    )
    VALUES (
        p_in_match_id, p_in_player_id, p_in_minutes,
        NVL(p_in_goals, 0), NVL(p_in_assists, 0),
        p_in_distance_km, p_in_sprints
    )
    RETURNING stat_id INTO p_out_stat_id;

    p_io_workload_score := NVL(p_io_workload_score, 0) + fn_calc_workload_index(p_in_minutes, p_in_distance_km, p_in_sprints);

    INSERT INTO audit_log (player_id, action_type, table_name, db_username, details)
    VALUES (
        p_in_player_id,
        'INSERT_STAT',
        'PLAYER_MATCH_STATS',
        USER,
        'Stat ID ' || p_out_stat_id || ' for match ' || p_in_match_id || '; cumulative workload=' || p_io_workload_score
    );

    COMMIT;
EXCEPTION
    WHEN e_bad_minutes THEN
        RAISE_APPLICATION_ERROR(-20052, 'Minutes played must be between 0 and 120.');
    WHEN e_bad_stats THEN
        RAISE_APPLICATION_ERROR(-20053, 'Goals, assists, distance, and sprints cannot be negative.');
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO sp_stat_insert;
        RAISE_APPLICATION_ERROR(-20054, 'Stats already exist for player ' || p_in_player_id || ' in match ' || p_in_match_id || '.');
    WHEN OTHERS THEN
        ROLLBACK TO sp_stat_insert;
        RAISE_APPLICATION_ERROR(-20059, 'Error in prc_record_player_stat: ' || SQLERRM);
END prc_record_player_stat;
/