# Medidas DAX · Cartões

* **Cartão Avençado:** Texto de destaque exibido no cartão executivo da proporção de carga em regime avençado.
```dax
Cartão Avençado = "78,20% Carga Avençada"
```

* **Cartão lampadas danificadas:** Rótulo dinâmico que concatena a contagem de luminárias com falha ao texto descritivo do cartão.
```dax
Cartão lampadas danificadas = [Lâmpadas danificadas] & " Lâmpadas Danificadas"
```

* **Titulo desvio:** Título dinâmico que exibe a quantidade de dias úteis de atraso em relação ao cronograma previsto.
```dax
Titulo desvio = [Desvio de Prazo] & " Dias de Desvio"
```