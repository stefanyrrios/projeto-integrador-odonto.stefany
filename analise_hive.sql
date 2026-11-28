-- 1. Criação do Banco e Tabela Externa no Hive
CREATE DATABASE IF NOT EXISTS db_odonto_estetica;
USE db_odonto_estetica;

CREATE EXTERNAL TABLE IF NOT EXISTS mencoes_estetica_dental (
    id_post STRING,
    data_publicacao STRING,
    hora_publicacao INT,
    plataforma STRING,
    texto STRING,
    engajamento INT,
    material_mencionado STRING,
    sentimento STRING,
    tema_principal STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ';'
STORED AS TEXTFILE
LOCATION '/user/hive/warehouse/odonto_dados'
TBLPROPERTIES ("skip.header.line.count"="1");

-- =========================================================================
-- CONSULTA 1: Comparativo de volume de menções e engajamento (Resina vs Porcelana)
-- Objetivo: Identificar qual material gera maior interesse e interação.
-- =========================================================================
SELECT 
    material_mencionado,
    COUNT(*) AS total_mencoes,
    SUM(engajamento) AS total_engajamento,
    ROUND(AVG(engajamento), 2) AS media_engajamento
FROM mencoes_estetica_dental
GROUP BY material_mencionado
ORDER BY total_mencoes DESC;

-- =========================================================================
-- CONSULTA 2: Análise de Sentimento por Tipo de Material
-- Objetivo: Avaliar a percepção de satisfação ou receio dos pacientes.
-- =========================================================================
SELECT 
    material_mencionado,
    sentimento,
    COUNT(*) AS quantidade,
    ROUND((COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(PARTITION BY material_mencionado)), 1) AS percentual
FROM mencoes_estetica_dental
GROUP BY material_mencionado, sentimento
ORDER BY material_mencionado, quantidade DESC;

-- =========================================================================
-- CONSULTA 3: Principais Dores e Critérios de Decisão (Temas mais discutidos)
-- Objetivo: Descobrir o que mais pesa na escolha (Preço, Naturalidade, Durabilidade).
-- =========================================================================
SELECT 
    tema_principal,
    COUNT(*) AS total_ocorrencias,
    SUM(engajamento) AS impacto_engajamento
FROM mencoes_estetica_dental
GROUP BY tema_principal
ORDER BY total_ocorrencias DESC;

-- =========================================================================
-- CONSULTA 4: Desempenho e Volume por Rede Social
-- Objetivo: Identificar em quais canais o público busca mais informações.
-- =========================================================================
SELECT 
    plataforma,
    COUNT(*) AS total_posts,
    ROUND(AVG(engajamento), 1) AS engajamento_medio
FROM mencoes_estetica_dental
GROUP BY plataforma
ORDER BY total_posts DESC;

-- =========================================================================
-- CONSULTA 5: Horários de Pico de Publicação e Interação
-- Objetivo: Orientar o horário ideal para postagens e campanhas da clínica.
-- =========================================================================
SELECT 
    hora_publicacao,
    COUNT(*) AS volume_posts,
    SUM(engajamento) AS engajamento_total
FROM mencoes_estetica_dental
GROUP BY hora_publicacao
ORDER BY engajamento_total DESC
LIMIT 5;