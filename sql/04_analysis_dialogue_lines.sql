-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 04_analysis_dialogue_lines.sql
-- Objetivo: Realizar análise exploratória da base de falas
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

USE gilmore_girls;

-- 1. Distribuição de falas por temporada
-- Objetivo: Comparar o volume de diálogos entre as temporadas.
SELECT season, COUNT(*) AS total_falas
FROM dialogue_lines
GROUP BY season
ORDER BY season;
-- Resultado: A segunda temporada apresenta o maior volume de falas. Após esse pico, observa-se uma redução geral, embora com pequenas oscilações entre as temporadas. A quarta temporada apresenta volume próximo ao da terceira, enquanto a sétima registra o menor número de falas.

-- 2. Personagens com maior quantidade de falas
-- Objetivo: Identificar os personagens mais recorrentes na série e comparar a participação dos dez personagens com maior volume de diálogos.
SELECT character_name, COUNT(*) AS total_falas
FROM dialogue_lines
GROUP BY character_name
ORDER BY total_falas DESC
LIMIT 10;
-- Resultado: Lorelai lidera o ranking, seguida por Rory, Luke, Emily e Sookie. A participação é concentrada principalmente nas protagonistas, com uma diferença expressiva entre os dois primeiros colocados e os demais personagens.

-- 3. Quantidade de falas por personagem em cada temporada
-- Objetivo: Comparar a participação dos personagens ao longo das temporadas, identificando mudanças no volume de diálogos e na presença dos personagens.
SELECT season, character_name, COUNT(*) AS total_falas
FROM dialogue_lines
GROUP BY season, character_name
ORDER BY season, total_falas DESC;
-- Resultado: Lorelai lidera o volume de falas em todas as temporadas, seguida por Rory. Ambas apresentam redução na quantidade de diálogos ao longo da série, especialmente a partir da segunda temporada. Em contrapartida, Luke amplia sua participação nas temporadas intermediárias, atingindo o maior volume na sexta temporada. Christopher e Logan também ganham destaque nas temporadas finais, evidenciando mudanças na distribuição dos diálogos entre os personagens ao longo da série.

-- 4. Média de caracteres por fala em cada temporada
-- Objetivo: Comparar o tamanho médio dos diálogos entre as temporadas, identificando possíveis variações na extensão das falas.
SELECT season, ROUND(AVG(CHAR_LENGTH(line_text)), 2) AS media_caracteres
FROM dialogue_lines
GROUP BY season
ORDER BY season;
-- Resultado: A média de caracteres por fala apresenta crescimento gradual da primeira à sexta temporada, passando de 44,12 para 57,89 caracteres. Na sétima temporada, ocorre uma pequena redução, para 55,78 caracteres.

-- 5. Média de caracteres por fala de cada personagem
-- Objetivo: Identificar os 10 personagens com maior média de caracteres por fala, considerando apenas aqueles com pelo menos 100 diálogos.
SELECT character_name, COUNT(*) AS total_falas, ROUND(AVG(CHAR_LENGTH(line_text)), 2) AS media_caracteres
FROM dialogue_lines
GROUP BY character_name
HAVING COUNT(*) >= 100
ORDER BY media_caracteres DESC
LIMIT 10;
-- Resultado: Mitchum apresenta a maior média de caracteres por fala, seguido por Taylor e Francie. Paris ocupa a quarta posição no ranking. Os resultados mostram que personagens com menor quantidade total de falas também podem apresentar diálogos mais extensos, em média.


-- 6. Participação percentual dos personagens no total de falas
-- Objetivo: Calcular a participação percentual dos 15 personagens com maior volume de falas em relação ao total de diálogos da série.
SELECT character_name, COUNT(*) AS total_falas, ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dialogue_lines),2) AS percentual_falas
FROM dialogue_lines
GROUP BY character_name
ORDER BY percentual_falas DESC
LIMIT 15;
-- Resultado: Lorelai e Rory concentram juntas 48,05% de todas as falas da série. Luke aparece em terceiro lugar, com 8,46%, seguido por Emily, com 5,71%. Os resultados evidenciam a concentração dos diálogos nos personagens centrais, com participação significativamente menor dos demais.

-- 7. Personagens com menor quantidade de falas
-- Objetivo: Identificar os 10 personagens com menor volume de diálogos na série, destacando participações menos recorrentes.
SELECT character_name, COUNT(*) AS total_falas
FROM dialogue_lines
GROUP BY character_name
ORDER BY total_falas ASC
LIMIT 10;
-- Resultado: Os personagens e identificadores apresentados no ranking possuem apenas uma fala cada. Entre os registros, há variações de escrita, como "Babete", correspondente a "Babette", além de identificadores que não representam personagens propriamente ditos. Isso evidencia inconsistências na identificação dos falantes na base original.

-- 8. Evolução da quantidade de falas dos 10 personagens principais por temporada
-- Objetivo: Acompanhar a variação do volume de diálogos dos 10 personagens com maior quantidade de falas ao longo das temporadas.
WITH top_personagens AS (
    SELECT
        character_name
    FROM dialogue_lines
    GROUP BY character_name
    ORDER BY COUNT(*) DESC
    LIMIT 10)

SELECT season, character_name, COUNT(*) AS total_falas
FROM dialogue_lines
WHERE character_name IN (
    SELECT character_name
    FROM top_personagens)
GROUP BY season, character_name
ORDER BY season, total_falas DESC;

-- Resultado: Lorelai lidera em todas as temporadas, com pico de participação na segunda. Rory apresenta redução no volume de falas ao longo da série, enquanto Luke amplia sua participação até a sexta temporada. Logan ganha destaque a partir da quinta temporada, e Christopher apresenta crescimento expressivo na sétima.

-- 9. Temporada com maior quantidade de falas dos 10 personagens principais
-- Objetivo: Identificar em qual temporada cada um dos 10 personagens com maior volume de falas apresentou sua maior participação.
WITH top_personagens AS (
    SELECT character_name
    FROM dialogue_lines
    GROUP BY character_name
    ORDER BY COUNT(*) DESC
    LIMIT 10),

falas_por_temporada AS (
    SELECT character_name, season, COUNT(*) AS total_falas
    FROM dialogue_lines
    WHERE character_name IN (SELECT character_name FROM top_personagens)
    GROUP BY character_name, season),

ranking_temporadas AS (
    SELECT character_name, season, total_falas,
        RANK() OVER (
            PARTITION BY character_name
            ORDER BY total_falas DESC) AS ranking
    FROM falas_por_temporada)

SELECT character_name, season, total_falas
FROM ranking_temporadas
WHERE ranking = 1
ORDER BY total_falas DESC;

-- Resultado: Lorelai apresenta seu maior volume de falas na segunda temporada, enquanto Rory atinge o pico já na primeira. Luke registra sua maior participação na sexta temporada. Entre os demais personagens, a maioria alcança o maior volume nas temporadas iniciais, com destaque para Christopher e Logan, cujos picos ocorrem na sétima temporada.

-- Encerramento:
-- As consultas deste arquivo exploraram a distribuição das falas por temporada e personagem, permitindo identificar padrões de participação e variações ao longo da série. As próximas análises serão dedicadas às bases de personagens e episódios.