/* -------------------------------------------------------------------------
   1. Carga de tb_backoffice
   Insere os dados de conferência interna (analista e data de análise) e
   converte o status textual de usuario_ponto na flag validacao_backoffice
   (1 = validado, 0 = excluído).
   ------------------------------------------------------------------------- */
INSERT INTO ativos_carapicuiba.tb_backoffice
SELECT 
	id_unico,
    id_ponto,
    usuario_backoffice,
    data_backoffice,
    CASE 
		WHEN TRIM(usuario_ponto) = 'VALIDADO BACKOFFICE' THEN 1
        WHEN TRIM(usuario_ponto) = 'EXCLUIDO' THEN 0
	END AS validacao_backoffice
FROM dados_brutos_ativos.bruto_tb_carapicuiba;


/* -------------------------------------------------------------------------
   2. Carga de tb_circuito
   Popula os atributos elétricos e de faturamento (medicao, medidor e circuito),
   replicando a flag de validação e convertendo ponto_alim ('SIM'/'NÃO') para
   valor numérico (1 ou 0).
   ------------------------------------------------------------------------- */
INSERT INTO ativos_carapicuiba.tb_circuito
SELECT 
	id_unico,
    id_ponto,
        CASE
        WHEN TRIM(usuario_ponto) = 'VALIDADO BACKOFFICE' THEN 1
        WHEN TRIM(usuario_ponto) = 'EXCLUIDO' THEN 0
    END AS validacao_backoffice,
    medicao,
    medidor,
    tipo_alim,
    CASE 
		WHEN TRIM(ponto_alim) = 'SIM' THEN 1
		WHEN TRIM(ponto_alim) = 'NÃO' THEN 0
	END AS ponto_alim,
    circ_exclusivo,
    numero_circuito,
    circuito
FROM dados_brutos_ativos.bruto_tb_carapicuiba;


/* -------------------------------------------------------------------------
   3. Carga de tb_prod_campo
   Carrega os registros de levantamento em campo (técnico responsável e data
   da vistoria) vinculados à flag de aprovação do backoffice.
   ------------------------------------------------------------------------- */
INSERT INTO ativos_carapicuiba.tb_prod_campo
SELECT 
	id_unico,
    id_ponto,
    usuario_levantador,
    data_hora_levantado,
    circ_exclusivo,
	CASE 
		WHEN TRIM(usuario_ponto) = 'VALIDADO BACKOFFICE' THEN 1
        WHEN TRIM(usuario_ponto) = 'EXCLUIDO' THEN 0
	END AS validacao_backoffice
FROM dados_brutos_ativos.bruto_tb_carapicuiba;


/* -------------------------------------------------------------------------
   4. Carga de tb_pot_lampada
   Transfere e padroniza as especificações técnicas das luminárias (caixa alta,
   unificação de pontos sem lâmpada e conversão de 'N/A'/'NAO' para 0 em
   quantidade, potência e presença/potência de reator).
   ------------------------------------------------------------------------- */
INSERT INTO ativos_carapicuiba.tb_pot_lampada
SELECT 
	id_unico, 
    id_ponto,
    CASE
		WHEN TRIM(usuario_ponto) = 'VALIDADO BACKOFFICE' THEN 1
        WHEN TRIM(usuario_ponto) = 'EXCLUIDO' THEN 0
	END AS validacao_backoffice,
    UPPER(tipo_item) AS tipo_item,
    UPPER(tipo_lampada) AS tipo_lampada,
	CASE 
		WHEN TRIM(lampada) = 'SEM LAMPADA' THEN 'SEM LAMPADA E LUMINARIA'
        ELSE TRIM(lampada)
	END lampada,
    CASE
		WHEN quantidade = 'N/A' THEN 0
        ELSE quantidade
	END AS quantidade,
    CASE
		WHEN potencia = 'N/A' THEN 0
        ELSE potencia
	END AS potencia,
	CASE
		WHEN possui_reator IN (400,250,100,'SIM') THEN 1
		WHEN possui_reator IN ('N/A','NAO') THEN 0
		ELSE possui_reator
	END AS possui_reator,
	CASE
		WHEN potencia_reator IN ('NAO','N/A') THEN 0
		ELSE potencia_reator
	END AS potencia_reator,
    situacao
FROM dados_brutos_ativos.bruto_tb_carapicuiba;


/* -------------------------------------------------------------------------
   5. Carga de tb_coordenada
   Extrai os identificadores e as coordenadas geográficas (latitude_sugerida e
   longitude_sugerida) da base bruta para a tabela espacial.
   ------------------------------------------------------------------------- */
INSERT INTO ativos_carapicuiba.tb_coordenada 
SELECT 
	id_unico,
    id_ponto,
    latitude_sugerida,
    longitude_sugerida
FROM dados_brutos_ativos.bruto_tb_carapicuiba;