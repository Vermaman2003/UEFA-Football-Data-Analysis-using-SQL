/* =========================================================
   UEFA PROJECT - FULL MASTER ANALYSIS SCRIPT
   ========================================================= */

/* ---------------- GOAL ANALYSIS ---------------- */

-- 1. Player with most goals each season
SELECT m.season, p.first_name || ' ' || p.last_name AS player_name, COUNT(*) AS goals
FROM Goals g
JOIN Players p ON g.player_id = p.player_id
JOIN Matches m ON g.match_id = m.match_id
GROUP BY m.season, player_name
ORDER BY m.season, goals DESC;

-- 2. Goals per player in a given season
SELECT p.first_name || ' ' || p.last_name AS player_name, COUNT(*) AS goals
FROM Goals g
JOIN Players p ON g.player_id = p.player_id
JOIN Matches m ON g.match_id = m.match_id
WHERE m.season = '2021-2022'
GROUP BY player_name
ORDER BY goals DESC;

-- 3. Total goals in match 'mt403'
SELECT COUNT(*) AS total_goals
FROM Goals
WHERE match_id = (SELECT match_id FROM Matches WHERE match_code = 'mt403');

-- 4. Player with most assists each season
SELECT m.season, p.first_name || ' ' || p.last_name AS player_name, COUNT(*) AS assists
FROM Goals g
JOIN Players p ON g.assist_id = p.player_id
JOIN Matches m ON g.match_id = m.match_id
GROUP BY m.season, player_name
ORDER BY m.season, assists DESC;

-- 5. Players scoring in more than 10 matches
SELECT p.first_name || ' ' || p.last_name AS player_name, COUNT(DISTINCT g.match_id) AS matches_scored
FROM Goals g
JOIN Players p ON g.player_id = p.player_id
GROUP BY player_name
HAVING COUNT(DISTINCT g.match_id) > 10;

-- 6. Avg goals per match in a season
SELECT m.season, ROUND(COUNT(g.goal_id)::NUMERIC / COUNT(DISTINCT m.match_id), 2) AS avg_goals
FROM Matches m
LEFT JOIN Goals g ON m.match_id = g.match_id
WHERE m.season = '2021-2022'
GROUP BY m.season;

-- 7. Player with most goals in a single match
SELECT p.first_name || ' ' || p.last_name AS player_name, m.match_code, COUNT(*) AS goals
FROM Goals g
JOIN Players p ON g.player_id = p.player_id
JOIN Matches m ON g.match_id = m.match_id
GROUP BY player_name, m.match_code
ORDER BY goals DESC
LIMIT 1;

-- 8. Team with most goals across all seasons
SELECT t.team_name, SUM(
    CASE WHEN m.home_team_id = t.team_id THEN m.home_team_score
         WHEN m.away_team_id = t.team_id THEN m.away_team_score END
) AS total_goals
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
GROUP BY t.team_name
ORDER BY total_goals DESC
LIMIT 1;

-- 9. Stadium hosting most goals in a single season
SELECT m.season, s.name, COUNT(g.goal_id) AS total_goals
FROM Goals g
JOIN Matches m ON g.match_id = m.match_id
JOIN Stadiums s ON m.stadium_id = s.stadium_id
GROUP BY m.season, s.name
ORDER BY total_goals DESC
LIMIT 1;

/* ---------------- MATCH ANALYSIS ---------------- */

-- 10. Highest-scoring match in a season
SELECT m.match_code, ht.team_name AS home_team, at.team_name AS away_team,
       m.home_team_score, m.away_team_score, (m.home_team_score + m.away_team_score) AS total_goals
FROM Matches m
JOIN Teams ht ON m.home_team_id = ht.team_id
JOIN Teams at ON m.away_team_id = at.team_id
WHERE m.season = '2021-2022'
ORDER BY total_goals DESC
LIMIT 1;

-- 11. Matches ending in draw in a season
SELECT COUNT(*) AS draws
FROM Matches
WHERE season = '2021-2022' AND home_team_score = away_team_score;

-- 12. Team with highest avg score in 2021-2022
SELECT t.team_name, ROUND(AVG(
    CASE WHEN m.home_team_id = t.team_id THEN m.home_team_score
         ELSE m.away_team_score END
), 2) AS avg_score
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
WHERE m.season = '2021-2022'
GROUP BY t.team_name
ORDER BY avg_score DESC
LIMIT 1;

