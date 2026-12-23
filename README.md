# 📦 Desafio Técnico – Analista de Integração de Dados (Systock)

Solução em SQL (PostgreSQL) para importação, transformação e validação de consistência entre pedidos de compra, entradas de mercadoria, vendas, produtos e fornecedores.

## 📥 Parte 1 – Documentação do Processo de Importação (`base_teste_systock.xlsx`)
- **Ferramenta utilizada:** DBeaver conectado ao banco PostgreSQL local.
- **Correções prévias no DDL (`Scripts/create_tables.sql`):**
  - Inclusão da coluna `ordem_compra` em `entradas_mercadoria` (exigida pela `PRIMARY KEY`).
  - Correção de nomes de colunas (`descricao`, `idfornecedor`), vírgula ausente, `filial_id NOT NULL` e chaves em `produtos_filial` e `fornecedor`.
- **Tratamentos aplicados na importação:**
  - Padronização de datas para `YYYY-MM-DD` e separador decimal com ponto (`.`) para campos numéricos (`numeric`/`float8`).
  - Remoção de espaços extras em códigos (`produto_id`) e tratamento de valores nulos em chaves obrigatórias.
  - Validação de integridade após a carga via consultas de conferência e geração do backup do banco.

## ✅ Parte 2 – Consultas SQL Básicas
- **1.1** Total de consumo por produto em fevereiro/2025 (quantidade e valor em R$, agrupado por filial)
- **1.2** Produtos com requisição pendente (`qtde_pendente > 0`, agrupado por filial)
- **1.3** Produtos requisitados, mas não consumidos e não recebidos em fevereiro/2025

📄 Acesse: [`Scripts/queries_parte1.sql`](Scripts/queries_parte1.sql)

## 🔄 Parte 3 – Transformações de Dados e Trigger
- Concatenação de `produto_id` e `descricao_produto` (`produto_id - descricao_produto`)
- Formatação de data para `DD/MM/YYYY`
- Filtro de produtos requisitados mais de 10 vezes no período (`COUNT(DISTINCT pedido_id) > 10`)
- `TRIGGER` (`trg_gera_idfornecedor`) para geração automática de `idfornecedor` numérico em `produtos_filial` vinculado à tabela `fornecedor`

📄 Acesse: [`Scripts/queries_parte2.sql`](Scripts/queries_parte2.sql)

## 👥 Parte 4 – Estratégia de Validação com o Cliente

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

## 💾 Backup do Banco
O arquivo de backup do banco PostgreSQL analisado está disponível na pasta do repositório para restauração via `pg_restore` / DBeaver.

## 👨‍💻 Autor
Lucas dos Santos Chaves  
📍 Manaus, AM – Brasil  
🎓 Graduando em Engenharia de Software – FUCAPI
