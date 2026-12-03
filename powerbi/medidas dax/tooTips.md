# Medidas DAX · Tooltips (`tooTips`)

* **Titulo:** Gera dinamicamente o cabeçalho da dica de ferramenta exibindo a categoria de item filtrada no visual.
```dax
Titulo = 
"Categoria: " & SELECTEDVALUE('tb_pot_lampada'[tipo_item], "Todas")
```