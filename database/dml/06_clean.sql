/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 06_clean.sql
-- Purpose: Clean staged data (deduplicate, trim spaces, normalize types/positions/stadiums, impute missing values)

CREATE TABLE stg_european_soccer_clean (
    match_api_id            NUMBER(12) NOT NULL,
    match_date              DATE NOT NULL,
    home_team_api_id        NUMBER(12) NOT NULL,
    home_team               VARCHAR2(120) NOT NULL,
    stadium                 VARCHAR2(140) NOT NULL,
    away_team_api_id        NUMBER(12) NOT NULL,
    away_team               VARCHAR2(120) NOT NULL,
    home_team_goal          NUMBER(3) NOT NULL,
    away_team_goal          NUMBER(3) NOT NULL,
    player_api_id           NUMBER(12) NOT NULL,
    player_name             VARCHAR2(120) NOT NULL,
    birthday                DATE NOT NULL,
    position_std            VARCHAR2(10) NOT NULL,
    minutes_played          NUMBER(3) NOT NULL,
    goals                   NUMBER(2) NOT NULL,
    assists                 NUMBER(2) NOT NULL,
    distance_covered_km     NUMBER(6,2) NOT NULL,
    sprints_count           NUMBER(4) NOT NULL,
    injury_description      VARCHAR2(120),
    recovery_days           NUMBER(4) DEFAULT 0 NOT NULL
) TABLESPACE footstat_data;

