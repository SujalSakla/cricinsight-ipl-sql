-- CricInsight | Player of the Match experiment
-- Sujal Sakla
USE cricinsight;

-- Score every player using batting runs plus bowler-credited wickets.
-- This is a post-match scoring heuristic, not a pre-match prediction model.
WITH batting AS (
    SELECT match_id, batter AS player, SUM(batsman_runs) AS runs
    FROM deliveries
    WHERE inning IN (1, 2) AND batter IS NOT NULL AND TRIM(batter) <> ''
    GROUP BY match_id, batter
), bowling AS (
    SELECT match_id, bowler AS player,
           SUM(CASE WHEN is_wicket = 1 AND LOWER(TRIM(COALESCE(dismissal_kind, ''))) IN
                    ('bowled', 'caught', 'caught and bowled', 'lbw', 'stumped', 'hit wicket')
                    THEN 1 ELSE 0 END) AS wickets
    FROM deliveries
    WHERE inning IN (1, 2) AND bowler IS NOT NULL AND TRIM(bowler) <> ''
    GROUP BY match_id, bowler
), player_events AS (
    SELECT match_id, player, runs, 0 AS wickets FROM batting
    UNION ALL
    SELECT match_id, player, 0 AS runs, wickets FROM bowling
), scores AS (
    SELECT match_id, player, SUM(runs) AS runs, SUM(wickets) AS wickets,
           SUM(runs) + 25 * SUM(wickets) AS performance_score
    FROM player_events
    GROUP BY match_id, player
), ranked AS (
    SELECT s.*,
           ROW_NUMBER() OVER (
               PARTITION BY match_id
               ORDER BY performance_score DESC, wickets DESC, runs DESC, player
           ) AS predicted_rank
    FROM scores s
), evaluated AS (
    SELECT r.match_id, r.player, m.player_of_match
    FROM ranked r
    JOIN matches m ON m.id = r.match_id
    WHERE r.predicted_rank = 1 AND m.player_of_match IS NOT NULL
          AND TRIM(m.player_of_match) <> '' AND LOWER(TRIM(m.player_of_match)) NOT IN ('na', 'null')
)
SELECT COUNT(*) AS matches_evaluated,
       SUM(CASE WHEN player = player_of_match THEN 1 ELSE 0 END) AS correct_predictions,
       ROUND(100.0 * SUM(CASE WHEN player = player_of_match THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS accuracy_pct
FROM evaluated;
