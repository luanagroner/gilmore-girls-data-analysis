-- Projeto: Análise de dados de Gilmore Girls
-- Arquivo: 07_integrated_analysis.sql
-- Objetivo: Integrar as bases de falas, personagens e episódios para investigar relações entre as informações da série
-- Banco de dados: gilmore_girls
-- SGBD: MySQL 8.4

USE gilmore_girls;

-- 1. Verificação dos nomes para integração
-- Objetivo: Conferir a quantidade de falas associadas aos nomes que exigem tratamento antes da integração.
SELECT character_name, COUNT(*) AS total_falas
FROM dialogue_lines
WHERE character_name IN ('Chris', 'Patty', 'Joe')
GROUP BY character_name
ORDER BY character_name;
-- Resultado: Foram identificadas 229 falas associadas a Chris, 66 a Patty e 95 a Joe. Chris e Patty correspondem, respectivamente, a Christopher e Miss Patty, sendo necessária a padronização dos nomes antes da integração. Os dois registros de Joe serão temporariamente excluídos da base auxiliar de personagens utilizada no cruzamento, pois representam personagens distintos e não há informações suficientes para associar suas falas a um deles. As falas serão preservadas na base integrada, mas permanecerão sem correspondência cadastral.

-- 3. Padronização dos nomes dos personagens
-- Objetivo: Padronizar os nomes Chris e Patty conforme os registros da base de personagens, preparando a integração das tabelas.
CREATE TEMPORARY TABLE dialogue_lines_integracao AS
SELECT
    CASE
        WHEN character_name = 'Chris' THEN 'Christopher'
        WHEN character_name = 'Patty' THEN 'Miss Patty'
        ELSE character_name
    END AS character_name, line_text, season
FROM dialogue_lines;
-- Resultado da padronização dos nomes
SELECT character_name, COUNT(*) AS total_falas
FROM dialogue_lines_integracao
WHERE character_name IN ('Christopher', 'Miss Patty', 'Joe')
GROUP BY character_name
ORDER BY character_name;
-- Resultado: Os nomes Chris e Patty foram padronizados para Christopher e Miss Patty, respectivamente. As 95 falas de Joe foram preservadas sem alteração, pois sua associação será tratada separadamente.

-- 4. Preparação da base de personagens para integração
-- Objetivo: Excluir temporariamente os dois registros de Joe da base auxiliar utilizada no cruzamento.
DROP TEMPORARY TABLE IF EXISTS characters_integracao;
CREATE TEMPORARY TABLE characters_integracao AS
SELECT *
FROM characters
WHERE TRIM(BOTH '\r' FROM name) <> 'Joe';
-- Verificação da quantidade de personagens após o tratamento
SELECT COUNT(*) AS total_personagens
FROM characters_integracao;
-- Resultado: A tabela auxiliar passou de 155 para 153 registros após a exclusão temporária dos dois personagens identificados como Joe. Os demais personagens foram preservados para a integração com a base de falas.

-- 5. Integração das bases de falas e personagens
-- Objetivo: Associar as falas aos dados cadastrais dos personagens por meio dos nomes padronizados.
DROP TEMPORARY TABLE IF EXISTS dialogue_lines_personagens;
CREATE TEMPORARY TABLE dialogue_lines_personagens AS
SELECT
    d.character_name,
    d.line_text,
    d.season,
    c.full_name,
    c.portrayed_by,
    c.num_episodes
FROM dialogue_lines_integracao d
LEFT JOIN characters_integracao c
    ON BINARY d.character_name = BINARY TRIM(BOTH '\r' FROM c.name);
-- Verificação da quantidade de registros após a integração
SELECT COUNT(*) AS falas_sem_correspondencia
FROM dialogue_lines_personagens
WHERE full_name IS NULL;
-- Resultado: A integração preservou os 115.198 registros da base original de falas, considerando uma comparação exata dos nomes, difereniando maiúsculas e minúscula. Foram identificadas 4.729 falas sem correspondência na base de personagens (4,11% do total), reproduzindo o resultado obtido anteriormente no Pandas.

-- 8. Volume de falas por intérprete
-- Objetivo: Identificar os intérpretes associados ao maior volume de falas na série.
SELECT portrayed_by, COUNT(*) AS total_falas
FROM dialogue_lines_personagens
WHERE portrayed_by IS NOT NULL
GROUP BY portrayed_by
ORDER BY total_falas DESC
LIMIT 10;
-- Resultado: Lauren Graham lidera o ranking, com 31.670 falas, seguida por Alexis Bledel, com 23.689, e Scott Patterson, com 9.748. Os três intérpretes concentram o maior volume de falas entre os registros associados, com destaque para a participação de Lauren Graham, que apresenta um total significativamente superior aos demais.

-- 10. Integração das bases de falas e episódios por temporada
-- Objetivo: Relacionar o volume de falas às características dos episódios de cada temporada.
WITH falas_temporada AS (
    SELECT season, COUNT(*) AS total_falas
    FROM dialogue_lines
    GROUP BY season),
episodios_temporada AS (
    SELECT season_number, COUNT(*) AS total_episodios, AVG(imdb_rating) AS media_avaliacao
    FROM episodes
    GROUP BY season_number)
SELECT e.season_number, COALESCE(f.total_falas, 0) AS total_falas, e.total_episodios, ROUND(COALESCE(f.total_falas, 0) / e.total_episodios, 2) AS media_falas_por_episodio, ROUND(e.media_avaliacao, 2) AS media_avaliacao
FROM episodios_temporada e
LEFT JOIN falas_temporada f
    ON e.season_number = f.season
ORDER BY e.season_number;
-- Resultado: A 2ª temporada apresenta a maior média de falas por episódio, com 821,32, enquanto a 7ª registra a menor, com 684,00. As avaliações médias do IMDb permaneceram próximas nas seis primeiras temporadas, apresentando queda mais expressiva na 7ª, com média de 7,49. A 8ª temporada possui quatro episódios e avaliação média de 8,07, mas não apresenta falas na base utilizada, o que evidencia uma limitação na cobertura dos dados.

-- 11. Limitações da integração entre personagens e episódios
-- Objetivo: Registrar as limitações encontradas na tentativa de relacionar as bases de personagens e episódios.
-- Resultado: A integração direta entre as bases não foi realizada devido à ausência de informações que relacionem cada personagem aos episódios específicos em que participa. Embora a base de personagens informe a quantidade de episódios por personagem, não identifica quais são esses episódios, impossibilitando estabelecer uma correspondência confiável com os registros da base de episódios.

-- Encerramento:
-- As análises integradas permitiram relacionar as falas aos dados cadastrais dos personagens e às características dos episódios, ampliando as perspectivas de exploração das informações da série. Foram identificadas diferenças na participação dos personagens e intérpretes, além de variações no volume de falas e nas avaliações entre as temporadas. Também foram identificadas limitações relacionadas à ausência da 8ª temporada na base de falas e à impossibilidade de relacionar diretamente personagens e episódios específicos. Dessa forma, os cruzamentos realizados permitiram explorar relações entre as bases, respeitando as limitações e a consistência dos dados disponíveis.