INSERT INTO stg_european_soccer_clean (
    match_api_id, match_date, home_team_api_id, home_team, stadium,
    away_team_api_id, away_team, home_team_goal, away_team_goal,
    player_api_id, player_name, birthday, position_std,
    minutes_played, goals, assists, distance_covered_km, sprints_count,
    injury_description, recovery_days
)
WITH normalized_raw AS (
    SELECT DISTINCT
           REGEXP_REPLACE(TRIM(match_api_id), '\.0+$', '') AS match_id_str,
           TRIM(match_date) AS match_date_str,
           REGEXP_REPLACE(TRIM(home_team_api_id), '\.0+$', '') AS home_id_str,
           TRIM(home_team) AS home_team,
           TRIM(stadium) AS stadium,
           REGEXP_REPLACE(TRIM(away_team_api_id), '\.0+$', '') AS away_id_str,
           TRIM(away_team) AS away_team,
           REGEXP_REPLACE(TRIM(home_team_goal), '\.0+$', '') AS h_goal_str,
           REGEXP_REPLACE(TRIM(away_team_goal), '\.0+$', '') AS a_goal_str,
           REGEXP_REPLACE(TRIM(player_api_id), '\.0+$', '') AS player_id_str,
           TRIM(player_name) AS player_name,
           TRIM(birthday) AS birthday_str,
           UPPER(TRIM(preferred_position)) AS pos_raw,
           REGEXP_REPLACE(TRIM(minutes_played), '\.0+$', '') AS mins_str,
           REGEXP_REPLACE(TRIM(goals), '\.0+$', '') AS goals_str,
           REGEXP_REPLACE(TRIM(assists), '\.0+$', '') AS assists_str,
           TRIM(REPLACE(LOWER(distance_covered), 'km', '')) AS dist_str,
           REGEXP_REPLACE(TRIM(high_intensity_sprints), '\.0+$', '') AS sprints_str,
           NULLIF(TRIM(injury_description), '') AS injury_description,
           REGEXP_REPLACE(NVL(NULLIF(TRIM(recovery_days), ''), '0'), '\.0+$', '') AS rec_days_str
    FROM stg_european_soccer_raw
    WHERE TRIM(home_team) IS NOT NULL
      AND TRIM(away_team) IS NOT NULL
      AND TRIM(player_name) IS NOT NULL
      AND LOWER(TRIM(match_api_id)) NOT IN ('match_api_id', 'id', '-')
      AND REGEXP_LIKE(REGEXP_REPLACE(TRIM(match_api_id), '\.0+$', ''), '^[0-9]+$')
      AND REGEXP_LIKE(REGEXP_REPLACE(TRIM(home_team_api_id), '\.0+$', ''), '^[0-9]+$')
      AND REGEXP_LIKE(REGEXP_REPLACE(TRIM(away_team_api_id), '\.0+$', ''), '^[0-9]+$')
      AND REGEXP_LIKE(REGEXP_REPLACE(TRIM(player_api_id), '\.0+$', ''), '^[0-9]+$')
),
typed AS (
    SELECT TO_NUMBER(match_id_str) AS match_api_id,
           COALESCE(
               TO_DATE(SUBSTR(match_date_str, 1, 10) DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD'),
               TO_DATE(SUBSTR(match_date_str, 1, 10) DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY'),
               TO_DATE(SUBSTR(match_date_str, 1, 10) DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY'),
               DATE '2015-10-15'
           ) AS match_date,
           TO_NUMBER(home_id_str) AS home_team_api_id,
           home_team,
           CASE
               WHEN stadium IS NULL OR TRIM(stadium) = '' THEN home_team || ' Stadium'
               WHEN stadium = 'Old Trafford Stadium' THEN 'Old Trafford'
               ELSE stadium
           END AS stadium,
           TO_NUMBER(away_id_str) AS away_team_api_id,
           away_team,
           GREATEST(0, NVL(TO_NUMBER(h_goal_str DEFAULT NULL ON CONVERSION ERROR), 0)) AS home_team_goal,
           GREATEST(0, NVL(TO_NUMBER(a_goal_str DEFAULT NULL ON CONVERSION ERROR), 0)) AS away_team_goal,
           TO_NUMBER(player_id_str) AS player_api_id,
           player_name,
           COALESCE(
               TO_DATE(SUBSTR(birthday_str, 1, 10) DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD'),
               TO_DATE(SUBSTR(birthday_str, 1, 10) DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY'),
               TO_DATE(SUBSTR(birthday_str, 1, 10) DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY'),
               DATE '1990-01-01'
           ) AS birthday,
           CASE
               WHEN pos_raw IN ('GK', 'GOALKEEPER') THEN 'GK'
               WHEN pos_raw IN ('DF', 'DEF', 'DEFENDER', 'CB', 'LB', 'RB') THEN 'DF'
               WHEN pos_raw IN ('FW', 'FWD', 'FORWARD', 'ST', 'CF', 'LW', 'RW') THEN 'FW'
               ELSE 'MF'
           END AS position_std,
           LEAST(120, GREATEST(0, NVL(TO_NUMBER(mins_str DEFAULT NULL ON CONVERSION ERROR), 0))) AS minutes_played,
           GREATEST(0, NVL(TO_NUMBER(goals_str DEFAULT NULL ON CONVERSION ERROR), 0)) AS goals,
           GREATEST(0, NVL(TO_NUMBER(assists_str DEFAULT NULL ON CONVERSION ERROR), 0)) AS assists,
           TO_NUMBER(NULLIF(dist_str, '') DEFAULT NULL ON CONVERSION ERROR) AS dist_num,
           GREATEST(0, NVL(TO_NUMBER(sprints_str DEFAULT NULL ON CONVERSION ERROR), 0)) AS sprints_count,
           injury_description,
           GREATEST(0, NVL(TO_NUMBER(rec_days_str DEFAULT NULL ON CONVERSION ERROR), 0)) AS recovery_days
    FROM normalized_raw
)
SELECT match_api_id,
       match_date,
       home_team_api_id,
       home_team,
       stadium,
       away_team_api_id,
       away_team,
       home_team_goal,
       away_team_goal,
       player_api_id,
       player_name,
       birthday,
       position_std,
       minutes_played,
       goals,
       assists,
       ROUND(NVL(dist_num, NVL(AVG(dist_num) OVER (PARTITION BY position_std), 8.50)), 2) AS distance_covered_km,
       sprints_count,
       injury_description,
       recovery_days
FROM typed;

COMMIT;
