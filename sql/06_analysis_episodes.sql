-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 06_analysis_episodes.sql
-- Objetivo: Realizar análise exploratória da base de episódios
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

USE gilmore_girls;

-- 1. Quantidade de episódios por temporada
-- Objetivo: Verificar a distribuição de episódios entre as temporadas da série.
SELECT season_number, COUNT(*) AS total_episodios
FROM episodes
GROUP BY season_number
ORDER BY season_number;
-- Resultado: As temporadas 1 a 7 possuem 22 episódios cada. A oitava temporada possui 4 episódios e corresponde à minissérie Gilmore Girls: A Year in the Life. Ao todo, a base reúne 158 episódios.

-- 2. Duração dos episódios por temporada
-- Objetivo: Comparar a duração média e a variação dos episódios entre as temporadas.
SELECT season_number, ROUND(AVG(runtime), 0) AS duracao_media, MIN(runtime) AS menor_duracao, MAX(runtime) AS maior_duracao
FROM episodes
WHERE runtime IS NOT NULL
GROUP BY season_number
ORDER BY season_number;
-- Resultado: As temporadas 1 a 7 apresentam duração média entre 44 e 46 minutos. A oitava temporada se destaca, com média de 92 minutos por episódio. Também foram identificados episódios de até 60 minutos nas temporadas 4, 6 e 7, indicando maior variação na duração dessas temporadas.

-- 3. Episódios com maiores avaliações
-- Objetivo: Identificar os 10 episódios mais bem avaliados no IMDb, utilizando a quantidade de votos como critério de desempate.
SELECT season_number, episode_number, title, imdb_rating, imdb_votes
FROM episodes
WHERE imdb_rating IS NOT NULL
ORDER BY imdb_rating DESC, imdb_votes DESC
LIMIT 10;
-- Resultado: "Raincoats and Recipes", da quarta temporada, apresenta a maior avaliação (9,3). "Bon Voyage" e "Friday Night's Alright for Fighting" aparecem em seguida, ambos com 9,1, sendo ordenados pela quantidade de votos.

-- 4. Episódios com menores avaliações
-- Objetivo: Identificar os 10 episódios com menores avaliações no IMDb, utilizando a quantidade de votos como critério de desempate.
SELECT season_number, episode_number, title, imdb_rating, imdb_votes
FROM episodes
WHERE imdb_rating IS NOT NULL
ORDER BY imdb_rating ASC, imdb_votes DESC
LIMIT 10;
-- Resultado: "French Twist", da sétima temporada, apresenta a menor avaliação do ranking, com nota 6,5. A sétima temporada concentra sete dos dez episódios listados, indicando maior presença de avaliações baixas nessa temporada.

-- 5. Avaliação média por faixa de votos
-- Objetivo: Comparar as avaliações médias dos episódios conforme o volume de votos recebidos.
SELECT
    CASE
        WHEN imdb_votes < 500 THEN 'Até 499 votos'
        WHEN imdb_votes < 1000 THEN '500 a 999 votos'
        WHEN imdb_votes < 1500 THEN '1.000 a 1.499 votos'
        ELSE '1.500 votos ou mais'
    END AS faixa_votos,
    COUNT(*) AS total_episodios,
    ROUND(AVG(imdb_rating), 2) AS avaliacao_media
FROM episodes
WHERE imdb_rating IS NOT NULL AND imdb_votes IS NOT NULL
GROUP BY faixa_votos
ORDER BY MIN(imdb_votes);
-- Resultado: Os episódios com 1.000 a 1.499 votos apresentam a maior avaliação média (8,44), enquanto aqueles com 500 a 999 votos registram a menor média (7,84). A faixa com 1.500 votos ou mais apresenta média de 8,06. Os resultados não indicam uma relação diretamente proporcional entre quantidade de votos e avaliação.

-- 6. Episódio mais bem avaliado de cada temporada
-- Objetivo: Identificar o episódio com maior avaliação no IMDb em cada temporada,
-- utilizando a quantidade de votos como critério de desempate.
WITH ranking AS (
    SELECT season_number, episode_number, title, imdb_rating, imdb_votes,
        RANK() OVER (
            PARTITION BY season_number
            ORDER BY imdb_rating DESC, imdb_votes DESC) AS posicao
    FROM episodes
    WHERE imdb_rating IS NOT NULL)

SELECT season_number, episode_number, title, imdb_rating, imdb_votes
FROM ranking
WHERE posicao = 1
ORDER BY season_number;
-- Resultado: "Raincoats and Recipes", da quarta temporada, apresenta a maior avaliação entre os episódios líderes de cada temporada, com nota 9,3. A quinta temporada registra a menor nota entre os selecionados, com 8,6. As demais temporadas apresentam episódios líderes com avaliações entre 8,7 e 9,1.

