# 03 · Entrega e achados estratégicos

Este documento consolida os principais diagnósticos obtidos a partir da auditoria da rede de iluminação pública de Carapicuíba (SP), as recomendações práticas para a gestão e o mapeamento completo do projeto segundo a metodologia CRISP-DM.

## 1. Principais achados

### Infraestrutura e faturamento energético

* **Volumetria da rede:** foram consolidados **21.391 pontos de iluminação** válidos distribuídos em **501 circuitos**, somando **1.998 kW** de potência instalada.
* **Exposição financeira na carga instalada:** dos 1.998 kW totais, **1.517,5 kW (75,91%)** operam em regime avençado (cobrança por carga estimada junto à concessionária), enquanto apenas **481,3 kW (24,09%)** contam com medição direta, abrangendo somente **151 dos 501 circuitos** mapeados.
* **Assimetria territorial da medição:** o cruzamento espacial evidencia que os circuitos com medição direta concentram-se nos vetores **sul e sudeste** de Carapicuíba (áreas de loteamentos e expansão urbana mais recentes), enquanto a malha mais antiga e adensada nas regiões **central e norte** permanece majoritariamente dependente do faturamento por estimativa.

### Modernização e manutenção do parque

* **Alto índice de modernização:** o parque apresenta **97% de cobertura em LED** (20.901 luminárias), restando uma parcela residual de tecnologias convencionais (vapor de sódio e metálico).
* **Incidência de falhas na malha modernizada:** das **381 lâmpadas danificadas** identificadas em campo (`NECESSITA MANUTENÇÃO`), **84%** pertencem à tecnologia LED. Esse padrão aponta para falhas pontuais de instalação, conexões ou relé fotocélula, e não para obsolescência tecnológica.

### Desempenho operacional e cumprimento de prazos

* **Desvio no cronograma de entrega:** a execução total do levantamento levou **3,6x mais tempo** que o previsto originalmente, impulsionada pela queda de ritmo produtivo e de aderência à meta diária (200 pontos/dia) após os meses iniciais da operação.
* **Gargalos de validação (SLA) como causa raiz:** a análise do fluxo entre coleta e aprovação revelou retenção elevada de registros na fila do backoffice. Esse acúmulo administrativo explica a lentidão na consolidação dos lotes e o alongamento do prazo final de entrega.
* **Perdas de qualidade na coleta:** o volume de registros descartados na etapa de conferência (`validacao_backoffice = 0`) evidenciou falhas na coleta inicial e reforçou a necessidade de rastrear detalhadamente os motivos de recusa (duplicidade versus erro cadastral).

## 2. Recomendações e impacto no negócio

Com a consolidação da base auditada, do painel executivo no Power BI e dos mapas temáticos no QGIS, a gestão passa a operar com suporte de evidências técnicas para três frentes de ação:

1. **Priorização de circuitos para medição direta:** direcionar a instalação de medidores para os circuitos avençados de maior carga instalada nas regiões central e norte, alinhando o faturamento junto à concessionária ao consumo real.
2. **Roteiro direcionado de manutenção corretiva:** atuar nas 381 luminárias danificadas com foco na inspeção de componentes periféricos (relés fotocélula e conexões) da malha LED, evitando substituições desnecessárias de luminárias inteiras.
3. **Condicionamento contratual ou substituição da parceira:** vincular a continuidade da empresa terceirizada ao cumprimento de travas rígidas de SLA de validação, aderência à meta diária e qualidade na coleta, ou avaliar sua substituição por uma operação com maior capacidade de entrega diante do histórico de atrasos (3,6x) e perdas no backoffice.

## 3. Mapeamento CRISP-DM

| Etapa CRISP-DM | Aplicação no projeto | Entregável no repositório |
| :--- | :--- | :--- |
| **1 · Entendimento do negócio** | Mapeamento das regras de faturamento (avençado × medido), metas diárias e objetivos da auditoria. | [`01_entendimento_negocio.md`](01_entendimento_negocio.md) |
| **2 · Entendimento dos dados** | Levantamento da estrutura das tabelas de campo, circuitos, potências e regras de validação. | [`02_definicoes.md`](02_definicoes.md) e [Fase 1 do README](../README.md#fase-1) |
| **3 · Preparação dos dados** | Limpeza, padronização de tipos, filtro de registros válidos e cruzamento relacional no MySQL. | [`01_criacao_tabelas.sql`](../sql/01_criacao_tabelas.sql), [`02_inserir_dados.sql`](../sql/02_inserir_dados.sql) e [`03_limpeza.sql`](../sql/03_limpeza.sql) |
| **4 · Modelagem analítica** | Construção das queries de auditoria, medidas DAX e camadas espaciais para análise territorial. | [`04_exploracao.sql`](../sql/04_exploracao.sql) e [`medidas dax/`](../powerbi/medidas%20dax/) |
| **5 · Avaliação** | Confronto dos indicadores com as metas contratuais e validação dos achados técnicos da rede. | [`03_entrega_e_achados.md`](03_entrega_e_achados.md) |
| **6 · Implantação** | Disponibilização do dashboard interativo no Power BI, mapas PNG do QGIS e estudo de caso no Notion. | [`README.md`](../README.md) e [`assets/screenshots/`](../assets/screenshots/) |
