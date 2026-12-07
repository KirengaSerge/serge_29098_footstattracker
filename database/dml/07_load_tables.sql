/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 07_load_tables.sql
-- Purpose: Populate 3NF target tables in parent-to-child order from stg_european_soccer_clean

INSERT INTO teams (team_name, stadium, coach_name)
SELECT team_name, MAX(stadium) AS stadium, 'Squad Manager'
FROM (
    SELECT DISTINCT home_team AS team_name, stadium
    FROM stg_european_soccer_clean
    UNION ALL
    SELECT DISTINCT away_team AS team_name, away_team || ' Stadium' AS stadium
    FROM stg_european_soccer_clean
) t
WHERE NOT EXISTS (
    SELECT 1 FROM teams existing WHERE existing.team_name = t.team_name
)
GROUP BY team_name;

INSERT INTO players (team_id, first_name, last_name, date_of_birth, position)
SELECT DISTINCT
       tm.team_id,
       REGEXP_SUBSTR(s.player_name, '^\S+') AS first_name,
       COALESCE(REGEXP_SUBSTR(s.player_name, '\S+$'), s.player_name) AS last_name,
       s.birthday,
       s.position_std
FROM stg_european_soccer_clean s
JOIN teams tm ON tm.team_name = s.home_team
WHERE NOT EXISTS (
    SELECT 1
    FROM players p
    WHERE p.first_name = REGEXP_SUBSTR(s.player_name, '^\S+')
      AND p.last_name = COALESCE(REGEXP_SUBSTR(s.player_name, '\S+$'), s.player_name)
      AND p.date_of_birth = s.birthday
);

INSERT INTO matches (home_team_id, away_team_id, match_date, home_score, away_score)
SELECT DISTINCT
       ht.team_id,
       at.team_id,
       s.match_date,
       s.home_team_goal,
       s.away_team_goal
FROM stg_european_soccer_clean s
JOIN teams ht ON ht.team_name = s.home_team
JOIN teams at ON at.team_name = s.away_team
WHERE ht.team_id <> at.team_id
  AND NOT EXISTS (
      SELECT 1
      FROM matches m
      WHERE m.home_team_id = ht.team_id
        AND m.away_team_id = at.team_id
        AND m.match_date = s.match_date
  );

INSERT INTO match_lineups (match_id, player_id, squad_role, clearance_status)
SELECT DISTINCT
       m.match_id,
       p.player_id,
       CASE WHEN s.minutes_played >= 60 THEN 'Starter' ELSE 'Substitute' END AS squad_role,
       'Cleared' AS clearance_status
FROM stg_european_soccer_clean s
JOIN teams ht ON ht.team_name = s.home_team
JOIN teams at ON at.team_name = s.away_team
JOIN matches m ON m.home_team_id = ht.team_id
             AND m.away_team_id = at.team_id
             AND m.match_date = s.match_date
JOIN players p ON p.first_name = REGEXP_SUBSTR(s.player_name, '^\S+')
              AND p.last_name = COALESCE(REGEXP_SUBSTR(s.player_name, '\S+$'), s.player_name)
              AND p.date_of_birth = s.birthday
WHERE NOT EXISTS (
    SELECT 1
    FROM match_lineups ml
    WHERE ml.match_id = m.match_id
      AND ml.player_id = p.player_id
);

INSERT INTO player_match_stats (
    match_id, player_id, minutes_played, goals, assists,
    distance_covered_km, sprints_count
)
SELECT DISTINCT
       m.match_id,
       p.player_id,
       s.minutes_played,
       s.goals,
       s.assists,
       s.distance_covered_km,
       s.sprints_count
FROM stg_european_soccer_clean s
JOIN teams ht ON ht.team_name = s.home_team
JOIN teams at ON at.team_name = s.away_team
JOIN matches m ON m.home_team_id = ht.team_id
             AND m.away_team_id = at.team_id
             AND m.match_date = s.match_date
JOIN players p ON p.first_name = REGEXP_SUBSTR(s.player_name, '^\S+')
              AND p.last_name = COALESCE(REGEXP_SUBSTR(s.player_name, '\S+$'), s.player_name)
              AND p.date_of_birth = s.birthday
WHERE NOT EXISTS (
    SELECT 1
    FROM player_match_stats pms
    WHERE pms.match_id = m.match_id
      AND pms.player_id = p.player_id
);

INSERT INTO injury_records (
    player_id, match_id, injury_date, injury_type,
    expected_recovery_days, status
)
SELECT DISTINCT
       p.player_id,
       m.match_id,
       s.match_date,
       s.injury_description,
       s.recovery_days,
       'Active/Injured'
FROM stg_european_soccer_clean s
JOIN teams ht ON ht.team_name = s.home_team
JOIN teams at ON at.team_name = s.away_team
JOIN matches m ON m.home_team_id = ht.team_id
             AND m.away_team_id = at.team_id
             AND m.match_date = s.match_date
JOIN players p ON p.first_name = REGEXP_SUBSTR(s.player_name, '^\S+')
              AND p.last_name = COALESCE(REGEXP_SUBSTR(s.player_name, '\S+$'), s.player_name)
              AND p.date_of_birth = s.birthday
WHERE s.injury_description IS NOT NULL;

COMMIT;