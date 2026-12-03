
/* =========================================================================
   1. tb_backoffice
   ========================================================================= */

/* -------------------------------------------------------------------------
   1.1 Valores NULL na coluna data_backoffice
   Identifica os registros que permaneceram sem data de conferência interna
   na tabela tb_backoffice, trazendo o ponto e o analista associado.
   ------------------------------------------------------------------------- */
SELECT
    id_ponto,
    usuario_backoffice,
    validacao_backoffice,
    data_backoffice,
    DATE_FORMAT(data_backoffice, "%M") AS mes
FROM ativos_carapicuiba.tb_backoffice
WHERE data_backoffice IS NULL;

/* -------------------------------------------------------------------------
   1.2 Produção individual de backoffice
   Contabiliza o volume total de registros analisados por cada profissional
   do backoffice em ordem decrescente de produtividade.
   ------------------------------------------------------------------------- */
SELECT
    usuario_backoffice,
    COUNT(id_unico) AS backoffice_feito
FROM ativos_carapicuiba.tb_backoffice
GROUP BY usuario_backoffice
ORDER BY backoffice_feito DESC;

/* -------------------------------------------------------------------------
   1.3 Produção mensal total de backoffice
   Agrupa o volume total de validações realizadas no backoffice por mês e
   ano para acompanhar a evolução cronológica das entregas.
   ------------------------------------------------------------------------- */
SELECT
    DATE_FORMAT(data_backoffice, "%M/%Y") AS mes,
    COUNT(*) AS contagem_mensal
FROM ativos_carapicuiba.tb_backoffice
GROUP BY
    DATE_FORMAT(data_backoffice, "%M/%Y"),
    YEAR(data_backoffice),
    MONTH(data_backoffice)
ORDER BY
    YEAR(data_backoffice) DESC,
    MONTH(data_backoffice) DESC;

/* -------------------------------------------------------------------------
   1.4 Produção individual mensal de backoffice
   Detalha a quantidade mensal de registros analisados por cada analista
   do backoffice ao longo dos meses do projeto.
   ------------------------------------------------------------------------- */
SELECT
    DATE_FORMAT(data_backoffice, "%M/%Y") AS mes,
    usuario_backoffice,
    COUNT(*) AS contagem_mensal
FROM ativos_carapicuiba.tb_backoffice
GROUP BY
    DATE_FORMAT(data_backoffice, "%M/%Y"),
    usuario_backoffice,
    YEAR(data_backoffice),
    MONTH(data_backoffice)
ORDER BY
    YEAR(data_backoffice) DESC,
    MONTH(data_backoffice) DESC;

/* -------------------------------------------------------------------------
   1.5 Produção individual diária de backoffice e meta (200) em 2024
   Avalia o volume diário de registros validados por analista em 2024 e
   classifica se a meta individual de 200 pontos por dia foi atingida.
   ------------------------------------------------------------------------- */
SELECT
    DATE_FORMAT(data_backoffice, "%d/%m/%Y") AS mes,
    usuario_backoffice,
    COUNT(*) AS qtd_backoffice_feito,
    CASE
        WHEN COUNT(*) < 200 THEN "Meta não alcançada"
        WHEN COUNT(*) >= 200 THEN "Meta alcançada"
    END AS meta
FROM ativos_carapicuiba.tb_backoffice
WHERE YEAR(data_backoffice) = 2024 AND validacao_backoffice = 1
GROUP BY
    DATE_FORMAT(data_backoffice, "%d/%m/%Y"),
    DAY(data_backoffice),
    MONTH(data_backoffice),
    usuario_backoffice
ORDER BY
    MONTH(data_backoffice) DESC,
    DAY(data_backoffice) DESC;

/* -------------------------------------------------------------------------
   1.6 Dias em que cada analista bateu a meta individual (200) em 2024
   Soma o total de dias trabalhados em 2024 nos quais cada analista de
   backoffice alcançou ou superou 200 validações aprovadas.
   ------------------------------------------------------------------------- */
SELECT
    usuario_backoffice,
    COUNT(*) AS qtd_metas_alcancadas
FROM (
    SELECT
        DATE(data_backoffice) AS data_backoffice,
        usuario_backoffice,
        COUNT(*) AS backoffice_feito
    FROM ativos_carapicuiba.tb_backoffice
    WHERE YEAR(data_backoffice) = 2024 AND validacao_backoffice = 1
    GROUP BY
        DATE(data_backoffice),
        usuario_backoffice
    HAVING COUNT(*) >= 200
) AS producao_diaria
GROUP BY usuario_backoffice
ORDER BY qtd_metas_alcancadas DESC;


/* =========================================================================
   2. tb_circuito
   ========================================================================= */

/* -------------------------------------------------------------------------
   2.1 Contagem de circuitos exclusivos
   Verifica a distribuição dos pontos validados entre circuitos exclusivos
   de iluminação pública e circuitos compartilhados.
   ------------------------------------------------------------------------- */
SELECT
    circ_exclusivo,
    COUNT(*) AS contagem
