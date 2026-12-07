/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 04_views.sql
-- Purpose: Create relational reporting view, summary GROUP BY view, and protected READ ONLY view

-- 1. Reporting view joining multiple tables into a readable match & player performance view
CREATE OR REPLACE VIEW vw_match_performance_report AS
SELECT m.match_id,
       m.match_date,
       ht.team_name AS home_team,
       at.team_name AS away_team,
       m.home_score || ' - ' || m.away_score AS scoreline,
       p.player_id,
       p.first_name || ' ' || p.last_name AS player_name,
       p.position,
       s.minutes_played,
       s.goals,
       s.assists,
       s.distance_covered_km,
       s.sprints_count
FROM player_match_stats s
JOIN matches m ON s.match_id = m.match_id
JOIN players p ON s.player_id = p.player_id
JOIN teams ht ON m.home_team_id = ht.team_id
JOIN teams at ON m.away_team_id = at.team_id;

-- 2. Summary view using GROUP BY for squad workload and injury counts per team
CREATE OR REPLACE VIEW vw_team_workload_summary AS
SELECT t.team_id,
       t.team_name,
       COUNT(DISTINCT p.player_id) AS squad_size,
       NVL(SUM(s.minutes_played), 0) AS total_minutes_played,
       ROUND(NVL(AVG(s.distance_covered_km), 0), 2) AS avg_distance_km,
       NVL(SUM(s.goals), 0) AS total_goals,
       (SELECT COUNT(*)
        FROM injury_records ir
        JOIN players p2 ON ir.player_id = p2.player_id
        WHERE p2.team_id = t.team_id
          AND ir.status = 'Active/Injured') AS active_injuries
FROM teams t
LEFT JOIN players p ON t.team_id = p.team_id
LEFT JOIN player_match_stats s ON p.player_id = s.player_id
GROUP BY t.team_id, t.team_name;

-- 3. Protected view using WITH READ ONLY to safeguard active injury surveillance data
CREATE OR REPLACE VIEW vw_active_injuries_ro AS
SELECT ir.injury_id,
       p.player_id,
       p.first_name || ' ' || p.last_name AS player_name,
       p.position,
       t.team_name,
       ir.injury_date,
       ir.injury_type,
       ir.expected_recovery_days,
       ir.status
FROM injury_records ir
JOIN players p ON ir.player_id = p.player_id
JOIN teams t ON p.team_id = t.team_id
WHERE ir.status IN ('Active/Injured', 'Under Observation')
WITH READ ONLY;