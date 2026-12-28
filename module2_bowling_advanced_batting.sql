-- CricInsight | Match phases and bowling
-- Sujal Sakla
USE cricinsight;

-- The dataset numbers overs from 0 to 19.
-- Powerplay: 0-5; middle: 6-14; death: 15-19. Exclude wides from balls faced.
WITH phases AS (
    SELECT batter,
           CASE WHEN `over` BETWEEN 0 AND 5 THEN 'Powerplay'
                WHEN `over` BETWEEN 6 AND 14 THEN 'Middle'
                WHEN `over` BETWEEN 15 AND 19 THEN 'Death' END AS phase,
           batsman_runs,
           CASE WHEN LOWER(TRIM(COALESCE(extras_type, ''))) IN ('wide', 'wides')
                THEN 0 ELSE 1 END AS ball_faced
    FROM deliveries
    WHERE inning IN (1, 2) AND `over` BETWEEN 0 AND 19
), phase_stats AS (
    SELECT batter, phase, SUM(batsman_runs) AS runs, SUM(ball_faced) AS balls_faced
    FROM phases
    GROUP BY batter, phase
)
SELECT batter, phase, runs, balls_faced,
       ROUND(100.0 * runs / NULLIF(balls_faced, 0), 2) AS strike_rate
FROM phase_stats
WHERE balls_faced >= 50
ORDER BY phase, strike_rate DESC, balls_faced DESC, batter;

-- Season rank based on total batting runs.
WITH season_runs AS (
    SELECT d.batter, m.season, SUM(d.batsman_runs) AS total_runs
    FROM deliveries d
    JOIN matches m ON m.id = d.match_id
    WHERE d.inning IN (1, 2)
    GROUP BY d.batter, m.season
)
SELECT batter, season, total_runs,
       RANK() OVER (PARTITION BY season ORDER BY total_runs DESC) AS season_rank
FROM season_runs
ORDER BY season, season_rank, batter;

-- Bowling economy: runs charged per six legal balls; byes, leg-byes and
-- penalty extras are not charged to the bowler.
WITH bowling AS (
    SELECT bowler,
           SUM(CASE WHEN LOWER(TRIM(COALESCE(extras_type, ''))) IN
                    ('byes', 'bye', 'legbyes', 'leg byes', 'legbye', 'penalty')
                    THEN batsman_runs ELSE total_runs END) AS runs_conceded,
           SUM(CASE WHEN LOWER(TRIM(COALESCE(extras_type, ''))) IN
                    ('wide', 'wides', 'noball', 'noballs', 'no ball', 'no balls', 'no-ball')
                    THEN 0 ELSE 1 END) AS legal_balls
    FROM deliveries
    WHERE inning IN (1, 2)
    GROUP BY bowler
)
SELECT bowler, runs_conceded, legal_balls,
       ROUND(6.0 * runs_conceded / NULLIF(legal_balls, 0), 2) AS economy_rate
FROM bowling
WHERE legal_balls >= 300
ORDER BY economy_rate, legal_balls DESC, bowler
LIMIT 10;
