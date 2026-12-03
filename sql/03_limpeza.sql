/* -------------------------------------------------------------------------
   0. Configuração de sessão
   Desativa temporariamente o modo de atualização segura para permitir
   operações de UPDATE baseadas em regras de negócio sem chave primária no WHERE.
   ------------------------------------------------------------------------- */
SET SQL_SAFE_UPDATES = 0;


/* =========================================================================
   1. LIMPEZA DA TABELA 'tb_pot_lampada'
   ========================================================================= */

/* -------------------------------------------------------------------------
   1.1 Ajuste na potência do reator (Vapor de Sódio)
   Atribui a potência correspondente da lâmpada (400W, 250W ou 100W) aos
   reatores de luminárias Vapor de Sódio marcados com possui_reator = 1,
   mas cadastrados com potência zerada.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_pot_lampada 
SET 
    potencia_reator = CASE
        WHEN potencia = 400 THEN 400
        WHEN potencia = 250 THEN 250
        WHEN potencia = 100 THEN 100
        ELSE potencia_reator
    END
WHERE
    validacao_backoffice = 1
        AND possui_reator = 1
        AND potencia_reator = 0
        AND tipo_lampada = 'ILUMINAÇÃO PUBLICA'
        AND lampada = 'VAPOR DE SODIO';

/* -------------------------------------------------------------------------
   1.2 Correção de reator em luminárias LED
   Remove a sinalização indevida de reator (possui_reator = 0) em pontos
   de iluminação pública com tecnologia LED e potência de reator zerada.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_pot_lampada 
SET possui_reator = 0
WHERE
     validacao_backoffice = 1
        AND possui_reator = 1
        AND potencia_reator = 0
        AND tipo_lampada = 'ILUMINAÇÃO PUBLICA'
        AND lampada = 'LED';

/* -------------------------------------------------------------------------
   1.3 Correção de reator nos demais equipamentos (ex.: semáforos)
   Zera a flag possui_reator nos registros restantes em que não há potência
   de reator associada.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_pot_lampada 
SET possui_reator = 0
WHERE
    validacao_backoffice = 1
        AND possui_reator = 1
        AND potencia_reator = 0;

/* -------------------------------------------------------------------------
   1.4 Criação da coluna 'status_manutencao'
   Adiciona a coluna categórica que sintetiza o diagnóstico operacional de
   manutenção de cada ponto.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_pot_lampada
ADD COLUMN status_manutencao VARCHAR(50) NOT NULL;

/* -------------------------------------------------------------------------
   1.5 Classificação de necessidade de manutenção
   Agrupa as ocorrências críticas ('ACESA 24H', 'DANIFICADA', 'SEM LAMPADA',
   'OSCILANDO') como 'NECESSITA MANUTENÇÃO' e os pontos em funcionamento
   como 'REGULAR'.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_pot_lampada
SET status_manutencao = 
	CASE 
		WHEN situacao IN ('ACESA 24H', 'DANIFICADA', 'SEM LAMPADA', 'OSCILANDO') THEN 'NECESSITA MANUTENÇÃO'
        WHEN situacao = 'NORMAL' THEN 'REGULAR'
	END;


/* =========================================================================
   2. LIMPEZA DA TABELA 'tb_backoffice' (Tipagem de Datas)
   ========================================================================= */

