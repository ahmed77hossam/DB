use football_league_final_db;
go

select * from appearances

select * from cards

select * from clubs

select * from coaches

select * from contracts

select * from goals

select * from matches

select * from persons

select * from player_positions

select * from players

select * from referees

select * from season_clubs

select * from seasons

select * from stadiums

select * 
from PERSONS p
where p.Person_ID in (
		select p.Player_ID
		from PLAYERS p
		where p.Preferred_Foot ='both'
		)

select * 
from PERSONS p
where p.Person_ID in (
		select p.Player_ID
		from PLAYERS p
		where p.Preferred_Foot ='right'
		)

select * 
from PERSONS p
where p.Person_ID in (
		select p.Player_ID
		from PLAYERS p
		where p.Preferred_Foot ='left'
		)

select pr.Person_ID ,pr.FirstName,pr.LastName ,COUNT(pr.Person_ID) as no_of_goals
from GOALS g join PLAYERS p
on g.Scorer_ID=p.Player_ID
join PERSONS pr
on pr.Person_ID=p.Player_ID
group by pr.Person_ID ,pr.FirstName,pr.LastName


select pr.Person_ID ,pr.FirstName,pr.LastName ,COUNT(pr.Person_ID) as no_of_assist
from GOALS g join PLAYERS p
on g.Assist_ID=p.Player_ID
join PERSONS pr
on pr.Person_ID=p.Player_ID
group by pr.Person_ID ,pr.FirstName,pr.LastName


select pr.FirstName,pr.LastName,ClubName,Salary
from PERSONS pr join PLAYERS p
on pr.Person_ID = p.Player_ID
join CONTRACTS c on c.Player_ID=p.Player_ID
join CLUBS cb on cb.Club_ID = c.Club_ID 
order by c.Salary desc


select * 
from PERSONS pr
where pr.Person_ID in (
		select top 1 with ties pr.Person_ID
		from PERSONS pr join PLAYERS p
		on pr.Person_ID = p.Player_ID
		join CONTRACTS c on c.Player_ID=p.Player_ID
		join CLUBS cb on cb.Club_ID = c.Club_ID 
		order by c.Salary desc
		)


select cb.ClubName,cast(avg(c.Salary * 1.0) as decimal(7,2)) avr_salary
from PERSONS pr join PLAYERS p
on pr.Person_ID = p.Player_ID
join CONTRACTS c on c.Player_ID=p.Player_ID
join CLUBS cb on cb.Club_ID = c.Club_ID 
group by cb.ClubName


select c.club_id,c.clubname,count(m.match_id) as wins
from clubs c left join matches m
        on  m.status = 'Played'
        and ((m.home_club_id = c.club_id and m.homegoals > m.awaygoals)
                 or (m.away_club_id = c.club_id and m.awaygoals > m.homegoals))
group by c.club_id, c.clubname
order by wins desc;


select c.club_id,c.clubname,count(m.match_id) as losses
from clubs c left join matches m
        on  m.status = 'Played'
        and ((m.home_club_id = c.club_id and m.homegoals < m.awaygoals)
                 or (m.away_club_id = c.club_id and m.awaygoals < m.homegoals))
group by c.club_id, c.clubname
order by losses desc;


select c.club_id,c.clubname,count(m.match_id) as draws
from clubs c left join matches m
        on  m.status = 'Played'
        and ((m.home_club_id = c.club_id and m.homegoals = m.awaygoals)
                 or (m.away_club_id = c.club_id and m.awaygoals = m.homegoals))
group by c.club_id, c.clubname
order by draws desc;



select *
from matches
where status = 'Scheduled'

select *
from contracts
where salary > 30000


select distinct nationality
from persons;


select *
from persons
where firstname like 'A%'


select *
from clubs
where city = 'Tanta'


select player_id, salary, salary * 12 as annualsalary
from contracts
order by annualsalary desc

select min(salary) as minimumsalary,
       max(salary) as maximumsalary,
       avg(salary) as averagesalary,
       sum(salary) as totalsalary
from contracts;


select p.player_id, n.firstname, n.lastname, c.clubname
from players p
join persons n
on p.player_id = n.person_id
join contracts ct
on ct.player_id = p.player_id
join clubs c
on c.club_id = ct.club_id;



select player_id, salary
from contracts
where salary > (
    select avg(salary)
    from contracts
)



select m.referee_id,pr.firstname,pr.lastname,COUNT(card_id) as no_of_yellow_cards
from matches m
join cards c on c.match_id = m.match_id
join persons pr on pr.person_id =m.referee_id
where c.cardtype='yellow'
group by m.referee_id,pr.firstname,pr.lastname



select player_id,pr.firstname,pr.lastname
from players,persons pr
where player_id not in (
    select scorer_id
    from goals
)
and players.player_id = pr.person_id


select club_id
from season_clubs
where season_id = 1
union
select club_id
from season_clubs
where season_id = 2;


select match_id,
       case
           when status <> 'Played' then status
           when homegoals > awaygoals then 'Home Win'
           when homegoals < awaygoals then 'Away Win'
           else 'Draw'
       end as result
from matches;



declare @club int = 3;
if @club in (
    select c.club_id
    from clubs c
)
    select *
    from contracts
    where club_id = @club;
else
    print 'Club not found'



go
create procedure getclubplayers @club_id int
as
if @club_id in (1,2,3,4,5,6)
    begin
        select p.player_id, n.firstname, n.lastname,
           ct.shirtnumber, ct.salary
        from players p
        join persons n
             on p.player_id = n.person_id
        join contracts ct
            on ct.player_id = p.player_id
        where club_id=@club_id
    end
else 
    print 'club not found'
go

exec getclubplayers 1
exec getclubplayers 10


go
create procedure updateplayersalary @contract_id int, @salary decimal(12, 2)
as
begin
    update contracts
    set salary = @salary
    where contract_id = @contract_id;
end
go

exec updateplayersalary 31,12500


go
create trigger protectclubs
on clubs
instead of insert
as
begin
    print 'you should disable trigger to insert'
end;
go


disable trigger protectclubs on clubs
go
enable trigger protectclubs on clubs


insert into clubs(club_id,clubname,city,foundedyear,stadium_id)
values (7,'Al Ahly','Cairo',1911,99)

delete from clubs
where clubs.club_id=7

select * from clubs



begin transaction;
insert into stadiums
values (99, 'Training Stadium', 'Tanta', 5000);
update stadiums
set capacity = 6000
where stadium_id = 99;
select *
from stadiums
where stadium_id = 99;
commit transaction;
go


delete from stadiums
where stadium_id = 99;