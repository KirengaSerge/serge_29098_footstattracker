/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE FUNCTION fn_calc_workload_index (
    p_in_minutes  IN player_match_stats.minutes_played%TYPE,
    p_in_distance IN player_match_stats.distance_covered_km%TYPE,
    p_in_sprints  IN player_match_stats.sprints_count%TYPE
) RETURN NUMBER IS
    c_min_weight    CONSTANT NUMBER := 1.0;
    c_dist_weight   CONSTANT NUMBER := 4.5;
    c_sprint_weight CONSTANT NUMBER := 0.4;
    v_mins          player_match_stats.minutes_played%TYPE := NVL(p_in_minutes, 0);
    v_dist          player_match_stats.distance_covered_km%TYPE := NVL(p_in_distance, 0);
    v_sprints       player_match_stats.sprints_count%TYPE := NVL(p_in_sprints, 0);
    e_bad_input     EXCEPTION;
BEGIN
    IF v_mins < 0 OR v_mins > 120 OR v_dist < 0 OR v_sprints < 0 THEN
        RAISE e_bad_input;
    END IF;

    RETURN ROUND((v_mins * c_min_weight) + (v_dist * c_dist_weight) + (v_sprints * c_sprint_weight), 2);
EXCEPTION
    WHEN e_bad_input THEN
        RAISE_APPLICATION_ERROR(-20010, 'Invalid workload inputs: minutes must be 0..120, distance and sprints must be >= 0.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20011, 'Numeric value error in fn_calc_workload_index.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20019, 'Unexpected error in fn_calc_workload_index: ' || SQLERRM);
END fn_calc_workload_index;
/