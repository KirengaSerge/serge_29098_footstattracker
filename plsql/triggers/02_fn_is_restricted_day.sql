/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_in_check_date IN DATE DEFAULT TRUNC(SYSDATE),
    p_out_reason    OUT VARCHAR2
) RETURN VARCHAR2 IS
    v_eff_date         DATE := TRUNC(NVL(p_in_check_date, SYSDATE));
    v_day_iso          VARCHAR2(1);
    v_next_month_start DATE := TRUNC(ADD_MONTHS(v_eff_date, 1), 'MM');
    v_next_month_end   DATE := LAST_DAY(ADD_MONTHS(v_eff_date, 1));
    v_holiday_cnt      NUMBER := 0;
    v_holiday_name     holidays.holiday_name%TYPE;
BEGIN
    -- ISO day of week: 1 = Monday .. 5 = Friday, 6 = Saturday, 7 = Sunday (NLS-independent)
    v_day_iso := TO_CHAR(v_eff_date, 'FMID', 'NLS_DATE_LANGUAGE=AMERICAN');

    IF v_day_iso IN ('1', '2', '3', '4', '5') THEN
        p_out_reason := 'DML blocked: ' || TO_CHAR(v_eff_date, 'Day', 'NLS_DATE_LANGUAGE=AMERICAN') || ' is a weekday (Mon-Fri).';
        RETURN 'Y';
    END IF;

    -- Check if v_eff_date matches an active holiday in the upcoming calendar month
    -- ADD_MONTHS + LAST_DAY handles month-end and Dec -> Jan year rollover cleanly
    SELECT COUNT(*)
    INTO v_holiday_cnt
    FROM holidays
    WHERE is_active = 'Y'
      AND TRUNC(holiday_date) = v_eff_date
      AND TRUNC(holiday_date) BETWEEN v_next_month_start AND v_next_month_end;

    IF v_holiday_cnt > 0 THEN
        SELECT holiday_name
        INTO v_holiday_name
        FROM holidays
        WHERE is_active = 'Y'
          AND TRUNC(holiday_date) = v_eff_date
          AND ROWNUM = 1;

        p_out_reason := 'DML blocked: ' || TO_CHAR(v_eff_date, 'YYYY-MM-DD') || ' is a public holiday in the upcoming month (' || v_holiday_name || ').';
        RETURN 'Y';
    END IF;

    p_out_reason := 'Permitted: ' || TO_CHAR(v_eff_date, 'YYYY-MM-DD') || ' is not a restricted weekday or upcoming-month holiday.';
    RETURN 'N';
EXCEPTION
    WHEN OTHERS THEN
        p_out_reason := 'Restriction check failed: ' || SQLERRM;
        RAISE_APPLICATION_ERROR(-20100, 'Error in fn_is_restricted_day: ' || SQLERRM);
END fn_is_restricted_day;
/