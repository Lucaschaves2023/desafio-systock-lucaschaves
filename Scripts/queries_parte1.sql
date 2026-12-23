-- 1.1 – Consumo por produto em fevereiro de 2025 (quantidade e valor em R$)
SELECT
    filial_id,
    produto_id,
    SUM(qtde_vendida) AS total_consumo_qtde,
    ROUND(SUM(qtde_vendida * valor_unitario), 2) AS total_consumo_valor_reais
FROM public.venda
WHERE data_emissao >= DATE '2025-02-01'
  AND data_emissao <  DATE '2025-03-01'
GROUP BY filial_id, produto_id
ORDER BY total_consumo_valor_reais DESC;

-- 1.2 – Produtos com requisição pendente
SELECT
    filial_id,
    produto_id,
    SUM(qtde_pedida) AS total_requisitada,
    SUM(qtde_entregue) AS total_entregue,
    SUM(qtde_pendente) AS pendente
FROM public.pedido_compra
WHERE qtde_pendente > 0
GROUP BY filial_id, produto_id
ORDER BY pendente DESC;

-- 1.3 – Produtos requisitados, mas não consumidos e não recebidos (fevereiro/2025)
SELECT DISTINCT
    p.filial_id,
    p.produto_id || ' - ' || COALESCE(p.descricao_produto, '') AS produto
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
