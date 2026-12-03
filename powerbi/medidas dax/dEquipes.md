# Medidas DAX · Equipes (`dEquipes`)

* **Dias Equipe Fora da Meta (Backoffice):** Contagem de dias em que a produção total do backoffice ficou abaixo da meta combinada dos analistas ativos (200 pontos/analista).
```dax
Dias Equipe Fora da Meta (Backoffice) = 
COUNTROWS(
    FILTER(
        SUMMARIZE(
            'tb_backoffice',
            'tb_backoffice'[data_backoffice],
            "Prod_Dia", COUNTROWS('tb_backoffice'),
            "Meta_Dia", DISTINCTCOUNT('tb_backoffice'[usuario_backoffice]) * 200
        ),
        [Prod_Dia] < [Meta_Dia]
    )
)
```

* **Dias Equipe Fora da Meta (Campo):** Contagem de dias em que a coleta total em campo ficou abaixo da meta combinada dos técnicos ativos (200 pontos/técnico).
```dax
Dias Equipe Fora da Meta (Campo) = 
COUNTROWS(
    FILTER(
        SUMMARIZE(
            'bruto_tb_carapicuiba',
            'bruto_tb_carapicuiba'[data_hora_levantado],
            "Prod_Dia", COUNTROWS('bruto_tb_carapicuiba'),
            "Meta_Dia", DISTINCTCOUNT('bruto_tb_carapicuiba'[usuario_levantador]) * 200
        ),
        [Prod_Dia] < [Meta_Dia]
    )
)
```

* **Dias Equipe na Meta (Backoffice):** Contagem de dias em que o time de backoffice atingiu ou superou a meta diária esperada.
```dax
Dias Equipe na Meta (Backoffice) = 
COUNTROWS(
    FILTER(
        SUMMARIZE(
            'tb_backoffice',
            'tb_backoffice'[data_backoffice],
            "Prod_Dia", COUNTROWS('tb_backoffice'),
            "Meta_Dia", DISTINCTCOUNT('tb_backoffice'[usuario_backoffice]) * 200
        ),
        [Prod_Dia] >= [Meta_Dia]
    )
)
```

* **Dias Equipe na Meta (Campo):** Contagem de dias em que a equipe de campo atingiu ou superou a meta diária esperada.
```dax
Dias Equipe na Meta (Campo) = 
COUNTROWS(
    FILTER(
        SUMMARIZE(
            'bruto_tb_carapicuiba',
            'bruto_tb_carapicuiba'[data_hora_levantado],
            "Prod_Dia", COUNTROWS('bruto_tb_carapicuiba'),
            "Meta_Dia", DISTINCTCOUNT('bruto_tb_carapicuiba'[usuario_levantador]) * 200
        ),
        [Prod_Dia] >= [Meta_Dia]
    )
)
```

* **Dias Fora da Meta:** Medida seletora que retorna os dias abaixo da meta conforme a frente selecionada no filtro (`Equipe Backoffice` ou `Equipe de Campo`).
```dax
Dias Fora da Meta = 
SWITCH(
    SELECTEDVALUE('dEquipes'[Equipe]),
    "Equipe Backoffice", [Dias Equipe Fora da Meta (Backoffice)],
    "Equipe de Campo", [Dias Equipe Fora da Meta (Campo)]
)
```

* **Dias na Meta:** Medida seletora que retorna os dias dentro da meta conforme a frente selecionada no filtro (`Equipe Backoffice` ou `Equipe de Campo`).
```dax
Dias na Meta = 
SWITCH(
    SELECTEDVALUE('dEquipes'[Equipe]),
    "Equipe Backoffice", [Dias Equipe na Meta (Backoffice)],
    "Equipe de Campo", [Dias Equipe na Meta (Campo)]
)
```