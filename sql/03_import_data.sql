-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 03_import_data.sql
-- Objetivo: Preparar a importação dos arquivos CSV para o MySQL
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

USE gilmore_girls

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

