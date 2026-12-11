/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE PROCEDURE prc_recalc_batch_workload (
    p_in_min_minutes IN  player_match_stats.minutes_played%TYPE,
    p_out_logged_cnt OUT NUMBER
) IS
    c_threshold CONSTANT NUMBER := NVL(p_in_min_minutes, 85);
    c_limit     CONSTANT PLS_INTEGER := 200;

    CURSOR c_high_workload IS
        SELECT s.stat_id,
               s.player_id,
               s.match_id,
               s.minutes_played,
               s.distance_covered_km,
               s.sprints_count
        FROM player_match_stats s
        WHERE s.minutes_played >= c_threshold;

    TYPE t_stat_tab IS TABLE OF c_high_workload%ROWTYPE;
    v_rows t_stat_tab;
BEGIN
    IF c_threshold < 0 OR c_threshold > 120 THEN
        RAISE_APPLICATION_ERROR(-20070, 'Minute threshold must be between 0 and 120.');
    END IF;

    p_out_logged_cnt := 0;
    SAVEPOINT sp_batch_workload;

    OPEN c_high_workload;
    LOOP
        FETCH c_high_workload BULK COLLECT INTO v_rows LIMIT c_limit;
        EXIT WHEN v_rows.COUNT = 0;

        FORALL i IN 1 .. v_rows.COUNT SAVE EXCEPTIONS
            INSERT INTO audit_log (player_id, action_type, table_name, db_username, details)
            VALUES (
                v_rows(i).player_id,
                'HIGH_WORKLOAD_FLAG',
                'PLAYER_MATCH_STATS',
                USER,
                'Match ' || v_rows(i).match_id || ' stat ' || v_rows(i).stat_id
                || ': mins=' || v_rows(i).minutes_played
                || ', idx=' || fn_calc_workload_index(v_rows(i).minutes_played, v_rows(i).distance_covered_km, v_rows(i).sprints_count)
            );

        p_out_logged_cnt := p_out_logged_cnt + v_rows.COUNT;
    END LOOP;
    CLOSE c_high_workload;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        IF c_high_workload%ISOPEN THEN
            CLOSE c_high_workload;
        END IF;
        ROLLBACK TO sp_batch_workload;
        RAISE_APPLICATION_ERROR(-20079, 'Error in batch workload recalculation: ' || SQLERRM);
END prc_recalc_batch_workload;
/