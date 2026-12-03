/* -------------------------------------------------------------------------
   1. bruto_tb_carapicuiba
   Tabela de staging que recebe a base bruta importada da concessionária,
   mantendo os campos originais em texto e gerando a chave id_unico (1:1).
   ------------------------------------------------------------------------- */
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


/* -------------------------------------------------------------------------
   2. tb_backoffice
   Armazena os dados da conferência interna (analista, data e status de
   aprovação) e atua como tabela central do modelo relacional para cálculo de SLA.
   ------------------------------------------------------------------------- */
CREATE TABLE `tb_backoffice` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `usuario_backoffice` varchar(50) NOT NULL,
  `data_backoffice` date DEFAULT NULL,
  `validacao_backoffice` tinyint(1) NOT NULL,
  PRIMARY KEY (`id_unico`)
);


/* -------------------------------------------------------------------------
   3. tb_circuito
   Concentra os atributos elétricos dos pontos, identificação de circuitos,
   medidores e classificação do regime de faturamento (avençado ou medido).
   ------------------------------------------------------------------------- */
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


/* -------------------------------------------------------------------------
   4. tb_coordenada
   Guarda as coordenadas geográficas tratadas (latitude e longitude em formato
   decimal) para plotagem e análise espacial no QGIS.
   ------------------------------------------------------------------------- */
CREATE TABLE `tb_coordenada` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `latitude_sugerida` decimal(10,8) NOT NULL,
  `longitude_sugerida` decimal(10,8) NOT NULL,
  PRIMARY KEY (`id_unico`)
);


/* -------------------------------------------------------------------------
   5. tb_pot_lampada
   Reúne as especificações técnicas das luminárias (tipo, tecnologia LED ou
   convencional, potência, reator e diagnóstico de manutenção).
   ------------------------------------------------------------------------- */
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


/* -------------------------------------------------------------------------
   6. tb_prod_campo
   Registra a execução do levantamento em campo (técnico responsável, data da
   vistoria e resultado da validação) para auditoria de produtividade e metas.
   ------------------------------------------------------------------------- */
CREATE TABLE `tb_prod_campo` (
  `id_unico` int NOT NULL,
  `id_ponto` int NOT NULL,
  `usuario_levantador` varchar(50) DEFAULT NULL,
  `data_hora_levantado` varchar(50) DEFAULT NULL,
  `circ_exclusivo` varchar(20) DEFAULT NULL,
  `validacao_backoffice` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id_unico`)
);