-- 7. Episódios bem avaliados por temporada
-- Objetivo: Identificar a quantidade e o percentual de episódios com avaliação igual ou superior a 8,5 em cada temporada.
SELECT season_number,
    COUNT(*) AS episodios_avaliados,
    SUM(CASE WHEN imdb_rating >= 8.5 THEN 1 ELSE 0 END) AS episodios_bem_avaliados,
    ROUND(SUM(CASE WHEN imdb_rating >= 8.5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS percentual
FROM episodes
WHERE imdb_rating IS NOT NULL
GROUP BY season_number
ORDER BY season_number;
-- Resultado: A oitava temporada apresenta o maior percentual de episódios com avaliação igual ou superior a 8,5 (33,33%), seguida pelas segunda e terceira temporadas (28,57%). A sétima temporada registra o menor percentual (9,09%). É importante considerar a diferença na quantidade de episódios avaliados por temporada, especialmente na oitava, que possui apenas três registros.

-- 8. Diretores com maior número de episódios
-- Objetivo: Identificar os diretores responsáveis pela direção de mais episódios na série.
SELECT director, COUNT(*) AS total_episodios
FROM episodes
WHERE director IS NOT NULL AND TRIM(director) <> ''
GROUP BY director
ORDER BY total_episodios DESC
LIMIT 10;
-- Resultado: Jamie Babbit lidera o ranking, com direção de 18 episódios, seguida por Amy Sherman-Palladino, com 17. Lee Shallat Chemel e Chris Long aparecem empatados na terceira posição, com 13 episódios cada. O resultado evidencia a participação recorrente de um grupo de diretores ao longo da série.

-- 9. Combinações de roteiristas mais frequentes
-- Objetivo: Identificar as combinações de roteiristas mais recorrentes nos episódios.
SELECT writer, COUNT(*) AS total_episodios
FROM episodes
WHERE writer IS NOT NULL AND TRIM(writer) <> ''
GROUP BY writer
ORDER BY total_episodios DESC
LIMIT 10;
-- Resultado: Amy Sherman-Palladino está presente em todas as dez combinações de roteiristas mais frequentes, aparecendo sozinha em 44 episódios e ao lado de Daniel Palladino em outros 41. As demais combinações envolvem diferentes profissionais, mas mantêm Amy como roteirista creditada, evidenciando sua presença recorrente na produção dos roteiros da série.

-- 10. Episódios sem avaliação por temporada
-- Objetivo: Identificar a quantidade e a proporção de episódios sem avaliação no IMDb em cada temporada.

WITH total AS (
    SELECT season_number, COUNT(*) AS total_episodios
    FROM episodes
    GROUP BY season_number)

SELECT episodes.season_number,
    COUNT(*) AS episodios_sem_avaliacao,
    total.total_episodios,
    ROUND(COUNT(*) * 100.0 / total.total_episodios, 2) AS percentual_sem_avaliacao
FROM episodes
JOIN total ON episodes.season_number = total.season_number
WHERE imdb_rating IS NULL
GROUP BY episodes.season_number, total.total_episodios
ORDER BY episodes.season_number;
-- Resultado: A sexta temporada apresenta a maior proporção de episódios sem avaliação no IMDb (72,73%), seguida pelas segunda e terceira temporadas (68,18%). A oitava temporada registra a menor proporção (25%). No total, 90 dos 158 episódios não possuem avaliação registrada, o que representa uma limitação para análises comparativas baseadas nas notas do IMDb.

-- 11. Duração dos episódios por faixa de avaliação
-- Objetivo: Comparar a duração média dos episódios conforme suas avaliações no IMDb.
SELECT
    CASE
        WHEN imdb_rating < 7.5 THEN 'Abaixo de 7,5'
        WHEN imdb_rating < 8.5 THEN 'De 7,5 a 8,4'
        ELSE '8,5 ou mais'
    END AS faixa_avaliacao,
    COUNT(*) AS total_episodios,
    ROUND(AVG(runtime), 2) AS duracao_media
FROM episodes
WHERE imdb_rating IS NOT NULL AND runtime IS NOT NULL
GROUP BY faixa_avaliacao
ORDER BY MIN(imdb_rating);
-- Resultado: Os episódios com avaliação igual ou superior a 8,5 apresentam a maior duração média (50,20 minutos), seguidos pelos episódios com notas abaixo de 7,5 (48,64 minutos). A faixa intermediária apresenta a menor duração média (45,45 minutos). Os resultados não indicam uma relação linear entre duração e avaliação.

-- Encerramento:
-- As consultas deste arquivo exploraram as características dos episódios, suas avaliações, duração e participação de diretores e roteiristas. As próximas análises serão dedicadas à integração entre as bases do projeto.