/* -------------------------------------------------------------------------
   2.1 Remoção do componente de hora
   Extrai apenas a parte da data (anterior ao espaço) da string original de
   data_backoffice.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice 
SET data_backoffice = LEFT(data_backoffice, LOCATE(' ', data_backoffice) - 1);

/* -------------------------------------------------------------------------
   2.2 Padronização do ano para dois dígitos
   Uniformiza os anos '2024' e '2025' para '24' e '25' para compatibilidade
   com a máscara de conversão STR_TO_DATE.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice
SET data_backoffice = REPLACE(REPLACE(data_backoffice, '2024', '24'), '2025', 25);

/* -------------------------------------------------------------------------
   2.3 Criação de coluna temporária para conversão
   Cria o campo auxiliar data_temp com tipagem nativa DATE.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
ADD COLUMN data_temp DATE;

/* -------------------------------------------------------------------------
   2.4 Conversão textual para DATE
   Popula data_temp convertendo as strings não vazias de data_backoffice no
   formato dia/mês/ano (%e/%c/%y).
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice
SET data_temp = STR_TO_DATE(data_backoffice, '%e/%c/%y')
WHERE data_backoffice <> '';

/* -------------------------------------------------------------------------
   2.5 Remoção da coluna textual antiga
   Exclui a coluna original data_backoffice armazenada como texto.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
DROP COLUMN data_backoffice;

/* -------------------------------------------------------------------------
   2.6 Reposicionamento da coluna temporária
   Posiciona data_temp imediatamente após usuario_backoffice para manter a
   organização estrutural da tabela.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
MODIFY COLUMN data_temp DATE AFTER usuario_backoffice;

/* -------------------------------------------------------------------------
   2.7 Renomeação para o nome definitivo
   Renomeia data_temp para data_backoffice já com o tipo DATE aplicado.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
RENAME COLUMN data_temp TO data_backoffice;


/* =========================================================================
   3. LIMPEZA DA TABELA 'tb_prod_campo' (Tipagem de Datas)
   ========================================================================= */

/* -------------------------------------------------------------------------
   3.1 Remoção do componente de hora
   Extrai apenas a data do campo textual data_hora_levantado.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_prod_campo
SET data_hora_levantado = LEFT(data_hora_levantado, LOCATE(' ', data_hora_levantado) -1);

/* -------------------------------------------------------------------------
   3.2 Padronização do ano para dois dígitos
   Converte '2024' e '2025' para '24' e '25' visando a padronização antes
   do parsing de data.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_prod_campo
SET data_hora_levantado = REPLACE(REPLACE(data_hora_levantado, '2024','24'),'2025','25');

/* -------------------------------------------------------------------------
   3.3 Criação de coluna temporária para conversão
   Adiciona a coluna auxiliar data_temp com tipo DATE.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
ADD COLUMN data_temp DATE;

/* -------------------------------------------------------------------------
   3.4 Conversão textual para DATE
   Converte as strings válidas de data_hora_levantado para o tipo DATE em
   data_temp.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_prod_campo
SET data_temp = STR_TO_DATE(data_hora_levantado, '%e/%c/%y')
WHERE data_hora_levantado <> '';

/* -------------------------------------------------------------------------
   3.5 Remoção da coluna textual antiga
   Exclui a coluna original data_hora_levantado.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
DROP COLUMN data_hora_levantado;

/* -------------------------------------------------------------------------
   3.6 Reposicionamento da coluna temporária
   Move data_temp para logo após usuario_levantador.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
MODIFY COLUMN data_temp DATE AFTER usuario_levantador;

/* -------------------------------------------------------------------------
   3.7 Renomeação para 'data_levantamento'
   Define o nome definitivo da coluna de data da vistoria em campo.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
RENAME COLUMN data_temp TO data_levantamento;


/* =========================================================================
   4. RECUPERAÇÃO DE DATAS NULAS E PADRONIZAÇÃO CADASTRAL
   ========================================================================= */

