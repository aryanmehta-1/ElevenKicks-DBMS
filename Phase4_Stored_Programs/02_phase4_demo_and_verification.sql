-- Phase 4 demo execution and data dictionary verification
-- Aryan Mehta (2510992822)

USE elevenkicks;

-- 1. Function: fn_match_points
SELECT fn_match_points(2,1) AS win, fn_match_points(1,1) AS draw, fn_match_points(0,3) AS loss;

SELECT tm.match_id, n.country_name,
       tm.goals_scored_by_team AS goals_for,
       opp.goals_scored_by_team AS goals_against,
       fn_match_points(tm.goals_scored_by_team, opp.goals_scored_by_team) AS points
FROM TEAM_MATCH tm
JOIN TEAM_MATCH opp ON opp.match_id = tm.match_id AND opp.team_id <> tm.team_id
JOIN NATIONAL_TEAM n ON n.team_id = tm.team_id
ORDER BY tm.match_id, tm.team_id;

-- negative tests (Error 1644)
-- SELECT fn_match_points(-1, 2);
-- SELECT fn_match_points(NULL, 2);

-- 2. Function: fn_squad_status
SELECT team_id, country_name, fn_squad_status(team_id) AS squad_status
FROM NATIONAL_TEAM ORDER BY team_id;

SELECT fn_squad_status(99) AS unknown_team, fn_squad_status(NULL) AS null_team;

-- 3. Trigger: trg_player_before_insert_squad_limit
INSERT INTO PLAYER (player_id, team_id, first_name, last_name, jersey_number, player_position)
SELECT 100 + n, 4, 'Test', CONCAT('Player', n), 10 + n, 'Midfielder'
FROM (WITH RECURSIVE s(n) AS (SELECT 1 UNION ALL SELECT n + 1 FROM s WHERE n < 23)
      SELECT n FROM s) x;

SELECT team_id, COUNT(*) AS players, fn_squad_status(team_id) AS squad_status
FROM PLAYER GROUP BY team_id ORDER BY team_id;

-- negative tests (Error 1644: 27th player and blank name)
-- INSERT INTO PLAYER VALUES (200, 4, 'Extra', 'Striker', 50, 'Forward');
-- INSERT INTO PLAYER VALUES (201, 3, '   ', 'Nobody', 50, 'Forward');

INSERT INTO PLAYER VALUES (202, 3, '  Pedro  ', '  Gomes  ', 7, 'Forward');
SELECT player_id, CONCAT('[', first_name, '] [', last_name, ']') AS stored_name
FROM PLAYER WHERE player_id = 202;
DELETE FROM PLAYER WHERE player_id = 202;

-- 4. Trigger: trg_match_event_after_insert
SELECT 'BEFORE' AS stage, pm.player_id, pm.goals_in_match, pm.cards_in_match,
       tm.team_id, tm.goals_scored_by_team AS team_goals
FROM PLAYER_MATCH pm
JOIN PLAYER p ON p.player_id = pm.player_id
JOIN TEAM_MATCH tm ON tm.match_id = pm.match_id AND tm.team_id = p.team_id
WHERE pm.match_id = 2 AND pm.player_id IN (9, 11) ORDER BY pm.player_id;

INSERT INTO MATCH_EVENT VALUES (2, 3, 80, 'Goal', 9, NULL);
INSERT INTO MATCH_EVENT VALUES (2, 4, 85, 'Yellow Card', 11, NULL);

SELECT 'AFTER' AS stage, pm.player_id, pm.goals_in_match, pm.cards_in_match,
       tm.team_id, tm.goals_scored_by_team AS team_goals
FROM PLAYER_MATCH pm
JOIN PLAYER p ON p.player_id = pm.player_id
JOIN TEAM_MATCH tm ON tm.match_id = pm.match_id AND tm.team_id = p.team_id
WHERE pm.match_id = 2 AND pm.player_id IN (9, 11) ORDER BY pm.player_id;

