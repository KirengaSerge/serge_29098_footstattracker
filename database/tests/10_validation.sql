/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 10_validation.sql
-- Purpose: Validate row counts, orphan absence, constraint ENABLE/VALIDATED states, and indexes

SELECT 'STG_EUROPEAN_SOCCER_RAW' AS table_name, COUNT(*) AS row_cnt FROM stg_european_soccer_raw
UNION ALL
SELECT 'STG_EUROPEAN_SOCCER_CLEAN', COUNT(*) FROM stg_european_soccer_clean
UNION ALL
SELECT 'TEAMS', COUNT(*) FROM teams
UNION ALL
SELECT 'PLAYERS', COUNT(*) FROM players
UNION ALL
SELECT 'MATCHES', COUNT(*) FROM matches
UNION ALL
SELECT 'MATCH_LINEUPS', COUNT(*) FROM match_lineups
UNION ALL
SELECT 'PLAYER_MATCH_STATS', COUNT(*) FROM player_match_stats
UNION ALL
SELECT 'INJURY_RECORDS', COUNT(*) FROM injury_records
UNION ALL
SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log;

SELECT COUNT(*) AS orphan_stats_players
FROM player_match_stats s
WHERE NOT EXISTS (SELECT 1 FROM players p WHERE p.player_id = s.player_id);

SELECT COUNT(*) AS orphan_lineups_matches
FROM match_lineups l
WHERE NOT EXISTS (SELECT 1 FROM matches m WHERE m.match_id = l.match_id);

SELECT constraint_name,
       constraint_type,
       table_name,
       status,
       validated
FROM user_constraints
WHERE constraint_name NOT LIKE 'SYS_%'
ORDER BY table_name, constraint_name;

SELECT index_name, table_name, tablespace_name, status
FROM user_indexes
WHERE tablespace_name = 'FOOTSTAT_IDX'
ORDER BY table_name, index_name;