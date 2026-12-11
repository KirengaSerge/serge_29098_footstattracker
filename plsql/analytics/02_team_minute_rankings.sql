/*
  Author: Kirenga Ngamije Serge
  Student ID: 29098
  Group: I
  Project: footstatTracker
  Business Question: Within each team, which players carry the heaviest total minutes and goal contributions?
*/
ALTER SESSION SET CONTAINER = I_29098_SERGE_FOOTSTATTRACKER_DB;
ALTER SESSION SET CURRENT_SCHEMA = SERGE_ADMIN;

WITH player_totals AS (
    SELECT t.team_name,
           p.player_id,
           p.first_name || ' ' || p.last_name AS player_name,
           p.position,
           SUM(s.minutes_played) AS total_minutes,
           SUM(s.goals + s.assists) AS goal_contributions
    FROM player_match_stats s
    JOIN players p ON s.player_id = p.player_id
    JOIN teams t ON p.team_id = t.team_id
    GROUP BY t.team_name, p.player_id, p.first_name, p.last_name, p.position
)
SELECT team_name,
       player_name,
       position,
       total_minutes,
       goal_contributions,
       DENSE_RANK() OVER (PARTITION BY team_name ORDER BY total_minutes DESC) AS minutes_rank_in_team,
       RANK() OVER (ORDER BY goal_contributions DESC) AS overall_ga_rank
FROM player_totals
ORDER BY team_name, minutes_rank_in_team;