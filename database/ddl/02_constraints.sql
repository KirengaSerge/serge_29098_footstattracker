/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 02_constraints.sql
-- Purpose: Add named PK, FK, UNIQUE, and CHECK constraints with ENABLE VALIDATE

-- Primary Keys
ALTER TABLE teams ADD CONSTRAINT pk_teams PRIMARY KEY (team_id) ENABLE VALIDATE;
ALTER TABLE players ADD CONSTRAINT pk_players PRIMARY KEY (player_id) ENABLE VALIDATE;
ALTER TABLE matches ADD CONSTRAINT pk_matches PRIMARY KEY (match_id) ENABLE VALIDATE;
ALTER TABLE match_lineups ADD CONSTRAINT pk_match_lineups PRIMARY KEY (lineup_id) ENABLE VALIDATE;
ALTER TABLE player_match_stats ADD CONSTRAINT pk_player_match_stats PRIMARY KEY (stat_id) ENABLE VALIDATE;
ALTER TABLE injury_records ADD CONSTRAINT pk_injury_records PRIMARY KEY (injury_id) ENABLE VALIDATE;
ALTER TABLE audit_log ADD CONSTRAINT pk_audit_log PRIMARY KEY (log_id) ENABLE VALIDATE;

-- Unique Constraints
ALTER TABLE teams ADD CONSTRAINT uq_teams_team_name UNIQUE (team_name) ENABLE VALIDATE;
ALTER TABLE match_lineups ADD CONSTRAINT uq_match_lineups_player UNIQUE (match_id, player_id) ENABLE VALIDATE;
ALTER TABLE player_match_stats ADD CONSTRAINT uq_stats_match_player UNIQUE (match_id, player_id) ENABLE VALIDATE;

-- Check Constraints
ALTER TABLE players ADD CONSTRAINT ck_players_position
    CHECK (position IN ('GK', 'DF', 'MF', 'FW')) ENABLE VALIDATE;

ALTER TABLE matches ADD CONSTRAINT ck_matches_teams
    CHECK (home_team_id <> away_team_id) ENABLE VALIDATE;
ALTER TABLE matches ADD CONSTRAINT ck_matches_home_score
    CHECK (home_score >= 0) ENABLE VALIDATE;
ALTER TABLE matches ADD CONSTRAINT ck_matches_away_score
    CHECK (away_score >= 0) ENABLE VALIDATE;

ALTER TABLE match_lineups ADD CONSTRAINT ck_lineups_squad_role
    CHECK (squad_role IN ('Starter', 'Substitute')) ENABLE VALIDATE;
ALTER TABLE match_lineups ADD CONSTRAINT ck_lineups_clearance
    CHECK (clearance_status IN ('Cleared', 'Medical Override')) ENABLE VALIDATE;

ALTER TABLE player_match_stats ADD CONSTRAINT ck_stats_minutes_played
    CHECK (minutes_played BETWEEN 0 AND 120) ENABLE VALIDATE;
ALTER TABLE player_match_stats ADD CONSTRAINT ck_stats_goals
    CHECK (goals >= 0) ENABLE VALIDATE;
ALTER TABLE player_match_stats ADD CONSTRAINT ck_stats_assists
    CHECK (assists >= 0) ENABLE VALIDATE;
ALTER TABLE player_match_stats ADD CONSTRAINT ck_stats_distance_km
    CHECK (distance_covered_km IS NULL OR distance_covered_km >= 0) ENABLE VALIDATE;
ALTER TABLE player_match_stats ADD CONSTRAINT ck_stats_sprints_count
    CHECK (sprints_count IS NULL OR sprints_count >= 0) ENABLE VALIDATE;

ALTER TABLE injury_records ADD CONSTRAINT ck_injury_recovery_days
    CHECK (expected_recovery_days >= 0) ENABLE VALIDATE;
ALTER TABLE injury_records ADD CONSTRAINT ck_injury_status
    CHECK (status IN ('Active/Injured', 'Under Observation', 'Cleared')) ENABLE VALIDATE;

-- Foreign Keys with explicit referential actions
ALTER TABLE players ADD CONSTRAINT fk_players_team
    FOREIGN KEY (team_id) REFERENCES teams (team_id) ENABLE VALIDATE;

ALTER TABLE matches ADD CONSTRAINT fk_matches_home_team
    FOREIGN KEY (home_team_id) REFERENCES teams (team_id) ENABLE VALIDATE;
ALTER TABLE matches ADD CONSTRAINT fk_matches_away_team
    FOREIGN KEY (away_team_id) REFERENCES teams (team_id) ENABLE VALIDATE;

ALTER TABLE match_lineups ADD CONSTRAINT fk_lineups_match
    FOREIGN KEY (match_id) REFERENCES matches (match_id) ON DELETE CASCADE ENABLE VALIDATE;
ALTER TABLE match_lineups ADD CONSTRAINT fk_lineups_player
    FOREIGN KEY (player_id) REFERENCES players (player_id) ENABLE VALIDATE;

ALTER TABLE player_match_stats ADD CONSTRAINT fk_stats_match
    FOREIGN KEY (match_id) REFERENCES matches (match_id) ON DELETE CASCADE ENABLE VALIDATE;
ALTER TABLE player_match_stats ADD CONSTRAINT fk_stats_player
    FOREIGN KEY (player_id) REFERENCES players (player_id) ENABLE VALIDATE;

ALTER TABLE injury_records ADD CONSTRAINT fk_injury_player
    FOREIGN KEY (player_id) REFERENCES players (player_id) ENABLE VALIDATE;
ALTER TABLE injury_records ADD CONSTRAINT fk_injury_match
    FOREIGN KEY (match_id) REFERENCES matches (match_id) ON DELETE SET NULL ENABLE VALIDATE;

ALTER TABLE audit_log ADD CONSTRAINT fk_audit_player
    FOREIGN KEY (player_id) REFERENCES players (player_id) ON DELETE SET NULL ENABLE VALIDATE;