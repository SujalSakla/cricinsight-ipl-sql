# CricInsight – IPL Analytics

I played cricket for a few years before getting into data analytics. I used to hear players being rated by commentators or teammates, and sometimes the numbers told a different story. When I started learning SQL, I wanted to build something around cricket instead of another basic practice database.

CricInsight uses ball-by-ball IPL data to analyse player performance, bowling economy, team strategy and season trends. I used MySQL for the analysis and Power BI to present the results.

## Power BI dashboard preview

![CricInsight dashboard](CricInsight_Dashboard-1.png)

This is my original dashboard screenshot. It shows 1,076 match records, 330,642 delivery records and 17 seasons. These are the values displayed in that version, not independently verified totals. The SQL definitions and data-quality checks have since been revised, so the dashboard needs to be refreshed with the original data before using the numbers as final results.

## Dataset

Source: [IPL Complete Dataset – Kaggle](https://www.kaggle.com/datasets/patrickb1912/ipl-complete-dataset-20082020).

The project uses two tables:

- `matches`: match ID, season, teams, toss decision, venue, winner and Player of the Match.
- `deliveries`: match ID, innings, over, batter, bowler, runs, extras and dismissal details.

The tables are joined using `deliveries.match_id = matches.id`. Download the CSV files separately from the dataset source.

## Analysis

| Module | Questions explored |
|---|---|
| [Data exploration](module0_data_exploration.sql) | How many matches, seasons and deliveries are in the data? Are there duplicate keys or unmatched records? |
| [Batting](Module1_Batting.sql) | Who are the leading run scorers, which batters score quickly, and how do runs vary across seasons? |
| [Bowling and phases](module2_bowling_advanced_batting.sql) | How does batting change between powerplay, middle and death overs? Which bowlers have a low economy rate? |
| [Team strategy](Module3_Team_Strategy.sql) | How often do toss winners win? Which teams succeed when batting second? |
| [Player of the Match](module4_potm.sql) | How closely does a simple performance score match the actual award? |
| [Season trends and views](module5_season_trends_and_views.sql) | How does scoring change over seasons, and how can the summaries be reused in Power BI? |

The team and batting summaries use the two regular innings. The chase query identifies the second-innings batting side rather than assuming the order of the team columns. Bowling economy uses legal balls and excludes byes and leg-byes charged as fielding extras.

### Player of the Match experiment

I wanted to see how far a simple SQL formula could go before considering a more complex model.

```text
Performance score = batting runs + (bowler-credited wickets × 25)
```

The query combines runs scored and wickets credited to each player, then ranks the players within a match. It selects one player per match using a consistent tie-break and compares the result against the recorded award.

This is a post-match scoring experiment, not a machine learning model or pre-match prediction. It does not account for fielding, match situation or bowling economy. The result needs to be recalculated on the original dataset after correcting wicket attribution and ranking ties.

## Run the analysis

1. Use MySQL 8.0 and MySQL Workbench.
2. Download `matches.csv` and `deliveries.csv` from the source above.
3. Create a schema named `cricinsight` and import both CSV files as tables with the corresponding names. Use the original column names and numeric types for run, ball and wicket fields.
4. Run `module0_data_exploration.sql` first. Check duplicate match IDs, duplicate delivery keys and unmatched records before aggregating any data.
5. Run the remaining SQL modules in order. Module 5 creates the views used for analysis and reporting.
6. Connect Power BI to the MySQL database and use the views, including `v_chase_summary`, to build or refresh the dashboard.

## SQL concepts used

Aggregations, joins, conditional aggregation, common table expressions, `NULLIF`, filters with `HAVING`, `RANK()`, `ROW_NUMBER()`, `LAG()`, and reusable database views.

**Sujal Sakla** · B.Tech CSE (Data Science), Ramdeobaba University, Nagpur
