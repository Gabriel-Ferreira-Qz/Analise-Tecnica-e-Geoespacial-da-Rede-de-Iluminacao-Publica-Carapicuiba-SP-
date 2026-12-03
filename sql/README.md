# SQL · Arquitetura relacional, limpeza e análise (MySQL)

Este diretório reúne os scripts que estruturam, limpam, segmentam e auditam a base da rede de iluminação pública de Carapicuíba (SP). Todo o tratamento estrutural foi feito no MySQL, antes da conexão com o Power BI e com o QGIS.

A base bruta foi extraída do sistema em CSV e carregada no banco `dados_brutos_ativos` por `LOAD DATA`. Os scripts leem essa tabela e gravam o resultado no banco `ativos_carapicuiba`.

## 1. Modelagem relacional da base

A base bruta vem como uma única tabela larga, com uma linha por ponto de iluminação e todos os atributos juntos: cadastro, levantamento, conferência do backoffice, lâmpada, circuito e coordenadas. Antes de criar qualquer tabela, o modelo relacional foi desenhado no MySQL Workbench para separar esses atributos por domínio.

- **Chave comum.** Cada ponto recebe um `id_unico`, e todas as tabelas segmentadas usam esse mesmo identificador. Cada ponto aparece uma vez em cada tabela, então a relação entre elas é de 1 para 1 pelo `id_unico`.
- **Tabela central.** `tb_backoffice` é a tabela central do modelo. Ela guarda a conferência interna (analista, data e validação) e é a referência para calcular o SLA, que é o tempo entre o levantamento e a validação.
- **Tabelas de domínio.** Em torno da central ficam `tb_prod_campo` (levantamento em campo), `tb_circuito` (faturamento, medidor e circuito), `tb_pot_lampada` (lâmpada, potência e reator) e `tb_coordenada` (localização).
- **Tabela de análise.** `tb_analise_final` reúne essas tabelas em uma estrutura plana, por `id_unico`. É a base usada no QGIS, porque o mapa precisa de uma linha por ponto com coordenadas e atributos juntos.

![Modelagem relacional no MySQL](img_modelagem_carap.png)

## 2. Estrutura dos scripts

| Arquivo | Etapa | Descrição |
| :--- | :--- | :--- |
| [`01_criacao_tabelas.sql`](01_criacao_tabelas.sql) | 2 · Criação das tabelas | Cria a tabela de staging e as tabelas segmentadas, com tipos de dados e chave primária `id_unico`, e monta a `tb_analise_final`. |
| [`02_inserir_dados.sql`](02_inserir_dados.sql) | 3 · Carga | Preenche as tabelas segmentadas a partir de `bruto_tb_carapicuiba`, com a conversão das flags. |
| [`03_limpeza.sql`](03_limpeza.sql) | 4 · Limpeza e regras de negócio | Corrige reatores, cria o status de manutenção, converte datas e corrige datas invertidas. |
| [`04_exploracao.sql`](04_exploracao.sql) | 5 · Exploração e análise | Consultas por tabela: produção, metas, circuitos e lâmpadas. |

## 3. Fluxo executado no MySQL

### Etapa 1 · Modelagem relacional

Desenho do modelo descrito na seção 1: uma tabela central (`tb_backoffice`), tabelas por domínio e a chave `id_unico` em comum.

### Etapa 2 · Criação das tabelas (`01_criacao_tabelas.sql`)

A tabela `bruto_tb_carapicuiba` recebeu a base como veio, com todas as colunas em texto e uma chave `id_unico` gerada automaticamente. As tabelas segmentadas foram criadas a partir do modelo:

- **`tb_backoffice`**: analista e data da conferência interna, e a flag `validacao_backoffice`.
- **`tb_prod_campo`**: técnico de campo e data do levantamento.
- **`tb_circuito`**: regime de faturamento (`medicao`), medidor, tipo de alimentação, circuito e ponto alimentador.
- **`tb_pot_lampada`**: tipo de item, tipo e modelo da lâmpada, quantidade, potência, reator e situação.
- **`tb_coordenada`**: latitude e longitude sugeridas, com `DECIMAL(10,8)`.