-- 13. Penalty shootouts per season
SELECT season, COUNT(*) AS shootouts
FROM Matches
WHERE penalty_shoot_out = TRUE
GROUP BY season;

-- 14. Avg attendance for home teams in 2021-2022
SELECT ROUND(AVG(attendance), 0) AS avg_attendance
FROM Matches
WHERE season = '2021-2022';

-- 15. Stadium hosting most matches each season
SELECT season, s.name, COUNT(*) AS matches
FROM Matches m
JOIN Stadiums s ON m.stadium_id = s.stadium_id
GROUP BY season, s.name
ORDER BY season, matches DESC;

-- 16. Distribution of matches by country in a season
SELECT s.country, COUNT(*) AS matches
FROM Matches m
JOIN Stadiums s ON m.stadium_id = s.stadium_id
WHERE m.season = '2021-2022'
GROUP BY s.country;

-- 17. Most common match result
SELECT result, COUNT(*) AS count
FROM (
    SELECT CASE
        WHEN home_team_score > away_team_score THEN 'Home Win'
        WHEN home_team_score < away_team_score THEN 'Away Win'
        ELSE 'Draw' END AS result
    FROM Matches
) sub
GROUP BY result
ORDER BY count DESC;

/* ---------------- PLAYER ANALYSIS ---------------- */

-- 18. Players with highest total goals + assists
SELECT p.first_name || ' ' || p.last_name AS player_name,
       COUNT(DISTINCT g.goal_id) + COUNT(DISTINCT a.goal_id) AS total_contributions
FROM Players p
LEFT JOIN Goals g ON p.player_id = g.player_id
LEFT JOIN Goals a ON p.player_id = a.assist_id
GROUP BY player_name
ORDER BY total_contributions DESC;

-- 19. Avg height & weight per position
SELECT position, ROUND(AVG(height),2) AS avg_height, ROUND(AVG(weight),2) AS avg_weight
FROM Players
GROUP BY position;

-- 20. Player with most left-foot goals
SELECT p.first_name || ' ' || p.last_name AS player_name, COUNT(*) AS goals
FROM Goals g
JOIN Players p ON g.player_id = p.player_id
WHERE p.foot = 'L'
GROUP BY player_name
ORDER BY goals DESC
LIMIT 1;

-- 21. Avg age per team
SELECT t.team_name, ROUND(AVG(EXTRACT(YEAR FROM AGE(p.dob))), 1) AS avg_age
FROM Players p
JOIN Teams t ON p.team_id = t.team_id
GROUP BY t.team_name;

-- 22. Player count per team
SELECT t.team_name, COUNT(*) AS players
FROM Players p
JOIN Teams t ON p.team_id = t.team_id
GROUP BY t.team_name;

-- 23. Player with most matches each season
SELECT m.season, p.first_name || ' ' || p.last_name AS player_name, COUNT(DISTINCT m.match_id) AS matches_played
FROM Players p
JOIN Goals g ON p.player_id = g.player_id
JOIN Matches m ON g.match_id = m.match_id
GROUP BY m.season, player_name
ORDER BY m.season, matches_played DESC;

-- 24. Most common position
SELECT position, COUNT(*) AS count
FROM Players
GROUP BY position
ORDER BY count DESC
LIMIT 1;

-- 25. Players who never scored
SELECT first_name || ' ' || last_name AS player_name
FROM Players
WHERE player_id NOT IN (SELECT DISTINCT player_id FROM Goals);

/* ---------------- TEAM ANALYSIS ---------------- */

-- 26. Team with largest home stadium
SELECT t.team_name, s.name, s.capacity
FROM Teams t
JOIN Stadiums s ON t.home_stadium = s.stadium_id
ORDER BY s.capacity DESC
LIMIT 1;

-- 27. Teams from each country
SELECT country, STRING_AGG(team_name, ', ') AS teams
FROM Teams
GROUP BY country;

-- 28. Team with most goals in a season
SELECT m.season, t.team_name, SUM(
    CASE WHEN m.home_team_id = t.team_id THEN m.home_team_score
         ELSE m.away_team_score END
) AS goals
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
GROUP BY m.season, t.team_name
ORDER BY m.season, goals DESC;
/* ---------------- TEAM ANALYSIS (continued) ---------------- */

