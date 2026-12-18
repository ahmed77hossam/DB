create database football_league_final_db
go
use football_league_final_db;
go
create table stadiums
(
    stadium_id int not null,
    stadiumname varchar(100) not null,
    city varchar(50) not null,
    capacity int not null,
    primary key (stadium_id),
    check (capacity > 0)
);

create table clubs
(
    club_id int not null,
    clubname varchar(100) not null,
    city varchar(50) not null,
    foundedyear int not null,
    stadium_id int not null,
    primary key (club_id),
    unique (clubname),
    foreign key (stadium_id) references stadiums(stadium_id)
        on delete no action on update cascade
);

create table persons
(
    person_id int not null,
    firstname varchar(50) not null,
    lastname varchar(50) not null,
    birthdate date not null,
    nationality varchar(50) not null,
    primary key (person_id)
);

create table players
(
    player_id int not null,
    preferred_foot varchar(10) not null,
    primary key (player_id),
    foreign key (player_id) references persons(person_id) on delete cascade on update cascade,
    check (preferred_foot in ('Left', 'Right', 'Both'))
);

create table player_positions
(
    player_id int not null,
    position varchar(30) not null,
    primary key (player_id, position),
    foreign key (player_id) references players(player_id) on delete cascade on update cascade,
    check (position in ('Goalkeeper', 'Defender', 'Midfielder', 'Forward'))
);

create table coaches
(
    coach_id int not null,
    club_id int not null,
    primary key (coach_id),
    unique (club_id),
    foreign key (coach_id) references persons(person_id) on delete cascade on update cascade,
    foreign key (club_id) references clubs(club_id)
);

create table referees
(
    referee_id int not null,
    licenselevel varchar(30) not null,
    primary key (referee_id),
    foreign key (referee_id) references persons(person_id) on delete cascade on update cascade
);

create table seasons
(
    season_id int not null,
    seasonname varchar(30) not null,
    startdate date not null,
    enddate date not null,
    primary key (season_id),
    unique (seasonname),
    check (enddate > startdate)
);

create table season_clubs
(
    season_id int not null,
    club_id int not null,
    primary key (season_id, club_id),
    foreign key (season_id) references seasons(season_id),
    foreign key (club_id) references clubs(club_id)
);

create table contracts
(
    contract_id int not null,
    startdate date not null,
    enddate date null,
    shirtnumber int not null,
    salary decimal(12,2) not null,
    club_id int not null,
    player_id int not null,
    primary key (contract_id),
    foreign key (club_id) references clubs(club_id)
        on delete no action on update cascade,
    foreign key (player_id) references players(player_id)
        on delete cascade on update cascade,
    check (shirtnumber between 1 and 99),
    check (salary >= 0),
    check (enddate is null or enddate > startdate)
);

create table matches
(
    match_id int not null,
    roundnumber int not null,
    matchdate date not null,
    homegoals int null,
    awaygoals int null,
    status varchar(20) not null default 'Scheduled',
    stadium_id int not null,
    home_club_id int not null,
    away_club_id int not null,
    referee_id int not null,
    season_id int not null,
    primary key (match_id),
    foreign key (stadium_id) references stadiums(stadium_id)
        on delete no action on update no action,
    foreign key (season_id, home_club_id) references season_clubs(season_id, club_id),
    foreign key (season_id, away_club_id) references season_clubs(season_id, club_id),
    foreign key (referee_id) references referees(referee_id)
        on delete no action on update no action,
    foreign key (season_id) references seasons(season_id)
        on delete no action on update no action,
    check (home_club_id <> away_club_id),
    check ((status = 'Played' and homegoals is not null and awaygoals is not null
           and homegoals >= 0 and awaygoals >= 0)
      or (status <> 'Played' and homegoals is null and awaygoals is null)),
    check (roundnumber > 0),
    check (status in ('Scheduled', 'Played', 'Postponed', 'Cancelled'))
);

create table goals
(
    goal_no int not null,
    minute int not null,
    goaltype varchar(30) not null,
    match_id int not null,
    scorer_id int not null,
    assist_id int null,
    primary key (match_id, goal_no),
    check (goal_no > 0),
    foreign key (match_id) references matches(match_id)
        on delete cascade on update no action,
    foreign key (scorer_id) references players(player_id)
        on delete no action on update no action,
    foreign key (assist_id) references players(player_id)
        on delete no action on update no action,
    check (minute between 0 and 130),
    check (goaltype in ('Open Play', 'Penalty', 'Free Kick', 'Own Goal')),
    check (goaltype <> 'Own Goal' or assist_id is null),
    check (assist_id is null or assist_id <> scorer_id)
);

create table cards
(
    card_id int not null,
    cardtype varchar(10) not null,
    minute int not null,
    match_id int not null,
    player_id int not null,
    primary key (card_id),
    foreign key (match_id) references matches(match_id)
        on delete cascade on update no action,
    foreign key (player_id) references players(player_id)
        on delete no action on update no action,
    check (minute between 0 and 130),
    check (cardtype in ('Yellow', 'Red'))
);

create table appearances
(
    match_id int not null,
    player_id int not null,
    club_id int not null,
    minutesplayed int not null,
    primary key (match_id, player_id),
    foreign key (match_id) references matches(match_id),
    foreign key (player_id) references players(player_id),
    foreign key (club_id) references clubs(club_id),
    check (minutesplayed between 0 and 130)
);
go
