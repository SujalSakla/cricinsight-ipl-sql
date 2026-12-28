-- CricInsight | Team strategy
-- Sujal Sakla
USE cricinsight;

-- Match result by toss winner's decision. Count only matches with a winner.
SELECT toss_decision, COUNT(*) AS matches_played,
       SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END) AS wins,
       ROUND(100.0 * SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS win_pct
FROM matches
WHERE winner IN (team1, team2) AND winner IS NOT NULL
GROUP BY toss_decision;

-- Identify the chasing side from the second innings, not team2 in matches.
WITH chasing AS (
    SELECT DISTINCT match_id, batting_team AS chasing_team
    FROM deliveries
    WHERE inning = 2
)
SELECT c.chasing_team, COUNT(*) AS chase_attempts,
       SUM(CASE WHEN c.chasing_team = m.winner THEN 1 ELSE 0 END) AS chase_wins,
       ROUND(100.0 * SUM(CASE WHEN c.chasing_team = m.winner THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS chase_win_pct
FROM chasing c
JOIN matches m ON m.id = c.match_id
WHERE m.winner IN (m.team1, m.team2) AND m.winner IS NOT NULL
GROUP BY c.chasing_team
HAVING COUNT(*) >= 5
ORDER BY chase_win_pct DESC, chase_attempts DESC, c.chasing_team;

-- Most wins by team at each venue; this is a count, not a win rate.
SELECT venue, winner, COUNT(*) AS venue_wins
FROM matches
WHERE winner IN (team1, team2) AND winner IS NOT NULL
GROUP BY venue, winner
HAVING COUNT(*) > 5
ORDER BY venue_wins DESC, venue, winner;
