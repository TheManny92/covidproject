select*
from CovidDeaths
WHERE continent IS NOT NULL
order by 3,4

--select*
--from CovidVaccinations
--order by 3,4

--Total cases vs Total deaths
--Likelyhood of dying if you contract covid in your country

select location, date, total_cases,total_deaths,(total_deaths/total_cases)*100 as Deathpercent
from CovidDeaths
WHERE location like '%ghana%'
order by 1,2

--Total Cases vs Population
 --what percentage of the population got covid
 select location, date, total_cases,population, (total_cases/population)*100 as casespercent
from CovidDeaths
where location like '%ghana%'
order by location,date

--Highest infection rate
Select location,population, MAX(total_cases)AS Highestcount, max(total_cases/population)*100 as PopulationInfected
From CovidDeaths
--Where location like '%ghana%'
Group by location,population
Order by PopulationInfected desc

--Countries with highest death per population
Select location,MAX(CAST (total_deaths AS int)) TotalDeathCount
From CovidDeaths
Group by location 
Order by TotalDeathCount desc


--Continents with highest deathcount

Select continent,MAX(CAST (total_deaths AS int)) TotalDeathCount
From CovidDeaths
WHERE continent IS NOT NULL
Group by continent
Order by TotalDeathCount desc


--Total Population vs Vaccinations

SELECT CDea.continent, CDea.location, CDea.date, CDea.population,CVac.new_vaccinations,
SUM(CAST(CVac.new_vaccinations AS int)) OVER (Partition by CDea.location ORDER BY Cdea.location,cdea.date)AS RollingPeopleVaccinated
FROM CovidDeaths CDea 
JOIN CovidVaccinations CVac
    ON CDea.location = CVac.location 
    AND CDea.date = CVac.date
    WHERE CDea.continent IS NOT NULL
    ORDER BY 2,3

--CTE
    WITH PopVsVac (Continent, Location, Date, Population,new_vaccinations,  RollingPeopleVaccinated)
    AS (
    SELECT CDea.continent, CDea.location, CDea.date, CDea.population,CVac.new_vaccinations,
SUM(CAST(CVac.new_vaccinations AS int)) OVER (Partition by CDea.location ORDER BY Cdea.location,cdea.date)AS RollingPeopleVaccinated
FROM CovidDeaths CDea 
JOIN CovidVaccinations CVac
    ON CDea.location = CVac.location 
    AND CDea.date = CVac.date
    WHERE CDea.continent IS NOT NULL
    --ORDER BY 2,3
    )
    SELECT*, (RollingPeopleVaccinated/Population)*100 as VaccinatedPopPercent
    FROM PopVsVac



    --TEMP TABLE
    CREATE TABLE #PercentPopVaccinated
    (
    Continent nvarchar(255),
    Location nvarchar(255),
    Date datetime,
    Population numeric,
    New_vaccinations numeric,
    RollingPeopleVaccinated numeric,
    )
    INSERT INTO #PercentPopVaccinated
     SELECT CDea.continent, CDea.location, CDea.date, CDea.population,CVac.new_vaccinations,
SUM(CAST(CVac.new_vaccinations AS int)) OVER (Partition by CDea.location ORDER BY Cdea.location,cdea.date)AS RollingPeopleVaccinated
FROM CovidDeaths CDea 
JOIN CovidVaccinations CVac
    ON CDea.location = CVac.location 
    AND CDea.date = CVac.date
    WHERE CDea.continent IS NOT NULL
    --ORDER BY 2,3
    SELECT*, (RollingPeopleVaccinated/Population)*100 
    FROM #PercentPopVaccinated

  --  creating a view
    CREATE VIEW PercentPopVaccinated AS
    SELECT CDea.continent, CDea.location, CDea.date, CDea.population,CVac.new_vaccinations,
SUM(CAST(CVac.new_vaccinations AS int))
OVER (Partition by CDea.location ORDER BY Cdea.location,cdea.date)AS RollingPeopleVaccinated
FROM CovidDeaths CDea 
JOIN CovidVaccinations CVac
    ON CDea.location = CVac.location 
    AND CDea.date = CVac.date
    WHERE CDea.continent IS NOT NULL
    --ORDER BY 2,3


    CREATE VIEW TotalPopulationVaccinated as
    SELECT CDea.continent, CDea.location, CDea.date, CDea.population,CVac.new_vaccinations,
SUM(CAST(CVac.new_vaccinations AS int)) OVER (Partition by CDea.location ORDER BY Cdea.location,cdea.date)AS RollingPeopleVaccinated
FROM CovidDeaths CDea 
JOIN CovidVaccinations CVac
    ON CDea.location = CVac.location 
    AND CDea.date = CVac.date
    WHERE CDea.continent IS NOT NULL
   -- ORDER BY 2,3

   select *
   from PercentPopVaccinated