Por último, a `tb_analise_final` foi criada com `CREATE TABLE ... AS SELECT`, que junta as coordenadas com as demais tabelas por `LEFT JOIN ... USING (id_unico)`.

### Etapa 3 · Carga (`02_inserir_dados.sql`)

Cada tabela segmentada foi preenchida com um `INSERT ... SELECT` a partir de `dados_brutos_ativos.bruto_tb_carapicuiba`. As regras de conversão são:

- **Flag de validação:** o texto `VALIDADO BACKOFFICE` vira `1` e `EXCLUIDO` vira `0`, em `tb_backoffice`, `tb_circuito`, `tb_prod_campo` e `tb_pot_lampada`.
- **Alimentador:** `SIM` vira `1` e `NÃO` vira `0` em `ponto_alim`.
- **Lâmpadas:** tipo e tipo de lâmpada passam para caixa alta. `SEM LAMPADA` é padronizado como `SEM LAMPADA E LUMINARIA`, e `N/A` em quantidade, potência e reator vira `0`.
- **Reator:** `400`, `250`, `100` e `SIM` em `possui_reator` viram `1`, e `N/A` e `NAO` viram `0`.

### Etapa 4 · Limpeza e regras de negócio (`03_limpeza.sql`)

O script roda com `SET SQL_SAFE_UPDATES = 0`, porque os ajustes são feitos por regra de negócio, sem chave primária no `WHERE`. As correções seguem esta ordem:

1. **Reatores.** Em luminárias de vapor de sódio com reator marcado e potência zerada, a potência do reator recebe o valor da lâmpada (400 W, 250 W ou 100 W). Em luminárias LED com reator zerado, a marcação de reator é removida. Nos demais equipamentos, como semáforos, a marcação também é zerada quando não há potência de reator.
2. **Status de manutenção.** A coluna `status_manutencao` foi criada a partir da situação em campo. `ACESA 24H`, `DANIFICADA`, `SEM LAMPADA` e `OSCILANDO` viram `NECESSITA MANUTENÇÃO`, e `NORMAL` vira `REGULAR`.
3. **Datas.** As datas chegaram como texto, com hora junto. A hora foi removida, os anos `2024` e `2025` foram abreviados e a conversão foi feita com `STR_TO_DATE(..., '%e/%c/%y')`. Os registros que ficaram nulos foram recuperados diretamente da base bruta, pelo `id_unico`.
4. **Datas invertidas.** Em alguns registros, a data do backoffice é anterior à data do levantamento, o que gera SLA negativo. Nesses casos, as duas datas foram trocadas entre `tb_backoffice` e `tb_prod_campo`.
5. **Padronização.** A coluna `circ_exclusivo` passou de `SIM`/`NÃO` para `1`/`0`, e ficou só em `tb_circuito`. Pontos marcados como alimentadores, mas com circuito de simples passagem (`SEGUE`), foram zerados. Um cadastro duplicado de técnico de campo foi unificado em um só nome.

### Etapa 5 · Exploração e análise (`04_exploracao.sql`)

As consultas de exploração foram organizadas por tabela e serviram para conferir a base antes da análise:

- **`tb_backoffice`:** registros sem data de backoffice, produção individual e mensal, produção diária com a meta de 200 em 2024 e dias em que cada analista bateu a meta.
- **`tb_circuito`:** circuitos exclusivos, pontos medidos e avençados, alimentadores por modalidade e os 10 circuitos com mais pontos, sem a ligação direta secundária.
- **`tb_pot_lampada`:** potência total do município em MW, potência por tipo de lâmpada, situação e status de manutenção, e reatores por tipo.
- **`tb_prod_campo`:** registros sem data de levantamento, produção individual e mensal, produção diária com a meta de 200 em 2024, dias em que cada técnico bateu a meta e produção mensal total.
