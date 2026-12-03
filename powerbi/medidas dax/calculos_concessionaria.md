# Medidas DAX · Cálculos Concessionária

* **% Carga Avençada:** Proporção da potência instalada que opera em regime avençado (estimativa) em relação à potência nominal total.
```dax
% Carga Avençada = DIVIDE([Potência nominal avençada],[Potência nominal total])
```

* **% Carga Medida:** Proporção da potência instalada que possui medição direta em relação à potência nominal de iluminação pública.
```dax
% Carga Medida = DIVIDE([Potência nominal medida],[Potência nominal de IP])
```

* **% Cobertura LED:** Percentual de luminárias com tecnologia LED sobre o total de lâmpadas válidas instaladas no parque.
```dax
% Cobertura LED = 
VAR TotalLampadasLED = 
    CALCULATE(
        COUNTROWS('tb_pot_lampada'),
        KEEPFILTERS(tb_pot_lampada[lampada] = "LED")
    )
VAR TotalLampadasGeral = 
    [Quantidade total de lâmpadas]
RETURN
    DIVIDE(TotalLampadasLED, TotalLampadasGeral, 0)
```

* **Lâmpadas com reator:** Contagem de luminárias que possuem equipamento auxiliar (reator) acoplado.
```dax
Lâmpadas com reator = 
CALCULATE(
    COUNTROWS('tb_pot_lampada'), 
    'tb_pot_lampada'[possui_reator] = 1
)
```

* **Lâmpadas danificadas:** Volume de pontos identificados em campo com necessidade de manutenção corretiva.
```dax
Lâmpadas danificadas = 
CALCULATE(
    COUNTROWS('tb_pot_lampada'), 
    'tb_pot_lampada'[status_manutencao] = "NECESSITA MANUTENÇÃO"
)
```

* **Pontos Avençados:** Quantidade de pontos distintos faturados por estimativa de carga (sem relógio medidor).
```dax
Pontos Avençados = 
CALCULATE(
    DISTINCTCOUNT('tb_circuito'[id_ponto]), 
    'tb_circuito'[medicao] = "AVENCADA"
)
```

* **Pontos Medidos:** Quantidade de pontos distintos vinculados a circuitos com medição direta de consumo.
```dax
Pontos Medidos = 
CALCULATE(
    DISTINCTCOUNT('tb_circuito'[id_ponto]), 
    'tb_circuito'[medicao] = "MEDIDO"
)
```

* **Potência nominal avençada:** Soma da potência instalada (em kW) dos pontos em regime avençado.
```dax
Potência nominal avençada = 
DIVIDE( 
    CALCULATE(
        SUMX('tb_pot_lampada', 'tb_pot_lampada'[potencia_nominal]), 
        'tb_circuito'[medicao] = "AVENCADA"
    ), 
    1000, 0
)
```

* **Potência nominal de IP:** Soma da potência instalada (em kW) classificada especificamente como iluminação pública.
```dax
Potência nominal de IP = 
DIVIDE(
    CALCULATE(
        SUM('tb_pot_lampada'[potencia_nominal]), 
        'tb_pot_lampada'[tipo_lampada] = "ILUMINAÇÃO PUBLICA"
    ),1000 , 0
)
```

* **Potência nominal medida:** Soma da potência instalada (em kW) dos pontos vinculados a circuitos com medição direta.
```dax
Potência nominal medida = 
DIVIDE( 
    CALCULATE(
        SUMX('tb_pot_lampada', 'tb_pot_lampada'[potencia_nominal]), 
        'tb_circuito'[medicao] = "MEDIDO"
    ), 
    1000, 0
)
```

* **Potência nominal total:** Carga total instalada (em kW) considerando a quantidade de lâmpadas multiplicada pela respectiva potência.
```dax
Potência nominal total = 
SUMX(
    'tb_pot_lampada',
    ('tb_pot_lampada'[quantidade] * 'tb_pot_lampada'[potencia]) / 1000
)
```

* **Quantidade de circuitos:** Contagem distinta de circuitos mapeados, desconsiderando ligações diretas secundárias.
```dax
Quantidade de circuitos = 
CALCULATE(
    DISTINCTCOUNT('tb_circuito'[numero_circuito]), 
    'tb_circuito'[numero_circuito] <> "LIG DIR SECUNDARIA"
)
```

* **Quantidade de lampadas IP's:** Total de luminárias aprovadas pelo backoffice classificadas como iluminação pública.
```dax
Quantidade de lampadas IP's = 
CALCULATE(
    COUNTROWS('tb_pot_lampada'), 
    'tb_pot_lampada'[validacao_backoffice] = 1 && 
    'tb_pot_lampada'[tipo_lampada] = "ILUMINAÇÃO PUBLICA"
)
```

* **Quantidade de Med:** Contagem distinta de medidores físicos instalados e identificados na rede.
```dax
Quantidade de Med = 
CALCULATE(
    DISTINCTCOUNT('tb_circuito'[medidor]), 
    'tb_circuito'[medidor] <> "N/A"
)
```

* **Quantidade de pontos:** Total de pontos de iluminação distintos aprovados na etapa de validação interna.
```dax
Quantidade de pontos = 
CALCULATE(
    DISTINCTCOUNT('tb_pot_lampada'[id_ponto]), 
    'tb_pot_lampada'[validacao_backoffice] = 1
)
```

* **Quantidade total de lâmpadas:** Contagem total de lâmpadas ativas validadas, excluindo pontos vazios (sem lâmpada e luminária).
```dax
Quantidade total de lâmpadas = 
CALCULATE(
    COUNTROWS('tb_pot_lampada'), 
    'tb_pot_lampada'[validacao_backoffice] = 1,
    'tb_pot_lampada'[lampada] <> "SEM LAMPADA E LUMINARIA"
)
```