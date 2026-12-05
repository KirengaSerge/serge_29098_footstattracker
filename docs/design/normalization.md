# Step-by-Step Normalization ($UNF \rightarrow 1NF \rightarrow 2NF \rightarrow 3NF$) & Field Mapping

## 1. Unnormalized Form (UNF)

In its raw wide/nested extract form, a single match record contains repeating groups of player appearances, telemetry stats, and injury events inside multi-valued cells.

| match_id | match_date | home_team | home_stadium | away_team | home_score | away_score | player_stats_group (Repeating Group) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `101` | `2016-05-15` | Arsenal | Emirates Stadium | Aston Villa | `4` | `0` | `[(P01, Olivier Giroud, FW, 90, 3, 0, 10.8, 18, None, 0), (P02, Mesut Ozil, MF, 88, 0, 1, 11.5, 22, None, 0)]` |
| `102` | `2016-05-15` | Chelsea | Stamford Bridge | Leicester City | `1` | `1` | `[(P03, Eden Hazard, FW, 90, 0, 0, 11.2, 25, None, 0), (P04, N'Golo Kante, MF, 90, 0, 0, 12.9, 31, None, 0)]` |
| `103` | `2016-05-16` | Liverpool | Anfield | West Brom | `1` | `1` | `[(P05, Philippe Coutinho, MF, 64, 0, 0, 8.1, 15, Hamstring Strain, 21)]` |

---

## 2. First Normal Form (1NF)

* **Dependency Removed:** Removed repeating groups by flattening nested player-match statistics so every column holds a single atomic value, uniquely identified by the composite key `(match_id, player_id)`.

| match_id (PK) | player_id (PK) | match_date | home_team | home_stadium | away_team | home_score | away_score | player_name | position | mins | goals | assists | dist_km | sprints | injury_type | recov_days |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `101` | `P01` | `2016-05-15` | Arsenal | Emirates Stadium | Aston Villa | `4` | `0` | Olivier Giroud | FW | `90` | `3` | `0` | `10.8` | `18` | `NULL` | `0` |
| `101` | `P02` | `2016-05-15` | Arsenal | Emirates Stadium | Aston Villa | `4` | `0` | Mesut Ozil | MF | `88` | `0` | `1` | `11.5` | `22` | `NULL` | `0` |
| `102` | `P03` | `2016-05-15` | Chelsea | Stamford Bridge | Leicester City | `1` | `1` | Eden Hazard | FW | `90` | `0` | `0` | `11.2` | `25` | `NULL` | `0` |
| `102` | `P04` | `2016-05-15` | Chelsea | Stamford Bridge | Leicester City | `1` | `1` | N'Golo Kante | MF | `90` | `0` | `0` | `12.9` | `31` | `NULL` | `0` |
| `103` | `P05` | `2016-05-16` | Liverpool | Anfield | West Brom | `1` | `1` | Philippe Coutinho | MF | `64` | `0` | `0` | `8.1` | `15` | Hamstring Strain | `21` |

---

## 3. Second Normal Form (2NF)

* **Dependency Removed:** Removed partial dependencies where match attributes (`match_date`, `home_team`, `away_team`, scores) depended solely on `match_id` and player attributes (`player_name`, `position`, `team_name`) depended solely on `player_id`, splitting them into `MATCHES` and `PLAYERS` while keeping match-specific metrics in `PLAYER_MATCH_STATS`.

### Table: `MATCHES`
| match_id (PK) | match_date | home_team | home_stadium | away_team | home_score | away_score |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `101` | `2016-05-15` | Arsenal | Emirates Stadium | Aston Villa | `4` | `0` |
| `102` | `2016-05-15` | Chelsea | Stamford Bridge | Leicester City | `1` | `1` |
| `103` | `2016-05-16` | Liverpool | Anfield | West Brom | `1` | `1` |

### Table: `PLAYERS`
| player_id (PK) | player_name | position | team_name |
| :--- | :--- | :--- | :--- |
| `P01` | Olivier Giroud | FW | Arsenal |
| `P02` | Mesut Ozil | MF | Arsenal |
| `P03` | Eden Hazard | FW | Chelsea |
| `P05` | Philippe Coutinho | MF | Liverpool |

### Table: `PLAYER_MATCH_STATS`
| stat_id (PK) | match_id (FK) | player_id (FK) | mins | goals | assists | dist_km | sprints | injury_type | recov_days |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `5001` | `101` | `P01` | `90` | `3` | `0` | `10.8` | `18` | `NULL` | `0` |
| `5002` | `101` | `P02` | `88` | `0` | `1` | `11.5` | `22` | `NULL` | `0` |
| `5003` | `102` | `P03` | `90` | `0` | `0` | `11.2` | `25` | `NULL` | `0` |
| `5004` | `103` | `P05` | `64` | `0` | `0` | `8.1` | `15` | Hamstring Strain | `21` |

---

## 4. Third Normal Form (3NF)

* **Dependencies Removed:**
  1. Removed transitive dependency where `home_stadium` depended on `home_team` (not `match_id`), moving club details into `TEAMS`.
  2. Removed transitive/optional dependency where injury attributes (`injury_type`, `expected_recovery_days`, `status`) belonged to distinct medical incidents rather than every match stat row, moving them into `INJURY_RECORDS`.
  3. Resolved the many-to-many relationship between `MATCHES` and `PLAYERS` for pre-match squad selection via the `MATCH_LINEUPS` junction table.

