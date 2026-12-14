 /*
  Names: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project Name: Football Match Performance & Player Injury Risk Management System
  Script: 02_create_user.sql - Create PDB admin user and grant DBA role
  */
ALTER SESSION SET CONTAINER = i_29098_serge_footstattracker_db;
CREATE ADMIN USER serge_admin IDENTIFIED BY <my_password>;
ROLES = (DBA)
GRANT CONNECT, RESOURCE TO serge_admin;
