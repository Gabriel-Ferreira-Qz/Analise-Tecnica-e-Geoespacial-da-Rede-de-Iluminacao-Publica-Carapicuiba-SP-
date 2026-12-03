# 02 · Definições e regras de negócio

Este documento estabelece o glossário técnico, as regras de negócio e os critérios de filtragem aplicados nas consultas SQL, no painel do Power BI e nos mapas temáticos do QGIS. O contexto estratégico está descrito em [`01_entendimento_negocio.md`](01_entendimento_negocio.md).

## 1. Registros e status de validação

| Termo | Definição |
| :--- | :--- |
| **Registro coletado** | Levantamento executado em campo e armazenado na tabela de origem (`base_campo`). |
| **Ponto validado** | Registro aprovado na etapa de conferência técnica (`validacao_backoffice = 1`). |
| **Ponto excluído** | Registro invalidado ou descartado durante a conferência (`validacao_backoffice = 0`, origem `EXCLUIDO`). Não compõe a base ativa de infraestrutura. |
| **Registro válido** | Ponto aprovado e ativo na base oficial. É a população utilizada para calcular potência instalada, cobertura LED e status de manutenção. |
| **Taxa de exclusão / descarte** | Proporção de registros marcados como excluídos em relação ao total coletado em campo (`pontos excluídos ÷ total coletado`). |


## 2. Produtividade e metas operacionais

| Termo | Definição |
| :--- | :--- |
| **Técnico de campo** | Profissional responsável pela coleta dos dados cadastrais nas vias (`usuario_levantador`). |
| **Analista de backoffice** | Profissional responsável pela auditoria e aprovação dos registros (`usuario_backoffice`). |
| **Meta diária** | 200 pontos por dia trabalhado por profissional em atividade. |
| **Dia trabalhado** | Data em que o profissional registrou ao menos um apontamento (coleta em campo ou validação no backoffice). |
| **Produtividade diária** | Média de pontos produzidos por dia trabalhado (`total de pontos ÷ dias trabalhados` no período analisado). |
| **Dias com meta atingida (200+)** | Quantidade de dias trabalhados em que o profissional alcançou ou superou a marca de 200 pontos. |
| **Aderência à meta (%)** | Proporção de dias produtivos dentro da meta (`dias com 200+ ÷ total de dias trabalhados`). |

## 3. Prazos e SLA de validação

| Termo | Definição |
| :--- | :--- |
| **SLA de validação** | Diferença, em dias corridos, entre a data do levantamento em campo e a data de aprovação no backoffice (calculado exclusivamente sobre pontos validados). |
| **Prazo contratual previsto** | Meta de **88 dias úteis** para o projeto completo (44 dias para levantamento em campo e 22 dias para análise de backoffice). |
| **Desvio de prazo** | Razão entre a duração total realizada do projeto em dias úteis e o prazo originalmente previsto em contrato (`tempo realizado ÷ 88 dias úteis = 3,6x`). |

> **Regra de leitura temporal do SLA:** A análise mensal do SLA é ancorada na **data de levantamento em campo**. Como o acúmulo de registros pendentes em um mês impacta o tempo de aprovação nos períodos subsequentes, o indicador deve ser interpretado como diagnóstico de retenção operacional para explicar o atraso global do cronograma, e não como métrica isolada de tendência.

## 4. Faturamento, circuitos e infraestrutura

| Termo | Definição |
| :--- | :--- |
| **Circuito elétrico** | Unidade de alimentação da rede pública (501 circuitos mapeados), podendo agrupar múltiplos pontos de iluminação. |
| **Faturamento avençado** | Modalidade de cobrança por estimativa junto à concessionária de energia, calculada a partir da potência nominal cadastrada e das horas estimadas de funcionamento (ausência de medidor no circuito). |
| **Faturamento medido** | Modalidade de cobrança baseada no consumo real apurado por relógio medidor instalado no circuito. |
| **Potência instalada (kW)** | Soma da potência nominal (em Watts, convertida para kW) de todos os pontos válidos, segmentada entre regime avençado e medido. |
| **Cobertura LED (%)** | Participação de luminárias com tecnologia LED sobre o total de pontos válidos (`luminárias LED ÷ total de pontos válidos`). |
| **Lâmpada danificada** | Ponto válido identificado em campo com necessidade de intervenção corretiva (`status_manutencao = NECESSITA MANUTENÇÃO`). |

## 5. Filtros dos mapas (QGIS)

Os filtros de atributo aplicados no QGIS foram congelados em camadas vetoriais derivadas (`.shp`) durante a composição cartográfica e exportados em PNG. O catálogo dos 12 mapas está em [`../qgis/README.md`](../qgis/README.md), seguindo os critérios abaixo:

| Camada / Recorte | Critério lógico aplicado | Objetivo analítico |
| :--- | :--- | :--- |
| **Malha municipal (IBGE 2025)** | Filtro regional por Região Metropolitana de São Paulo (`NM_RGI` / `NM_RGINT`) com destaque para Carapicuíba | Contextualizar o município frente aos vizinhos limítrofes (Barueri, Jandira, Cotia e Osasco) e à RMSP. |
| **Base de pontos ativos** | `validacao_backoffice = 1` sobre a tabela consolidada `tb_analise_final` (SIRGAS 2000) | Garantir que apenas registros aprovados na conferência interna entrem na análise espacial. |
| **Categoria de ativos** | Separação por `tipo_item` (`IP`, `SEM IP`, `SEMAFORO`, `OUTROS`) | Mapear a cobertura viária da rede de iluminação e a distribuição dos pontos semafóricos. |
| **Regime de faturamento** | Segmentação por `medicao` (`MEDIDO` vs. `AVENCADA`), `medidor` e `ponto_alim` | Evidenciar a assimetria territorial entre o setor sul/sudeste (medido) e o centro-norte (avençado). |
| **Rede de alimentação** | Classificação por `tipo_alim` (`ET`, `MED`, `SECUNDÁRIO`, `SEM CIRCUITO`, `BI`) | Identificar a topologia predominante de alimentação elétrica por região do município. |
| **Tecnologia e manutenção** | Separação por `lampada` (LED, Vapor, Ornamental) e `status_manutencao = 'NECESSITA MANUTENÇÃO'` | Avaliar a capilaridade do parque LED e verificar se as falhas são pontuais ou concentradas. |
| **Evolução cronológica** | Comparação mensal entre `data_levantamento` (campo) e `data_backoffice` (validação) | Demonstrar espacialmente o avanço da coleta e o acúmulo de fila na validação ao longo do projeto. |