-- Phase 3 queries and constraint tests
-- Aryan Mehta (2510992822)

USE elevenkicks;

-- Q1
SHOW FULL TABLES;
SHOW CREATE TABLE MATCH_EVENT;

-- Q2 row counts
SELECT 'NATIONAL_TEAM' AS table_name, COUNT(*) AS rows_loaded FROM NATIONAL_TEAM
UNION ALL SELECT 'MANAGER', COUNT(*) FROM MANAGER
UNION ALL SELECT 'PLAYER', COUNT(*) FROM PLAYER
UNION ALL SELECT 'STADIUM', COUNT(*) FROM STADIUM
UNION ALL SELECT 'MATCHES', COUNT(*) FROM MATCHES
UNION ALL SELECT 'MATCH_EVENT', COUNT(*) FROM MATCH_EVENT
UNION ALL SELECT 'REFEREE', COUNT(*) FROM REFEREE
UNION ALL SELECT 'REFEREE_LANGUAGE', COUNT(*) FROM REFEREE_LANGUAGE
UNION ALL SELECT 'GROUP_STANDING', COUNT(*) FROM GROUP_STANDING
UNION ALL SELECT 'SPONSOR', COUNT(*) FROM SPONSOR
UNION ALL SELECT 'TEAM_MATCH', COUNT(*) FROM TEAM_MATCH
UNION ALL SELECT 'PLAYER_MATCH', COUNT(*) FROM PLAYER_MATCH
UNION ALL SELECT 'MATCH_REFEREE', COUNT(*) FROM MATCH_REFEREE
UNION ALL SELECT 'TEAM_SPONSOR', COUNT(*) FROM TEAM_SPONSOR;

-- Q3 fixtures
SELECT m.match_id, m.match_date, m.stage, s.stadium_name, s.city,
       t.country_name, tm.goals_scored_by_team, tm.formation_used
FROM MATCHES m
JOIN STADIUM s       ON s.stadium_id = m.stadium_id
JOIN TEAM_MATCH tm   ON tm.match_id  = m.match_id
JOIN NATIONAL_TEAM t ON t.team_id    = tm.team_id
ORDER BY m.match_id, t.country_name;

-- Q4 match events
SELECT e.match_id, e.event_no, e.minute_occurred, e.event_type,
       CONCAT(p.first_name,' ',p.last_name) AS player, t.country_name
FROM MATCH_EVENT e
JOIN PLAYER p        ON p.player_id = e.player_id
JOIN NATIONAL_TEAM t ON t.team_id   = p.team_id
ORDER BY e.match_id, e.event_no;

-- Q5 squads and managers
SELECT t.country_name, mg.full_name AS manager, p.first_name, p.last_name,
       p.jersey_number, p.player_position
FROM NATIONAL_TEAM t
JOIN MANAGER mg ON mg.team_id = t.team_id
JOIN PLAYER p   ON p.team_id  = t.team_id
ORDER BY t.country_name, p.jersey_number;

-- Q6 referees and languages
SELECT mr.match_id, r.referee_name, mr.role_assigned,
       GROUP_CONCAT(rl.language ORDER BY rl.language SEPARATOR ', ') AS languages
FROM MATCH_REFEREE mr
JOIN REFEREE r           ON r.ref_id  = mr.ref_id
JOIN REFEREE_LANGUAGE rl ON rl.ref_id = r.ref_id
GROUP BY mr.match_id, r.referee_name, mr.role_assigned
ORDER BY mr.match_id, mr.role_assigned;

-- Q7 sponsors
SELECT t.country_name, sp.brand_name, ts.sponsorship_amount, ts.contract_start_date
FROM TEAM_SPONSOR ts
JOIN SPONSOR sp      ON sp.sponsor_id = ts.sponsor_id
JOIN NATIONAL_TEAM t ON t.team_id     = ts.team_id
ORDER BY t.country_name;

-- Q8 views
SELECT * FROM VW_MATCH_TOTAL_GOALS;

SELECT g.team_id, t.country_name, g.points_earned, g.matches_played, g.goal_difference
FROM VW_GROUP_TABLE g
JOIN NATIONAL_TEAM t ON t.team_id = g.team_id
ORDER BY g.points_earned DESC, g.goal_difference DESC;

-- Q9 lossless join check
SELECT COUNT(*) AS rebuilt_rows
FROM PLAYER_MATCH pm
JOIN PLAYER p        ON p.player_id  = pm.player_id
JOIN NATIONAL_TEAM t ON t.team_id    = p.team_id
JOIN MATCHES m       ON m.match_id   = pm.match_id
JOIN STADIUM s       ON s.stadium_id = m.stadium_id;

SELECT COUNT(*) AS original_rows FROM PLAYER_MATCH;

-- Q10 orphan checks
SELECT 'PLAYER -> NATIONAL_TEAM' AS fk_check, COUNT(*) AS orphan_rows
FROM PLAYER p LEFT JOIN NATIONAL_TEAM t ON t.team_id = p.team_id WHERE t.team_id IS NULL
UNION ALL SELECT 'MATCHES -> STADIUM', COUNT(*)
FROM MATCHES m LEFT JOIN STADIUM s ON s.stadium_id = m.stadium_id WHERE s.stadium_id IS NULL
UNION ALL SELECT 'MATCH_EVENT -> PLAYER_MATCH', COUNT(*)
FROM MATCH_EVENT e LEFT JOIN PLAYER_MATCH pm ON pm.match_id = e.match_id AND pm.player_id = e.player_id
WHERE pm.player_id IS NULL;

-- Q11 FD checks
SELECT team_id, COUNT(DISTINCT country_name) AS n FROM NATIONAL_TEAM GROUP BY team_id HAVING n > 1;
SELECT match_id, COUNT(DISTINCT stadium_id) AS n FROM MATCHES GROUP BY match_id HAVING n > 1;

-- Q12 referee count check
SELECT match_id, COUNT(*) AS officials FROM MATCH_REFEREE GROUP BY match_id HAVING COUNT(*) < 3;

-- cascade test
START TRANSACTION;
DELETE FROM MATCHES WHERE match_id = 2;
SELECT COUNT(*) AS events_left_for_match2 FROM MATCH_EVENT WHERE match_id = 2;
ROLLBACK;

-- negative tests (commented out so script runs without stopping)
-- INSERT INTO NATIONAL_TEAM VALUES (1,'Spain',4,'C');
-- INSERT INTO PLAYER VALUES (99,999,'Ghost','Player',7,'Forward');
-- INSERT INTO PLAYER VALUES (98,1,'Dup','Jersey',10,'Forward');
-- INSERT INTO MATCHES VALUES (9,NULL,'2026-06-20','Group');
-- INSERT INTO MATCHES VALUES (9,1,'2026-06-20','Friendly');
-- INSERT INTO MATCH_EVENT VALUES (2,3,80,'Goal',1,NULL);
-- INSERT INTO TEAM_SPONSOR VALUES (3,1,0,'2026-03-01');
-- INSERT INTO MATCH_EVENT VALUES (2,3,80,'Substitution',8,NULL);
-- DELETE FROM NATIONAL_TEAM WHERE team_id = 1;