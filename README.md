<div align="center">

# Análise Técnica e Geoespacial da Rede de Iluminação Pública · Carapicuíba (SP)

**MySQL · Power BI · QGIS**

</div>

## Projeto: Eficiência Operacional, Auditoria Energética e Gestão de SLA

Foi feita uma análise técnica e geoespacial para dimensionar o consumo de energia da rede de iluminação pública de Carapicuíba (SP) e assegurar a precisão do faturamento cobrado do município pela concessionária (Enel).

O objetivo do estudo foi dimensionar a potência instalada dos pontos avençados (sem medidor) em relação aos medidos, avaliar o avanço da modernização em LED, localizar falhas de manutenção no território e auditar os prazos de entrega da empresa responsável pelo levantamento. Abaixo estão as fases detalhadas do projeto, desde a modelagem relacional até a entrega executiva.

## 🧭 Navegue pelo projeto

Acompanhe as seis fases do projeto, da estruturação do banco à entrega dos achados e mapas.

| Fase | Conteúdo |
| --- | --- |
| [**1 · Banco de Dados**](#fase-1) | Modelagem relacional `1:1`, ingestão e saneamento no MySQL. |
| [**2 · Entendimento do Negócio**](#fase-2) | Contexto operacional, regras, KPIs e dimensões analíticas. |
| [**3 · Análise Exploratória**](#fase-3) | Auditoria de qualidade, nulos, circuitos, tecnologia e metas. |
| [**4 · Modelagem Analítica (BI)**](#fase-4) | Modelo dimensional e medidas DAX. |
| [**5 · Visualização e Mapas**](#fase-5) | Painel executivo de 4 páginas (Power BI) e cartografia (QGIS). |
| [**6 · Entrega e Achados**](#fase-6) | Diagnóstico final, recomendações e ciclo CRISP-DM. |

[📊 Abrir o dashboard interativo no Power BI](https://app.powerbi.com/view?r=eyJrIjoiZmI1ZDc4NmMtM2ZlYS00ZjI5LWI2NWMtMGVmOGYzNjFmY2MwIiwidCI6IjA5ZjFmYWFlLTM2OGQtNDA5OS05ZDA4LWE2NjIyNmIwOGZiNyJ9)

> **Como ler:** use o índice acima para navegar diretamente para cada fase.

---

<a id="fase-1"></a>

## Fase 1: Criação do Banco de Dados e Limpeza da Base (MySQL)

### Estrutura do Banco de Dados
A partir da base bruta importada do levantamento cadastral (`bruto_tb_carapicuiba`), estruturamos o banco relacional **`ativos_carapicuiba`** no [MySQL](https://www.mysql.com/) dividido em tabelas de domínio conectadas `1:1` pela chave primária **`id_unico`**, além de uma tabela consolidada para geoprocessamento:

- **`tb_backoffice`:** Registra a conferência interna (`usuario_backoffice`, `data_backoffice`) e a flag de aprovação (`validacao_backoffice`), atuando como núcleo para cálculo de SLA.
- **`tb_prod_campo`:** Armazena os dados da coleta em campo (`usuario_levantador`, `data_levantamento`) e o vínculo de validação.
- **`tb_circuito`:** Concentra os atributos elétricos (`numero_circuito`, `tipo_alim`, `ponto_alim`, `circ_exclusivo`), medidores e o regime de faturamento (`medicao`: avençado ou medido).
- **`tb_pot_lampada`:** Detalha a categoria do ativo (`tipo_item`), tecnologia (`lampada`), potência unitária, presença/potência de reator e o diagnóstico `status_manutencao`.
- **`tb_coordenada`:** Guarda latitude e longitude tratadas para plotagem espacial.
- **`tb_analise_final`:** Tabela consolidada gerada após a limpeza para consumo direto no QGIS.

> **Nota de Engenharia de Dados:** No cenário real deste projeto, os dados brutos vieram armazenados integralmente como texto (`TEXT`), com datas contendo carimbos de hora misturados, anos em formatos distintos (`2024`/`24`), datas invertidas entre campo e backoffice (`SLA < 0`) e inconsistências de reatores em luminárias LED. Todo o saneamento foi automatizado em SQL antes da camada visual.

### Scripts SQL de Criação de Tabelas e Inserção de Dados

<details>
<summary><strong>💻 Ver o códico SQL</strong></summary>

```sql
-- Criando o Banco de Dados para Dados Brutos
CREATE DATABASE dados_brutos_ativos;

-- Criando o Banco de Dados para Dados Segmentados e Tradatos
CREATE DATABASE ativos_carapicuiba;

-- Tabela Dados Brutos
CREATE TABLE `bruto_tb_carapicuiba` (
  `id_unico` int NOT NULL AUTO_INCREMENT,
  `id_enel` int NOT NULL,
  `latitude_enel` text,
  `longitude_enel` text,
  `id_ponto` text,
  `controle` text,
  `id` text,
  `lote` text,
  `etapa` text,
  `solicitante` text,
  `status_etapa` text,
  `municipio` text,
  `latitude_sugerida` text,
  `longitude_sugerida` text,
  `endereco_ponto` text,
  `data_hora_cadastrado` text,
  `usuario_cadastrador` text,
  `data_hora_levantado` text,
  `usuario_levantador` text,
  `data_backoffice` text,
  `usuario_backoffice` text,
  `usuario_ponto` text,
  `tipo_item` text,
  `tipo_rede` text,
  `tipo_poste` text,
  `condicao_poste` text,
  `tipo_lampada` text,
  `lampada` text,
  `quantidade` text,
  `potencia` text,
  `plaqueta_municipio` text,
  `possui_reator` text,
  `potencia_reator` text,
  `situacao` text,
  `braco` text,
  `medicao` text,
  `medidor` text,
  `transformador` text,
  `qtd_trafo` text,
  `kva_trafo` text,
  `codigo_et` text,
  `tipo_alim` text,
  `ponto_alim` text,
  `circ_exclusivo` text,
  `numero_circuito` text,
  `circuito` text,
  `tipo_acionamento` text,
  `obs` text,
  `fotos` text,
  PRIMARY KEY (`id_unico`)
);

-- Tabela Backoffice
CREATE TABLE `tb_backoffice` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `usuario_backoffice` varchar(50) NOT NULL,
  `data_backoffice` date DEFAULT NULL,
  `validacao_backoffice` tinyint(1) NOT NULL,
  PRIMARY KEY (`id_unico`)
);

-- Tabela Circuito
CREATE TABLE `tb_circuito` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `validacao_backoffice` tinyint(1) NOT NULL,
  `medicao` varchar(20) NOT NULL,
  `medidor` varchar(30) DEFAULT NULL,
  `tipo_alim` varchar(50) NOT NULL,
  `ponto_alim` tinyint(1) NOT NULL,
  `circ_exclusivo` varchar(50) NOT NULL,
  `numero_circuito` varchar(50) NOT NULL,
  `circuito` varchar(50) NOT NULL,
  PRIMARY KEY (`id_unico`)
);

-- Tabela Coordenada
CREATE TABLE `tb_coordenada` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `latitude_sugerida` decimal(10,8) NOT NULL,
  `longitude_sugerida` decimal(10,8) NOT NULL,
  PRIMARY KEY (`id_unico`)
);

-- Tabela Lâmpadas
CREATE TABLE `tb_pot_lampada` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `validacao_backoffice` tinyint(1) NOT NULL,
  `tipo_item` varchar(50) NOT NULL,
  `tipo_lampada` varchar(50) NOT NULL,
  `lampada` varchar(50) NOT NULL,
  `quantidade` int NOT NULL,
  `potencia` int NOT NULL,
  `possui_reator` tinyint(1) NOT NULL,
  `potencia_reator` int NOT NULL,
  `situacao` varchar(50) NOT NULL,
  PRIMARY KEY (`id_unico`)
);

-- Tabela Tec. Campo
CREATE TABLE `tb_prod_campo` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `usuario_levantador` varchar(50) DEFAULT NULL,
  `data_hora_levantado` varchar(50) DEFAULT NULL,
  `circ_exclusivo` varchar(20) DEFAULT NULL,
  `validacao_backoffice` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id_unico`)
);

-- Inserção de Dados para Tabela Backoffice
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

-- Inserção de Dados para Tabela Circuito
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

-- Inserção de Dados para Tabela Tec. Campo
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

-- Inserção de Dados para Tabela Lâmpada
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

-- Inserção de Dados para Tabela Coordenada 
INSERT INTO ativos_carapicuiba.tb_coordenada 
SELECT 
	id_unico,
    id_ponto,
    latitude_sugerida,
    longitude_sugerida
FROM dados_brutos_ativos.bruto_tb_carapicuiba;

-- Criação de uma Nova Tabela para Geoprocessamento no QGIS.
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
```

*(Consulte os arquivos completos em [`sql/01_criacao_tabelas.sql`](sql/01_criacao_tabelas.sql), [`sql/02_inserir_dados.sql`](sql/02_inserir_dados.sql) e [`sql/03_limpeza.sql`](sql/03_limpeza.sql)).*

</details>

### Desenho da Modelagem Relacional (MySQL)

<img src="sql/img_modelagem_carap.png" alt="Modelagem Relacional MySQL - Carapicuíba" width="680"/>

---

<a id="fase-2"></a>

## Fase 2: Entendimento do Negócio e Definição de KPIs

### Contextualização
A concessionária (Enel) precisava auditar a iluminação pública no município de Carapicuíba, a base foi levantado por uma empresa parceira terceirizada e validado internamente pelo backoffice, respondendo a dois grandes desafios de gestão:

- **Quais problemas a gestão enfrenta?**
  - Falta de visibilidade sobre a real potência instalada cobrada pela concessionária sob regime **avençado** (estimado) versus **medido** (relógio).
  - Desconhecimento da distribuição territorial das falhas em luminárias já modernizadas (LED).
  - Atraso no cronograma de entrega do cadastro pela empresa parceira sem rastreabilidade de onde estava o gargalo (coleta em campo ou validação no backoffice).

- **KPIs definidos para responder ao negócio:**
  1. **Carga Instalada e Regime de Faturamento (kW e %):**
     - *Descrição:* Potência nominal total (lâmpada + reator) segmentada entre pontos avençados e medidos.
     - *Regra:* `SUM((quantidade * potencia) + (possui_reator * potencia_reator)) / 1000` com `validacao_backoffice = 1`.
  2. **Taxa de Modernização LED e Índice de Falhas:**
     - *Descrição:* Percentual de pontos de iluminação pública (`tipo_item = 'IP'`) com tecnologia LED e volume de luminárias classificadas como `NECESSITA MANUTENÇÃO`.
  3. **Produtividade Diária e Aderência à Meta da Parceira:**
     - *Descrição:* Comparação da produção diária de campo e backoffice frente à meta contratual de **200 pontos por profissional/dia**.
  4. **SLA de Validação e Desvio de Cronograma:**
     - *Descrição:* Tempo médio em dias corridos entre a coleta em campo e a validação interna (`DATEDIFF(data_backoffice, data_levantamento)`), além da razão entre prazo realizado e prazo contratual previsto (**88 dias úteis**).

*(Detalhes completos disponíveis em [`docs/01_entendimento_negocio.md`](docs/01_entendimento_negocio.md) e [`docs/02_definicoes.md`](docs/02_definicoes.md)).*

---

<a id="fase-3"></a>

## Fase 3: Análise Exploratória de Dados (EDA)

### Contextualização
Antes de construir os visuais no Power BI e os mapas no QGIS, executamos consultas exploratórias diretamente no banco **`ativos_carapicuiba`** para auditar registros nulos, validar a volumetria de pontos aprovados vs. excluídos e testar as agregações de carga elétrica, falhas por tecnologia e ritmo mensal das equipes.

### Consultas Exploratórias em SQL

<details>
<summary><strong>💻 Ver consultas exploratórias (MySQL)</strong></summary>

```sql
-- 1. Auditoria de registros validados vs. excluídos na conferência
SELECT
    validacao_backoffice,
    COUNT(*) AS total_registros
FROM ativos_carapicuiba.tb_prod_campo
GROUP BY validacao_backoffice;

-- 2. Cobertura tecnológica e potência instalada em Iluminação Pública (IP)
SELECT
    lampada,
    COUNT(*) AS quantidade_luminarias,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentual_parque,
    ROUND(SUM(potencia) / 1000, 2) AS potencia_kw
FROM ativos_carapicuiba.tb_pot_lampada
WHERE validacao_backoffice = 1
  AND tipo_item = 'IP'
  AND lampada <> 'SEM LAMPADA E LUMINARIA'
GROUP BY lampada
ORDER BY quantidade_luminarias DESC;

-- 3. Tempo médio de validação (SLA) por mês de aprovação
SELECT
    DATE_FORMAT(b.data_backoffice, '%M/%Y') AS mes_validacao,
    COUNT(b.id_unico) AS total_validados,
    ROUND(AVG(DATEDIFF(b.data_backoffice, p.data_levantamento)), 2) AS sla_medio_dias
FROM ativos_carapicuiba.tb_prod_campo AS p
INNER JOIN ativos_carapicuiba.tb_backoffice AS b
    USING (id_unico)
WHERE b.validacao_backoffice = 1
  AND p.data_levantamento IS NOT NULL
  AND b.data_backoffice IS NOT NULL
GROUP BY
    YEAR(b.data_backoffice),
    MONTH(b.data_backoffice),
    DATE_FORMAT(b.data_backoffice, '%M/%Y')
ORDER BY
    YEAR(b.data_backoffice),
    MONTH(b.data_backoffice);
```

*(Consulte todas as 16 consultas organizadas por página do dashboard em [`sql/04_exploracao.sql`](sql/04_exploracao.sql)).*

</details>

Essa etapa revelou que **75,91%** da carga energética municipal ainda é faturada por estimativa (avençada) e que **84%** das 381 luminárias com necessidade de manutenção já são de tecnologia LED.

---

<a id="fase-4"></a>

## Fase 4: Modelagem Analítica no Power BI e Medidas DAX

### Contextualização
No [Power BI](https://app.powerbi.com/view?r=eyJrIjoiZmI1ZDc4NmMtM2ZlYS00ZjI5LWI2NWMtMGVmOGYzNjFmY2MwIiwidCI6IjA5ZjFmYWFlLTM2OGQtNDA5OS05ZDA4LWE2NjIyNmIwOGZiNyJ9), conectamos as tabelas normalizadas do MySQL mantendo o relacionamento `1:1` via `id_unico` e estruturamos tabelas auxiliares em DAX (`dEquipes`, `dEtapas_Prazo` e `Top N`) sem depender de uma `dCalendario` tradicional — preservando a granularidade independente entre a data da coleta em campo e a data de aprovação no backoffice.

### Exemplos de Medidas DAX Implementadas

<details>
<summary><strong>💻 Ver medidas DAX</strong></summary>

```dax
-- Potência nominal total (Lâmpada + Reator) em kW
Potência nominal total = 
CALCULATE(
    SUMX(
        tb_pot_lampada,
        (tb_pot_lampada[quantidade] * tb_pot_lampada[potencia]) +
        (tb_pot_lampada[possui_reator] * tb_pot_lampada[potencia_reator])
    ) / 1000,
    tb_pot_lampada[validacao_backoffice] = 1
)

-- SLA médio entre levantamento em campo e validação no backoffice
SLA Médio Validação (Dias) = 
AVERAGEX(
    FILTER(
        tb_prod_campo,
        tb_prod_campo[validacao_backoffice] = 1 &&
        NOT(ISBLANK(tb_prod_campo[data_levantamento])) &&
        NOT(ISBLANK(RELATED(tb_backoffice[data_backoffice])))
    ),
    DATEDIFF(
        tb_prod_campo[data_levantamento],
        RELATED(tb_backoffice[data_backoffice]),
        DAY
    )
)
```

*(Consulte o catálogo completo de fórmulas e tabelas calculadas na pasta [`powerbi/medidas%20dax/`](powerbi/medidas%20dax/)).*

</details>

### Desenho da Modelagem Dimensional no Power BI

<img src="powerbi/modelagem-dimensional.png" alt="Modelagem Dimensional no Power BI" width="680"/>

---

<a id="fase-5"></a>

## Fase 5: Visualização de Dados (Power BI) e Análise Espacial (QGIS)

### Contextualização
Para transformar os indicadores em tomada de decisão executiva e territorial, dividimos a entrega visual em duas frentes complementares: um **dashboard interativo de 4 páginas no Power BI** e uma série de **12 mapas temáticos no QGIS** (SIRGAS 2000, base territorial IBGE 2025).

### 1. Painel Executivo no Power BI (4 Páginas)

1. **Visão Geral:** Panorama executivo dos pontos validados por categoria (`IP`, `SEM IP`, `SEMAFORO`, `OUTROS`), taxa de rejeição no backoffice e anomalias de manutenção (`ACESA 24H`, `DANIFICADA`, `OSCILANDO`).

<img src="powerbi/1-visao-geral.PNG" alt="Página 1 - Visão Geral" width="680"/>

2. **Concessionária e Circuitos:** Auditoria de potência instalada (`1.998 kW`), divisão entre regime **avençado (75,91%)** e **medido (24,09%)**, medidores únicos (`151` de `501` circuitos) e ranking dos maiores circuitos.

<img src="powerbi/2-circuito.PNG" alt="Página 2 - Concessionária e Circuitos" width="680"/>

3. **Tecnologia e Manutenção:** Cobertura de modernização do parque (**97% LED**), incidência de reatores remanescentes e concentração de luminárias danificadas por tecnologia.

<img src="powerbi/3-tecnologia.PNG" alt="Página 3 - Tecnologia e Manutenção" width="680"/>

4. **Desempenho da Parceira e SLA:** Evolução mensal de campo e backoffice frente à meta de `200 pts/dia`, dias na meta vs. fora da meta, tempo médio de fila (`SLA`) e o impacto do atraso (**3,6x** acima do previsto).

<img src="powerbi/4-parceira.PNG" alt="Página 4 - Desempenho da Parceira" width="680"/>

### 2. Cartografia Temática e Evolução Territorial no QGIS

No [QGIS](https://qgis.org/), cruzamos a tabela `tb_analise_final` com as malhas municipais do IBGE (2025) para mapear o território de Carapicuíba sem expor coordenadas brutas no repositório:

- **Diagnóstico Espacial (Regime de Faturamento e Manutenção):** Evidencia a assimetria entre os circuitos com medição direta (concentrados no eixo sul/sudeste) e o predomínio do regime avençado no setor centro-norte, além da dispersão de pontos com falha de manutenção.

<img src="qgis/mapas/02_faturamento_medido_avencado.png" alt="Mapa QGIS - Regime de Faturamento Medido vs Avençado" width="680"/>

- **Evolução Espaço-Temporal (Campo × Backoffice):** Série cartográfica em 8 etapas que acompanha o avanço da coleta em campo e o fechamento de 100% da validação interna em todo o perímetro urbano.

<img src="qgis/mapas/07_evolucao_etapa_03.png" alt="Mapa QGIS - Cobertura 100% Validada" width="680"/>

*(Veja todos os 12 mapas comentados e os critérios cartográficos em [`qgis/README.md`](qgis/README.md)).*

---

<a id="fase-6"></a>

## Fase 6: Entrega Executiva, Achados e Ciclo CRISP-DM

### Principais Achados e Recomendações ao Gestor
1. **Exposição financeira no faturamento estimado (75,91% avençado):** Dos **1.998 kW** totais instalados, **1.517,5 kW (75,91%)** operam em regime avençado e apenas **481,3 kW (24,09%)** possuem medição direta — cobrindo somente **151 dos 501 circuitos** mapeados.
   * *Recomendação:* Priorizar a instalação de medidores nos circuitos avençados de maior carga para migrar o faturamento estimado para consumo real medido e evitar cobranças por superestimativa.

2. **Assimetria territorial da medição no município:** O mapeamento espacial no QGIS evidencia que a maior parte dos pontos medidos concentra-se no **lado sul e sudeste** de Carapicuíba — região marcada por loteamentos e eixos de expansão urbana mais recentes, onde a rede já foi implantada com medição dedicada — enquanto a malha urbana mais antiga e adensada nas **regiões central e norte** permanece majoritariamente dependente da cobrança por carga estimada.
   * *Recomendação:* Direcionar o plano de eficientização e implantação de medição dedicada prioritariamente para os corredores e bairros das regiões central e norte do município.

3. **Incidência de falhas na malha modernizada (84% das falhas em LED):** O parque está amplamente modernizado, com **97% de cobertura em LED (20.901 luminárias)**, mas **84% das 381 lâmpadas danificadas** concentram-se justamente nessa tecnologia — apontando para falhas pontuais de instalação, conexões ou de relé fotocélula, e não fim de vida útil do equipamento.
   * *Recomendação:* Estruturar roteiros georreferenciados de manutenção corretiva focados na inspeção e substituição de periféricos (relés fotocélula e conectores) nas 381 ocorrências críticas, evitando a troca desnecessária de luminárias inteiras.

4. **Atraso de ~3,6x sobre o prazo ideal por baixa aderência às metas:** Projetada para ser concluída em **3 a 4 meses (66 a 88 dias úteis)**, a operação estendeu-se por **1 ano e 2 meses (~308 a 323 dias úteis)**, refletindo o não atingimento da meta diária de **200 pontos/profissional** tanto em campo (**100% dos dias fora da meta**) quanto no backoffice (**94,74% dos dias fora da meta**).
   * *Recomendação:* Estabelecer gatilhos contratuais de medição e cobrança atrelados à produtividade diária mínima por equipe e dimensionar o efetivo de campo de forma proporcional ao volume total do parque.

5. **Gargalo de homologação, escalada do SLA e retrabalho na base:** A incapacidade do backoffice de acompanhar o ritmo de coleta em campo gerou acúmulo na esteira de validação, elevando o SLA médio de **12,26 dias (fevereiro)** para **176,40 dias (setembro)**. Além disso, o registro de coletas e análises residuais no final de 2024 e início de 2025 — após o pico de produção — evidencia retrabalhos na base cadastral, agravando o atraso na entrega final.
   * *Recomendação:* Implementar controles de qualidade na origem (validação obrigatória de campos no aplicativo de coleta em campo) e definir SLAs máximos entre levantamento e homologação para impedir o represamento de lotes e retrabalhos tardios.

### Relação com a Metodologia CRISP-DM
O projeto seguiu integralmente as seis etapas do **CRISP-DM**:
1. **Entendimento do Negócio:** Definição dos objetivos de auditoria energética, manutenção e SLA (Fase 2).
2. **Entendimento dos Dados:** Diagnóstico de nulos, categorias e volumetria na base bruta (Fase 3).
3. **Preparação dos Dados:** Modelagem relacional `1:1`, tipagem de datas, correção de reatores e criação da `tb_analise_final` no MySQL (Fase 1).
4. **Modelagem:** Construção das métricas DAX e tabelas auxiliares no Power BI (Fase 4).
5. **Avaliação:** Cruzamento entre indicadores quantitativos do dashboard e evidências espaciais no QGIS (Fase 5).
6. **Implantação:** Documentação técnica completa e plano de ação gerencial (Fase 6 e [`docs/03_entrega_e_achados.md`](docs/03_entrega_e_achados.md)).

---

**Gabriel F. Queiroz — Analista de Dados**

[📌LinkedIn](www.linkedin.com/in/gabriel-f-queiroz) · [💡Relatório - Notion](https://app.notion.com/p/An-lise-T-cnica-e-Geoespacial-da-Rede-de-Ilumina-o-P-blica-4257c39a0eb480888058d91612d97727?source=copy_link) · [📊Dashborad Interativo](https://app.powerbi.com/view?r=eyJrIjoiZmI1ZDc4NmMtM2ZlYS00ZjI5LWI2NWMtMGVmOGYzNjFmY2MwIiwidCI6IjA5ZjFmYWFlLTM2OGQtNDA5OS05ZDA4LWE2NjIyNmIwOGZiNyJ9) · [↑ Voltar ao início](#auditoria-e-gestão-da-rede-de-iluminação-pública--carapicuíba-sp)