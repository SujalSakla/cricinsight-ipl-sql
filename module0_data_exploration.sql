-- CricInsight | Data exploration and validation
-- Sujal Sakla
USE cricinsight;

-- Count match records, distinct matches and seasons.
SELECT COUNT(*) AS match_rows, COUNT(DISTINCT id) AS unique_matches,
       COUNT(DISTINCT season) AS seasons
FROM matches;

SELECT COUNT(*) AS delivery_rows, COUNT(DISTINCT match_id) AS matches_with_delivery_data
FROM deliveries;

-- All teams represented in either team column.
SELECT team1 AS team FROM matches
UNION
SELECT team2 AS team FROM matches
ORDER BY team;

SELECT season, COUNT(DISTINCT id) AS matches_played
FROM matches
GROUP BY season
ORDER BY season;

DESCRIBE matches;
DESCRIBE deliveries;

SELECT COUNT(*) AS matches_without_winner
FROM matches
WHERE winner IS NULL OR TRIM(winner) = '' OR winner NOT IN (team1, team2);

-- These checks should return no rows. Investigate them before relying on totals.
SELECT id, COUNT(*) AS copies
FROM matches
GROUP BY id
HAVING COUNT(*) > 1;

SELECT match_id, inning, `over`, ball, COUNT(*) AS copies
FROM deliveries
GROUP BY match_id, inning, `over`, ball
HAVING COUNT(*) > 1
ORDER BY copies DESC;

SELECT DISTINCT d.match_id
FROM deliveries d
LEFT JOIN matches m ON m.id = d.match_id
WHERE m.id IS NULL;

-- A delivery row is not necessarily a legal ball.
SELECT inning, extras_type, COUNT(*) AS delivery_rows
FROM deliveries
GROUP BY inning, extras_type
ORDER BY inning, extras_type;
