/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 08_constraint_tests.sql
-- Purpose: Demonstrate constraint enforcement across PK, FK, UNIQUE, CHECK, NOT NULL, and DEFAULT

INSERT INTO teams (team_id, team_name, stadium)
SELECT team_id, 'Duplicate PK Club', 'Test Arena' FROM teams WHERE ROWNUM = 1;

INSERT INTO teams (team_name, stadium)
SELECT team_name, 'Another Stadium' FROM teams WHERE ROWNUM = 1;

INSERT INTO players (team_id, first_name, last_name, date_of_birth, position)
VALUES (999999, 'Ghost', 'Player', DATE '1995-01-01', 'FW');

INSERT INTO players (team_id, first_name, last_name, date_of_birth, position)
SELECT team_id, 'Invalid', 'Pos', DATE '1995-01-01', 'ST' FROM teams WHERE ROWNUM = 1;

INSERT INTO teams (team_name, stadium)
VALUES (NULL, 'Missing Name Stadium');

INSERT INTO matches (home_team_id, away_team_id, match_date)
SELECT t1.team_id, t2.team_id, DATE '2026-12-05'
FROM teams t1 JOIN teams t2 ON t1.team_id <> t2.team_id
WHERE ROWNUM = 1;

SELECT match_id, home_score, away_score FROM matches WHERE match_date = DATE '2026-12-05';
ROLLBACK;