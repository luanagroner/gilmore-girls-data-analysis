-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 02_test_mysql.sql
-- Objetivo: Verificar a criação das tabelas e a conexão com o banco de dados
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

-- Verificação do banco de dados selecionado
SELECT DATABASE();

-- Verificação das tabelas criadas
SHOW TABLES FROM gilmore_girls;

-- Estrutura da tabela de falas
DESCRIBE gilmore_girls.dialogue_lines;

-- Estrutura da tabela de personagens
DESCRIBE gilmore_girls.characters;

-- Estrutura da tabela de episódios
DESCRIBE gilmore_girls.episodes;
