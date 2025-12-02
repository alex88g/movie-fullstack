-- ============================================================
-- RESET DATABASE (DROP TABLES IN CORRECT ORDER)
-- ============================================================

DROP TABLE IF EXISTS movieActors;
DROP TABLE IF EXISTS movieGenres;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS actors;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS directors;

-- ============================================================
-- CREATE TABLES
-- ============================================================

-- Directors table
CREATE TABLE directors (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    birthYear SMALLINT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Movies table
CREATE TABLE movies (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    releaseYear SMALLINT NOT NULL,
    directorId INT,
    imageUrl VARCHAR(255),
    rating FLOAT DEFAULT 0,
    views INT DEFAULT 0,
    description TEXT,
    FOREIGN KEY (directorId) REFERENCES directors(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Genres table
CREATE TABLE genres (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Actors table
CREATE TABLE actors (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    birthYear SMALLINT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Many-to-many movies ↔ genres
CREATE TABLE movieGenres (
    movieId INT,
    genreId INT,
    PRIMARY KEY (movieId, genreId),
    FOREIGN KEY (movieId) REFERENCES movies(id) ON DELETE CASCADE,
    FOREIGN KEY (genreId) REFERENCES genres(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Many-to-many movies ↔ actors
CREATE TABLE movieActors (
    movieId INT,
    actorId INT,
    PRIMARY KEY (movieId, actorId),
    FOREIGN KEY (movieId) REFERENCES movies(id) ON DELETE CASCADE,
    FOREIGN KEY (actorId) REFERENCES actors(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Indexes for speed
CREATE INDEX idxMovieGenres ON movieGenres(movieId, genreId);
CREATE INDEX idxMovieActors ON movieActors(movieId, actorId);

-- Add duplicate protection
ALTER TABLE movies ADD UNIQUE(title, releaseYear);

-- ============================================================
-- INSERT SAMPLE DATA
-- ============================================================

-- Directors
INSERT INTO directors (name, birthYear) VALUES
('Christopher Nolan', 1970),
('Martin Scorsese', 1942),
('Steven Spielberg', 1946),
('Quentin Tarantino', 1963);

-- Movies
INSERT INTO movies (title, releaseYear, directorId, imageUrl, rating, views, description) VALUES
('Inception', 2010, 1, '/uploads/movies/inception.png', 8.8, 5000, 'A skilled thief uses dream-sharing to steal secrets.'),
('The Dark Knight', 2008, 1, '/uploads/movies/thedarknight.png', 8.7, 4200, 'Batman battles Joker to save Gotham.'),
('Inglorious Basterds', 2009, 4, '/uploads/movies/inglouriousbasterds.png', 8.4, 2500, 'Jewish soldiers plot to kill Nazis in WWII.'),
('Raiders of the Lost Ark', 1981, 3, '/uploads/movies/raidersofthelostark.png', 8.4, 3000, 'An archaeologist searches for the Ark of the Covenant.'),
('Goodfellas', 1990, 2, '/uploads/movies/goodfellas.png', 8.7, 3900, 'A true story of mob life in New York.');

-- Genres
INSERT INTO genres (name) VALUES
('Action'),
('Comedy'),
('Drama'),
('Horror'),
('Thriller');

-- Actors
INSERT INTO actors (name, birthYear) VALUES
('Leonardo DiCaprio', 1974),
('Robert De Niro', 1943),
('Harrison Ford', 1942),
('Brad Pitt', 1963);

-- Movie ↔ Genre relations
INSERT INTO movieGenres (movieId, genreId) VALUES
(1, 1),
(1, 3),
(2, 3),
(3, 1),
(4, 1),
(4, 3),
(5, 5);

-- Movie ↔ Actor relations
INSERT INTO movieActors (movieId, actorId) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 1);

-- ============================================================
-- PREVIEW JOINED DATA (OPTIONAL)
-- ============================================================

SELECT
    m.id AS movieId,
    m.title,
    m.releaseYear,
    m.imageUrl,
    m.description,
    m.rating,
    m.views,
    d.id AS directorId,
    d.name AS directorName,
    d.birthYear AS directorBirthYear,
    GROUP_CONCAT(DISTINCT g.name) AS genres,
    GROUP_CONCAT(DISTINCT a.name) AS actors,
    GROUP_CONCAT(DISTINCT a.birthYear) AS actorsBirthYear
FROM movies m
LEFT JOIN directors d ON m.directorId = d.id
LEFT JOIN movieGenres mg ON m.id = mg.movieId
LEFT JOIN genres g ON mg.genreId = g.id
LEFT JOIN movieActors ma ON m.id = ma.movieId
LEFT JOIN actors a ON ma.actorId = a.id
GROUP BY m.id, d.id;

-- ============================================================
-- DONE
-- ============================================================
