-- ######## CREATION DES TABLES ODS #########--
CREATE SCHEMA ODS; 
CREATE table ODS.Demographie (
    Annee  int NULL, 
    code_departement varchar (100) NULL ,
    nom_departement varchar(100) NULL,
    Nbr_hbts int NULL
);


CREATE table ODS.tqd (
    date DATE NULL, 
    code_departement varchar (100) NULL ,
    departement varchar(100) NULL,
    TMin float NULL,
    TMax float NULL,
    TMoy float NULL
);

-- ######## CREATION DES TABLES DWH #########--
CREATE SCHEMA DWH; 

CREATE TABLE DWH.dim_Demographie(
    Demographie_rowid int identity(1,1) NOT NULL,
	Annee int NULL,
	code_département varchar(100) NULL,
    département varchar(100) NULL,
	Nbr_hbts int NULL
);

CREATE TABLE DWH.dim_Geographie(
    Geographique_rowid int identity(1,1) NOT NULL,
	code_département varchar(100) NULL,
    département varchar(100) NULL,
    code_région VARCHAR(100) NULL,
    nom_région VARCHAR(100) NULL
);

CREATE TABLE DWH.dim_Categorie_conso(
    Categorie_conso_rowid  int identity(1,1) NOT NULL,
    code_grand_secteur varchar(100) NULL   
);

CREATE TABLE DWH.fact_consommation_electrique(
	ID_consommation_electrique float identity(1,1) PRIMARY KEY,
    idDate int,
	Demographie_rowid int,
    Geographique_rowid int,
    Categorie_conso_rowid int,
    nb_sites FLOAT NULL,
    conso_totale_mwh FLOAT NULL,
    conso_moyenne_mwh FLOAT NULL,
    part_thermosensible FLOAT NULL,
    conso_totale__usages_thermosensibles_mwh FLOAT NULL,
    conso_totale__usages_non_thermosensibles_mwh FLOAT NULL,
    thermosensibilite_totale_kwh_dju FLOAT NULL,
    conso_moyenne_usages_thermosensibles_mwh FLOAT NULL,
    conso_moyenne_usages_non_thermosensibles_mwh FLOAT NULL,
    thermosensibilite_moyenne_kwh_dju FLOAT NULL
);


-- ###### CREATION DE LA TABLE CALENDRIER ######## --

CREATE TABLE DWH.CALENDRIER (
    idDate INT PRIMARY KEY,
    Date_cal DATE,
    Year INT,
    Month INT,
    Day INT,
    Week INT,
    Quarter INT,
    DayOfWeek INT,
    DayName NVARCHAR(10),
    MonthName NVARCHAR(10),
    IsWeekend BIT,
    IsHoliday BIT
);


DECLARE @StartDate DATE = '2011-01-01';
DECLARE @EndDate DATE = '2026-12-31';

WITH Dates AS (
    SELECT @StartDate AS Date
    UNION ALL
    SELECT DATEADD(DAY, 1, Date)
    FROM Dates
    WHERE DATEADD(DAY, 1, Date) <= @EndDate
)
INSERT INTO DWH.CALENDRIER (idDate, Date_cal, Year, Month, Day, Week, Quarter, DayOfWeek, DayName, MonthName, IsWeekend, IsHoliday)
SELECT
    CONVERT(INT, FORMAT(Date, 'yyyyMMdd')) AS idDate,
    Date,
    YEAR(Date) AS Year,
    MONTH(Date) AS Month,
    DAY(Date) AS Day,
    DATEPART(WEEK, Date) AS Week,
    DATEPART(QUARTER, Date) AS Quarter,
    DATEPART(WEEKDAY, Date) AS DayOfWeek,
    DATENAME(WEEKDAY, Date) AS DayName,
    DATENAME(MONTH, Date) AS MonthName,
    CASE
        WHEN DATEPART(WEEKDAY, Date) IN (1, 7) THEN 1
        ELSE 0
    END AS IsWeekend,
    0 AS IsHoliday  -- Vous pouvez mettre à jour cette colonne manuellement pour les jours fériés
FROM Dates
OPTION (MAXRECURSION 0);