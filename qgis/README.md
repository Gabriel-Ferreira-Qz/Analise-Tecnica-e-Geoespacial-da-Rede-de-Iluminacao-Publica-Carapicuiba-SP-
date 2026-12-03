# QGIS · Análise Geoespacial e Cartografia Temática

Este diretório documenta a etapa de geoprocessamento do parque de iluminação pública de Carapicuíba (SP), desenvolvida no **QGIS** a partir da base consolidada no MySQL (`tb_analise_final`) cruzada com as malhas territoriais oficiais do **IBGE (2025)**.

> **Nota sobre arquivos do repositório:** Por boas práticas de versionamento e segurança da infraestrutura urbana, projetos do QGIS (`.qgz`/`.qgs`) e camadas vetoriais (`.shp`, `.gpkg`, `.geojson`) não são publicados neste repositório. Estão versionados apenas os mapas finais exportados em alta resolução (`.png`).

---

## 1. Fontes de Dados e Configuração Cartográfica

- **Base cadastral de ativos:** Tabela `tb_analise_final` (MySQL), contendo as coordenadas geográficas tratadas (`latitude_sugerida` e `longitude_sugerida`) e os atributos técnicos e operacionais dos pontos validados (`validacao_backoffice = 1`).
- **Malhas territoriais oficiais:** Malha Municipal e Unidades da Federação obtidas no portal do **IBGE (2025)**, recortadas para destacar Carapicuíba, os municípios limítrofes (Barueri, Jandira, Cotia e Osasco), a Região Metropolitana de São Paulo (RMSP) e o Estado de São Paulo.
- **Sistema de Referência de Coordenadas (SRC):** **SIRGAS 2000** (EPSG:4674).
- **Composição de Layout:** Mapas articulados em três quadros (área municipal principal com grade de coordenadas, seta norte e escala gráfica; mapa de contexto da RMSP; e mapa de localização estadual), com travamento de camadas e estilos no compositor de impressão.

---

## 2. Metodologia de Recorte e Tratamento Espacial

Para garantir fidelidade visual e congelar os recortes analíticos de cada mapa, os filtros de atributo foram aplicados sobre a camada de pontos validados e exportados como camadas vetoriais derivadas (`.shp`) antes da estilização final:

1. **Recorte territorial (IBGE 2025):** Filtragem da malha estadual para isolar os municípios integrantes da Região Metropolitana de São Paulo (`NM_RGI` / `NM_RGINT`) e destacar o polígono de Carapicuíba.
2. **Saneamento cadastral:** Consideração exclusiva dos registros aprovados na conferência interna (`validacao_backoffice = 1`).
3. **Segmentação temática:** Separação das camadas por categoria de ativo, regime de faturamento, tipo de alimentação elétrica, estado de manutenção e marcos mensais de execução (`data_levantamento` vs. `data_backoffice`).
4. **Critérios de publicação:** Escala mantida no nível municipal, ocultação de rótulos de logradouros e ausência de arquivos vetoriais brutos no repositório público.

---

## 3. Catálogo de Mapas Produzidos

Os **12 mapas** gerados no QGIS dividem-se em dois eixos analíticos: **diagnóstico técnico/financeiro da rede** (4 mapas) e **evolução espaço-temporal da operação** (8 mapas).

### Eixo A · Infraestrutura, Tecnologia e Faturamento (4 mapas)

| Arquivo no repositório | Tema e camadas representadas | Principal leitura espacial |
| :--- | :--- | :--- |
| [`mapas/01_categoria_pontos.png`](mapas/01_categoria_pontos.png) | **Categoria de Pontos Cadastrados:** Pontos IP, Sem IP, Semáforo e Outros | Cobertura completa da malha viária urbana de Carapicuíba, com pontos semafóricos concentrados nos principais corredores viários. |
| [`mapas/02_faturamento_medido_avencado.png`](mapas/02_faturamento_medido_avencado.png) | **Regime de Faturamento e Medidores:** Pontos Medidos, Pontos Avençados, Medidores e Alimentadores Avençados | Forte assimetria territorial: os circuitos com medição direta (verde) concentram-se no setor sul/sudeste, enquanto a região centro-norte permanece majoritariamente no regime avençado (laranja). |
| [`mapas/03_rede_alimentacao.png`](mapas/03_rede_alimentacao.png) | **Tipo de Alimentação Elétrica:** ET, MED, Secundário, Sem Circuito e BI | Evidencia o predomínio de alimentação via Estação Transformadora (ET) no setor norte e redes dedicadas (MED) no sul. |
| [`mapas/04_tecnologia_manutencao.png`](mapas/04_tecnologia_manutencao.png) | **Tecnologia e Manutenção:** LED, Lâmpadas de Vapor, Ornamental, IP Sem Lâmpada e Lâmpadas Danificadas | Confirma a capilaridade da modernização em LED em todo o município e mostra que as ocorrências de manutenção ocorrem de forma pulverizada ao longo dos eixos viários. |

### Eixo B · Evolução Temporal: Levantamento de Campo vs. Validação Backoffice (8 mapas)

Série cartográfica que compara, ao longo do cronograma (2024–2025), os **Pontos Levantados em Campo** (laranja) frente aos **Pontos Analisados pelo Backoffice** (verde), ilustrando espacialmente o ritmo de coleta e o acúmulo de fila na validação:

| Etapa | Arquivo no repositório | Estágio representado no mapa |
| :---: | :--- | :--- |
| **1** | [`mapas/05_evolucao_etapa_01.png`](mapas/05_evolucao_etapa_01.png) | **Início do levantamento em campo:** frentes de coleta atuando nos setores norte, nordeste e extremidade sul, ainda sem lotes validados pelo backoffice. |
| **2** | [`mapas/06_evolucao_etapa_02.png`](mapas/06_evolucao_etapa_02.png) | **Expansão da coleta e primeiras validações:** adensamento do levantamento em quase todo o território, com início pontual da validação interna no extremo norte. |
| **3** | [`mapas/07_evolucao_etapa_03.png`](mapas/07_evolucao_etapa_03.png) | **Avanço do backoffice no setor nordeste:** consolidação da validação no quadrante nordeste e em trechos do sudoeste, enquanto a faixa central permanece pendente de análise. |
| **4** | [`mapas/08_evolucao_etapa_04.png`](mapas/08_evolucao_etapa_04.png) | **Cobertura do setor norte e oeste:** validação concluída na metade norte e na borda oeste, restando o miolo central e o sudeste em fila de backoffice. |
| **5** | [`mapas/09_evolucao_etapa_05.png`](mapas/09_evolucao_etapa_05.png) | **Fechamento da malha central:** quase todo o município validado, restando apenas pequenos trechos residuais no sul. |
| **6** | [`mapas/10_evolucao_etapa_06.png`](mapas/10_evolucao_etapa_06.png) | **Revisão complementar no sudoeste:** ajuste fino nos últimos corredores pendentes da porção sudoeste e borda sudeste. |
| **7** | [`mapas/11_evolucao_etapa_07.png`](mapas/11_evolucao_etapa_07.png) | **Consolidação final de lotes:** restam apenas pontos isolados nas bordas aguardando fechamento administrativo. |
| **8** | [`mapas/12_evolucao_concluida.png`](mapas/12_evolucao_concluida.png) | **100% da base validada:** encerramento completo da conferência territorial em todo o perímetro urbano de Carapicuíba. |
