"""
Author: Kirenga Ngamije Serge
Student ID: 29098
Group: I
Project: footstatTracker
Purpose: Live Streamlit analytics & governance console connected to I_29098_SERGE_FOOTSTATTRACKER_DB
"""
import datetime
import os

import oracledb
import pandas as pd
import streamlit as st

st.set_page_config(page_title="footstatTracker Live Console", layout="wide")


def get_connection():
    user = os.getenv("ORACLE_USER", "SERGE_ADMIN")
    password = os.getenv("ORACLE_PASSWORD", "<my_password>")
    dsn = os.getenv("ORACLE_DSN", "localhost:1521/I_29098_SERGE_FOOTSTATTRACKER_DB")
    if not password:
        st.error("Set the ORACLE_PASSWORD environment variable before running the app.")
        st.stop()
    return oracledb.connect(user=user, password=password, dsn=dsn)
    

st.title("footstatTracker — Live Oracle Analytics & Governance Console")

conn = get_connection()
with conn.cursor() as cur:
    cur.execute("SELECT SYS_CONTEXT('USERENV', 'CON_NAME'), USER FROM dual")
    pdb_name, db_user = cur.fetchone()

st.caption(f"Connected Live to PDB: **{pdb_name}** | User: **{db_user}**")

tab1, tab2, tab3 = st.tabs([
    "1. Live Team & Workload Analytics",
    "2. Match Entry (Trigger-Enforced)",
    "3. Security & Audit Log Monitor",
])

with tab1:
    kpi_df = pd.read_sql(
        """
        SELECT
            (SELECT COUNT(*) FROM teams) AS total_teams,
            (SELECT COUNT(*) FROM players) AS total_players,
            (SELECT COUNT(*) FROM matches) AS total_matches,
            (SELECT COUNT(*) FROM injury_records) AS total_injuries
        FROM dual
        """,
        conn,
    )
    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Teams", int(kpi_df["TOTAL_TEAMS"].iloc[0]))
    c2.metric("Players", int(kpi_df["TOTAL_PLAYERS"].iloc[0]))
    c3.metric("Matches", int(kpi_df["TOTAL_MATCHES"].iloc[0]))
    c4.metric("Injury Records", int(kpi_df["TOTAL_INJURIES"].iloc[0]))

    workload_df = pd.read_sql(
        """
        SELECT p.first_name || ' ' || p.last_name AS player_name,
               p.position,
               t.team_name,
               COUNT(s.stat_id) AS appearances,
               NVL(SUM(s.minutes_played), 0) AS total_minutes,
               NVL(SUM(s.goals), 0) AS total_goals,
               NVL(SUM(s.sprints_count), 0) AS total_sprints
        FROM players p
        JOIN teams t ON p.team_id = t.team_id
        LEFT JOIN player_match_stats s ON p.player_id = s.player_id
        GROUP BY p.first_name, p.last_name, p.position, t.team_name
        ORDER BY total_minutes DESC
        """,
        conn,
    )
    st.subheader("Player Workload & Output Summary")
    st.dataframe(workload_df, use_container_width=True)

with tab2:
    st.subheader("Record New Match (Protected by Phase VI DML Guard Trigger)")
    teams_df = pd.read_sql("SELECT team_id, team_name FROM teams ORDER BY team_name", conn)
    team_map = dict(zip(teams_df["TEAM_NAME"], teams_df["TEAM_ID"]))

    with st.form("insert_match_form"):
        match_date = st.date_input("Match Date", value=datetime.date.today())
        home_team = st.selectbox("Home Team", list(team_map.keys()))
        away_team = st.selectbox("Away Team", list(team_map.keys()), index=min(1, len(team_map) - 1))
        col_a, col_b = st.columns(2)
        home_score = col_a.number_input("Home Score", min_value=0, max_value=20, value=1)
        away_score = col_b.number_input("Away Score", min_value=0, max_value=20, value=0)
        submitted = st.form_submit_button("Insert Match into Oracle")

    if submitted:
        if home_team == away_team:
            st.warning("Home team and away team must be different.")
        else:
            try:
                with conn.cursor() as cur:
                    cur.execute(
                        """
                        INSERT INTO matches (match_date, home_team_id, away_team_id, home_score, away_score)
                        VALUES (:m_date, :h_id, :a_id, :h_score, :a_score)
                        """,
                        {
                            "m_date": match_date,
                            "h_id": int(team_map[home_team]),
                            "a_id": int(team_map[away_team]),
                            "h_score": int(home_score),
                            "a_score": int(away_score),
                        },
                    )
                conn.commit()
                st.success("Match inserted successfully! Logged as ALLOWED in OPERATION_AUDIT_LOG.")
            except oracledb.DatabaseError as exc:
                conn.rollback()
                st.error(f"Blocked by Oracle Database Trigger:\n{exc}")

with tab3:
    st.subheader("Live OPERATION_AUDIT_LOG (ALLOWED vs. DENIED)")
    audit_df = pd.read_sql(
        """
        SELECT audit_id,
               db_username,
               TO_CHAR(event_timestamp, 'YYYY-MM-DD HH24:MI:SS') AS event_time,
               table_name,
               dml_operation,
               status,
               reason
        FROM operation_audit_log
        ORDER BY audit_id DESC
        FETCH FIRST 25 ROWS ONLY
        """,
        conn,
    )
    st.dataframe(audit_df, use_container_width=True)

conn.close()
