-- CricInsight | Batting analysis
-- Sujal Sakla
USE cricinsight;

-- Top 10 run scorers; normal innings only.
SELECT batter, SUM(batsman_runs) AS total_runs
FROM deliveries
WHERE inning IN (1, 2)
GROUP BY batter
ORDER BY total_runs DESC, batter
LIMIT 10;

-- Strike rate (minimum 200 recorded non-wide deliveries).
WITH batting AS (
    SELECT batter, SUM(batsman_runs) AS runs,
           SUM(CASE WHEN LOWER(TRIM(COALESCE(extras_type, ''))) IN ('wide', 'wides')
                    THEN 0 ELSE 1 END) AS balls_faced
    FROM deliveries
    WHERE inning IN (1, 2)
    GROUP BY batter
)
SELECT batter, runs, balls_faced,
       ROUND(100.0 * runs / NULLIF(balls_faced, 0), 2) AS strike_rate
FROM batting
WHERE balls_faced >= 200
ORDER BY strike_rate DESC, balls_faced DESC, batter
LIMIT 10;

-- Fours and sixes recorded off the bat.
SELECT batter,
       SUM(CASE WHEN batsman_runs = 4 THEN 1 ELSE 0 END) AS fours,
       SUM(CASE WHEN batsman_runs = 6 THEN 1 ELSE 0 END) AS sixes
FROM deliveries
WHERE inning IN (1, 2)
GROUP BY batter
ORDER BY (fours + sixes) DESC, batter
LIMIT 10;

-- Team runs (including extras) by season.
SELECT m.season, SUM(d.total_runs) AS season_runs
FROM deliveries d
JOIN matches m ON m.id = d.match_id
WHERE d.inning IN (1, 2)
GROUP BY m.season
ORDER BY m.season;
