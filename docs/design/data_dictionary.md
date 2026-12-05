# Logical Data Dictionary (3NF Schema)

> **Note:** Per Phase II guidelines, Oracle physical data types and column sizes are omitted in this logical design and will be defined during physical implementation in Phase IV.

## 1. Entity Relationship Overview (Crow's-Foot Cardinality)

1. **`TEAMS` to `PLAYERS` (`1 : 0..*`):** One team registers zero or many players; each player belongs to exactly one parent team.
2. **`TEAMS` to `MATCHES` (`1 : 0..*`):** One team participates in zero or many home matches and zero or many away matches; every match requires exactly one home team and one away team.
3. **`MATCHES` to `MATCH_LINEUPS` (`1 : 1..*`) & `PLAYERS` to `MATCH_LINEUPS` (`1 : 0..*`):** Resolves the many-to-many relationship between matches and players; a match has one or more lineup entries, while a player appears in zero or many match lineups.
4. **`MATCHES` to `PLAYER_MATCH_STATS` (`1 : 0..*`) & `PLAYERS` to `PLAYER_MATCH_STATS` (`1 : 0..*`):** Tracks atomic match telemetry per player appearance.
5. **`PLAYERS` to `INJURY_RECORDS` (`1 : 0..*`):** A player sustains zero or many injuries; each injury record belongs to one player and optionally references the `MATCHES` record where the injury occurred.

---

## 2. Table Definitions

### 2.1 `TEAMS`
| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `team_id` | PK | Yes | Yes | Surrogate unique identifier for each football club. |
| `team_name` | — | Yes | Yes | Official registered name of the football club. |
| `stadium` | — | Yes | No | Name of the club's primary home stadium. |
| `coach_name` | — | No | No | Full name of the club's current head coach. |

### 2.2 `PLAYERS`
| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `player_id` | PK | Yes | Yes | Surrogate unique identifier for each registered player. |
| `team_id` | FK | Yes | No | References `TEAMS.team_id` indicating the player's current club. |
| `first_name` | — | Yes | No | Player's given first name. |
| `last_name` | — | Yes | No | Player's family surname. |
| `date_of_birth` | — | Yes | No | Player's birth date used to calculate age-adjusted recovery baselines. |
| `position` | — | Yes | No | Standardized tactical role (`GK`, `DF`, `MF`, `FW`). |

### 2.3 `MATCHES`
| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `match_id` | PK | Yes | Yes | Unique identifier for each scheduled or completed fixture. |
| `home_team_id` | FK | Yes | No | References `TEAMS.team_id` for the hosting club. |
| `away_team_id` | FK | Yes | No | References `TEAMS.team_id` for the visiting club. |
| `match_date` | — | Yes | No | Calendar date on which the match takes place. |
| `home_score` | — | No | No | Total goals scored by the home team (NULL prior to kickoff). |
| `away_score` | — | No | No | Total goals scored by the away team (NULL prior to kickoff). |

### 2.4 `MATCH_LINEUPS` *(Junction Table)*
| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `lineup_id` | PK | Yes | Yes | Unique identifier for a player's squad selection entry. |
| `match_id` | FK | Yes | No | References `MATCHES.match_id` (composite unique with `player_id`). |
| `player_id` | FK | Yes | No | References `PLAYERS.player_id` (composite unique with `match_id`). |
| `squad_role` | — | Yes | No | Indicates whether the player is a `Starter` or `Substitute`. |
| `clearance_status` | — | Yes | No | Medical validation result (`Cleared` or `Medical Override`). |

### 2.5 `PLAYER_MATCH_STATS`
| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `stat_id` | PK | Yes | Yes | Unique identifier for an individual player's match telemetry record. |
| `match_id` | FK | Yes | No | References `MATCHES.match_id` for the corresponding fixture. |
| `player_id` | FK | Yes | No | References `PLAYERS.player_id` for the competing athlete. |
| `minutes_played` | — | Yes | No | Total match minutes played (`0` to `120`). |
| `goals` | — | Yes | No | Number of goals scored by the player in the match. |
| `assists` | — | Yes | No | Number of goal-creating passes completed by the player. |
| `distance_covered_km` | — | No | No | Total distance run in kilometers during the match. |
| `sprints_count` | — | No | No | Number of high-intensity sprints (>25 km/h) used in fatigue calculations. |

### 2.6 `INJURY_RECORDS`
| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `injury_id` | PK | Yes | Yes | Unique identifier for a logged medical injury incident. |
| `player_id` | FK | Yes | No | References `PLAYERS.player_id` identifying the injured player. |
| `match_id` | FK | No | No | References `MATCHES.match_id` if injured in a match (NULL if injured in training). |
| `injury_date` | — | Yes | No | Date the injury was diagnosed by medical staff. |
| `injury_type` | — | Yes | No | Clinical description of the injury (e.g., `Hamstring Strain`, `Ankle Sprain`). |
| `expected_recovery_days` | — | Yes | No | Estimated rehabilitation duration in days. |
| `status` | — | Yes | No | Current medical state (`Active/Injured`, `Under Observation`, or `Cleared`). |

### 2.7 `AUDIT_LOG`
| Column Name | Key | Required | Unique | Business Meaning |
| :--- | :--- | :--- | :--- | :--- |
| `log_id` | PK | Yes | Yes | Unique identifier for each database audit entry. |
| `player_id` | FK | No | No | References `PLAYERS.player_id` involved in a restricted lineup action. |
| `action_type` | — | Yes | No | Category of audited event (e.g., `DENIED_LINEUP`, `MEDICAL_OVERRIDE`). |
| `table_name` | — | Yes | No | Name of the database table targeted by the transaction. |
| `db_username` | — | Yes | No | Oracle database user account that attempted the operation. |
| `action_timestamp` | — | Yes | No | Exact date and time the audited event occurred. |
| `details` | — | Yes | No | Descriptive message explaining why the action was blocked or logged. |
