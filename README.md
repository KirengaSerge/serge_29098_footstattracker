# Football Match Performance & Player Injury Risk Management
Names: Kirenga Ngamije Serge
ID: 29098
Group: I
PDB name: i_29098_sergefootstattracker_db
# Problem Statement: 
Modern professional and amateur football clubs face challenges in managing player workload, match performance and injury risks. Tight match schedules, poor rotation planning and too much intense sprinting frequently lead to player fatigue and severe muscular injuries. Without a unified database system that helps track player performances and injury tendencies, coaches and medical staff struggle to make proper data backed selection decisions which causes high injury rates and poor match performance.
# Objectives:
The main objective of this project is to build a fully normalized Oracle Database that tracks football match stats, computes players' physical fatigue rates and prevents unsafe team selections. Other objectives include to achieve a well structured schema design & data normalization, PL/SQL automation, database security and interactive analytics.
# Data Source
Dataset Name: European Soccer Database / Match & Player Performance Records
Source: Kaggle
Dataset URL: https://www.kaggle.com/datasets/hugomathien/soccer
Data Volume: Over 25,000 match records, 10,000+ player attribute entries, and granular match event metrics.
Licensing & Privacy: Released under Open Educational License. Contains fully anonymized player performance statistics with no private or sensitive personal identifying information.
Dataset card link: https://github.com/KirengaSerge/serge_29098_footstattracker/blob/main/data/dataset_card.md
# Innovation Approach
Option Chosen: Analytics Dashboard (Visual Intelligence & Reporting)
Tool Used: Power BI connected via Oracle ODBC / Power Query integration.
Description: An interactive dashboard that connects directly to the live Oracle database. It displays high-level Key Performance Indicators (KPIs) such as average team sprint distance, fixture congestion severity, player fatigue indexes, and real-time red-flag alerts for players whose injury risk score exceeds established safety thresholds.
# Planned Tables
TEAMS (Team_ID, Team_Name, Stadium, Coach)
PLAYERS (Player_ID, First_Name, Last_Name, Date_Of_Birth, Position, Team_ID)
MATCHES (Match_ID, Home_Team_ID, Away_Team_ID, Match_Date, Home_Score, Away_Score)
PLAYER_MATCH_STATS (Stat_ID, Match_ID, Player_ID, Minutes_Played, Goals, Assists, Yellow_Cards, Red_Cards, Distance_Covered_Km, Sprints_Count)
INJURY_RECORDS (Injury_ID, Player_ID, Injury_Date, Injury_Type, Expected_Recovery_Days, Status)
AUDIT_LOG (Log_ID, Action_Type, Table_Name, Username, Timestamp, Details)
# Planned PL/SQL Features
Procedures:
sp_register_match_stats: Ingests and validates batch match telemetry data.
sp_update_player_workload: Recalculates 30-day cumulative fatigue and high-intensity metrics.
Functions:
fn_calculate_injury_risk_score(p_player_id): Returns a percentage score indicating injury likelihood based on recent workload spikes and recovery time.
Cursors:
Explicit cursor block to scan team rosters before matchday and auto-generate fitness recommendations for technical staff.
Packages:
pkg_football_management: Modular package grouping routines for performance calculations, roster management, and injury monitoring.
Triggers:
trg_prevent_injured_lineup: Before-insert trigger on match lineup tables that raises an exception (RAISE_APPLICATION_ERROR) if a selected player has an active status in INJURY_RECORDS.
trg_audit_player_status: Trigger to log changes in player injury statuses to AUDIT_LOG.
# References (APA)
- Abbott, A. (2023). Workload monitoring and injury prevention in professional football. Journal of Sports Analytics, 9(2), 115–128.
- Kaggle. (2025). European Soccer Database: Match events, player stats, and attributes. Retrieved from https://www.kaggle.com
- Oracle Corporation. (2026). Oracle Database PL/SQL Language Reference, Release 23c. Oracle Documentation.
- Reilly, T. (2005). Science and football: evaluation of match data. Journal of Sports Sciences, 23(6), 633–643.
- World Bank. (2025). Data governance and educational data sharing frameworks. World Bank Open Data.
- Feuerstein, S., & Pribyl, B. (2014). *Oracle PL/SQL programming* (6th ed.). O'Reilly Media.
- Oracle Corporation. (2025). *Oracle Database PL/SQL language reference (23ai)*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
- Oracle Corporation. (2025). *Oracle Database security guide (23ai)*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
- python-oracledb Contributors. (2025). *python-oracledb documentation*. Oracle Corporation. https://python-oracledb.readthedocs.io/

 # Phase I – Business Process Modeling
 # Brief description:
 The business process I chose is the one for my project which is injury prevention and football performance management.
