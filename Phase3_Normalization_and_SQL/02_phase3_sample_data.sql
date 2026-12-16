-- ElevenKicks DBMS Project - Phase 3 Sample Data
-- Aryan Mehta | 2510992822 | G12

USE elevenkicks;

INSERT INTO NATIONAL_TEAM (team_id, country_name, world_ranking, group_assigned) VALUES
 (1,'Argentina',3,'A'),(2,'France',2,'A'),(3,'Brazil',1,'B'),(4,'Germany',5,'B');

INSERT INTO MANAGER (manager_id, team_id, full_name, nationality, contract_end_year) VALUES
 (1,1,'Carlos Mendez','Argentine',2028),
 (2,2,'Pierre Laurent','French',2030),
 (3,3,'Joao Pereira','Brazilian',2029),
 (4,4,'Stefan Wagner','German',2028);

INSERT INTO STADIUM (stadium_id, stadium_name, city, seating_capacity) VALUES
 (1,'Azteca Grand Stadium','Mexico City',83000),
 (2,'Liberty Dome','New York',82500),
 (3,'Maple Arena','Toronto',45000);

INSERT INTO REFEREE (ref_id, referee_name, fifa_license_grade) VALUES
 (1,'Marco Bianchi','Elite'),(2,'Ahmed Farouk','Grade 1'),
 (3,'Kenji Watanabe','Grade 1'),(4,'Daniel Ortiz','Elite');

INSERT INTO REFEREE_LANGUAGE (ref_id, language) VALUES
 (1,'Italian'),(1,'English'),(2,'Arabic'),(2,'English'),(2,'French'),
 (3,'Japanese'),(4,'Spanish'),(4,'English');

INSERT INTO SPONSOR (sponsor_id, brand_name, industry_category, contract_value) VALUES
 (1,'SwiftSport','Sportswear',50000000.00),
 (2,'AeroJet Airways','Aviation',35000000.00),
 (3,'FizzCola','Beverages',28000000.00);

INSERT INTO TEAM_SPONSOR (sponsor_id, team_id, sponsorship_amount, contract_start_date) VALUES
 (1,1,12000000.00,'2026-01-10'),(1,2,15000000.00,'2026-01-12'),
 (2,3,9000000.00,'2026-02-01'),(3,4,7500000.00,'2026-02-15');

INSERT INTO PLAYER (player_id, team_id, first_name, last_name, jersey_number, player_position) VALUES
 (1,1,'Mateo','Alvarez',1,'Goalkeeper'),
 (2,1,'Lucas','Fernandez',10,'Forward'),
 (3,1,'Diego','Romero',8,'Midfielder'),
 (4,2,'Hugo','Lambert',1,'Goalkeeper'),
 (5,2,'Antoine','Duval',9,'Forward'),
 (6,2,'Remi','Fournier',4,'Defender'),
 (7,3,'Gabriel','Santos',1,'Goalkeeper'),
 (8,3,'Rafael','Costa',11,'Forward'),
 (9,3,'Thiago','Lima',5,'Midfielder'),
 (10,4,'Jonas','Keller',1,'Goalkeeper'),
 (11,4,'Felix','Brandt',9,'Forward'),
 (12,4,'Lukas','Hahn',3,'Defender');

INSERT INTO GROUP_STANDING (standing_id, team_id, points_earned, matches_played) VALUES
 (1,1,3,1),(2,2,0,1),(3,3,1,1),(4,4,1,1);

INSERT INTO MATCHES (match_id, stadium_id, match_date, stage) VALUES
 (1,1,'2026-06-12','Group'),
 (2,2,'2026-06-13','Group');

INSERT INTO TEAM_MATCH (match_id, team_id, goals_scored_by_team, possession_percentage, formation_used) VALUES
 (1,1,2,55.50,'4-3-3'),(1,2,1,44.50,'4-2-3-1'),
 (2,3,1,58.00,'4-2-3-1'),(2,4,1,42.00,'3-5-2');

INSERT INTO PLAYER_MATCH (match_id, player_id, minutes_played, distance_covered_km, goals_in_match, cards_in_match) VALUES
 (1,1,90,4.80,0,0),(1,2,90,10.20,1,0),(1,3,90,11.10,1,0),
 (1,4,90,4.60,0,0),(1,5,30,3.40,1,0),(1,6,60,6.90,0,1),
 (2,7,90,4.70,0,0),(2,8,90,10.50,1,0),(2,9,90,11.30,0,0),
 (2,10,90,4.90,0,0),(2,11,90,10.80,1,0),(2,12,90,9.60,0,0);

INSERT INTO MATCH_REFEREE (match_id, ref_id, role_assigned) VALUES
 (1,1,'Head Referee'),(1,2,'Linesman'),(1,3,'VAR'),
 (2,4,'Head Referee'),(2,2,'Linesman'),(2,3,'VAR');

INSERT INTO MATCH_EVENT (match_id, event_no, minute_occurred, event_type, player_id, sub_player_id) VALUES
 (1,1,23,'Goal',2,NULL),
 (1,2,55,'Yellow Card',6,NULL),
 (1,3,60,'Substitution',6,5),
 (1,4,61,'Goal',3,NULL),
 (1,5,78,'Goal',5,NULL),
 (2,1,34,'Goal',8,NULL),
 (2,2,67,'Goal',11,NULL);