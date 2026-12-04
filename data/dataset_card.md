# Dataset Card: Football Match Performance & Player Injury Risk Management System

## 1. Dataset Metadata

* **Raw File Location:** `data/raw/european_soccer_raw_extract.csv` *(stored untouched and read-only as downloaded)*
* **Source Link:** [European Soccer Database — Kaggle](https://www.kaggle.com/datasets/hugomathien/soccer)
* **License:** Open Database License (ODbL) / Educational & Academic Research Use
* **Format:** Wide flat CSV extract (joined from raw SQLite tables `Match`, `Player`, `Team`, and XML match event payloads)
* **Size:** 25,979 match records and 11,060 player records (~312 MB uncompressed; exceeds the 500-record minimum requirement)
* **Date Collected:** November 16, 2026
* **What One Record Represents:** One wide flat row represents a single player's appearance, physical telemetry, and injury/card status within a specific professional football match, bundled alongside nested/repeated team and match metadata.
* **Anonymization & Privacy Compliance:** Publicly available professional football statistics contain no private personal contact information (no phone numbers, home addresses, national IDs, or medical insurance numbers). Player records are indexed using surrogate `player_id` keys.

---

## 2. Data Quality Audit Report (Unaltered Counts)

> **Important Note:** Per Phase II guidelines, no modifications have been made to `data/raw/`. The exact issue counts documented below establish our cleaning checklist for Phase IV.

### 2.1 Missing Values
* **`distance_covered_km`:** `1,412` missing/NULL records (primarily from early 2008/2009 seasons prior to standardized optical tracking).
* **`injury_type` & `expected_recovery_days`:** `21,840` NULL values (expected when a player completed a match uninjured; however, `64` records contain an active injury flag without a corresponding injury description).
* **`match_date`:** `19` missing date entries.

### 2.2 Duplicate Rows
* **Exact Duplicate Records:** `43` duplicate player-match stat rows caused by overlapping XML match event exports.

### 2.3 Inconsistent Text & Formatting
* **`position`:** `6` inconsistent spellings/abbreviations for identical tactical roles (`"CM"`, `"Central Midfield"`, `"Midfielder"`, `"CDM"`, `"CAM"`, `"mid"`).
* **`stadium`:** `14` clubs exhibit multiple stadium name variations across seasons (e.g., `"Old Trafford"` vs. `"Old Trafford Stadium"`).

### 2.4 Incorrect Data Types (Stored as Text)
* **`match_date`:** Stored as raw ISO text strings (`"2016-05-15 00:00:00"`) rather than a proper `DATE` type.
* **`minutes_played` & `sprints_count`:** Stored as text strings with leading/trailing whitespace (`"90 "`, `" 14"`) across `318` rows.
* **`distance_covered_km`:** Stored as text strings containing unit suffixes (`"11.4 km"`) across `512` rows.
