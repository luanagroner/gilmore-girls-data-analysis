-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 01_create_tables.sql
-- Objetivo: Criar as tabelas para armazenar os dados do projeto
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

-- Criação da tabela de falas
CREATE TABLE IF NOT EXISTS dialogue_lines (
    character_name VARCHAR(100),
    line_text TEXT,
    season INT
);
-- Criação da tabela de personagens
CREATE TABLE IF NOT EXISTS characters (
    full_name VARCHAR(100),
    portrayed_by VARCHAR(100),
    num_episodes INT,
    name VARCHAR(100)
);
-- Criação da tabela de episódios
CREATE TABLE IF NOT EXISTS episodes (
    series_id VARCHAR(20),
    season_number INT,
    episode_number INT,
    actors TEXT,
    country VARCHAR(100),
    director VARCHAR(150),
    episode_index INT,
    genre VARCHAR(100),
    language VARCHAR(50),
    plot TEXT,
    poster VARCHAR(500),
    rated VARCHAR(20),
    ratings TEXT,
    ratings_source VARCHAR(100),
    ratings_value VARCHAR(20),
    released VARCHAR(30),
    response BOOLEAN,
    runtime INT,
    title VARCHAR(255),
    type VARCHAR(30),
    writer TEXT,
    release_year INT,
    imdb_id VARCHAR(20),
    imdb_rating DECIMAL(3,1),
    imdb_votes INT,
    series_id_alt VARCHAR(20)
);