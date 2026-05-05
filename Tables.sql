use ipl_db;
-- create table matches(
-- id int primary key,
-- season int,
-- city varchar(100),
-- date date,
-- team_1 varchar(50),
-- team_2 varchar(50),
-- toss_winner varchar(50),
-- toss_decision varchar(50),
-- result varchar(50),
-- dl_applied int,
-- winner varchar(50),
-- win_by_runs int,
-- win_by_wickets int,
-- player_of_the_match varchar(50),
-- venue varchar(100),
-- umpire_1 varchar(50),
-- umpire_2 varchar (50)
-- );
--  Create	table deliveries(
--  match_id int,
--  season int,
--  inning int,
--  batting_team varchar(50),
--  bowling_team varchar(50),
--  overs int,
--  ball  int,
--  batsman varchar(50),
--  non_striker varchar(50),
--  bowler varchar(50),
--  is_super_over boolean,
--  wide_runs int,
--  bye_runs int,
--  legbye_runs int,
--  noball_runs int,
--  penalty_runs int,
--  Batsman_runs int,
--  extra_runs int,
--  Total_runs int, 
--  Player_dismissed varchar(50),
--  Dismissal_kind varchar(50),
--  Fielder varchar(50),
--  foreign key (match_id) references matches(id)
--  );

create table innings_summary(
match_id int,
inning int,
season int, 
batting_team varchar(50),
bowling_team varchar(50),
total_runs int,
Fours int,
Sixes int,
Dot_balls int,
Extra_runs int,
Wickets int,
foreign key (match_id) references matches(id)
);

 
