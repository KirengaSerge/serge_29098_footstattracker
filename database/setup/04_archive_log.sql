/*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project Name: Football Match Performance & Player Injury Risk Management System
  Script: 04_archive_log.sql - Check and configure ARCHIVELOG mode (CDB-level)
*/
/*
  Archive logging protects redo data across the entire database instance for point-in-time recovery.
  In Oracle multitenant architecture, redo logs and archivelog mode are managed at the CDB level,
  not independently per PDB. Enabling ARCHIVELOG requires SYSDBA privileges and restarting the CDB
  instance; do not run shutdown/startup commands on a shared lab server.
*/
ALTER SESSION SET CONTAINER = CDB$ROOT;
ARCHIVE LOG LIST;
SELECT LOG_MODE FROM V$DATABASE;
/*Run in SQL Plus only*/
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ALTER PLUGGABLE DATABASE ALL OPEN;
ARCHIVE LOG LIST;
