# 01 · Entendimento do negócio

Este documento apresenta o contexto operacional, as regras do setor elétrico e os objetivos de gestão que nortearam a análise da rede de iluminação pública do município de Carapicuíba (SP).

## 1. Contexto e problema de negócio

A gestão eficiente de um parque de iluminação pública exige visibilidade precisa sobre três frentes: **o que está instalado em campo**, **como a energia é faturada pela concessionária** e **como a operação de levantamento e manutenção está performando**.

No município de Carapicuíba, havia a necessidade de auditar a base cadastral levantada em campo para responder a quatro dores principais da operação:

1. **Risco de faturamento por estimativa:** grande parte dos pontos de iluminação pública no Brasil é cobrada por meio de **faturamento avençado** (estimativa baseada na potência nominal cadastrada e nas horas de funcionamento), em vez de **medição direta** (leitura real via relógio medidor). Cadastros desatualizados ou falta de medição expõem a gestão a pagamentos imprecisos junto à concessionária de energia.
2. **Desconhecimento da distribuição territorial:** sem o cruzamento geoespacial dos ativos, não era possível identificar quais regiões do município concentravam circuitos medidos ou avençados, o que dificultava o planejamento de expansão da medição direta.
3. **Eficácia da modernização em LED:** o parque passou por um amplo processo de substituição de lâmpadas convencionais (vapor de sódio e metálico) por luminárias LED, mas ainda ocorriam chamados corretivos que precisavam ser quantificados e localizados para orientar as equipes de manutenção.
4. **Controle de prazos e SLA da operação terceirizada:** o levantamento cadastral foi executado por uma empresa parceira sujeita a metas diárias de produtividade e a prazos de validação interna (backoffice). Era necessário auditar objetivamente o cumprimento do cronograma, o volume de retrabalho e onde ocorriam os gargalos operacionais.

## 2. Regras de negócio do setor aplicadas

Para traduzir os dados brutos em diagnósticos relevantes, o estudo incorporou as seguintes regras do domínio de iluminação pública:

* **Regime avençado × medição direta:**
  * *Ponto avençado (sem medidor):* o consumo faturado é calculado pela potência instalada declarada do ponto. Qualquer divergência cadastral impacta diretamente o custo mensal da fatura.
  * *Ponto medido (com medidor):* o consumo é apurado por medição real instalada no circuito, garantindo maior precisão e controle financeiro.
* **Relação circuito × ponto de iluminação:** um único circuito elétrico pode alimentar múltiplos pontos de iluminação. A auditoria avaliou tanto a granularidade de **ponto** (21.391 ativos) quanto a de **circuito** (501 circuitos).
* **Fluxo operacional do levantamento (campo → backoffice):**
  * Todo registro coletado em campo passa por uma etapa de conferência e validação técnica (backoffice) antes de ser considerado concluído e aprovado na base oficial;
  * Registros duplicados, reprovados ou inconsistentes geram retrabalho ou exclusão na validação, impactando a produtividade líquida e o SLA contratual.
* **Premissa de registros válidos:** os indicadores de infraestrutura ativa (carga instalada, cobertura LED e status de manutenção) consideram apenas pontos válidos e aprovados na base, desconsiderando registros marcados para exclusão durante a etapa de backoffice (detalhes técnicos em [`02_definicoes.md`](02_definicoes.md)).

## 3. Perguntas de negócio e objetivos do estudo

1. **Exposição financeira e carga instalada:** qual parcela da potência instalada (em kW) opera em regime avençado frente aos circuitos medidos, e como essa distribuição se comporta no território?
2. **Modernização e manutenção:** qual é o percentual de cobertura em LED do parque e onde se concentram as falhas e lâmpadas danificadas?
3. **Regularidade e produtividade da parceira:** a equipe de campo e backoffice mantém regularidade no cumprimento da meta diária, e qual o impacto do retrabalho na operação?
4. **Atraso na entrega e causas raiz**: qual foi o desvio do prazo realizado em relação ao cronograma previsto, e de que forma os gargalos de validação (SLA) e a queda de ritmo explicam a demora na entrega do projeto?

## 4. Metas e parâmetros operacionais

* **Meta de produtividade diária:** 200 pontos por dia trabalhado por profissional em atividade.
* **Aderência à meta:** monitoramento da média diária por profissional e da proporção de dias trabalhados acima e abaixo da meta estabelecida de 200 pontos/dia.
* **Controle de qualidade (retrabalho):** acompanhamento dos registros invalidados, duplicados ou devolvidos durante a conferência do backoffice frente ao volume total levantado.

Definições completas das fórmulas e regras de exclusão em [`02_definicoes.md`](02_definicoes.md).

## 5. Indicadores-chave de desempenho (KPIs)

| Dimensão analítica | KPI | Regra | Objetivo de gestão |
| :--- | :--- | :--- | :--- |
| Faturamento e carga | Potência instalada (kW) e % avençado × medido | Soma da potência nominal por regime de faturamento | Medir o grau de exposição à cobrança por estimativa da concessionária. |
| Faturamento e carga | Proporção de circuitos com medição direta | Circuitos medidos ÷ total de circuitos | Identificar o potencial de expansão de medição real na rede. |
| Infraestrutura e qualidade | Cobertura LED (%) | Luminárias LED ÷ total de luminárias válidas | Acompanhar o avanço da modernização tecnológica do parque. |
| Infraestrutura e qualidade | Lâmpadas danificadas por tecnologia | Contagem por tecnologia com status de manutenção | Direcionar rotas de manutenção corretiva e investigar falhas recorrentes (ex.: relé fotocélula ou instalação). |
| Operação e SLA | Fator de desvio de prazo (realizado × previsto) | Tempo realizado ÷ tempo previsto do cronograma | Avaliar o cumprimento do cronograma global da empresa parceira. |
| Operação e SLA | SLA de validação | Dias entre a data do levantamento e a data de validação (somente pontos validados) | Detectar gargalos administrativos entre a coleta em campo e a aprovação final. |
| Operação e SLA | Produtividade diária e aderência à meta | Média de pontos/dia por profissional e % de dias $\ge$ 200 pontos | Avaliar o ritmo operacional e identificar quedas de desempenho ao longo dos meses. |
| Operação e SLA | Volume e taxa de retrabalho | Registros duplicados/excluídos ou devolvidos ÷ total de registros | Monitorar a qualidade da coleta de campo e a eficiência das validações. |

## 6. Dimensões de análise

* Tempo (mês e ano do levantamento e validação)
* Profissional (técnico de campo e analista de backoffice)
* Circuito e região do município
* Regime de faturamento (avençado ou medido)
* Tipo de lâmpada, potência nominal (W) e status de manutenção

## 7. Público-alvo e decisões apoiadas

Os resultados desta análise foram estruturados para apoiar **gestores de infraestrutura urbana, engenheiro eletricista e fiscalização de contratos**, fornecendo evidências técnicas para:

1. Priorizar bairros e circuitos para implantação de medição direta;
2. Organizar roteiros preventivos e corretivos para o parque LED;
3. Embasar cobranças contratuais, revisão de metas e ajustes de fluxo junto à empresa terceirizada.