# Innovation Module — footstatTracker Live Analytics & Governance Console

- **Author:** Kirenga Ngamije Serge (ID: `29098`, Group `I`)
- **Tool & Version:** Python 3.11+, Streamlit (`>=1.35.0`), `python-oracledb` (`>=2.2.0`)
- **Target Database:** Oracle PDB `I_29098_SERGE_FOOTSTATTRACKER_DB` (`SERGE_ADMIN`)
- 
---

## 1. Overview & What It Does

The `footstatTracker` innovation layer is a live interactive web application built with **Streamlit** and **`python-oracledb`** that connects directly to the Oracle Pluggable Database **`I_29098_SERGE_FOOTSTATTRACKER_DB`** (schema `SERGE_ADMIN`). Rather than relying on static charts, mockups, or SQL Developer alone, it lets coaches, analysts, and administrators inspect live database metrics, submit new match entries through a form backed by Oracle tables, and monitor real-time DML audit records.

The application is organized into three tabs:
1. **Live Team & Workload Analytics:** Queries live counts across `TEAMS`, `PLAYERS`, `MATCHES`, and `INJURY_RECORDS`, and displays a player workload and output table (`appearances`, `total_minutes`, `total_goals`, `total_sprints`) aggregated from `PLAYERS`, `TEAMS`, and `PLAYER_MATCH_STATS`.
2. **Match Entry (Trigger-Enforced):** Provides a form to insert a new match (`match_date`, `home_team`, `away_team`, `home_score`, `away_score`) directly into `MATCHES` using parameterized bind variables. All business and schedule rules stay enforced inside Oracle PL/SQL triggers.
3. **Security & Audit Log Monitor:** Displays recent `ALLOWED` and `DENIED` entries from `OPERATION_AUDIT_LOG`, including `audit_id`, `db_username`, `event_time`, `table_name`, `dml_operation`, `status`, and `reason`.

---

## 2. Architecture & How Business Rules Stay in PL/SQL

- **Live Database Connection:** Uses `oracledb.connect()` in thin mode against `I_29098_SERGE_FOOTSTATTRACKER_DB` (`SERGE_ADMIN`) and verifies the active container via `SELECT SYS_CONTEXT('USERENV', 'CON_NAME'), USER FROM dual`.
- **Database-Side Rule Enforcement:** The Streamlit app does not duplicate or bypass database rules. When a user submits a match insert on a restricted weekday (Monday–Friday) or upcoming-month holiday, Oracle executes `TRG_MATCHES_DML_GUARD` (`fn_is_restricted_day`), records a `DENIED` entry in `OPERATION_AUDIT_LOG` via `prc_log_dml_attempt` (`PRAGMA AUTONOMOUS_TRANSACTION`), rolls back the failed statement in the app (`conn.rollback()`), and surfaces the database error message (`ORA-20110` / trigger error) directly in the UI.
- **SQL Injection Prevention:** Every write query uses named bind variables (`:m_date`, `:h_id`, `:a_id`, `:h_score`, `:a_score`) so user input is bound as data rather than concatenated into SQL strings.
- **Credential Safety:** No passwords or connection secrets are hardcoded or committed to GitHub. Connection details are read from environment variables (`ORACLE_USER`, `ORACLE_PASSWORD`, `ORACLE_DSN`).

---
