# Power BI

Este diretório documenta o modelo, as medidas e as páginas do painel de auditoria da rede de iluminação pública de Carapicuíba (SP).

O relatório foi feito no Power BI Desktop e não é publicado no repositório, porque contém dados importados.

## Conexão com os dados
 
Os dados foram importados do MySQL local, banco `ativos_carapicuiba`, por ODBC, no modo Importar. Foram carregadas cinco tabelas: `tb_backoffice`, `tb_prod_campo`, `tb_circuito`, `tb_pot_lampada` e a tabela bruta `bruto_tb_carapicuiba`.
 
As tabelas foram importadas depois da carga e da limpeza no MySQL, feitas pelos scripts da pasta [`sql/`](../sql/). Os números do painel batem com os publicados no README principal por causa dessa ordem.

## 0. Modelo de dados no Power BI

### Tabelas de dados

| Tabela | Função |
| :--- | :--- |
| `tb_backoffice` | Tabela central: validação no backoffice e SLA |
| `tb_prod_campo` | Produção de campo |
| `tb_circuito` | Circuitos e regime de faturamento |
| `tb_pot_lampada` | Lâmpadas, potência e reator |
| `bruto_tb_carapicuiba` | Tabela bruta, ligada às segmentadas |

### Tabelas auxiliares (sem relação com o modelo)

| Tabela | Função |
| :--- | :--- |
| `Calculos Concessionaria` | Medidas de carga instalada e modernização |
| `Calculos Parceira` | Medidas de prazo, produtividade e SLA |
| `Cartoes` | Textos e indicadores dos cartões |
| `dEtapas_Prazo` | Ordenação das etapas do cronograma |
| `dEquipes` | Ordenação das frentes de trabalho |
| `TooTips` | Títulos das dicas de ferramenta |
| `Top N` | Parâmetro numérico para ranking de circuitos |

### Modelagem Dimensional

As tabelas se ligam pela chave `id_unico`, com a tabela `tb_backoffice` no centro:

![Relacionamentos do modelo](modelagem-dimensional.png)

Vista completa, com as tabelas de medidas e as tabelas auxiliares, desconectadas do modelo:

![Modelo completo com tabelas de medidas e auxiliares](tabela_aux.png)

## 1. Arquitetura do modelo (`1:1`)

Em vez de um *Star Schema* tradicional, o modelo foi estruturado de forma relacional (`1:1`), conectando as tabelas operacionais e técnicas por meio da chave primária única (`id_unico`) para garantir integridade referencial sem ambiguidade de filtros:

* **Tabela central (`tb_backoffice`):** atua como núcleo de ligação entre a validação interna e as demais frentes:
  * `tb_prod_campo`: datas de levantamento, técnico responsável e status de validação (`validacao_backoffice`).
  * `tb_circuito`: identificação dos 501 circuitos, tipo de alimentação e regime de faturamento (avençado ou medido).
  * `tb_pot_lampada`: tipo de tecnologia (LED, vapor de sódio e metálico), potência nominal e presença e potência de reator.
  * `bruto_tb_carapicuiba`: tabela de referência cadastral e auditoria de registros completos, contendo endereços, etapas e coordenadas.
* **Modelo temporal enxuto (sem `dCalendario`):** para manter o arquivo leve e focado na análise operacional, não foi utilizada uma tabela calendário dedicada. Os indicadores de duração, SLA e produtividade diária são calculados em DAX diretamente sobre `data_levantamento` e `data_backoffice`.

## 2. Ajustes no Power Query

A limpeza pesada, a padronização de textos e o tratamento de nulos foram feitos antes, no MySQL (ver [`sql/03_limpeza.sql`](../sql/03_limpeza.sql)). O Power Query fez apenas ajustes de preparação analítica:

- **Tipagem:** datas, inteiros (`id_unico`, `id_ponto`) e decimais (potências em W e kW).
- **Colunas auxiliares de segmentação:** cópias de atributos categóricos, como `lampada - Copiar` e `tipo_alim - Copiar`, para permitir cruzamentos independentes em visuais específicos, sem conflito de contexto de filtro.
- **Colunas calculadas:**
  - `potencia_nominal`: potência da lâmpada somada à do reator, quando houver.
  - `SLA`: diferença em dias entre o levantamento e a validação.

## 3. Tabelas de medidas (DAX)

As medidas ficam em tabelas dedicadas, sem relacionamento com o modelo, para facilitar a manutenção:

| Tabela de medidas | Foco analítico | Exemplos de métricas |
| :--- | :--- | :--- |
| [`Calculos Concessionaria`](/powerbi/medidas%20dax/calculos_concessionaria.md) | Infraestrutura, carga instalada e modernização | `% Carga Avençada`, `% Carga Medida`, `% Cobertura LED`, `Lâmpadas com reator`, potência instalada total (kW) e contagem de circuitos medidos |
| [`Calculos Parceira`](/powerbi/medidas%20dax/calculos_parceira.md) | Desempenho operacional, cronograma e SLA | `Desvio de Prazo`, `Duração projeto dias corridos`, `Dias de campo`, `Dias de análise`, produtividade diária e aderência à meta de 200 pontos por dia |
| [`Cartoes`](/powerbi/medidas%20dax/cartoes.md) | Textos e indicadores dinâmicos para os cartões | `Cartão Avençado`, `Cartão lâmpadas danificadas` e `Título desvio` |

As fórmulas completas estão na pasta [`medidas dax/`](/powerbi/medidas%20dax/).

## 4. Tabelas auxiliares

Tabelas desconectadas, usadas para ordenação, segmentação de página e textos explicativos:

- **[`dEtapas_Prazo`](/powerbi/medidas%20dax/dEtapas_Prazo.md)** (`Etapa`, `Ordem`): ordena cronologicamente as etapas do cronograma (previsto × realizado) nos gráficos de desvio de prazo.
- **[`dEquipes`](/powerbi/medidas%20dax/dEquipes.md)** (`Equipe`, `Ordem`): padroniza e ordena as frentes de trabalho, Campo e Backoffice, nos filtros e comparativos de produtividade.
- **[`Top N`](/powerbi/medidas%20dax/top_N.md)** (`Top`): parâmetro numérico dinâmico para filtrar o ranking dos circuitos com maior concentração de pontos.
- **[`TooTips`](/powerbi/medidas%20dax/tooTips.md)** (`Titulo`): tabela oculta na visão de relatório, que guarda as medidas de título e descrição exibidas nas dicas de ferramenta.

## 5. Páginas do painel

1. **Visão Geral:** resumo executivo da potência instalada (1.998 kW), divisão entre faturamento avençado e medido e indicadores principais do parque.

   ![Visão Geral](1-visao-geral.PNG)

2. **Concessionária e circuitos:** detalhamento da exposição financeira por regime de faturamento e distribuição dos 501 circuitos.

   ![Circuitos](2-circuito.PNG)

3. **Tecnologia e manutenção:** avanço da modernização em LED (97%) e diagnóstico das 381 lâmpadas danificadas por tipo de tecnologia.

   ![Tecnologia](3-tecnologia.PNG)

4. **Desempenho da parceira:** auditoria do cronograma (desvio de 3,6x), regularidade diária frente à meta de 200 pontos por dia e comportamento do SLA de validação no backoffice.

   ![Parceira](4-parceira.PNG)
