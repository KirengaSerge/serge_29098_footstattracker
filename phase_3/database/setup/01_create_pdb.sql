/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project Name: Football Match Performance & Player Injury Risk Management System
  Script: 01_create_pdb.sql - Create, open, and save PDB state
*/
ALTER SESSION SET CONTAINER = CDB$ROOT;
CREATE PLUGGABLE DATABASE i_29098_serge_footstattracker_db
  FILE_NAME_CONVERT = ('C:\APP\SERGE\PRODUCT\ORADATA\FREE','C:\APP\SERGE\PRODUCT\ORADATA\FREE\i_29098_serge_footstattracker_db');
  ALTER PLUGGABLE DATABASE i_29098_serge_footstattracker_db OPEN READ WRITE;
  ALTER PLUGGABLE DATABASE i_29098_serge_footstattracker_db SAVE STATE;
  SHOW PDBS;