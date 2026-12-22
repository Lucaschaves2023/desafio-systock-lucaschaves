-- 3.1 – Produtos vendidos no mês de fevereiro/2025
SELECT
    filial_id,
    produto_id,
    SUM(qtde_vendida) AS total_vendido
FROM public.venda
WHERE data_emissao >= DATE '2025-02-01'
  AND data_emissao <  DATE '2025-03-01'
GROUP BY filial_id, produto_id;

-- 3.2 – Produtos recebidos no mês de fevereiro/2025
SELECT
    filial_id,
    produto_id,
    SUM(qtde_recebida) AS total_recebida
FROM public.entradas_mercadoria
WHERE data_entrada >= DATE '2025-02-01'
  AND data_entrada <  DATE '2025-03-01'
GROUP BY filial_id, produto_id;

-- 3.3 – Produtos requisitados no mês de fevereiro/2025
SELECT
    filial_id,
    produto_id,
    SUM(qtde_pedida) AS total_requisitado
FROM public.pedido_compra
WHERE data_pedido >= DATE '2025-02-01'
  AND data_pedido <  DATE '2025-03-01'
GROUP BY filial_id, produto_id;

-- 3.4 – Requisitados sem entrada e sem venda no período
SELECT DISTINCT
    p.filial_id,
    p.produto_id
FROM public.pedido_compra p
LEFT JOIN public.venda v
    ON p.filial_id = v.filial_id
   AND p.produto_id = v.produto_id
   AND v.data_emissao >= DATE '2025-02-01'
   AND v.data_emissao <  DATE '2025-03-01'
LEFT JOIN public.entradas_mercadoria e
    ON p.filial_id = e.filial_id
   AND p.ordem_compra = e.ordem_compra
   AND p.produto_id = e.produto_id
WHERE p.data_pedido >= DATE '2025-02-01'
  AND p.data_pedido <  DATE '2025-03-01'
  AND v.venda_id IS NULL
  AND e.produto_id IS NULL;

-- 3.5 – Custo médio de entrada vs. preço médio de venda
WITH entradas_agg AS (
    SELECT
        filial_id,
        produto_id,
        SUM(qtde_recebida) AS qtde_recebida,
        CASE
            WHEN SUM(qtde_recebida) > 0
            THEN SUM(qtde_recebida * custo_unitario) / SUM(qtde_recebida)
            ELSE 0
        END AS custo_medio_ponderado
    FROM public.entradas_mercadoria
    WHERE data_entrada >= DATE '2025-02-01'
      AND data_entrada <  DATE '2025-03-01'
    GROUP BY filial_id, produto_id
),
vendas_agg AS (
    SELECT
        filial_id,
        produto_id,
        SUM(qtde_vendida) AS qtde_vendida,
        CASE
            WHEN SUM(qtde_vendida) > 0
            THEN SUM(qtde_vendida * valor_unitario) / SUM(qtde_vendida)
            ELSE 0
        END AS preco_medio_venda
    FROM public.venda
    WHERE data_emissao >= DATE '2025-02-01'
      AND data_emissao <  DATE '2025-03-01'
    GROUP BY filial_id, produto_id
)
SELECT
    COALESCE(v.filial_id, e.filial_id) AS filial_id,
    COALESCE(v.produto_id, e.produto_id) AS produto_id,
    e.custo_medio_ponderado,
    v.preco_medio_venda,
    (v.preco_medio_venda - e.custo_medio_ponderado) AS margem_unitaria,
    CASE
        WHEN v.preco_medio_venda < e.custo_medio_ponderado THEN 'ALERTA_MARGEM'
        ELSE 'OK'
    END AS status_margem
FROM vendas_agg v
FULL OUTER JOIN entradas_agg e
    ON v.filial_id = e.filial_id
   AND v.produto_id = e.produto_id;
