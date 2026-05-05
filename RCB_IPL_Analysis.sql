-- Royal challengers Bangalore Team Analysis (2008-2017)
-- Season Wise Analysis Intelligence Report

use ipl_db;
-- RCB seasonal Overview 
SELECT
season,
COUNT(DISTINCT id) AS matches_played,
SUM(CASE WHEN winner = 'Royal Challengers Bangalore' THEN 1 ELSE 0 END) AS matches_won,
    ROUND(SUM(CASE WHEN winner = 'Royal Challengers Bangalore' THEN 1 ELSE 0 END)/ COUNT(DISTINCT id) * 100, 2) AS win_percentage
FROM matches 
WHERE 'Royal Challengers Bangalore' IN (team_1, team_2)
GROUP BY season
ORDER BY season;
-- Toss decision Impact
select 
season , toss_decision ,
count(*) as matches_after_toss,
sum(case when winner='Royal Challengers Bangalore' then 1 else 0 end) as wins,
round(sum(case when winner='Royal Challengers Bangalore' then 1 else 0 end)/count(*)*100,2) as win_percent
from matches 
where toss_winner='Royal Challengers Bangalore'
group by season ,toss_decision
order by season;

-- Chasing vs Defending
SELECT
season,
CASE WHEN team_1 = 'Royal Challengers Bangalore' THEN 'Defending'
WHEN team_2 = 'Royal Challengers Bangalore' THEN 'Chasing'
END AS strategy,
COUNT(*) AS matches_played,
SUM(CASE WHEN winner = 'Royal Challengers Bangalore' THEN 1 ELSE 0 END) AS matches_won,
ROUND(SUM(CASE WHEN winner = 'Royal Challengers Bangalore' THEN 1 ELSE 0 END)/ COUNT(*) * 100, 2) AS win_percentage
FROM matches
WHERE 'Royal Challengers Bangalore' IN (team_1, team_2)
GROUP BY season, strategy
ORDER BY season, strategy;

-- Home ground vs Away win perecentage
select Season,
'Royal Challengers Bangalore' as Team,
case when city='Bangalore' then 'Home' else 'Away' end as Venue_category,
count(*) as matches_played,
sum(case when winner='Royal Challengers Bangalore' then 1 else 0 end) as Wins,
round((sum(case when winner='Royal Challengers Bangalore' then 1 else 0 end))/count(*)*100,2) as Win_percentage
from matches
where team_1='Royal Challengers Bangalore' or team_2='Royal Challengers Bangalore'
group by season,venue_category
order by season , venue_category;

-- Average powerplay/middle over /death over runs by the team every season
SELECT
season,
ROUND(SUM(CASE WHEN overs BETWEEN 1 AND 6 THEN total_runs END)/ COUNT(DISTINCT match_id), 2) AS Average_powerplay_runs,
ROUND(SUM(CASE WHEN overs BETWEEN 7 AND 15 THEN total_runs END)/ COUNT(DISTINCT match_id), 2) AS Average_middle_overs_runs,
ROUND(SUM(CASE WHEN overs >= 16 THEN total_runs END)/ COUNT(DISTINCT match_id), 2) AS Average_death_overs_runs
FROM deliveries
WHERE batting_team = 'Royal Challengers Bangalore'
GROUP BY season
ORDER BY season;

-- Average Powerplay/middleover/deathover economy of the team (economy = total runs conceded/total overs bowled)
SELECT
season,
ROUND(SUM(CASE WHEN overs BETWEEN 1 AND 6 THEN total_runs END)/ (SUM(CASE WHEN overs BETWEEN 1 AND 6 THEN 1 ELSE 0 END) / 6),2) 
AS Average_powerplay_economy,
ROUND(SUM(CASE WHEN overs BETWEEN 7 AND 15 THEN total_runs END)/ (SUM(CASE WHEN overs BETWEEN 7 AND 15 THEN 1 ELSE 0 END)/6),2) 
AS Average_middle_overs_economy,
ROUND(SUM(CASE WHEN overs >= 16 THEN total_runs END)/ (SUM(CASE WHEN overs >= 16 THEN 1 ELSE 0 END) / 6),2) 
AS Average_death_overs_economy
FROM deliveries
WHERE bowling_team = 'Royal Challengers Bangalore'
GROUP BY season
ORDER BY season;

-- Top Batsman and Top bowler of Each season for the team
with batting_stats as (
select season, 
batsman, 
sum(batsman_runs) as total_runs,
rank() over(partition by season order by sum(batsman_runs) desc) as bat_rank
from deliveries 
where batting_team='Royal Challengers Bangalore'
group by season, batsman),

bowling_stats as (
select
 season, bowler,
sum(case when dismissal_kind in ('caught','bowled','lbw','stumped','caught and bowled','hit wicket') then 1 else 0 end)
 as total_wickets,
rank() over(partition by season 
order by sum(case when dismissal_kind in ('caught','bowled','lbw','stumped','caught and bowled','hit wicket') 
then 1 else 0 end) desc) 
as bowl_rank
from deliveries 
where bowling_team='Royal Challengers Bangalore'
group by season, bowler)
select 
b.season,
 b.batsman as top_batsman, 
 b.total_runs,
 w.bowler as top_bowler,
 w.total_wickets
from batting_stats b 
join bowling_stats w on b.season=w.season
where b.bat_rank=1 and w.bowl_rank=1 
order by b.season;
