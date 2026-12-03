# Medidas DAX · Cálculos Parceira

* **Desvio de Prazo:** Diferença em dias úteis entre a duração realizada do projeto e o prazo contratual de 88 dias.
```dax
Desvio de Prazo = "+" & ([Duração projeto dias uteis] - 88)
```

* **Dias de análise:** Quantidade de dias distintos em que houve atividade de conferência e validação no backoffice.
```dax
Dias de análise = DISTINCTCOUNT('tb_backoffice'[data_backoffice])
```

* **Dias de campo:** Quantidade de dias distintos em que houve registro de levantamento técnico nas ruas.
```dax
Dias de campo = DISTINCTCOUNT('bruto_tb_carapicuiba'[data_hora_levantado])
```

* **Duração projeto dias corridos:** Intervalo total em dias corridos entre o primeiro levantamento válido em campo e a última aprovação no backoffice.
```dax
Duração projeto dias corridos = 
VAR primeiroDiaCampo = 
    CALCULATE(
        MIN('tb_prod_campo'[data_levantamento]),
        'tb_prod_campo'[validacao_backoffice] = 1
    )
VAR ultimoDiaBackoffice = 
    CALCULATE(
        MAX('tb_backoffice'[data_backoffice]),
        'tb_prod_campo'[validacao_backoffice] = 1
    )
RETURN DATEDIFF(primeiroDiaCampo, ultimoDiaBackoffice,DAY)
```

* **Duração projeto dias uteis:** Intervalo total em dias úteis entre o início do levantamento em campo e a conclusão das validações.
```dax
Duração projeto dias uteis = 
VAR primeiroDiaCampo = 
    CALCULATE(
        MIN('tb_prod_campo'[data_levantamento]),
        'tb_prod_campo'[validacao_backoffice] = 1
    )
VAR ultimoDiaBackoffice = 
    CALCULATE(
        MAX('tb_backoffice'[data_backoffice]),
        'tb_prod_campo'[validacao_backoffice] = 1
    )
RETURN NETWORKDAYS(primeiroDiaCampo, ultimoDiaBackoffice)
```

* **Meta de backoffice:** Volume esperado de validações para a equipe interna, considerando a meta de 200 pontos por dia trabalhado por analista.
```dax
Meta de backoffice = 
SUMX(
    VALUES('tb_backoffice'[usuario_backoffice]), 
    [Dias de análise] * 200
)
```

* **Meta de produção:** Volume esperado de cadastros em campo, considerando a meta de 200 pontos por dia trabalhado por técnico.
```dax
Meta de produção = 
SUMX(
    VALUES('tb_prod_campo'[usuario_levantador]), 
    [Dias de campo] * 200
)
```

* **Prazo ideal (Meta):** Texto de referência com a janela contratual prevista para a entrega completa do levantamento.
```dax
Prazo ideal (Meta) = "66 a 88 dias"
```

* **Rotulo Producao Backoffice:** Rótulo dinâmico que exibe o volume de pontos validados nos meses ativos da operação de backoffice (fevereiro a maio).
```dax
Rotulo Producao Backoffice = 
VAR _Mes = MONTH(MAX('tb_backoffice'[data_backoffice]))
VAR _QtdPontos = DISTINCTCOUNT('tb_backoffice'[id_ponto])
RETURN
IF(
    _Mes IN {2, 3, 4, 5},
    _QtdPontos,
    BLANK()
)
```

* **Rotulo Producao Campo:** Rótulo dinâmico que exibe o volume de pontos coletados nos meses ativos da operação de campo (janeiro a junho).
```dax
Rotulo Producao Campo = 
VAR _Mes = MONTH(MAX('tb_prod_campo'[data_levantamento]))
VAR _QtdPontos = DISTINCTCOUNT('tb_prod_campo'[id_ponto])
RETURN
IF(
    _Mes IN {1, 2, 3, 4,5, 6},
    _QtdPontos,
    BLANK()
)
```