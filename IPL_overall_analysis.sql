use ipl_db;
-- We are going to calculate some insights from the given dataset , we will query cross relational queries between the tables that 
-- would be otherwise difficult to query in spreadsheets 

-- 1. Death over strike rates (strike rate being calculated by (scores run in last 5 overs/ balls played in the last 5 overs)*100)
SELECT
  batsman,
  SUM(death_runs) AS death_runs,
  SUM(death_balls) AS death_balls,
  ROUND(SUM(death_runs) / SUM(death_balls) * 100, 2) AS death_strike_rate,
  ROUND(AVG(match_death_sr), 2) AS avg_death_strike_rate
FROM (
  SELECT
    match_id,
    batsman,
    SUM(batsman_runs) AS death_runs,
    COUNT(ball) AS death_balls,
    (SUM(batsman_runs) / COUNT(ball)) * 100 AS match_death_sr
  FROM deliveries
  WHERE overs >= 16
  GROUP BY match_id, batsman
) t
GROUP BY batsman
HAVING SUM(death_balls) > 100
ORDER BY avg_death_strike_rate DESC
limit 10;


-- 2. Batsmen that are weak against specific bowlers , this data gives the bowling team to save the overs for specific bowlers when that
-- batsmen comes on strike
SELECT 
batsman, 
bowler, 
COUNT(dismissal_kind) as times_dismissed
FROM deliveries
WHERE dismissal_kind NOT IN ('run out', 'retired hurt', 'obstructing the field')
GROUP BY batsman, bowler
HAVING times_dismissed >= 6 -- Threshold: Only show serious rivalries (6+ outs is huge)
ORDER BY times_dismissed DESC;

-- 3. "the home ground" data will provide insights regarding which team performs best on respective stadiums as thier home turf and 
-- strong pint , this data allows the teams to deivise their playing strategy against their opponenets regarding if they perform
-- better than them or worse on that stadium.
SELECT * FROM (
SELECT 
venue,
city,
winner as team_name,
COUNT(*) as wins,
MAX(season) as latest_win_year,
DENSE_RANK() OVER (PARTITION BY venue ORDER BY COUNT(*) DESC,MAX(season) DESC) as venue_rank
FROM matches
WHERE winner IS NOT NULL
GROUP BY venue, city, winner) as stadium_stats
WHERE venue_rank <= 3
ORDER BY venue, venue_rank;
-- since some teams won the same amount of times on the same venue , we have ranked them on the basis of latest winner as for strategy 
-- deivising a team would consider which team has performed best most recently on that venue 

-- 4. Partnership statistics of batsmen who have together scored more than 1000 runs throughout the seasons.
select 
least(batsman,non_striker) as player_1,
greatest(batsman,non_striker) as player_2,
sum(total_runs) as partnership_runs,
count(ball) as balls_faced,
(sum(total_runs)/count(ball))*100 as strike_rate
from deliveries
where batsman is not null and non_striker is not null
group by player_1,player_2
having partnership_runs>1000
order by partnership_runs desc;

-- 5.This query will consist of the stats regarding chasing and defending win percentage of a team , how many matches they won chasing 
-- and defending which gives a clear idea of the team strategy they use and what are their strengths 
WITH team_strategy AS (
SELECT
id AS match_id,
team_1 AS team,
CASE
WHEN team_1 = toss_winner AND toss_decision = 'bat' THEN 'Defending'
WHEN team_1 = toss_winner AND toss_decision = 'field' THEN 'Chasing'
WHEN team_2 = toss_winner AND toss_decision = 'bat' THEN 'Chasing'
ELSE 'Defending'
END AS strategy,
CASE WHEN team_1 = winner THEN 1 ELSE 0 END AS win
FROM matches
WHERE winner IS NOT NULL
UNION ALL
SELECT
id AS match_id,
team_2 AS team,
CASE
WHEN team_2 = toss_winner AND toss_decision = 'bat' THEN 'Defending'
WHEN team_2 = toss_winner AND toss_decision = 'field' THEN 'Chasing'
WHEN team_1 = toss_winner AND toss_decision = 'bat' THEN 'Chasing'
ELSE 'Defending'
END AS strategy,
CASE WHEN team_2 = winner THEN 1 ELSE 0 END AS win
FROM matches
WHERE winner IS NOT NULL
)
SELECT
  team,
  strategy,
  COUNT(*) AS matches_played,
  SUM(win) AS matches_won,
  ROUND(SUM(win) * 100.0 / COUNT(*), 2) AS win_percentage
