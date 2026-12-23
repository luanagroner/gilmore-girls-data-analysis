-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 00_test_connection.sql
-- Objetivo: Testar a conexão com o servidor MySQL
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

-- Criação do banco de dados
CREATE DATABASE IF NOT EXISTS gilmore_girls;

-- Seleção do banco de dados
USE gilmore_girls;

-- Verificação dos bancos disponíveis
SHOW DATABASES;

-- Verificação da conexão
SELECT
    VERSION() AS mysql_version,
    CURRENT_USER() AS connected_user,
    DATABASE() AS current_database;