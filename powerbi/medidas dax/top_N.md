# Medidas DAX · Ranking Top N (`top_N`)

* **Circuitos validados Top N:** Exibe a quantidade de pontos apenas para os circuitos posicionados dentro do corte selecionado no parâmetro `Top N`.
```dax
Circuitos validados Top N = IF([Rank Circuito] <= [Top N Selecionado], [Quantidade de pontos])
```

* **Rank Circuito:** Classifica os circuitos em ordem decrescente pelo volume de pontos instalados, ignorando ligações diretas secundárias e registros `N/A`.
```dax
Rank Circuito = 
RANKX(
    FILTER(
        ALL('tb_circuito'[numero_circuito]),
        NOT 'tb_circuito'[numero_circuito] IN { "LIG DIR SECUNDARIA", "N/A" }
    ),
        [Quantidade de pontos],
    ,
    DESC
)
```

* **Título Top Circuito:** Título dinâmico que atualiza o texto do gráfico conforme o valor escolhido no segmentador `Top N`.
```dax
Título Top Circuito = "Top " & [Top N Selecionado] & " Circuitos por Quantidade de Pontos"
```

* **Top N Selecionado:** Captura o valor numérico escolhido pelo usuário no parâmetro de ranking (com padrão definido em `10`).
```dax
Top N Selecionado = SELECTEDVALUE('Top N'[Top], 10)
```