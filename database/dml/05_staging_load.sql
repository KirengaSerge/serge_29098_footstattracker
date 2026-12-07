/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Course: INSY 8311 - Database Development with PL/SQL (AUCA)
  Project: Football Match Performance & Player Injury Risk Management System (footstat)
*/
-- Script: 05_staging_load.sql
-- Purpose: Create raw text staging table and load european_soccer_raw_extract.csv (662 raw rows)
CREATE TABLE stg_european_soccer_raw (
    match_api_id            VARCHAR2(100),
    match_date              VARCHAR2(100),
    home_team_api_id        VARCHAR2(100),
    home_team               VARCHAR2(150),
    stadium                 VARCHAR2(150),
    away_team_api_id        VARCHAR2(100),
    away_team               VARCHAR2(150),
    home_team_goal          VARCHAR2(50),
    away_team_goal          VARCHAR2(50),
    player_api_id           VARCHAR2(100),
    player_name             VARCHAR2(150),
    birthday                VARCHAR2(100),
    preferred_position      VARCHAR2(50),
    minutes_played          VARCHAR2(50),
    goals                   VARCHAR2(50),
    assists                 VARCHAR2(50),
    distance_covered        VARCHAR2(60),
    high_intensity_sprints  VARCHAR2(60),
    injury_description      VARCHAR2(200),
    recovery_days           VARCHAR2(50)
) TABLESPACE footstat_data;