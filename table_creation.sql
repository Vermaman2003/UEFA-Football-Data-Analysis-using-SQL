-- Stadiums
CREATE TABLE Stadiums (
    stadium_id   SERIAL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    city         VARCHAR(50),
    country      VARCHAR(50),
    capacity     INT
);

-- Teams
CREATE TABLE Teams (
    team_id      SERIAL PRIMARY KEY,
    team_name    VARCHAR(100) NOT NULL,
    country      VARCHAR(50),
    home_stadium INT REFERENCES Stadiums(stadium_id)
);

-- Matches
CREATE TABLE Matches (
    match_id          SERIAL PRIMARY KEY,
    match_code        VARCHAR(20) UNIQUE, -- from CSV
    season            VARCHAR(20),
    match_date        DATE,
    home_team_id      INT REFERENCES Teams(team_id),
    away_team_id      INT REFERENCES Teams(team_id),
    stadium_id        INT REFERENCES Stadiums(stadium_id),
    home_team_score   INT,
    away_team_score   INT,
    penalty_shoot_out BOOLEAN,
    attendance        INT
);

-- Players
CREATE TABLE Players (
    player_id     SERIAL PRIMARY KEY,
    player_code   VARCHAR(20) UNIQUE, -- from CSV
    first_name    VARCHAR(50),
    last_name     VARCHAR(50),
    nationality   VARCHAR(50),
    dob           DATE,
    team_id       INT REFERENCES Teams(team_id),
    jersey_number INT,
    position      VARCHAR(50),
    height        NUMERIC(5,2),
    weight        NUMERIC(5,2),
    foot          CHAR(1) CHECK (foot IN ('R','L'))
);

-- Goals
CREATE TABLE Goals (
    goal_id     SERIAL PRIMARY KEY,
    goal_code   VARCHAR(20) UNIQUE, -- from CSV
    match_id    INT REFERENCES Matches(match_id),
    player_id   INT REFERENCES Players(player_id),
    duration    INT,
    assist_id   INT REFERENCES Players(player_id),
    goal_desc   TEXT
);
CREATE TABLE Stadiums_staging (
    name       VARCHAR(100),
    city       VARCHAR(50),
    country    VARCHAR(50),
    capacity   INT
);

CREATE TABLE Teams_staging (
    team_name     VARCHAR(100),
    country       VARCHAR(50),
    home_stadium  VARCHAR(100) -- stadium name from CSV
);

CREATE TABLE Matches_staging (
    match_code        VARCHAR(20),
    season            VARCHAR(20),
    match_date        DATE,
    home_team         VARCHAR(100),
    away_team         VARCHAR(100),
    stadium           VARCHAR(100),
    home_team_score   INT,
    away_team_score   INT,
    penalty_shoot_out BOOLEAN,
    attendance        INT
);

CREATE TABLE Players_staging (
    player_code   VARCHAR(20),
    first_name    VARCHAR(50),
    last_name     VARCHAR(50),
    nationality   VARCHAR(50),
    dob           DATE,
    team          VARCHAR(100),
    jersey_number INT,
    position      VARCHAR(50),
    height        NUMERIC(5,2),
    weight        NUMERIC(5,2),
    foot          CHAR(1)
);

CREATE TABLE Goals_staging (
    goal_code   VARCHAR(20),
    match_code  VARCHAR(20),
    player_code VARCHAR(20),
    duration    INT,
    assist_code VARCHAR(20),
    goal_desc   TEXT
);
COPY Stadiums_staging FROM 'C:\\Users\\verma\\OneDrive\\Desktop\\module project\\stadiums.csv' DELIMITER ',' CSV HEADER;
COPY Teams_staging FROM 'C:\\Users\\verma\\OneDrive\\Desktop\\module project\\teams.csv' DELIMITER ',' CSV HEADER;
COPY Matches_staging FROM 'C:\\Users\\verma\\OneDrive\\Desktop\\module project\\matches.csv' DELIMITER ',' CSV HEADER;
COPY Players_staging FROM 'C:\\Users\\verma\\OneDrive\\Desktop\\module project\\players.csv' DELIMITER ',' CSV HEADER;
COPY Goals_staging FROM 'C:\\Users\\verma\\OneDrive\\Desktop\\module project\\goals.csv' DELIMITER ',' CSV HEADER;
-- Stadiums
INSERT INTO Stadiums(name, city, country, capacity)
SELECT DISTINCT name, city, country, capacity
FROM Stadiums_staging;

-- Teams
INSERT INTO Teams(team_name, country, home_stadium)
SELECT ts.team_name, ts.country, s.stadium_id
FROM Teams_staging ts
JOIN Stadiums s ON ts.home_stadium = s.name;

-- Matches
INSERT INTO Matches(match_code, season, match_date, home_team_id, away_team_id, stadium_id, home_team_score, away_team_score, penalty_shoot_out, attendance)
SELECT ms.match_code, ms.season, ms.match_date,
       ht.team_id, at.team_id, s.stadium_id,
       ms.home_team_score, ms.away_team_score, ms.penalty_shoot_out, ms.attendance
FROM Matches_staging ms
JOIN Teams ht ON ms.home_team = ht.team_name
JOIN Teams at ON ms.away_team = at.team_name
JOIN Stadiums s ON ms.stadium = s.name
ON CONFLICT (match_code) DO NOTHING;

-- Players
INSERT INTO Players(player_code, first_name, last_name, nationality, dob, team_id, jersey_number, position, height, weight, foot)
SELECT ps.player_code, ps.first_name, ps.last_name, ps.nationality, ps.dob,
       t.team_id, ps.jersey_number, ps.position, ps.height, ps.weight, ps.foot
FROM Players_staging ps
JOIN Teams t ON ps.team = t.team_name
ON CONFLICT (player_code) DO NOTHING;

-- Goals
INSERT INTO Goals(goal_code, match_id, player_id, duration, assist_id, goal_desc)
SELECT gs.goal_code, m.match_id, p.player_id, gs.duration, a.player_id, gs.goal_desc
FROM Goals_staging gs
JOIN Matches m ON gs.match_code = m.match_code
LEFT JOIN Players p ON gs.player_code = p.player_code
LEFT JOIN Players a ON gs.assist_code = a.player_code;