/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
  Business Question: How does each match's total goal count compare with the previous, next, and rolling 3-match average?
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

SELECT match_id,
       match_date,
       (home_score + away_score) AS total_goals,
       LAG(home_score + away_score) OVER (ORDER BY match_date, match_id) AS prev_match_goals,
       LEAD(home_score + away_score) OVER (ORDER BY match_date, match_id) AS next_match_goals,
       ROUND(AVG(home_score + away_score) OVER (ORDER BY match_date, match_id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS rolling_3_match_avg_goals
FROM matches
ORDER BY match_date, match_id;