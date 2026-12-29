-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 03_import_data.sql
-- Objetivo: Preparar a importação dos arquivos CSV para o MySQL
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

USE gilmore_girls;

-- Habilitação da importação de arquivos locais
SET GLOBAL local_infile = ON;

-- Verificação da configuração
SHOW VARIABLES LIKE 'local_infile';

-- Importação da base de falas
LOAD DATA INFILE 'C:/Users/luana/Documents/GitHub/gilmore-girls-data-analysis/data/processed/Gilmore_Girls_Lines_cleaned.csv'
INTO TABLE gilmore_girls.dialogue_lines
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(character_name, line_text, season);

-- Verificação da quantidade de registros importados
SELECT COUNT(*) AS total_registros
FROM dialogue_lines;

-- Visualização dos primeiros registros
SELECT *
FROM dialogue_lines
LIMIT 10;

-- Importação da base de personagens
LOAD DATA INFILE 'C:/Users/luana/Documents/GitHub/gilmore-girls-data-analysis/data/processed/characters_info_cleaned.csv'
INTO TABLE characters
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(full_name, portrayed_by, num_episodes, name);

-- Verificação da quantidade de registros importados
SELECT COUNT(*) AS total_personagens
FROM characters;

-- Visualização dos primeiros registros
SELECT *
FROM characters
LIMIT 10;

-- Importação da base de episódios
LOAD DATA INFILE 'C:/Users/luana/Documents/GitHub/gilmore-girls-data-analysis/data/processed/gilmore_girls_episodes_cleaned.csv'
INTO TABLE episodes
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    series_id,
    season_number,
    episode_number,
    actors,
    country,
    director,
    episode_index,
    genre,
    language,
    plot,
    poster,
    rated,
    ratings,
    ratings_source,
    ratings_value,
    released,
    @response,
    @runtime,
    title,
    type,
    writer,
    @release_year,
    imdb_id,
    @imdb_rating,
    @imdb_votes,
    series_id_alt
)
SET
    response = IF(@response = 'True', 1, 0),
    runtime = NULLIF(@runtime, ''),
    release_year = NULLIF(@release_year, ''),
    imdb_rating = NULLIF(@imdb_rating, ''),
    imdb_votes = NULLIF(@imdb_votes, '');

-- Verificação da quantidade de registros importados
SELECT COUNT(*) AS total_episodios
FROM episodes;

-- Visualização dos primeiros registros
SELECT *
FROM episodes
LIMIT 10;




