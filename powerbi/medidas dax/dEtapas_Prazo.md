# Medidas DAX · Etapas de Prazo (`dEtapas_Prazo`)

* **Dias para entrega:** Retorna a duração realizada (em dias úteis ou trabalhados) de acordo com a etapa selecionada no visual (`Projeto Completo`, `Levantamento de Campo` ou `Análise de Backoffice`).
```dax
Dias para entrega = 
SWITCH(
    SELECTEDVALUE('dEtapas_Prazo'[Etapa]),
    "Projeto Completo (Total)", [Duração projeto dias uteis],
    "Levantamento de Campo", [Dias de campo],
    "Análise de Backoffice (BPO)", [Dias de análise]
)
```

* **Prazo ideal para entrega:** Retorna o parâmetro de referência contratual em dias para comparação visual em cada etapa do cronograma (88, 44 ou 22 dias).
```dax
Prazo ideal para entrega = 
SWITCH(
    SELECTEDVALUE('dEtapas_Prazo'[Etapa]),
    "Projeto Completo (Total)", 88,
    "Levantamento de Campo", 44,
    "Análise de Backoffice (BPO)", 22
)
```