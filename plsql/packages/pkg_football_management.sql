/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE PACKAGE pkg_football_management AS
    c_max_match_minutes CONSTANT NUMBER := 120;

    FUNCTION fn_calc_workload_index (
        p_in_minutes  IN player_match_stats.minutes_played%TYPE,
        p_in_distance IN player_match_stats.distance_covered_km%TYPE,
        p_in_sprints  IN player_match_stats.sprints_count%TYPE
    ) RETURN NUMBER;

    FUNCTION fn_chk_player_eligible (
        p_in_player_id IN players.player_id%TYPE
    ) RETURN VARCHAR2;

    FUNCTION fn_get_active_injury_days (
        p_in_player_id IN players.player_id%TYPE
    ) RETURN NUMBER;

    PROCEDURE prc_record_match_result (
        p_in_match_id   IN     matches.match_id%TYPE,
        p_io_home_score IN OUT matches.home_score%TYPE,
        p_io_away_score IN OUT matches.away_score%TYPE,
        p_out_outcome   OUT    VARCHAR2
    );

    PROCEDURE prc_record_player_stat (
        p_in_match_id       IN     player_match_stats.match_id%TYPE,
        p_in_player_id      IN     player_match_stats.player_id%TYPE,
        p_in_minutes        IN     player_match_stats.minutes_played%TYPE,
        p_in_goals          IN     player_match_stats.goals%TYPE,
        p_in_assists        IN     player_match_stats.assists%TYPE,
        p_in_distance_km    IN     player_match_stats.distance_covered_km%TYPE,
        p_in_sprints        IN     player_match_stats.sprints_count%TYPE,
        p_io_workload_score IN OUT NUMBER,
        p_out_stat_id       OUT    player_match_stats.stat_id%TYPE
    );

    PROCEDURE prc_log_player_injury (
        p_in_player_id     IN  injury_records.player_id%TYPE,
        p_in_match_id      IN  injury_records.match_id%TYPE,
        p_in_injury_date   IN  injury_records.injury_date%TYPE,
        p_in_injury_type   IN  injury_records.injury_type%TYPE,
        p_in_recovery_days IN  injury_records.expected_recovery_days%TYPE,
        p_out_injury_id    OUT injury_records.injury_id%TYPE
    );

    PROCEDURE prc_recalc_batch_workload (
        p_in_min_minutes IN  player_match_stats.minutes_played%TYPE,
        p_out_logged_cnt OUT NUMBER
    );
END pkg_football_management;
/

CREATE OR REPLACE PACKAGE BODY pkg_football_management AS
    -- Private helper subprogram (hidden from external callers)
    PROCEDURE prc_write_audit (
        p_in_player_id   IN audit_log.player_id%TYPE,
        p_in_action_type IN audit_log.action_type%TYPE,
        p_in_table_name  IN audit_log.table_name%TYPE,
        p_in_details     IN audit_log.details%TYPE
    ) IS
    BEGIN
        INSERT INTO audit_log (player_id, action_type, table_name, db_username, details)
        VALUES (p_in_player_id, p_in_action_type, p_in_table_name, USER, p_in_details);
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20080, 'Audit write failed: ' || SQLERRM);
    END prc_write_audit;

    FUNCTION fn_calc_workload_index (
        p_in_minutes  IN player_match_stats.minutes_played%TYPE,
        p_in_distance IN player_match_stats.distance_covered_km%TYPE,
        p_in_sprints  IN player_match_stats.sprints_count%TYPE
    ) RETURN NUMBER IS
    BEGIN
        RETURN SERGE_ADMIN.fn_calc_workload_index(p_in_minutes, p_in_distance, p_in_sprints);
    END fn_calc_workload_index;

    FUNCTION fn_chk_player_eligible (
        p_in_player_id IN players.player_id%TYPE
    ) RETURN VARCHAR2 IS
    BEGIN
        RETURN SERGE_ADMIN.fn_chk_player_eligible(p_in_player_id);
    END fn_chk_player_eligible;

    FUNCTION fn_get_active_injury_days (
        p_in_player_id IN players.player_id%TYPE
    ) RETURN NUMBER IS
    BEGIN
        RETURN SERGE_ADMIN.fn_get_active_injury_days(p_in_player_id);
    END fn_get_active_injury_days;

    PROCEDURE prc_record_match_result (
        p_in_match_id   IN     matches.match_id%TYPE,
        p_io_home_score IN OUT matches.home_score%TYPE,
        p_io_away_score IN OUT matches.away_score%TYPE,
        p_out_outcome   OUT    VARCHAR2
    ) IS
    BEGIN
        SERGE_ADMIN.prc_record_match_result(p_in_match_id, p_io_home_score, p_io_away_score, p_out_outcome);
    END prc_record_match_result;

    PROCEDURE prc_record_player_stat (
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
    BEGIN
        SERGE_ADMIN.prc_record_player_stat(
            p_in_match_id, p_in_player_id, p_in_minutes, p_in_goals, p_in_assists,
            p_in_distance_km, p_in_sprints, p_io_workload_score, p_out_stat_id
        );
    END prc_record_player_stat;

    PROCEDURE prc_log_player_injury (
        p_in_player_id     IN  injury_records.player_id%TYPE,
        p_in_match_id      IN  injury_records.match_id%TYPE,
        p_in_injury_date   IN  injury_records.injury_date%TYPE,
        p_in_injury_type   IN  injury_records.injury_type%TYPE,
        p_in_recovery_days IN  injury_records.expected_recovery_days%TYPE,
        p_out_injury_id    OUT injury_records.injury_id%TYPE
    ) IS
    BEGIN
        SERGE_ADMIN.prc_log_player_injury(
            p_in_player_id, p_in_match_id, p_in_injury_date,
            p_in_injury_type, p_in_recovery_days, p_out_injury_id
        );
    END prc_log_player_injury;

    PROCEDURE prc_recalc_batch_workload (
        p_in_min_minutes IN  player_match_stats.minutes_played%TYPE,
        p_out_logged_cnt OUT NUMBER
    ) IS
    BEGIN
        SERGE_ADMIN.prc_recalc_batch_workload(p_in_min_minutes, p_out_logged_cnt);
        prc_write_audit(NULL, 'BATCH_RUN', 'PKG_FOOTBALL_MANAGEMENT', 'Batch workload completed; min_mins=' || NVL(p_in_min_minutes, 85));
        COMMIT;
    END prc_recalc_batch_workload;
END pkg_football_management;
/