In this process, I will aim that it evaluates the physical fitness of players in it, calculate injury risk percentages & establish a transparent, auditable communication loop between the coaching staff, medical department, and performance analysts to protect player workload and improve player performance.
The main actors & their responsibilities in this business process include:
-Head Coach / Technical Staff: Initiates the squad selection process, proposes the match-day lineup, reviews player risk warnings, and submits alternative players if a selection is blocked.
-Performance Analyst: Compiles post-match physical telemetry (minutes played, distance covered, high-intensity sprints) and triggers workload updates in the system.   
-Team Doctor: Conducts physical assessments, logs active injuries and recovery timelines, and approves or denies medical clearance for borderline players.  
-Oracle Database & PL/SQL Engine: Executes fn_calculate_injury_risk, enforces business rules via triggers (blocking injured players), stores validated match lineups, and writes security events to AUDIT_LOG.
-Power BI Analytics Dashboard: Retrieves real-time risk percentages and workload metrics from Oracle to display squad readiness heatmaps for management.
# Modelling tool used:
I used the application draw.io to make the business process diagram.
# Published Diagram Link:
https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=business_process_diagram.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%224okdV5Uustxs9YIXzG9S%22%3E7Vxtd6I4G%2F41npn5YA%2Fv4Edr7bR7OlO3OrPtp54IUZkicSFO6%2F76J%2BFFIKaCSNA%2Bu%2FacCiEJmPu63%2B%2FQUQfLt68BWC2%2BIQd6HUVy3jrqVUdRZM2QyBdt2cQtli7HDfPAdZJOWcPY%2FQcmjcm4%2Bdp1YFjoiBHysLsqNtrI96GNC20gCNBrsdsMecW7rsAc7jSMbeDttv7lOniRtMqSlF24ge58gdPfl1xYgrRz0hAugINec03qsKMOAoRwfLR8G0CPLl66LvG463eubh8sgD6uMkCd%2FX40H8H91cvjw9N18OvnjTzv8qZJmkK8SRchfHWXHvDJ2eUCBe4%2FyMfAI5ck0vC6cDEcr4BN%2B74SENBOeEkvy%2BRw5nreAHkoiGZSZzNo2DZpD3GAXmDuimP2phKdML77b%2BCtk7vfB8AmT6JIVwCDKQjpYUcxwJLeKv5PWkZ35KeP%2FyT%2FpaE%2Fd8nDxvPAAMO33A9LFucrREuIgw3pssiRT0np%2BpojtmQljW9FbCaQ1tRegrcEa%2FPt3Bk5yEFCkQOooxrxxNDZAWlGrr10DdE6sOG%2BjuYOtendxskpCvACzZEPvGHWehmgte9AJ0FA1ucOoVVC918Q403CzmCNUREV8M3Fj7njJzrVhZ6cXb0lM0cnm%2FTEJ0v6mD95yp9kg6KzdJQDZ2Dt4Tswhd4lsF%2Fm0bOnuIu5%2F9KjV0fAcVx%2FHo1TJG2LRAyCOdy71hYfVwH0AHZ%2FFynXOEZSAlaHREbpjI5yOScnnUcwcMmTwyBp3mHXwQLaL6TpG3RcIkfJ0RgDvA65XDsAnk2%2Bbv1f62jNHtzwZdvLn4ZxN8PDlJTub3I4p4efH4aTh9vhT7JM%2FfQyWb1cD86gmf9MnsdeE6rAZze643NA7vflvRlqyA9D2xUfKRcns%2BhmUXyYmiBkaC1ID%2BuDS4941InlR%2B%2BU8sMy%2F89RkiHjKQ8MLkqOpfYRREyGjpBLFn0rLCyjKCwMZoYYXMkgBgnbpzhCuVhHKJcFWk6J2C9VLMQwXsFbPySG%2FntG40x5x2g0poZu8LRQqnN2tEB0WfoUaRzofOqo1w2Kf2vXemRsR5MhqCwJY2xNPGP3zkb8C2PrTHFcyOT35pSHfCFJVon6qKgC9ENMyARJXfJAsqQeKlF6ZgkARYuU3kcVKQXbNJIRpt5R9EiCCJEVltWWrNCPkfMNOBEMdRwdWo7Go46lTFWDS50BWi5divOfwHMdYuI71AcB2F6Q7zvXh%2BsVz5EYPAz7kyFZtB%2BjK3pwgD%2FxrT8Z3Dzf3X4f%2FhiNG3UiODEIpQiNnl6EhirMvTTOChkzy4Z8vp1auqZz40eTwJ3PyYSKdOkh%2ByWM%2FM2QkITrkd6hOe3RxxguV3gPZChSpP6Pq9vJ89391ybpr3GcSJ0xIyy9KBpEOZHWwUZDzhbwPHcVwjriGoSrOJo7c98ogprAwdB3eOScQLCkkQcInI1gLjYYJu4x8l2ck6cItwX1M3Ly0itloYALVTUPCSZGZ3kJ1VKEwHoHbi1FCI4wDgjD4CLFeKKgyMQ%2BijINeY5Pmohmn%2Fvk1CbPQdf%2FkrIkDTL2kwtL13E4wNoRBU8wrMXTailPs4KZddibo8oRdvSZUuU7EkQUS21L0MocqojMp0GZ2MomTw%2F2DFMFXEv5hmg60jJAgNrG1xNoL%2FwsUj%2Bb1SJCncSZIi5xptbVdykBS%2FVd%2Blvy%2Bs53%2BjTlTHnBA2Ho2lwTtwG9UTeaXSdyXlFHKdoO0MpRk1q1XEWWQxJj%2FUoXkpqGJt%2BNfBBSgE2uw4pGNMI8tHZiI4bMOtxS8SYxKnZiI7sTMVE%2BnZlHcIwl%2FRnV0S44J%2FgAf7vwNbGyiS8e8rOBVwGY4b3ueiHvJ43Qa%2BzX3VJfnyyaa4eiHXFGtaiMDa8xlG4uRFM7m1dZpCn6rkhrwYRPZZlclGXKOaTmND5IWkrt66dl4wZ87jH0qB%2BvSMTo8PAiSvHDlUceZAkjgTnywIbycB3u5IRJmDAZmz7ThJFKOzOJO15P43DoKEArFEbR0NIoqNoXFtM0y0WpoRSJpeqCiCVzHFqRRroDoDXjMo5hW3A649GPEHiGgiXwyS3eqYcJV8AvPLLx95oWE8ZP1w3jx6N6chXAeFzSIRfUpp5Cbk6ynvG0cYc%2BEeSbENeieB2PQJhDoNQOgKVgKdWeJ8mFur4PA9r7L7BJDNz6gbEWFOpJS13M2qUulUHwXz3UB8dI1VinvEtpIXr81p9DKoClSQBcn64nz3FK85wTYm4l67A%2FbzW66z8NH55jdT%2Be9CfClT3jwstWS35T1TBpWwT9ConEBhiy7isxi1HAzTcyPm9EuXFHGURkI9%2B33%2F%2F4QTq0ba615vma9T3fqmL7AxbBX8iqWhTdmrr1oE8nvE9aC1%2B1FJ7D6wJz1XWqWcZkobnCQLMWkVMHu6nYb5Lty2uSmEyKKorpU1%2BwtY1JOv2j7WSOXHv84fpu0YdHvGznwxUkz4%2FjUEdLLpQhTA6nwZMaRQRprqRMDqdwOlEE8vxsYfWkmX%2BtttdcneKcsqHzLBtpg9rKkdQuSXy9UxHMxN16zD5SdkvC3u7kIL5%2FowktlaMN9uNO9CY35DvrKLA9WmzCRNr3wxCGYSzty8z4yGh%2Fen4YDu4froRXj6pFlWGw9RDCnK%2FaefgPIkDkVsRHoWKtaPWXqKiKgkc%2FJOaS23%2Bg7AnR15NFjFNp7BEupYMtBtaCs%2B7qwdg%2Bl50NpRmF6RawXTuekMowHAA%2FTH8tDUPlrnlUIHUdELx8JreWok9HGUT3DT53u3PYjbvEY6Ir8dOTz5cv8Xy0Tq3rQBsFBIXIJyP8JKPh%2BgsiopMcBpPVSMxvj%2BLuOsqBEe6NM43F3V75TEctUXvAFo7mS5yU06rERpLDlDjZ7nDaKH3q25HEUa63W%2FQ4yjS3W6NlVcpkmHf28wnTpXrlgs9WCF4nqnGHaPg6c48HHgRBnOKU7gltAirVzpna7LabnjDD6Qju%2FrdX95rCiFJ5L9SHIYq4QvieVqSKuMI4vYKPUXUXy0k3NNfcxLINU53J%2B3BiDXiqmJVhNQiHtKzrQ%2BFBU4phTMlSTg%2BK%2BDVFJ0sMNQoK43xAsf%2B9B3lQyMWdbhe9bOvbCVGhnxIVqW%2B2P8dUpFyJ7byjYGmmLqvOiHaaxjWxxJ%2Ft8Eo5mFdhSTfAd7yo7qOGmk6rTQ%2FZlCNKT1tN6mn9xIrarMGEhfr2M0jVH%2FTSkebhUKWqoyoc0mDIieCQx0JJAUdTr6JRi2i6kPQyRIkQyVkoWNWNslfRHBoL1tgX5Vn7E1Nsf9XY39%2ByehfWvhEl4WaLCTerLceb09s3Y9T85%2FkcL1HVQzyfjHckU2s8j8LERNKM33u8YEr6vv5isrq9Si8f%2FtdFTiwmyGjUCCmT0%2BzN0jG9svdzq8P%2FAQ%3D%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E
# Link to the supporting explanation document: 
https://github.com/KirengaSerge/my_final_year_project/blob/main/docs/business_process/business_process_explanation.pdf
# Database design from Phase II:
ERD image: https://github.com/KirengaSerge/serge_29098_footstattracker/blob/main/docs/design/erd.png
Data dictionary: https://github.com/KirengaSerge/serge_29098_footstattracker/blob/main/docs/design/data_dictionary.md
# How to run:
Every SQL script includes the standard project header (`Kirenga Ngamije Serge`, ID `29098`, Group `I`, `footstatTracker`) and targets `I_29098_SERGE_FOOTSTATTRACKER_DB`.
**Create PDB, Tablespaces & Admin User:**
   - `database/setup/01_create_pdb.sql` - Creates `I_29098_SERGE_FOOTSTATTRACKER_DB` and opens it.
   - `database/setup/02_create_user.sql` - Creates a PDB user with required quotas and privileges.
   - `database/setup/03_tablespaces.sql` - Creates tablespaces like `FOOTSTAT_DATA`, `FOOTSTAT_IDX` and temporary tablespaces.
   - `database/setup/04_archive_log.sql` - Loads the archive log which protects the redo data when shut off at CDB level.
   - `database/setup/05_verify.sql` — Verifies PDB name, tablespaces and table row counts
   - `database/ddl/01_create_tables.sql`- Creates core 3NF tables (`TEAMS`, `PLAYERS`, `MATCHES`, `MATCH_LINEUPS`, `PLAYER_MATCH_STATS`, `INJURY_RECORDS`).