-- 29. Team with most wins in a season
SELECT m.season, t.team_name,
       SUM(
           CASE 
               WHEN (m.home_team_id = t.team_id AND m.home_team_score > m.away_team_score) OR
                    (m.away_team_id = t.team_id AND m.away_team_score > m.home_team_score)
               THEN 1 ELSE 0 END
       ) AS wins
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
GROUP BY m.season, t.team_name
ORDER BY m.season, wins DESC;

-- 30. Team with most clean sheets in a season
SELECT m.season, t.team_name,
       SUM(
           CASE 
               WHEN (m.home_team_id = t.team_id AND m.away_team_score = 0) OR
                    (m.away_team_id = t.team_id AND m.home_team_score = 0)
               THEN 1 ELSE 0 END
       ) AS clean_sheets
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
GROUP BY m.season, t.team_name
ORDER BY m.season, clean_sheets DESC;

-- 31. Average goals scored per match by each team
SELECT t.team_name,
       ROUND(AVG(
           CASE WHEN m.home_team_id = t.team_id THEN m.home_team_score
                ELSE m.away_team_score END
       ), 2) AS avg_goals
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
GROUP BY t.team_name
ORDER BY avg_goals DESC;

-- 32. Average goals conceded per match by each team
SELECT t.team_name,
       ROUND(AVG(
           CASE WHEN m.home_team_id = t.team_id THEN m.away_team_score
                ELSE m.home_team_score END
       ), 2) AS avg_conceded
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
GROUP BY t.team_name
ORDER BY avg_conceded ASC;

/* ---------------- STADIUM ANALYSIS ---------------- */

-- 33. Stadium with highest average attendance
SELECT s.name, ROUND(AVG(m.attendance), 0) AS avg_attendance
FROM Stadiums s
JOIN Matches m ON s.stadium_id = m.stadium_id
GROUP BY s.name
ORDER BY avg_attendance DESC
LIMIT 1;

-- 34. Stadium hosting most matches overall
SELECT s.name, COUNT(m.match_id) AS matches_played
FROM Stadiums s
JOIN Matches m ON s.stadium_id = m.stadium_id
GROUP BY s.name
ORDER BY matches_played DESC
LIMIT 1;

-- 35. Average goals per match in each stadium
SELECT s.name, ROUND(COUNT(g.goal_id)::NUMERIC / COUNT(DISTINCT m.match_id), 2) AS avg_goals
FROM Stadiums s
JOIN Matches m ON s.stadium_id = m.stadium_id
LEFT JOIN Goals g ON m.match_id = g.match_id
GROUP BY s.name
ORDER BY avg_goals DESC;

-- 36. Stadium usage by season
SELECT m.season, s.name, COUNT(*) AS matches
FROM Matches m
JOIN Stadiums s ON m.stadium_id = s.stadium_id
GROUP BY m.season, s.name
ORDER BY m.season, matches DESC;



-- 37. Correlation between attendance and goals scored
SELECT ROUND(CORR(m.attendance, goal_count), 3) AS correlation
FROM (
    SELECT m.match_id, m.attendance, COUNT(g.goal_id) AS goal_count
    FROM Matches m
    LEFT JOIN Goals g ON m.match_id = g.match_id
    GROUP BY m.match_id, m.attendance
) sub;

-- 38. Matches where top scorer and top assist provider played together
WITH top_scorer AS (
    SELECT player_id
    FROM Goals
    GROUP BY player_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
),
top_assist AS (
    SELECT assist_id AS player_id
    FROM Goals
    WHERE assist_id IS NOT NULL
    GROUP BY assist_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
)
SELECT DISTINCT m.match_code
FROM Matches m
JOIN Goals g1 ON m.match_id = g1.match_id AND g1.player_id IN (SELECT player_id FROM top_scorer)
JOIN Goals g2 ON m.match_id = g2.match_id AND g2.assist_id IN (SELECT player_id FROM top_assist);

-- 39. Season with highest average attendance
SELECT season, ROUND(AVG(attendance), 0) AS avg_attendance
FROM Matches
GROUP BY season
ORDER BY avg_attendance DESC
LIMIT 1;

-- 40. Team with best goal difference in a season
SELECT m.season, t.team_name,
       SUM(CASE WHEN m.home_team_id = t.team_id THEN m.home_team_score - m.away_team_score
                ELSE m.away_team_score - m.home_team_score END) AS goal_difference
FROM Teams t
JOIN Matches m ON t.team_id IN (m.home_team_id, m.away_team_id)
GROUP BY m.season, t.team_name
ORDER BY m.season, goal_difference DESC;