/* -------------------------------------------------------------------------
   4.1 Criação de coluna temporária de resgate (tb_backoffice)
   Adiciona data_temp para recuperar registros que ficaram sem data após a
   primeira etapa de limpeza (datas sem componente de hora na origem).
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
ADD COLUMN data_temp DATE;

/* -------------------------------------------------------------------------
   4.2 Leitura direta da base bruta para registros nulos (tb_backoffice)
   Busca e converte a data original da bruto_tb_carapicuiba via id_unico
   onde data_backoffice permaneceu NULL.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice AS B
JOIN dados_brutos_ativos.bruto_tb_carapicuiba AS C
USING (id_unico)
SET B.data_temp = STR_TO_DATE(REPLACE(REPLACE(C.data_backoffice, '2024', '24'), '2025', '25'), '%e/%c/%y')
WHERE B.data_backoffice IS NULL;

/* -------------------------------------------------------------------------
   4.3 Preenchimento dos nulos em data_backoffice
   Atualiza os registros nulos com as datas recuperadas em data_temp.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice
SET data_backoffice = data_temp
WHERE data_backoffice IS NULL;

/* -------------------------------------------------------------------------
   4.4 Remoção da coluna temporária (tb_backoffice)
   Exclui a coluna auxiliar data_temp após o resgate dos valores.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
DROP COLUMN data_temp;

/* -------------------------------------------------------------------------
   4.5 Criação de coluna temporária de resgate (tb_prod_campo)
   Adiciona data_temp para recuperar datas de levantamento sem carimbo de hora
   na tabela bruta.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
ADD COLUMN data_temp DATE;

/* -------------------------------------------------------------------------
   4.6 Leitura direta da base bruta para registros nulos (tb_prod_campo)
   Busca e converte data_hora_levantado da bruto_tb_carapicuiba via id_unico
   onde data_levantamento ficou NULL.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_prod_campo AS P
JOIN dados_brutos_ativos.bruto_tb_carapicuiba AS C
USING (id_unico)
SET P.data_temp = STR_TO_DATE(REPLACE(REPLACE(C.data_hora_levantado, '2024', '24'), '2025', '25'), '%e/%c/%y')
WHERE P.data_levantamento IS NULL;

/* -------------------------------------------------------------------------
   4.7 Preenchimento dos nulos em data_levantamento
   Atualiza os campos nulos com as datas recuperadas em data_temp.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_prod_campo
SET data_levantamento = data_temp
WHERE data_levantamento IS NULL;

/* -------------------------------------------------------------------------
   4.8 Remoção da coluna temporária (tb_prod_campo)
   Exclui a coluna auxiliar data_temp.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
DROP COLUMN data_temp;

/* -------------------------------------------------------------------------
   4.9 Remoção da coluna redundante 'circ_exclusivo'
   Exclui circ_exclusivo de tb_prod_campo, mantendo-a apenas na tabela de
   domínio tb_circuito.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
DROP COLUMN circ_exclusivo;

/* -------------------------------------------------------------------------
   4.10 Unificação de nome do técnico de campo
   Padroniza o cadastro duplicado 'FABIELEALVES' para 'FABIELE' em
   usuario_levantador, evitando fragmentação na produtividade individual.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_prod_campo
SET usuario_levantador = 
	CASE
		WHEN usuario_levantador = 'FABIELEALVES' THEN 'FABIELE'
        ELSE usuario_levantador
	END;

/* -------------------------------------------------------------------------
   4.11 Reposicionamento de 'validacao_backoffice'
   Posiciona a flag de validação logo após id_ponto para padronizar o layout
   com as demais tabelas do modelo.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_prod_campo
MODIFY COLUMN validacao_backoffice BOOLEAN AFTER id_ponto;


/* =========================================================================
   5. LIMPEZA DA TABELA 'tb_circuito'
   ========================================================================= */

/* -------------------------------------------------------------------------
   5.1 Binarização de 'circ_exclusivo'
   Converte os valores textuais 'SIM' e 'NÃO' para flags numéricas (1 e 0).
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_circuito
SET circ_exclusivo = 
	CASE 
		WHEN circ_exclusivo = 'SIM' THEN 1
        WHEN circ_exclusivo = 'NÃO' THEN 0
	END;

/* -------------------------------------------------------------------------
   5.2 Correção de pontos alimentadores em trechos de passagem
   Corrige pontos marcados como alimentadores (ponto_alim = 1) cuja descrição
   de circuito indica apenas continuidade ('SEGUE').
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_circuito
SET ponto_alim = 
    CASE
        WHEN ponto_alim = '1' THEN '0'
        ELSE ponto_alim
	END
WHERE
    ponto_alim = 1 AND circuito = 'SEGUE';


/* =========================================================================
   6. CORREÇÃO DE DATAS INVERTIDAS (Campo × Backoffice)
   ========================================================================= */