FROM team_strategy
GROUP BY team, strategy
HAVING matches_played >= 20
ORDER BY team, strategy;

-- 6. Toss impact by venue , decisions to bat or ball on the basis of venue makes a good data to analyse
SELECT
  venue,
  toss_decision,
  COUNT(*) AS matches,
  SUM(toss_winner = winner) AS wins,
  ROUND(SUM(toss_winner = winner) * 100.0 / COUNT(*), 2) AS win_percentage
FROM matches
WHERE winner IS NOT NULL
GROUP BY venue, toss_decision
ORDER BY venue, toss_decision;
-- 7. This query tells us about the players which perform the best during powerplay when the field restrictions are on, using strike 
-- rate as the KPI during powerplay
select 
batsman ,
sum(batsman_runs) as powerplay_runs,
(sum(batsman_runs)/count(ball))*100 as powerplay_strike_rate
from deliveries
where overs<=6
group by batsman
having powerplay_runs>1000
order by powerplay_strike_rate desc
limit 10;
-- 8.highest scoring batsman , highest wicket taking bowler , highest dot balls , best fielder of each season. 
WITH ranks_table AS (

-- ORANGE CAP
SELECT 
    season,
    batsman AS player,
    batting_team AS team_name,
    SUM(batsman_runs) AS metric_score,
    'Orange Cap (Most Runs)' AS title,
    ROW_NUMBER() OVER (
        PARTITION BY season 
        ORDER BY SUM(batsman_runs) DESC
    ) AS rn
FROM deliveries
WHERE batsman IS NOT NULL
GROUP BY season, batsman, batting_team

UNION ALL

-- PURPLE CAP (FIXED WICKET LOGIC)
SELECT 
    season,
    bowler AS player,
    bowling_team AS team_name,
    COUNT(*) AS metric_score,
    'Purple Cap (Most Wickets)' AS title,
    ROW_NUMBER() OVER (
        PARTITION BY season 
        ORDER BY COUNT(*) DESC
    ) AS rn
FROM deliveries
WHERE dismissal_kind IN (
    'bowled',
    'caught',
    'lbw',
    'stumped',
    'hit wicket',
    'caught and bowled'
)
GROUP BY season, bowler, bowling_team

UNION ALL

-- MOST DOT BALLS
SELECT 
    season,
    bowler AS player,
    bowling_team AS team_name,
    SUM(CASE WHEN total_runs = 0 THEN 1 ELSE 0 END) AS metric_score,
    'Most Dot Balls' AS title,
    ROW_NUMBER() OVER (
        PARTITION BY season 
        ORDER BY SUM(CASE WHEN total_runs = 0 THEN 1 ELSE 0 END) DESC
    ) AS rn
FROM deliveries
GROUP BY season, bowler, bowling_team

UNION ALL

-- MOST CATCHES
SELECT 
    season,
    fielder AS player,
    bowling_team AS team_name,
    COUNT(*) AS metric_score,
    'Most Catches' AS title,
    ROW_NUMBER() OVER (
        PARTITION BY season 
        ORDER BY COUNT(*) DESC
    ) AS rn
FROM deliveries
WHERE dismissal_kind IN ('caught', 'caught and bowled')
  AND fielder IS NOT NULL
GROUP BY season, fielder, bowling_team
)

SELECT
    season,
    title,
    player,
    team_name,
    metric_score
FROM ranks_table
WHERE rn = 1
ORDER BY season, title;






