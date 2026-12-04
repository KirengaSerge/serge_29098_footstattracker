/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project Name: Football Match Performance & Player Injury Risk Management System
  Script: 03_tablespaces.sql - Create PDB admin user and grant DBA role
*/
CREATE TABLESPACE footstat_data
  DATAFILE 'footstat_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;
CREATE TABLESPACE footstat_idx
  DATAFILE 'footstat_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;
CREATE TEMPORARY TABLESPACE footstat_temp
  TEMPFILE 'footstat_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;
ALTER USER serge_admin
  DEFAULT TABLESPACE footstat_data
  TEMPORARY TABLESPACE footstat_temp;
ALTER USER serge_admin QUOTA UNLIMITED ON footstat_data;
ALTER USER serge_admin QUOTA UNLIMITED ON footstat_idx;