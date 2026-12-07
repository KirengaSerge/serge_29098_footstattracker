/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: queries.sql
-- Purpose: Test JOINs, GROUP BY aggregations, subqueries, and views

SELECT p.player_id,
       p.first_name || ' ' || p.last_name AS player_name,
       t.team_name,
       COUNT(s.stat_id) AS matches_played,
       SUM(s.goals) AS total_goals,
       SUM(s.assists) AS total_assists,
       SUM(s.sprints_count) AS total_sprints
FROM player_match_stats s
JOIN players p ON s.player_id = p.player_id
JOIN teams t ON p.team_id = t.team_id
GROUP BY p.player_id, p.first_name, p.last_name, t.team_name
ORDER BY total_goals DESC, total_sprints DESC;

SELECT p.position,
       COUNT(*) AS stat_records,
       ROUND(AVG(s.minutes_played), 1) AS avg_minutes,
       ROUND(AVG(s.distance_covered_km), 2) AS avg_distance_km,
       ROUND(AVG(s.sprints_count), 1) AS avg_sprints
FROM player_match_stats s
JOIN players p ON s.player_id = p.player_id
GROUP BY p.position
ORDER BY avg_sprints DESC;

SELECT p.first_name || ' ' || p.last_name AS player_name,
       ROUND(AVG(s.distance_covered_km), 2) AS player_avg_km
FROM player_match_stats s
JOIN players p ON s.player_id = p.player_id
GROUP BY p.player_id, p.first_name, p.last_name
HAVING AVG(s.distance_covered_km) > (
    SELECT AVG(distance_covered_km) FROM player_match_stats
)
ORDER BY player_avg_km DESC;

SELECT * FROM vw_match_performance_report WHERE ROWNUM <= 10;
SELECT * FROM vw_team_workload_summary ORDER BY team_name;
SELECT * FROM vw_active_injuries_ro WHERE ROWNUM <= 10;