-- negative test (Error 1644: player's team not in match)
-- INSERT INTO PLAYER_MATCH (match_id, player_id, minutes_played) VALUES (2, 1, 10);
-- INSERT INTO MATCH_EVENT VALUES (2, 5, 86, 'Goal', 1, NULL);
-- DELETE FROM PLAYER_MATCH WHERE match_id = 2 AND player_id = 1;

-- 5. Procedure: sp_register_player
CALL sp_register_player(13, 1, 'Nicolas', 'Paz', 5, 'Defender', @size, @status);
SELECT @size AS squad_size, @status AS status;

CALL sp_register_player(14, 1, 'Test', 'Dup', 10, 'Forward', @size, @status);
SELECT @size AS squad_size, @status AS status;

CALL sp_register_player(15, 99, 'Ghost', 'Player', 7, 'Forward', @size, @status);
SELECT @size AS squad_size, @status AS status;

CALL sp_register_player(16, 2, 'Sam', 'Coach', 20, 'Manager', @size, @status);
SELECT @size AS squad_size, @status AS status;

CALL sp_register_player(17, 2, '', 'Blank', 20, 'Forward', @size, @status);
SELECT @size AS squad_size, @status AS status;

CALL sp_register_player(18, 4, 'Extra', 'Man', 50, 'Forward', @size, @status);
SELECT @size AS squad_size, @status AS status;

SELECT player_id, team_id, first_name, last_name, jersey_number, player_position
FROM PLAYER WHERE player_id IN (13, 14, 15, 16, 17, 18);

-- 6. Procedure: sp_record_match_event
CALL sp_record_match_event(1, 88, 'Goal', 3, NULL, @eno, @status);
SELECT @eno AS event_no, @status AS status;

CALL sp_record_match_event(2, 72, 'Yellow Card', 12, NULL, @eno, @status);
SELECT @eno AS event_no, @status AS status;

CALL sp_record_match_event(2, 75, 'Goal', 1, NULL, @eno, @status);
SELECT @eno AS event_no, @status AS status;

CALL sp_record_match_event(2, 76, 'Substitution', 8, NULL, @eno, @status);
SELECT @eno AS event_no, @status AS status;

CALL sp_record_match_event(2, 200, 'Goal', 8, NULL, @eno, @status);
SELECT @eno AS event_no, @status AS status;

CALL sp_record_match_event(9, 10, 'Goal', 8, NULL, @eno, @status);
SELECT @eno AS event_no, @status AS status;

SELECT match_id, event_no, minute_occurred, event_type, player_id
FROM MATCH_EVENT WHERE (match_id = 1 AND event_no >= 5) OR match_id = 2
ORDER BY match_id, event_no;

-- 7. Cursor 1: cur_recalculate_group_standings
ALTER TABLE GROUP_STANDING
    ADD CONSTRAINT chk_demo CHECK (standing_id <> 3 OR points_earned < 3);
CALL cur_recalculate_group_standings(@updated, @status);
SELECT @updated AS teams_updated, @status AS status;

ALTER TABLE GROUP_STANDING DROP CHECK chk_demo;
CALL cur_recalculate_group_standings(@updated, @status);
SELECT @updated AS teams_updated, @status AS status;

SELECT g.standing_id, n.country_name, g.matches_played, g.points_earned, v.goal_difference
FROM GROUP_STANDING g
JOIN NATIONAL_TEAM n ON n.team_id = g.team_id
JOIN VW_GROUP_TABLE v ON v.standing_id = g.standing_id
ORDER BY g.standing_id;

-- 8. Cursor 2: cur_squad_compliance_report
CALL cur_squad_compliance_report(@checked, @incomplete, @status);
SELECT @checked AS teams_checked, @incomplete AS not_compliant, @status AS status;

SELECT report_id, team_id, country_name, players_registered, players_required,
       shortfall, squad_status
FROM SQUAD_COMPLIANCE_REPORT ORDER BY report_id;

RENAME TABLE SQUAD_COMPLIANCE_REPORT TO SQUAD_REPORT_TMP;
CALL cur_squad_compliance_report(@checked, @incomplete, @status);
SELECT @checked AS teams_checked, @status AS status;
RENAME TABLE SQUAD_REPORT_TMP TO SQUAD_COMPLIANCE_REPORT;

-- 9. Data dictionary verification
SELECT ROUTINE_NAME, ROUTINE_TYPE, DATA_TYPE AS RETURNS_TYPE, SQL_DATA_ACCESS
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'elevenkicks'
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

SELECT TRIGGER_NAME, ACTION_TIMING, EVENT_MANIPULATION, EVENT_OBJECT_TABLE
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'elevenkicks'
ORDER BY TRIGGER_NAME;