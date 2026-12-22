# 📦 Desafio Técnico – Analista de Integração de Dados (Systock)

Solução em SQL (PostgreSQL) para análise de consistência entre pedidos de compra, entradas de mercadoria e vendas no contexto de implantação e integração de dados.

## ✅ Parte 1 – Consultas SQL Básicas
- **1.1** Total de consumo por produto no mês de fevereiro/2025 (agrupado por filial)
- **1.2** Produtos com requisição pendente (`qtde_pendente > 0`, agrupado por filial)
- **1.3** Produtos requisitados, mas não consumidos e não recebidos em fevereiro/2025 (com vínculo por filial e ordem de compra)

📄 Acesse: [`Scripts/queries_parte1.sql`](Scripts/queries_parte1.sql)

## 🔄 Parte 2 – Transformações de Dados
Consulta que retorna:
- Concatenação de `produto_id` e `descricao_produto`
- Data formatada como `DD/MM/YYYY`
- Apenas produtos requisitados mais de 10 vezes no período (`COUNT(DISTINCT pedido_id) > 10`)

📄 Acesse: [`Scripts/queries_parte2.sql`](Scripts/queries_parte2.sql)

## 👥 Parte 3 – Estratégia de Validação com o Cliente

### 📌 Pontos validados com o cliente
1. Conferência dos pedidos registrados (produto, quantidade, data e filial);
2. Vinculação das entradas de mercadoria às ordens de compra;
3. Cruzamento entre vendas e entradas realizadas no período;
4. Identificação de produtos requisitados, mas **não recebidos e nem vendidos**;
5. Avaliação de margem comparando **custo médio ponderado de entrada** e **preço médio de venda**.

### 🧠 Técnicas utilizadas
- `CTEs` (`WITH`) e agregações por `filial_id` + `produto_id` para evitar explosão cartesiana antes do cruzamento;
- `LEFT JOIN + IS NULL` e `FULL OUTER JOIN` para localizar divergências e alertas de margem;
- `SUM()` e `COUNT(DISTINCT ...)` com `GROUP BY` / `HAVING`;
- Filtros de data abertos (`>=` e `<`) para evitar falhas de limite de período.

📄 Acesse: [`Scripts/validacao_cliente.sql`](Scripts/validacao_cliente.sql)

## ⚙️ ETL, Validação e Linux (Implantação)
- Reprocessamento idempotente por `filial_id` e chave documental para evitar duplicidade em cargas.
- Conferência de *encoding* (`UTF-8`), separadores e *logs* via `psql` em rotinas agendadas no Linux.
- Ressalva de modelagem: o DDL original mantém tipos legados (`float8` em chaves/itens) do case; em produção, recomenda-se revisar para inteiros e `numeric`.

## 👨‍💻 Autor
Lucas dos Santos Chaves  
📍 Manaus, AM – Brasil  
🎓 Graduando em Engenharia de Software – FUCAPI