/* -------------------------------------------------------------------------
   6.1 Criação da coluna temporária 'data_temp_backoffice'
   Armazena temporariamente a data de backoffice dos registros em que a
   validação aparece registrada antes do levantamento (SLA negativo).
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
ADD COLUMN data_temp_backoffice DATE;

/* -------------------------------------------------------------------------
   6.2 Captura de 'data_backoffice' com SLA negativo
   Salva a data atual de backoffice nos casos em que DATEDIFF(data_backoffice,
   data_levantamento) < 0.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice AS B
JOIN ativos_carapicuiba.tb_prod_campo AS C
USING (id_unico)
SET B.data_temp_backoffice = B.data_backoffice
WHERE DATEDIFF(B.data_backoffice, C.data_levantamento) < 0;

/* -------------------------------------------------------------------------
   6.3 Criação da coluna temporária 'data_temp_levantamento'
   Armazena temporariamente a data de levantamento dos mesmos registros com
   inversão cronológica.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
ADD COLUMN data_temp_levantamento DATE;

/* -------------------------------------------------------------------------
   6.4 Captura de 'data_levantamento' com SLA negativo
   Salva a data atual de campo nos casos em que houve preenchimento invertido
   entre as duas etapas.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice AS B
JOIN ativos_carapicuiba.tb_prod_campo AS C
USING (id_unico)
SET B.data_temp_levantamento = C.data_levantamento
WHERE DATEDIFF(B.data_backoffice, C.data_levantamento) < 0;

/* -------------------------------------------------------------------------
   6.5 Inversão: atualização de 'data_levantamento'
   Grava em tb_prod_campo a data que havia sido lançada erroneamente na coluna
   de backoffice.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice AS B
JOIN ativos_carapicuiba.tb_prod_campo AS C
USING (id_unico)
SET C.data_levantamento = B.data_temp_backoffice
WHERE DATEDIFF(B.data_backoffice, C.data_levantamento) < 0;

/* -------------------------------------------------------------------------
   6.6 Inversão: atualização de 'data_backoffice'
   Grava em tb_backoffice a data que havia sido lançada erroneamente na coluna
   de levantamento em campo.
   ------------------------------------------------------------------------- */
UPDATE ativos_carapicuiba.tb_backoffice
SET data_backoffice = data_temp_levantamento
WHERE data_temp_levantamento IS NOT NULL;

/* -------------------------------------------------------------------------
   6.7 Remoção da coluna temporária 'data_temp_backoffice'
   Exclui a primeira coluna auxiliar após a troca cronológica.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
DROP COLUMN data_temp_backoffice;

/* -------------------------------------------------------------------------
   6.8 Remoção da coluna temporária 'data_temp_levantamento'
   Exclui a segunda coluna auxiliar, concluindo o saneamento de datas.
   ------------------------------------------------------------------------- */
ALTER TABLE ativos_carapicuiba.tb_backoffice
DROP COLUMN data_temp_levantamento;


/* -------------------------------------------------------------------------
   7. tb_analise_final
   Consolida coordenadas, datas, atributos técnicos e de circuito em uma
   tabela única via LEFT JOIN para exportação e geoprocessamento no QGIS.
   ------------------------------------------------------------------------- */
CREATE TABLE `ativos_carapicuiba`.`tb_analise_final` AS 
SELECT 
	C.id_unico, 
    C.id_ponto,
    C.latitude_sugerida,
    C.longitude_sugerida,
    T.data_levantamento,
    B.data_backoffice,
    T.validacao_backoffice,
    L.tipo_item,
    L.tipo_lampada,
    L.lampada,
    L.possui_reator,
    L.situacao,
    L.status_manutencao,
    M.medicao,
    M.medidor,
    M.tipo_alim,
    M.ponto_alim,
    M.circ_exclusivo
FROM ativos_carapicuiba.tb_coordenada AS C
LEFT JOIN ativos_carapicuiba.tb_prod_campo AS T
	USING(id_unico)
LEFT JOIN ativos_carapicuiba.tb_backoffice AS B
	USING(id_unico)
LEFT JOIN ativos_carapicuiba.tb_pot_lampada AS L
	USING(id_unico)
LEFT JOIN ativos_carapicuiba.tb_circuito AS M
	USING(id_unico);
