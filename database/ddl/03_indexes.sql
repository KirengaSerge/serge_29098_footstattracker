/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 03_indexes.sql
-- Purpose: Create indexes on FKs, filtered/sorted columns, composite key, and function-based expression in FOOTSTAT_IDX

-- Foreign key indexes (prevents full table scans & locks on parent deletes)
CREATE INDEX idx_players_team_id ON players (team_id) TABLESPACE footstat_idx;
CREATE INDEX idx_matches_home_team_id ON matches (home_team_id) TABLESPACE footstat_idx;
CREATE INDEX idx_matches_away_team_id ON matches (away_team_id) TABLESPACE footstat_idx;
CREATE INDEX idx_lineups_match_id ON match_lineups (match_id) TABLESPACE footstat_idx;
CREATE INDEX idx_lineups_player_id ON match_lineups (player_id) TABLESPACE footstat_idx;
CREATE INDEX idx_stats_match_id ON player_match_stats (match_id) TABLESPACE footstat_idx;
CREATE INDEX idx_stats_player_id ON player_match_stats (player_id) TABLESPACE footstat_idx;
CREATE INDEX idx_injury_player_id ON injury_records (player_id) TABLESPACE footstat_idx;
CREATE INDEX idx_injury_match_id ON injury_records (match_id) TABLESPACE footstat_idx;
CREATE INDEX idx_audit_player_id ON audit_log (player_id) TABLESPACE footstat_idx;

-- Filter / sort indexes
CREATE INDEX idx_matches_match_date ON matches (match_date) TABLESPACE footstat_idx;
CREATE INDEX idx_audit_action_timestamp ON audit_log (action_timestamp) TABLESPACE footstat_idx;

-- Composite index for player injury status lookups
CREATE INDEX idx_injury_player_status ON injury_records (player_id, status) TABLESPACE footstat_idx;

-- Function-based index for case-insensitive player name lookups
CREATE INDEX idx_players_upper_name ON players (UPPER(last_name), UPPER(first_name)) TABLESPACE footstat_idx;

-- Execution plan comparison demo for idx_stats_player_id
EXPLAIN PLAN FOR
SELECT player_id, COUNT(*) AS appearances, SUM(minutes_played) AS total_mins
FROM player_match_stats
WHERE player_id = 1
GROUP BY player_id;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);