use PortfollioProject;

--drop table covidDeaths;
--drop table covidVaccine;


select * 
from PortfollioProject..covidDeaths; 

select * 
from PortfollioProject..covidVaccine; 

---- NOTE: found non-covid-death or error in data
select country,date,population,total_cases,total_deaths
from covidDeaths
where total_cases=0 and total_deaths<>0
and continent is not null; 


----looking at total cases vs total deaths
select country,date,population,total_cases,total_deaths
from PortfollioProject..covidDeaths
where continent is not null
order by 1,2
; 
---- total case vs total death
----death percent in india
select country,date,population,total_cases,total_deaths,(total_deaths/total_cases)*100 as death_percent
from PortfollioProject..covidDeaths
where country like '%india%' and total_cases <> 0
and continent is not null; 

---Looking at Total Cases vs Population
--- shows what percentage of population got covid
select country,date,population,total_cases,(total_cases/population)*100 as infacted_percent
from PortfollioProject..covidDeaths
where country like '%india%' and total_cases <> 0
and continent is not null; 

---Looking at ccountries with highest infaction rate compared to population
select country,max(total_cases) as HighestCases
from PortfollioProject..covidDeaths
where continent is not null
group by country
order by HighestCases desc; 

--- showing the country with Highest death count per population
select country,max(total_deaths) as HighestDeathCount
from PortfollioProject..covidDeaths
where continent is not null
group by country
order by HighestDeathCount desc; 


----- let's break thing down by continent


--- showing the continents with the highest death count per population
select continent,max(total_deaths) as HighestDeathCount
from PortfollioProject..covidDeaths
where continent is not null
group by continent
order by HighestDeathCount desc; 


----Global Number
select sum(new_cases) as total_new_cases, sum(new_deaths) as total_new_death, (sum(new_deaths)/sum(new_cases))*100 as death_percentage
from PortfollioProject..covidDeaths
where continent is not null and new_cases<>0
order by 1,2; 


---- looking at total population vs vaccenaion

select dth.continent,dth.country,dth.date,dth.population,vac.new_vaccinations
from PortfollioProject..covidDeaths as dth
join PortfollioProject..covidVaccine as vac
	on dth.country=vac.country 
	and  dth.date=vac.date
where dth.continent is not null
;


---use CTE
---{
---  note: type casting:-
---  convert(data_type,column_name) or cast(column_name as data_type)
---}
with PopVsVac(Continent, Country, Date, Population,new_vaccinations, RollingPeopleVaccinated )
as
(
select dth.continent,dth.country,dth.date,dth.population,vac.new_vaccinations
, sum(convert(float,vac.new_vaccinations)) over(partition by dth.country order by dth.country, dth.date) as RollingPeopleVaccinated 
from PortfollioProject..covidDeaths as dth
join PortfollioProject..covidVaccine as vac
	on dth.country=vac.country 
	and  dth.date=vac.date
where dth.continent is not null
)
select * , (RollingPeopleVaccinated/Population)*100
from PopVsVac



--- Temp table
drop table if exists #PercentPopulationVaccinated;
create table #PercentPopulationVaccinated
(
Continent Varchar(255),
Country Varchar(255),
Date datetime,
Population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
)
insert into #PercentPopulationVaccinated
select dth.continent,dth.country,dth.date,dth.population,vac.new_vaccinations
, sum(convert(float,vac.new_vaccinations)) over(partition by dth.country order by dth.country, dth.date) as RollingPeopleVaccinated 
from PortfollioProject..covidDeaths as dth
join PortfollioProject..covidVaccine as vac
	on dth.country=vac.country 
	and  dth.date=vac.date
where dth.continent is not null;

 select * , (RollingPeopleVaccinated/Population)*100 as RollingPeopleVaccinatedPercent
from #PercentPopulationVaccinated


--- Creating view to store data for later visualization
create view PercentPopulationVaccinated as
select dth.continent,dth.country,dth.date,dth.population,vac.new_vaccinations
, sum(convert(float,vac.new_vaccinations)) over(partition by dth.country order by dth.country, dth.date) as RollingPeopleVaccinated 
from PortfollioProject..covidDeaths as dth
join PortfollioProject..covidVaccine as vac
	on dth.country=vac.country 
	and  dth.date=vac.date
where dth.continent is not null;

 select * , (RollingPeopleVaccinated/Population)*100 as RollingPeopleVaccinatedPercent
from PercentPopulationVaccinated