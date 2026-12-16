-- ============================================================================
-- ElevenKicks - World Cup Tournament & Squad Management System
-- Phase 2: ER-to-Relational Schema Mapping (DDL Script)
-- Student: Aryan Mehta | Roll No: 2510992822 | Section: G12
-- ============================================================================

CREATE DATABASE IF NOT EXISTS elevenkicks;
USE elevenkicks;

-- 1. NATIONAL_TEAM
CREATE TABLE NATIONAL_TEAM (
    team_id        INT         NOT NULL,
    country_name   VARCHAR(60) NOT NULL,
    world_ranking  INT         NOT NULL,
    group_assigned CHAR(1)     NOT NULL,
    CONSTRAINT pk_team PRIMARY KEY (team_id),
    CONSTRAINT uq_team_country UNIQUE (country_name),
    CONSTRAINT chk_team_rank CHECK (world_ranking > 0),
    CONSTRAINT chk_team_group CHECK (group_assigned BETWEEN 'A' AND 'L')
);

-- 2. MANAGER
CREATE TABLE MANAGER (
    manager_id        INT          NOT NULL,
    team_id           INT          NOT NULL,
    full_name         VARCHAR(100) NOT NULL,
    nationality       VARCHAR(60)  NOT NULL,
    contract_end_year INT          NOT NULL,
    CONSTRAINT pk_manager PRIMARY KEY (manager_id),
    CONSTRAINT uq_manager_team UNIQUE (team_id),
    CONSTRAINT fk_manager_team FOREIGN KEY (team_id)
        REFERENCES NATIONAL_TEAM (team_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_manager_year CHECK (contract_end_year >= 2000)
);

-- 3. STADIUM
CREATE TABLE STADIUM (
    stadium_id       INT          NOT NULL,
    stadium_name     VARCHAR(100) NOT NULL,
    city             VARCHAR(60)  NOT NULL,
    seating_capacity INT          NOT NULL,
    CONSTRAINT pk_stadium PRIMARY KEY (stadium_id),
    CONSTRAINT uq_stadium_name UNIQUE (stadium_name),
    CONSTRAINT chk_stadium_cap CHECK (seating_capacity > 0)
);

-- 4. REFEREE
CREATE TABLE REFEREE (
    ref_id             INT          NOT NULL,
    referee_name       VARCHAR(100) NOT NULL,
    fifa_license_grade VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_referee PRIMARY KEY (ref_id)
);

-- 5. SPONSOR
CREATE TABLE SPONSOR (
    sponsor_id        INT           NOT NULL,
    brand_name        VARCHAR(100)  NOT NULL,
    industry_category VARCHAR(60)   NOT NULL,
    contract_value    DECIMAL(14,2) NOT NULL,
    CONSTRAINT pk_sponsor PRIMARY KEY (sponsor_id),
    CONSTRAINT uq_sponsor_brand UNIQUE (brand_name),
    CONSTRAINT chk_sponsor_value CHECK (contract_value > 0)
);

-- 6. PLAYER
CREATE TABLE PLAYER (
    player_id       INT         NOT NULL,
    team_id         INT         NOT NULL,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    jersey_number   INT         NOT NULL,
    player_position VARCHAR(20) NOT NULL,
    CONSTRAINT pk_player PRIMARY KEY (player_id),
    CONSTRAINT uq_player_jersey UNIQUE (team_id, jersey_number),
    CONSTRAINT fk_player_team FOREIGN KEY (team_id)
        REFERENCES NATIONAL_TEAM (team_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_player_jersey CHECK (jersey_number BETWEEN 1 AND 99),
    CONSTRAINT chk_player_pos CHECK (player_position IN ('Goalkeeper', 'Defender', 'Midfielder', 'Forward'))
);

-- 7. GROUP_STANDING
CREATE TABLE GROUP_STANDING (
    standing_id    INT NOT NULL,
    team_id        INT NOT NULL,
    points_earned  INT NOT NULL DEFAULT 0,
    matches_played INT NOT NULL DEFAULT 0,
    CONSTRAINT pk_standing PRIMARY KEY (standing_id),
    CONSTRAINT uq_standing_team UNIQUE (team_id),
    CONSTRAINT fk_standing_team FOREIGN KEY (team_id)
        REFERENCES NATIONAL_TEAM (team_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_standing_pts CHECK (points_earned >= 0),
    CONSTRAINT chk_standing_mp CHECK (matches_played >= 0)
);

-- 8. MATCHES
CREATE TABLE MATCHES (
    match_id   INT         NOT NULL,
    stadium_id INT         NOT NULL,
    match_date DATE        NOT NULL,
    stage      VARCHAR(15) NOT NULL,
    CONSTRAINT pk_matches PRIMARY KEY (match_id),
    CONSTRAINT fk_matches_stadium FOREIGN KEY (stadium_id)
        REFERENCES STADIUM (stadium_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_matches_stage CHECK (stage IN ('Group', 'Round of 16', 'Quarter-Final', 'Semi-Final', 'Final'))
);

-- 9. REFEREE_LANGUAGE
CREATE TABLE REFEREE_LANGUAGE (
    ref_id   INT         NOT NULL,
    language VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ref_lang PRIMARY KEY (ref_id, language),
    CONSTRAINT fk_ref_lang_ref FOREIGN KEY (ref_id)
        REFERENCES REFEREE (ref_id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- 10. TEAM_MATCH
CREATE TABLE TEAM_MATCH (
    match_id              INT          NOT NULL,
    team_id               INT          NOT NULL,
    goals_scored_by_team  INT          NOT NULL DEFAULT 0,
    possession_percentage DECIMAL(5,2) NOT NULL DEFAULT 0,
    formation_used        VARCHAR(15)  NOT NULL,
    CONSTRAINT pk_team_match PRIMARY KEY (match_id, team_id),
    CONSTRAINT fk_tm_match FOREIGN KEY (match_id)
        REFERENCES MATCHES (match_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_tm_team FOREIGN KEY (team_id)
        REFERENCES NATIONAL_TEAM (team_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_tm_goals CHECK (goals_scored_by_team >= 0),
    CONSTRAINT chk_tm_poss CHECK (possession_percentage BETWEEN 0 AND 100)
);

-- 11. PLAYER_MATCH
CREATE TABLE PLAYER_MATCH (
    match_id            INT          NOT NULL,
    player_id           INT          NOT NULL,
    minutes_played      INT          NOT NULL DEFAULT 0,
    distance_covered_km DECIMAL(5,2) NOT NULL DEFAULT 0,
    goals_in_match      INT          NOT NULL DEFAULT 0,
    cards_in_match      INT          NOT NULL DEFAULT 0,
    CONSTRAINT pk_player_match PRIMARY KEY (match_id, player_id),
    CONSTRAINT fk_pm_match FOREIGN KEY (match_id)
        REFERENCES MATCHES (match_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pm_player FOREIGN KEY (player_id)
        REFERENCES PLAYER (player_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_pm_minutes CHECK (minutes_played BETWEEN 0 AND 130),
    CONSTRAINT chk_pm_distance CHECK (distance_covered_km >= 0),
    CONSTRAINT chk_pm_goals CHECK (goals_in_match >= 0),
    CONSTRAINT chk_pm_cards CHECK (cards_in_match BETWEEN 0 AND 2)
);

-- 12. MATCH_REFEREE
CREATE TABLE MATCH_REFEREE (
    match_id      INT         NOT NULL,
    ref_id        INT         NOT NULL,
    role_assigned VARCHAR(15) NOT NULL,
    CONSTRAINT pk_match_referee PRIMARY KEY (match_id, ref_id),
    CONSTRAINT fk_mr_match FOREIGN KEY (match_id)
        REFERENCES MATCHES (match_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_mr_ref FOREIGN KEY (ref_id)
        REFERENCES REFEREE (ref_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_mr_role CHECK (role_assigned IN ('Head Referee', 'Linesman', 'VAR'))
);

-- 13. TEAM_SPONSOR
CREATE TABLE TEAM_SPONSOR (
    sponsor_id          INT           NOT NULL,
    team_id             INT           NOT NULL,
    sponsorship_amount  DECIMAL(14,2) NOT NULL,
    contract_start_date DATE          NOT NULL,
    CONSTRAINT pk_team_sponsor PRIMARY KEY (sponsor_id, team_id),
    CONSTRAINT fk_ts_sponsor FOREIGN KEY (sponsor_id)
        REFERENCES SPONSOR (sponsor_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ts_team FOREIGN KEY (team_id)
        REFERENCES NATIONAL_TEAM (team_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ts_amount CHECK (sponsorship_amount > 0)
);

-- 14. MATCH_EVENT
CREATE TABLE MATCH_EVENT (
    match_id        INT         NOT NULL,
    event_no        INT         NOT NULL,
    minute_occurred INT         NOT NULL,
    event_type      VARCHAR(15) NOT NULL,
    player_id       INT         NOT NULL,
    sub_player_id   INT         NULL,
    CONSTRAINT pk_match_event PRIMARY KEY (match_id, event_no),
    CONSTRAINT fk_me_match FOREIGN KEY (match_id)
        REFERENCES MATCHES (match_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_me_player FOREIGN KEY (match_id, player_id)
        REFERENCES PLAYER_MATCH (match_id, player_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_me_sub FOREIGN KEY (match_id, sub_player_id)
        REFERENCES PLAYER_MATCH (match_id, player_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_me_no CHECK (event_no > 0),
    CONSTRAINT chk_me_minute CHECK (minute_occurred BETWEEN 0 AND 130),
    CONSTRAINT chk_me_type CHECK (event_type IN ('Goal', 'Yellow Card', 'Red Card', 'Substitution')),
    CONSTRAINT chk_me_sub CHECK (
        (event_type = 'Substitution' AND sub_player_id IS NOT NULL AND sub_player_id <> player_id)
        OR (event_type <> 'Substitution' AND sub_player_id IS NULL)
    )
);

-- 15-16. Views for Derived Attributes
CREATE VIEW VW_MATCH_TOTAL_GOALS AS
SELECT m.match_id, COUNT(e.event_no) AS total_goals
FROM MATCHES m
LEFT JOIN MATCH_EVENT e ON e.match_id = m.match_id AND e.event_type = 'Goal'
GROUP BY m.match_id;

CREATE VIEW VW_GROUP_TABLE AS
SELECT gs.standing_id, gs.team_id, gs.points_earned, gs.matches_played,
       COALESCE(SUM(tm.goals_scored_by_team - opp.goals_scored_by_team), 0) AS goal_difference
FROM GROUP_STANDING gs
LEFT JOIN TEAM_MATCH tm  ON tm.team_id = gs.team_id
LEFT JOIN TEAM_MATCH opp ON opp.match_id = tm.match_id AND opp.team_id <> tm.team_id
GROUP BY gs.standing_id, gs.team_id, gs.points_earned, gs.matches_played;