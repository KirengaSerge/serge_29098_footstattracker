/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE FUNCTION fn_chk_player_eligible (
    p_in_player_id IN players.player_id%TYPE
) RETURN VARCHAR2 IS
    v_exists     NUMBER := 0;
    v_active_cnt NUMBER := 0;
    e_no_player  EXCEPTION;
BEGIN
    IF p_in_player_id IS NULL THEN
        RAISE e_no_player;
    END IF;

    SELECT COUNT(*)
    INTO v_exists
    FROM players
    WHERE player_id = p_in_player_id;

    IF v_exists = 0 THEN
        RAISE e_no_player;
    END IF;

    SELECT COUNT(*)
    INTO v_active_cnt
    FROM injury_records
    WHERE player_id = p_in_player_id
      AND status IN ('Active/Injured', 'Under Observation');

    IF v_active_cnt > 0 THEN
        RETURN 'INELIGIBLE';
    ELSE
        RETURN 'ELIGIBLE';
    END IF;
EXCEPTION
    WHEN e_no_player THEN
        RAISE_APPLICATION_ERROR(-20020, 'Player ID ' || NVL(TO_CHAR(p_in_player_id), 'NULL') || ' does not exist.');
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20029, 'Error in fn_chk_player_eligible: ' || SQLERRM);
END fn_chk_player_eligible;
/