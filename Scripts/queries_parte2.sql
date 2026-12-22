SELECT
    p.filial_id,
    p.produto_id || ' - ' || COALESCE(p.descricao_produto, '') AS produto,
    COUNT(DISTINCT p.pedido_id) AS qtd_requisicoes,
    SUM(p.qtde_pedida) AS qtde_requisitada,
    TO_CHAR(MAX(p.data_pedido), 'DD/MM/YYYY') AS ultima_solicitacao
FROM public.pedido_compra p
WHERE p.data_pedido >= DATE '2025-01-01'
  AND p.data_pedido <  DATE '2025-04-01'
GROUP BY p.filial_id, p.produto_id, p.descricao_produto
HAVING COUNT(DISTINCT p.pedido_id) > 10
ORDER BY qtd_requisicoes DESC;