FROM ativos_carapicuiba.tb_circuito
WHERE validacao_backoffice = 1
GROUP BY circ_exclusivo;

/* -------------------------------------------------------------------------
   2.2 Contagem de pontos medidos e avençados
   Apura a divisão dos pontos validados entre o regime de cobrança por
   estimativa (avençado) e o faturamento por medição direta.
   ------------------------------------------------------------------------- */
SELECT
    medicao,
    COUNT(*) AS quantidade_pontos
FROM ativos_carapicuiba.tb_circuito
WHERE validacao_backoffice = 1
GROUP BY medicao
ORDER BY quantidade_pontos DESC;

/* -------------------------------------------------------------------------
   2.3 Pontos alimentadores em circuitos medidos e avençados
   Contabiliza os pontos sinalizados como alimentadores (ponto_alim = 1)
   segmentados por modalidade de faturamento.
   ------------------------------------------------------------------------- */
SELECT
    medicao,
    COUNT(*) AS contagem
FROM ativos_carapicuiba.tb_circuito
WHERE validacao_backoffice = 1 AND ponto_alim = 1
GROUP BY medicao;

/* -------------------------------------------------------------------------
   2.4 10 circuitos que mais concentram lâmpadas (exclui LIG DIR SECUNDARIA)
   Ranqueia os 10 circuitos elétricos com maior volume de pontos únicos,
   desconsiderando ligações diretas secundárias.
   ------------------------------------------------------------------------- */
SELECT
    numero_circuito,
    COUNT(DISTINCT id_ponto) AS contagem
FROM ativos_carapicuiba.tb_circuito
WHERE numero_circuito <> 'LIG DIR SECUNDARIA'
GROUP BY numero_circuito
ORDER BY contagem DESC
LIMIT 10;


/* =========================================================================
   3. tb_pot_lampada
   ========================================================================= */

/* -------------------------------------------------------------------------
   3.1 Visão geral da tabela
   Consulta exploratória inicial para inspecionar a estrutura, as colunas e
   o preenchimento geral dos registros em tb_pot_lampada.
   ------------------------------------------------------------------------- */
SELECT * FROM ativos_carapicuiba.tb_pot_lampada;

/* -------------------------------------------------------------------------
   3.2 Potência total do município (MW)
   Calcula a carga instalada bruta total registrada na tabela convertida de
   Watts para Megawatts (MW).
   ------------------------------------------------------------------------- */
SELECT SUM((quantidade * potencia) / 1000000) AS potencia_municipio_em_MW
FROM ativos_carapicuiba.tb_pot_lampada;

/* -------------------------------------------------------------------------
   3.3 Quantidade de lâmpadas e potência total por tipo de lâmpada (IP, validadas)
   Agrupa o volume de luminárias e a potência instalada (W) por tecnologia
   de lâmpada nos pontos validados de iluminação pública.
   ------------------------------------------------------------------------- */
SELECT
    lampada,
    COUNT(*) AS contagem__lampada,
    SUM(quantidade * potencia) AS potencia
FROM ativos_carapicuiba.tb_pot_lampada
WHERE validacao_backoffice = 1 AND tipo_item = 'IP'
GROUP BY lampada
ORDER BY potencia DESC;

/* -------------------------------------------------------------------------
   3.4 Contagem por situação das lâmpadas
   Apura a distribuição dos pontos validados de iluminação pública conforme
   o estado operacional observado em campo (normal, danificada, acesa 24h, etc.).
   ------------------------------------------------------------------------- */
SELECT
    situacao,
    COUNT(situacao) AS contagem
FROM ativos_carapicuiba.tb_pot_lampada
WHERE validacao_backoffice = 1 AND tipo_item = 'IP'
GROUP BY situacao
ORDER BY contagem DESC;

/* -------------------------------------------------------------------------
   3.5 Contagem por status de manutenção
   Resume o total de luminárias de iluminação pública classificadas como
   regulares ou com necessidade de manutenção.
   ------------------------------------------------------------------------- */
SELECT
    status_manutencao,
    COUNT(situacao) AS contagem
FROM ativos_carapicuiba.tb_pot_lampada
WHERE validacao_backoffice = 1 AND tipo_item = 'IP'
GROUP BY status_manutencao
ORDER BY status_manutencao DESC;

/* -------------------------------------------------------------------------
   3.6 Lâmpadas que necessitam de manutenção, por situação
   Detalha as causas específicas (danificada, acesa 24h, oscilando, etc.)
   dentro do grupo de pontos sinalizados para manutenção.
   ------------------------------------------------------------------------- */
SELECT
    situacao,
    COUNT(situacao) AS contagem
FROM ativos_carapicuiba.tb_pot_lampada
WHERE validacao_backoffice = 1
  AND tipo_item = 'IP'
  AND status_manutencao = 'NECESSITA MANUTENÇÃO'
GROUP BY situacao
ORDER BY contagem DESC;

