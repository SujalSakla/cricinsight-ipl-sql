-- CricInsight | Season trends and Power BI views
-- Sujal Sakla
USE cricinsight;

-- Average runs per match, combining the two regular innings.
WITH match_total AS (
    SELECT match_id, SUM(total_runs) AS match_runs
    FROM deliveries
    WHERE inning IN (1, 2)
    GROUP BY match_id
)
SELECT m.season, AVG(mt.match_runs) AS avg_per_match
FROM match_total mt
JOIN matches m ON mt.match_id = m.id
GROUP BY m.season
ORDER BY m.season;

-- Compare each season with the previous season in chronological order.
WITH match_total AS (
    SELECT match_id, SUM(total_runs) AS match_runs
    FROM deliveries
    WHERE inning IN (1, 2)
    GROUP BY match_id
), season_avg AS (
    SELECT m.season, AVG(mt.match_runs) AS avg_per_match
    FROM match_total mt
    JOIN matches m ON mt.match_id = m.id
    GROUP BY m.season
)
SELECT season, avg_per_match,
       LAG(avg_per_match) OVER (ORDER BY season) AS prev_season_avg
FROM season_avg
ORDER BY season;

-- Views used to prepare data for Power BI. Re-running the script replaces views.
CREATE OR REPLACE VIEW v_batting_summary AS
SELECT batter, SUM(batsman_runs) AS total_runs
FROM deliveries
WHERE inning IN (1, 2)
GROUP BY batter;

CREATE OR REPLACE VIEW v_bowling_summary AS
SELECT bowler,
       ROUND(6.0 * SUM(CASE WHEN LOWER(TRIM(COALESCE(extras_type, ''))) IN
                           ('byes', 'bye', 'legbyes', 'leg byes', 'legbye', 'penalty')
                           THEN batsman_runs ELSE total_runs END) /
             NULLIF(SUM(CASE WHEN LOWER(TRIM(COALESCE(extras_type, ''))) IN
                             ('wide', 'wides', 'noball', 'noballs', 'no ball', 'no balls', 'no-ball')
                             THEN 0 ELSE 1 END), 0), 2) AS Economy_Rate,
       SUM(CASE WHEN is_wicket = 1 AND LOWER(TRIM(COALESCE(dismissal_kind, ''))) IN
                ('bowled', 'caught', 'caught and bowled', 'lbw', 'stumped', 'hit wicket')
                THEN 1 ELSE 0 END) AS total_wickets
FROM deliveries
WHERE inning IN (1, 2)
GROUP BY bowler
HAVING SUM(CASE WHEN LOWER(TRIM(COALESCE(extras_type, ''))) IN
                    ('wide', 'wides', 'noball', 'noballs', 'no ball', 'no balls', 'no-ball')
                    THEN 0 ELSE 1 END) >= 300;

CREATE OR REPLACE VIEW v_team_strategy AS
SELECT toss_decision, COUNT(*) AS matches_played,
       ROUND(100.0 * SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS win_pct
FROM matches
WHERE winner IN (team1, team2) AND winner IS NOT NULL
GROUP BY toss_decision;

CREATE OR REPLACE VIEW v_chase_summary AS
SELECT c.chasing_team, COUNT(*) AS chase_attempts,
       SUM(CASE WHEN c.chasing_team = m.winner THEN 1 ELSE 0 END) AS chase_wins,
       ROUND(100.0 * SUM(CASE WHEN c.chasing_team = m.winner THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS chase_win_pct
FROM (SELECT DISTINCT match_id, batting_team AS chasing_team
      FROM deliveries WHERE inning = 2) c
JOIN matches m ON m.id = c.match_id
WHERE m.winner IN (m.team1, m.team2) AND m.winner IS NOT NULL
GROUP BY c.chasing_team;

CREATE OR REPLACE VIEW v_season_trends AS
SELECT m.season, AVG(mt.match_runs) AS avg_per_match
FROM (SELECT match_id, SUM(total_runs) AS match_runs
      FROM deliveries WHERE inning IN (1, 2)
      GROUP BY match_id) mt
JOIN matches m ON mt.match_id = m.id
GROUP BY m.season;

SHOW TABLES;