### Table: `TEAMS`
| team_id (PK) | team_name | stadium | coach_name |
| :--- | :--- | :--- | :--- |
| `T01` | Arsenal | Emirates Stadium | Arsene Wenger |
| `T02` | Chelsea | Stamford Bridge | Guus Hiddink |
| `T03` | Liverpool | Anfield | Jurgen Klopp |

### Table: `PLAYERS`
| player_id (PK) | team_id (FK) | first_name | last_name | date_of_birth | position |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `P01` | `T01` | Olivier | Giroud | `1986-09-30` | FW |
| `P02` | `T01` | Mesut | Ozil | `1988-10-15` | MF |
| `P03` | `T02` | Eden | Hazard | `1991-01-07` | FW |
| `P05` | `T03` | Philippe | Coutinho | `1992-06-12` | MF |

### Table: `MATCHES`
| match_id (PK) | home_team_id (FK) | away_team_id (FK) | match_date | home_score | away_score |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `101` | `T01` | `T04` | `2016-05-15` | `4` | `0` |
| `102` | `T02` | `T05` | `2016-05-15` | `1` | `1` |
| `103` | `T03` | `T06` | `2016-05-16` | `1` | `1` |

### Table: `MATCH_LINEUPS` *(Junction Table)*
| lineup_id (PK) | match_id (FK) | player_id (FK) | squad_role | clearance_status |
| :--- | :--- | :--- | :--- | :--- |
| `9001` | `101` | `P01` | Starter | Cleared |
| `9002` | `101` | `P02` | Starter | Cleared |
| `9003` | `103` | `P05` | Starter | Medical Override |

### Table: `PLAYER_MATCH_STATS`
| stat_id (PK) | match_id (FK) | player_id (FK) | minutes_played | goals | assists | distance_covered_km | sprints_count |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `5001` | `101` | `P01` | `90` | `3` | `0` | `10.8` | `18` |
| `5002` | `101` | `P02` | `88` | `0` | `1` | `11.5` | `22` |
| `5004` | `103` | `P05` | `64` | `0` | `0` | `8.1` | `15` |

### Table: `INJURY_RECORDS`
| injury_id (PK) | player_id (FK) | match_id (FK) | injury_date | injury_type | expected_recovery_days | status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `301` | `P05` | `103` | `2016-05-16` | Hamstring Strain | `21` | Active/Injured |

---

## 5. Raw Field Mapping & Phase IV Cleaning Checklist

| Raw CSV Field | Target Table | Target Column | Transformation / Type Conversion Needed (Phase IV Checklist) |
| :--- | :--- | :--- | :--- |
| `match_api_id` | `MATCHES` | `match_id` | Convert text/float ID to integer primary key; remove `43` duplicate rows. |
| `date` | `MATCHES` | `match_date` | Strip timestamp `"00:00:00"` and convert string to `DATE` (`YYYY-MM-DD`); handle `19` missing dates. |
| `home_team_api_id` / `home_team` | `TEAMS` / `MATCHES` | `team_id`, `team_name`, `home_team_id` | Deduplicate team names into `TEAMS` lookup table and map foreign key `home_team_id`. |
| `away_team_api_id` / `away_team` | `TEAMS` / `MATCHES` | `away_team_id` | Map against `TEAMS.team_id` foreign key. |
| `stadium` | `TEAMS` | `stadium` | Standardize `14` inconsistent stadium name variants (e.g., trim `"Stadium"` suffix). |
| `home_team_goal` | `MATCHES` | `home_score` | Convert text/numeric string to non-negative integer. |
| `away_team_goal` | `MATCHES` | `away_score` | Convert text/numeric string to non-negative integer. |
| `player_api_id` | `PLAYERS` | `player_id` | Convert to integer primary key. |
| `player_name` | `PLAYERS` | `first_name`, `last_name` | Split full name string on first space into atomic `first_name` and `last_name` columns. |
| `birthday` | `PLAYERS` | `date_of_birth` | Convert string to `DATE` format. |
| `preferred_position` | `PLAYERS` | `position` | Normalize `6` inconsistent role strings into standardized codes (`GK`, `DF`, `MF`, `FW`). |
| `minutes_played` | `PLAYER_MATCH_STATS` | `minutes_played` | `TRIM()` whitespace in `318` rows and cast text to numeric (`0–120`). |
| `goals` / `assists` | `PLAYER_MATCH_STATS` | `goals`, `assists` | Replace NULLs with `0` and cast to integer. |
| `distance_covered` | `PLAYER_MATCH_STATS` | `distance_covered_km` | Strip `" km"` suffix in `512` rows, cast text to decimal, and flag `1,412` missing values. |
| `high_intensity_sprints` | `PLAYER_MATCH_STATS` | `sprints_count` | `TRIM()` whitespace and cast text to integer. |
| `injury_description` | `INJURY_RECORDS` | `injury_type` | Extract non-null injury rows into `INJURY_RECORDS`; resolve `64` rows missing descriptions. |
| `recovery_days` | `INJURY_RECORDS` | `expected_recovery_days` | Cast text to integer days. |
| `raw_xml_blob` | *Dropped* | *N/A* | Dropped after extracting atomic goal, card, and sprint metrics to avoid storing unparsed XML. |
| `betting_odds_b365` | *Dropped* | *N/A* | Dropped because bookmaker betting odds are outside the scope of player injury risk analytics. |