**DML and DDL scripts:**
   - `database/ddl/02_constraints.sql`- Creates table constraints.
   - `database/ddl/03_indexes.sql` - Creates table indexes.
   - `database/ddl/04_views.sql` - Creates table views.
   - `database/dml/05_staging_load.sql` - It prepares for table loads by inputting the raw data inside those tables.
   - `database/dml/06_clean.sql` - Cleanses the raw values by trimming.
   - `database/dml/07_load_tables.sql` - It moves verified records into the normalized 3NF schema.
**Tests:**
   - `database/tests/08_constraint_tests.sql` - Checks for data to reject in the database according to conditions set.
   - `database/tests/09_cascade_tests.sql` - Checks what happens to child rows when you delete a parent row.
   - `database/tests/10_validation.sql` - Checks for the schema and PL/SQL logic and validates it.
# PL/SQL,Triggers and Security:
**PL/SQL:**
- `plsql/functions/` — Workload ratio and injury-risk scoring.
- `plsql/procedures/` — Match stat ingestion, injury logging, and autonomous audit logger.
- `plsql/packages/` — Analytics specification and body.
- `plsql/analytics/` — Window function queries (`RANK()`, `DENSE_RANK()`, rolling `SUM() OVER`, `LAG()`).
**Triggers:**
- `plsql/triggers/01_holidays_and_audit_tables.sql` — Creates `HOLIDAYS` and `OPERATION_AUDIT_LOG`.
- `plsql/triggers/02_fn_is_restricted_day.sql` — ISO weekday (`1..5`) + upcoming-month holiday check.
- `plsql/triggers/03_audit_helper_and_triggers.sql` — `prc_log_dml_attempt`, simple triggers (`trg_matches_dml_guard`, `trg_injury_records_dml_guard`), and compound trigger (`trg_player_match_stats_cmpd`).
**Security Controls:** Least-privilege read-only user (`FOOTSTAT_VIEWER`), parameterized queries using Oracle bind variables (`:param`) to neutralize SQL injection, and environment-variable credentials in the innovation app (zero hardcoded passwords).
# Innovation:
**Tool Used:** Python 3.11 + Streamlit + oracledb (thin mode) connected live to `I_29098_SERGE_FOOTSTATTRACKER_DB`.
**What It Does:**
1. Displays live KPIs (total matches, goals, high-workload players, active injuries) and team/player performance charts from `SERGE_ADMIN` tables.
2. Provides a Match & Stat Entry form that executes parameterized `INSERT` statements directly against Oracle—demonstrating live how database triggers allow valid weekend entries or block weekday/holiday entries with the exact `ORA-20110` error message.
3. Provides a Security & Audit Monitor tab displaying real-time `ALLOWED` vs. `DENIED` attempts from `OPERATION_AUDIT_LOG`.
**Documentation & Source:**https://github.com/KirengaSerge/serge_29098_footstattracker/blob/main/innovation/README.md
# Data pipeline:
**Diagram:**https://github.com/KirengaSerge/serge_29098_footstattracker/blob/main/pipeline/data_pipeline.png
**Pipeline stages** 
1. **Stage 1 — Data Source (Phases 0, II):** Raw CSV/SQL football match and player datasets stored in `data/raw/` and documented in `data/dataset_card.md`.
2. **Stage 2 — Quality Check & Design (Phase II):** Null/duplicate audit, normalization from `UNF → 3NF`, ERD (`erd.png`), and Data Dictionary (`data_dictionary.md`).
3. **Stage 3 — Database Infrastructure (Phase III):** Oracle PDB `I_29098_SERGE_FOOTSTATTRACKER_DB`, `FOOTSTAT_DATA`/`FOOTSTAT_IDX` tablespaces, and `SERGE_ADMIN` schema.
4. **Stage 4 — Cleaning & Loading (Phase IV):** Staging tables, cleanse strings/dates and load deduplicated 3NF records.
5. **Stage 5 — Business Logic & Analytics (Phase V):** PL/SQL functions, procedures, `pkg_footstat_analytics`, cursors, and window functions (`RANK`, rolling `SUM`, `LAG`).
6. **Stage 6 — Rules, Security & Auditing (Phase VI):** `HOLIDAYS`, `fn_is_restricted_day`, simple & compound triggers, autonomous `OPERATION_AUDIT_LOG`, least privilege, and bind variables.
7. **Stage 7 — Innovation Layer (Phase VII):** Streamlit + `oracledb` live web interface reading analytics and submitting DML through Oracle's trigger-protected tables.
8. **Stage 8 — Final Results (Phase VII):** Live KPI dashboards, workload alerts, audit compliance logs, and TKPROF performance reports.

**Challenges & How They Were Solved**
- **NLS-Dependent Weekday Numbers:** Using `TO_CHAR(dt, 'D')` varies across client `NLS_TERRITORY` settings (Sunday = 1 in US vs. Monday = 1 in ISO regions). Solved by computing ISO day numbers deterministically via `(v_eff_date - TRUNC(v_eff_date, 'IW')) + 1`.
- **Testing Holiday Rules on a Weekday:** Because `SYSDATE` during Monday testing triggers the weekday check first, `fn_is_restricted_day` was designed with an optional `p_in_check_date` parameter so both weekday and upcoming-month holiday paths can be verified cleanly.
- **Preserving Denied Audit Records Across Rollbacks:** Standard trigger inserts roll back when `RAISE_APPLICATION_ERROR` fires. Solved by isolating `prc_log_dml_attempt` with `PRAGMA AUTONOMOUS_TRANSACTION`.

**Future Work**
- Automate nightly injury-risk alert summaries using `DBMS_SCHEDULER`.
- Add role-based authentication (`COACH_ROLE`, `MEDICAL_ROLE`, `AUDITOR_ROLE`) mapped directly to the Streamlit login screen.
- Integrate GPS wearable telemetry CSV ingestion directly into the staging pipeline.