/* -------------------------------------------------------------------------
   3.7 Contagem de reatores por tipo de lâmpada
   Identifica a quantidade de luminárias validadas de iluminação pública que
   possuem reator auxiliar instalado (possui_reator = 1) por tecnologia.
   ------------------------------------------------------------------------- */
SELECT
    lampada,
    COUNT(possui_reator) AS contagem_reatores
FROM ativos_carapicuiba.tb_pot_lampada
WHERE possui_reator = 1 AND validacao_backoffice = 1 AND tipo_item = 'IP'
GROUP BY lampada
ORDER BY contagem_reatores DESC;


/* =========================================================================
   4. tb_prod_campo
   ========================================================================= */

/* -------------------------------------------------------------------------
   4.1 Valores NULL na coluna data_levantamento
   Verifica a existência de apontamentos em tb_prod_campo sem data de
   levantamento preenchida.
   ------------------------------------------------------------------------- */
SELECT *
FROM ativos_carapicuiba.tb_prod_campo
WHERE data_levantamento IS NULL;

/* -------------------------------------------------------------------------
   4.2 Produção individual de campo (validados)
   Contabiliza o total de pontos aprovados levantados por cada técnico de
   campo ao longo do projeto.
   ------------------------------------------------------------------------- */
SELECT
    usuario_levantador,
    COUNT(*) AS prod_total_individual
FROM ativos_carapicuiba.tb_prod_campo
WHERE validacao_backoffice = 1
GROUP BY usuario_levantador
ORDER BY prod_total_individual DESC;

/* -------------------------------------------------------------------------
   4.3 Produção individual mensal de campo
   Detalha a evolução mensal da quantidade de pontos validados coletados por
   cada técnico de campo.
   ------------------------------------------------------------------------- */
SELECT
    DATE_FORMAT(data_levantamento, "%M/%Y") AS mes,
    usuario_levantador,
    COUNT(*) AS producao_mensal
FROM ativos_carapicuiba.tb_prod_campo
WHERE validacao_backoffice = 1
GROUP BY
    DATE_FORMAT(data_levantamento, "%M/%Y"),
    MONTH(data_levantamento),
    YEAR(data_levantamento),
    usuario_levantador
ORDER BY
    YEAR(data_levantamento) DESC,
    MONTH(data_levantamento) DESC;

/* -------------------------------------------------------------------------
   4.4 Produção individual diária de campo e meta (200) em 2024
   Avalia a produção diária de cada técnico em 2024 e sinaliza os dias em
   que a meta individual de 200 pontos foi atingida.
   ------------------------------------------------------------------------- */
SELECT
    DATE_FORMAT(data_levantamento, "%d/%m/%Y") AS dia,
    usuario_levantador,
    COUNT(*) AS prod_diaria,
    CASE
        WHEN COUNT(*) < 200 THEN "Meta não alcançada"
        WHEN COUNT(*) >= 200 THEN "Meta alcançada"
    END AS metas
FROM ativos_carapicuiba.tb_prod_campo
WHERE YEAR(data_levantamento) = 2024 AND validacao_backoffice = 1
GROUP BY
    DATE_FORMAT(data_levantamento, "%d/%m/%Y"),
    usuario_levantador,
    DAY(data_levantamento),
    MONTH(data_levantamento)
ORDER BY
    MONTH(data_levantamento) DESC,
    DAY(data_levantamento) DESC;

/* -------------------------------------------------------------------------
   4.5 Dias em que cada técnico de campo bateu a meta individual (200) em 2024
   Conta o número de dias trabalhados em 2024 em que cada técnico atingiu ou
   superou a meta diária de 200 pontos validados.
   ------------------------------------------------------------------------- */
SELECT
    usuario_levantador,
    COUNT(*) AS qtd_dias_metas_batidas
FROM (
    SELECT
        DATE(data_levantamento) AS data,
        usuario_levantador,
        COUNT(*) AS prod_diaria
    FROM ativos_carapicuiba.tb_prod_campo
    WHERE YEAR(data_levantamento) = 2024 AND validacao_backoffice = 1
    GROUP BY
        DATE(data_levantamento),
        usuario_levantador
    HAVING COUNT(*) >= 200
) AS producao_diaria
GROUP BY usuario_levantador
ORDER BY qtd_dias_metas_batidas DESC;

/* -------------------------------------------------------------------------
   4.6 Produção mensal total de campo
   Consolida o volume total de pontos levantados e aprovados por mês e ano
   para análise do ritmo geral da operação em campo.
   ------------------------------------------------------------------------- */
SELECT
    DATE_FORMAT(data_levantamento, "%M/%Y") AS mes,
    COUNT(*) AS producao_mensal
FROM ativos_carapicuiba.tb_prod_campo
WHERE validacao_backoffice = 1
GROUP BY
    DATE_FORMAT(data_levantamento, "%M/%Y"),
    MONTH(data_levantamento),
    YEAR(data_levantamento)
ORDER BY
    YEAR(data_levantamento) DESC,
    MONTH(data_levantamento) DESC;