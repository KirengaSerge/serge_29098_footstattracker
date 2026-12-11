/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE FUNCTION fn_get_active_injury_days (
    p_in_player_id IN players.player_id%TYPE
) RETURN NUMBER IS
    v_total_days injury_records.expected_recovery_days%TYPE := 0;
BEGIN
    IF p_in_player_id IS NULL OR p_in_player_id <= 0 THEN
        RAISE_APPLICATION_ERROR(-20030, 'Valid positive player_id is required.');
    END IF;

    SELECT NVL(SUM(expected_recovery_days), 0)
    INTO v_total_days
    FROM injury_records
    WHERE player_id = p_in_player_id
      AND status IN ('Active/Injured', 'Under Observation');

    RETURN v_total_days;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20039, 'Error in fn_get_active_injury_days: ' || SQLERRM);
END fn_get_active_injury_days;
/