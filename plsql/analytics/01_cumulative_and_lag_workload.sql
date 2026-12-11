/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
  Business Question: How do cumulative minutes/distance build up per player, and how much did minutes change from the previous match?
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

SELECT p.player_id,
       p.first_name || ' ' || p.last_name AS player_name,
       p.position,
       m.match_date,
       s.minutes_played,
       LAG(s.minutes_played) OVER (PARTITION BY p.player_id ORDER BY m.match_date, m.match_id) AS prev_match_minutes,
       s.minutes_played - LAG(s.minutes_played) OVER (PARTITION BY p.player_id ORDER BY m.match_date, m.match_id) AS delta_minutes,
       SUM(s.minutes_played) OVER (PARTITION BY p.player_id ORDER BY m.match_date, m.match_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_minutes,
       ROUND(SUM(s.distance_covered_km) OVER (PARTITION BY p.player_id ORDER BY m.match_date, m.match_id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2) AS running_distance_km
FROM player_match_stats s
JOIN players p ON s.player_id = p.player_id
JOIN matches m ON s.match_id = m.match_id
ORDER BY p.player_id, m.match_date;