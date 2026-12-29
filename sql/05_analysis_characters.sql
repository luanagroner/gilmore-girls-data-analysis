-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 05_analysis_characters.sql
-- Objetivo: Realizar análise exploratória da base de personagens
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

USE gilmore_girls;

-- 1. Personagens com maior número de episódios
-- Objetivo: Identificar os personagens com maior participação na série.
SELECT full_name, portrayed_by, num_episodes
FROM characters
ORDER BY num_episodes DESC
LIMIT 10;
-- Resultado: Lorelai Gilmore e Michel Gerard lideram o ranking, com participação em 158 episódios cada, seguidos por Rory Gilmore, com 157. Conforme mencionado anteriormente, fontes disponíveis na internet registram a participação de Rory em todos os episódios da série. Essa diferença indica uma possível inconsistência na contagem da base utilizada.

-- 2. Atores que interpretam mais de um personagem
-- Objetivo: Identificar atores associados a múltiplos personagens na base.
SELECT portrayed_by, COUNT(DISTINCT full_name) AS total_personagens, GROUP_CONCAT(full_name ORDER BY full_name SEPARATOR ', ') AS personagens
FROM characters
GROUP BY portrayed_by
HAVING COUNT(DISTINCT full_name) > 1
ORDER BY total_personagens DESC;
-- Resultado: Foram identificados quatro atores associados a dois personagens cada. Alex Borstein, Kelly Bishop, Marion Ross e Sherilyn Fenn aparecem vinculadas a diferentes personagens da série. Também foi identificado o registro "mentioned", associado a 17 personagens, que não representa um ator e indica uma inconsistência na identificação dos intérpretes na base.

-- 3. Distribuição de personagens por faixa de participação
-- Objetivo: Identificar a concentração de personagens conforme o número de episódios em que aparecem.
SELECT
    CASE
        WHEN num_episodes <= 10 THEN 'Até 10 episódios'
        WHEN num_episodes <= 50 THEN '11 a 50 episódios'
        WHEN num_episodes <= 100 THEN '51 a 100 episódios'
        ELSE 'Mais de 100 episódios'
    END AS faixa_participacao,
    COUNT(*) AS total_personagens,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM characters), 2) AS percentual
FROM characters
GROUP BY faixa_participacao
ORDER BY MIN(num_episodes);
-- Resultado: A maior parte dos personagens (72,90%) aparece em até 10 episódios. Outros 17,42% participam de 11 a 50 episódios, enquanto apenas 9,68% aparecem em mais de 50 episódios. Isso evidencia a predominância de personagens com participações pontuais na base.

-- 4. Participação percentual dos personagens
-- Objetivo: Calcular a participação relativa de cada personagem no total de participações registradas.
SELECT full_name, num_episodes,
ROUND(num_episodes * 100.0 / (SELECT SUM(num_episodes) FROM characters), 2) AS percentual
FROM characters
ORDER BY percentual DESC
LIMIT 15;
-- Resultado: Michel Gerard e Lorelai Gilmore apresentam a maior participação relativa, com 6,25% cada. Isso significa que, individualmente, cada personagem está presente em 6,25% da soma de todas as participações registradas na tabela. Rory Gilmore aparece em seguida, com 6,22%. Juntos, os três representam 18,72% do total de participações. Esse indicador permite comparar o peso de cada personagem na base, mas não corresponde ao percentual de episódios únicos em que aparecem.

-- 5. Verificação de valores ausentes
-- Objetivo: Identificar campos com informações ausentes na base de personagens.
SELECT full_name, portrayed_by, num_episodes, name
FROM characters
WHERE full_name IS NULL OR portrayed_by IS NULL
    OR num_episodes IS NULL OR name IS NULL;
-- Resultado: Não foram identificados valores NULL nos campos analisados, indicando que todos os 155 registros possuem informações preenchidas nesses campos.

-- 6. Identificação de personagens duplicados
-- Objetivo: Identificar nomes de personagens associados a mais de um registro.
SELECT full_name, COUNT(*) AS quantidade_registros
FROM characters
GROUP BY full_name
HAVING COUNT(*) > 1
ORDER BY quantidade_registros DESC;
-- Resultado: Não foram identificados nomes de personagens duplicados na tabela, indicando unicidade dos registros em relação ao campo full_name.

-- Encerramento:
-- As consultas deste arquivo exploraram a participação dos personagens, as relações entre atores e personagens e a consistência dos dados. As próximas análises serão dedicadas à base de episódios.


