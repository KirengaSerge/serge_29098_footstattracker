/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 09_cascade_tests.sql
-- Purpose: Demonstrate ON DELETE CASCADE, ON DELETE SET NULL, and NO ACTION behaviors

INSERT INTO matches (home_team_id, away_team_id, match_date, home_score, away_score)
SELECT t1.team_id, t2.team_id, DATE '2026-11-01', 2, 1
FROM teams t1 JOIN teams t2 ON t1.team_id <> t2.team_id
WHERE ROWNUM = 1;

INSERT INTO player_match_stats (match_id, player_id, minutes_played, goals, assists, distance_covered_km, sprints_count)
SELECT m.match_id, p.player_id, 90, 1, 0, 10.5, 22
FROM matches m CROSS JOIN (SELECT player_id FROM players WHERE ROWNUM = 1) p
WHERE m.match_date = DATE '2026-11-01';

DELETE FROM matches WHERE match_date = DATE '2026-11-01';
SELECT COUNT(*) AS remaining_stats_for_deleted_match
FROM player_match_stats
WHERE match_id NOT IN (SELECT match_id FROM matches);

INSERT INTO matches (home_team_id, away_team_id, match_date, home_score, away_score)
SELECT t1.team_id, t2.team_id, DATE '2026-11-02', 1, 1
FROM teams t1 JOIN teams t2 ON t1.team_id <> t2.team_id
WHERE ROWNUM = 1;

INSERT INTO injury_records (player_id, match_id, injury_date, injury_type, expected_recovery_days, status)
SELECT p.player_id, m.match_id, DATE '2026-11-02', 'Calf Strain', 10, 'Cleared'
FROM matches m CROSS JOIN (SELECT player_id FROM players WHERE ROWNUM = 1) p
WHERE m.match_date = DATE '2026-11-02';

DELETE FROM matches WHERE match_date = DATE '2026-11-02';
SELECT injury_id, match_id, injury_type
FROM injury_records
WHERE injury_date = DATE '2026-11-02';

DELETE FROM teams WHERE team_id = (SELECT team_id FROM players WHERE ROWNUM = 1);

ROLLBACK;