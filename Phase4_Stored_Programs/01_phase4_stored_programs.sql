-- Phase 4 stored programs (table, functions, triggers, procedures, cursors)
-- Aryan Mehta (2510992822)

USE elevenkicks;

-- supporting table for cursor 2
DROP TABLE IF EXISTS SQUAD_COMPLIANCE_REPORT;
CREATE TABLE SQUAD_COMPLIANCE_REPORT (
    report_id          INT AUTO_INCREMENT PRIMARY KEY,
    team_id            INT NOT NULL,
    country_name       VARCHAR(60) NOT NULL,
    players_registered INT NOT NULL,
    players_required   INT NOT NULL DEFAULT 26,
    shortfall          INT NOT NULL,
    squad_status       VARCHAR(40) NOT NULL,
    generated_on       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

-- Function 1: fn_match_points
DROP FUNCTION IF EXISTS fn_match_points$$
CREATE FUNCTION fn_match_points(p_goals_for INT, p_goals_against INT)
RETURNS INT
DETERMINISTIC
BEGIN
    IF p_goals_for IS NULL OR p_goals_against IS NULL
       OR p_goals_for < 0 OR p_goals_against < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'fn_match_points: goals must be non-negative and not NULL';
    END IF;

    IF p_goals_for > p_goals_against THEN
        RETURN 3;
    ELSEIF p_goals_for = p_goals_against THEN
        RETURN 1;
    END IF;
    RETURN 0;
END$$

-- Function 2: fn_squad_status
DROP FUNCTION IF EXISTS fn_squad_status$$
CREATE FUNCTION fn_squad_status(p_team_id INT)
RETURNS VARCHAR(40)
READS SQL DATA
BEGIN
    DECLARE v_team_count   INT DEFAULT 0;
    DECLARE v_player_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN 'ERROR';

    IF p_team_id IS NULL THEN
        RETURN 'INVALID TEAM';
    END IF;

    SELECT COUNT(*) INTO v_team_count FROM NATIONAL_TEAM WHERE team_id = p_team_id;
    IF v_team_count = 0 THEN
        RETURN 'INVALID TEAM';
    END IF;

    SELECT COUNT(*) INTO v_player_count FROM PLAYER WHERE team_id = p_team_id;
    IF v_player_count = 26 THEN
        RETURN 'COMPLETE';
    ELSEIF v_player_count < 26 THEN
        RETURN CONCAT('INCOMPLETE (', v_player_count, '/26)');
    END IF;
    RETURN CONCAT('OVERFULL (', v_player_count, '/26)');
END$$

-- Trigger 1: trg_player_before_insert_squad_limit
DROP TRIGGER IF EXISTS trg_player_before_insert_squad_limit$$
CREATE TRIGGER trg_player_before_insert_squad_limit
BEFORE INSERT ON PLAYER
FOR EACH ROW
BEGIN
    DECLARE v_squad_size INT DEFAULT 0;
    DECLARE v_msg VARCHAR(200);

    SET NEW.first_name = TRIM(NEW.first_name);
    SET NEW.last_name  = TRIM(NEW.last_name);

    IF NEW.first_name = '' OR NEW.last_name = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Player first name and last name must not be blank';
    END IF;

    SELECT COUNT(*) INTO v_squad_size FROM PLAYER WHERE team_id = NEW.team_id;
    IF v_squad_size >= 26 THEN
        SET v_msg = CONCAT('Squad limit reached: team ', NEW.team_id,
                           ' already has 26 registered players (Rule 2)');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$

-- Trigger 2: trg_match_event_after_insert
DROP TRIGGER IF EXISTS trg_match_event_after_insert$$
CREATE TRIGGER trg_match_event_after_insert
AFTER INSERT ON MATCH_EVENT
FOR EACH ROW
BEGIN
    DECLARE v_team_id INT;

    IF NEW.event_type = 'Goal' THEN
        SELECT team_id INTO v_team_id FROM PLAYER WHERE player_id = NEW.player_id;

        UPDATE PLAYER_MATCH
        SET goals_in_match = goals_in_match + 1
        WHERE match_id = NEW.match_id AND player_id = NEW.player_id;

        UPDATE TEAM_MATCH
        SET goals_scored_by_team = goals_scored_by_team + 1
        WHERE match_id = NEW.match_id AND team_id = v_team_id;

        IF ROW_COUNT() = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Goal rejected: scoring team has no TEAM_MATCH row for this match';
        END IF;
    ELSEIF NEW.event_type IN ('Yellow Card', 'Red Card') THEN
        UPDATE PLAYER_MATCH
        SET cards_in_match = LEAST(cards_in_match + 1, 2)
        WHERE match_id = NEW.match_id AND player_id = NEW.player_id;
    END IF;
END$$

-- Procedure 1: sp_register_player
DROP PROCEDURE IF EXISTS sp_register_player$$
CREATE PROCEDURE sp_register_player(
    IN  p_player_id  INT,
    IN  p_team_id    INT,
    IN  p_first_name VARCHAR(50),
    IN  p_last_name  VARCHAR(50),
    IN  p_jersey     INT,
    IN  p_position   VARCHAR(20),
    OUT p_squad_size INT,
    OUT p_status     VARCHAR(200)
)
BEGIN
    DECLARE v_msg TEXT;

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SELECT COUNT(*) INTO p_squad_size FROM PLAYER WHERE team_id = p_team_id;
        SET p_status = 'FAILED: duplicate player_id or jersey number in this team';
    END;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        ROLLBACK;
        SET p_squad_size = NULL;
        SET p_status = 'FAILED: team_id does not exist in NATIONAL_TEAM';
    END;

    DECLARE EXIT HANDLER FOR 3819
    BEGIN
        ROLLBACK;
        SELECT COUNT(*) INTO p_squad_size FROM PLAYER WHERE team_id = p_team_id;
        SET p_status = 'FAILED: jersey must be 1-99 and position must be a valid position';
    END;

    DECLARE EXIT HANDLER FOR SQLSTATE '45000'
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SELECT COUNT(*) INTO p_squad_size FROM PLAYER WHERE team_id = p_team_id;
        SET p_status = CONCAT('FAILED: ', v_msg);
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_squad_size = NULL;
        SET p_status = CONCAT('FAILED: unexpected error - ', v_msg);
    END;

    IF p_first_name IS NULL OR TRIM(p_first_name) = ''
       OR p_last_name IS NULL OR TRIM(p_last_name) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'first name and last name are required';
    END IF;

    START TRANSACTION;
    INSERT INTO PLAYER (player_id, team_id, first_name, last_name, jersey_number, player_position)
    VALUES (p_player_id, p_team_id, p_first_name, p_last_name, p_jersey, p_position);
    COMMIT;

    SELECT COUNT(*) INTO p_squad_size FROM PLAYER WHERE team_id = p_team_id;
    SET p_status = CONCAT('SUCCESS: player ', p_player_id, ' registered - squad size is ', p_squad_size);
END$$

-- Procedure 2: sp_record_match_event
DROP PROCEDURE IF EXISTS sp_record_match_event$$
CREATE PROCEDURE sp_record_match_event(
    IN  p_match_id      INT,
    IN  p_minute        INT,
    IN  p_event_type    VARCHAR(15),
    IN  p_player_id     INT,
    IN  p_sub_player_id INT,
    OUT p_event_no      INT,
    OUT p_status        VARCHAR(200)
)
BEGIN
    DECLARE v_next_no INT DEFAULT 0;
    DECLARE v_msg     TEXT;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        ROLLBACK;
        SET p_event_no = NULL;
        SET p_status = 'FAILED: match not found, or player/substitute not in this match (Rule 3)';
    END;

    DECLARE EXIT HANDLER FOR 3819
    BEGIN
        ROLLBACK;
        SET p_event_no = NULL;
        SET p_status = 'FAILED: invalid minute (0-130), event type, or substitution data';
    END;

    DECLARE EXIT HANDLER FOR SQLSTATE '45000'
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_event_no = NULL;
        SET p_status = CONCAT('FAILED: ', v_msg);
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_event_no = NULL;
        SET p_status = CONCAT('FAILED: unexpected error - ', v_msg);
    END;

    START TRANSACTION;
    SELECT COALESCE(MAX(event_no), 0) + 1 INTO v_next_no
    FROM MATCH_EVENT WHERE match_id = p_match_id FOR UPDATE;

    INSERT INTO MATCH_EVENT (match_id, event_no, minute_occurred, event_type, player_id, sub_player_id)
    VALUES (p_match_id, v_next_no, p_minute, p_event_type, p_player_id, p_sub_player_id);
    COMMIT;

    SET p_event_no = v_next_no;
    SET p_status = CONCAT('SUCCESS: ', p_event_type, ' recorded as event ', v_next_no);
END$$

-- Cursor 1: cur_recalculate_group_standings
DROP PROCEDURE IF EXISTS cur_recalculate_group_standings$$
CREATE PROCEDURE cur_recalculate_group_standings(
    OUT p_teams_updated INT,
    OUT p_status        VARCHAR(200)
)
BEGIN
    DECLARE v_done        INT DEFAULT 0;
    DECLARE v_standing_id INT;
    DECLARE v_team_id     INT;
    DECLARE v_played      INT DEFAULT 0;
    DECLARE v_points      INT DEFAULT 0;
    DECLARE v_err_no      INT;
    DECLARE v_err_msg     TEXT;

    DECLARE cur_teams CURSOR FOR
        SELECT standing_id, team_id FROM GROUP_STANDING ORDER BY standing_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err_no = MYSQL_ERRNO, v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_teams_updated = 0;
        SET p_status = CONCAT('ERROR ', v_err_no, ': ', v_err_msg, ' (all changes rolled back)');
    END;

    SET p_teams_updated = 0;
    START TRANSACTION;
    OPEN cur_teams;

    read_loop: LOOP
        FETCH cur_teams INTO v_standing_id, v_team_id;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT COUNT(*),
               COALESCE(SUM(fn_match_points(tm.goals_scored_by_team, opp.goals_scored_by_team)), 0)
        INTO v_played, v_points
        FROM TEAM_MATCH tm
        JOIN MATCHES m      ON m.match_id = tm.match_id AND m.stage = 'Group'
        JOIN TEAM_MATCH opp ON opp.match_id = tm.match_id AND opp.team_id <> tm.team_id
        WHERE tm.team_id = v_team_id;

        UPDATE GROUP_STANDING
        SET matches_played = v_played,
            points_earned  = v_points
        WHERE standing_id = v_standing_id;

        SET p_teams_updated = p_teams_updated + 1;
    END LOOP read_loop;

    CLOSE cur_teams;
    COMMIT;
    SET p_status = CONCAT('SUCCESS: ', p_teams_updated, ' group standings recalculated');
END$$

-- Cursor 2: cur_squad_compliance_report
DROP PROCEDURE IF EXISTS cur_squad_compliance_report$$
CREATE PROCEDURE cur_squad_compliance_report(
    OUT p_teams_checked    INT,
    OUT p_teams_incomplete INT,
    OUT p_status           VARCHAR(200)
)
BEGIN
    DECLARE v_done       INT DEFAULT 0;
    DECLARE v_team_id    INT;
    DECLARE v_country    VARCHAR(60);
    DECLARE v_registered INT;
    DECLARE v_status     VARCHAR(40);
    DECLARE v_err_no     INT;
    DECLARE v_err_msg    TEXT;

    DECLARE cur_squads CURSOR FOR
        SELECT t.team_id, t.country_name, COUNT(p.player_id)
        FROM NATIONAL_TEAM t
        LEFT JOIN PLAYER p ON p.team_id = t.team_id
        GROUP BY t.team_id, t.country_name
        ORDER BY t.team_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err_no = MYSQL_ERRNO, v_err_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_teams_checked = 0;
        SET p_teams_incomplete = 0;
        SET p_status = CONCAT('ERROR ', v_err_no, ': ', v_err_msg);
    END;

    SET p_teams_checked = 0;
    SET p_teams_incomplete = 0;
    START TRANSACTION;
    DELETE FROM SQUAD_COMPLIANCE_REPORT;
    OPEN cur_squads;

    squad_loop: LOOP
        FETCH cur_squads INTO v_team_id, v_country, v_registered;
        IF v_done = 1 THEN
            LEAVE squad_loop;
        END IF;

        SET v_status = fn_squad_status(v_team_id);

        INSERT INTO SQUAD_COMPLIANCE_REPORT
            (team_id, country_name, players_registered, players_required, shortfall, squad_status)
        VALUES
            (v_team_id, v_country, v_registered, 26, GREATEST(26 - v_registered, 0), v_status);

        SET p_teams_checked = p_teams_checked + 1;
        IF v_status <> 'COMPLETE' THEN
            SET p_teams_incomplete = p_teams_incomplete + 1;
        END IF;
    END LOOP squad_loop;

    CLOSE cur_squads;
    COMMIT;
    SET p_status = CONCAT('SUCCESS: ', p_teams_checked, ' squads checked, ', p_teams_incomplete, ' not compliant');
END$$

DELIMITER ;