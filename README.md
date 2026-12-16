# ElevenKicks - World Cup Tournament & Squad Management System

This repository contains the Database Management Systems (DBMS) project for **ElevenKicks**, implemented in **MySQL 8.0** across four phases—from the initial case study and ER modeling to BCNF normalization and stored programs.

**Student:** Aryan Mehta  
**Roll Number:** 2510992822  
**Section:** G12  

---

## Project Structure

- **`Phase1_Case_Study/`**  
  Case study specification covering the 9 entities, 9 relationships, and 7 business rules.
  - `ElevenKicks_Case_Study_Phase1.pdf`

- **`Phase2_ER_and_Relational_Schema/`**  
  Individual and integrated Chen ER diagrams, relational schema mapping, and the initial DDL script.
  - `01_phase2_ddl_schema.sql`
  - `ElevenKicks_DBMS_Phase2.pdf`

- **`Phase3_Normalization_and_SQL/`**  
  Step-by-step normalization (1NF to BCNF) resulting in 14 base tables and 2 views (`VW_MATCH_TOTAL_GOALS`, `VW_GROUP_TABLE`), sample data, JOIN queries, and constraint tests.
  - `01_phase3_schema_and_views.sql`
  - `02_phase3_sample_data.sql`
  - `03_phase3_queries_and_tests.sql`
  - `ElevenKicks_Phase3_Final.docx`

- **`Phase4_Stored_Programs/`**  
  Adds the `SQUAD_COMPLIANCE_REPORT` audit table and 8 stored programs with exception handling:
  - **Functions:** `fn_match_points`, `fn_squad_status`
  - **Triggers:** `trg_player_before_insert_squad_limit`, `trg_match_event_after_insert`
  - **Stored Procedures:** `sp_register_player`, `sp_record_match_event`
  - **Cursors:** `cur_recalculate_group_standings`, `cur_squad_compliance_report`
  - Files: `01_phase4_stored_programs.sql`, `02_phase4_demo_and_verification.sql`, `ElevenKicks_DBMS_Project_Phase_4_Report_SUBMIT.pdf`

---

## How to Run (MySQL Command Prompt)

1. Clone the repository and open MySQL CLI from the project root folder:
   ```bash
   mysql -u root -p
