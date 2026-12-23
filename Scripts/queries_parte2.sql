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

-- Sequence para gerar idfornecedor numérico automaticamente
CREATE SEQUENCE IF NOT EXISTS public.seq_idfornecedor START WITH 1 INCREMENT BY 1;

-- Função da trigger
CREATE OR REPLACE FUNCTION public.fn_gera_idfornecedor_produto()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.idfornecedor IS NULL THEN
        NEW.idfornecedor := nextval('public.seq_idfornecedor');

        INSERT INTO public.fornecedor (idfornecedor, razao_social)
        VALUES (NEW.idfornecedor, 'Fornecedor Automático ' || NEW.idfornecedor)
        ON CONFLICT (idfornecedor) DO NOTHING;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger na tabela de produtos
DROP TRIGGER IF EXISTS trg_gera_idfornecedor ON public.produtos_filial;

CREATE TRIGGER trg_gera_idfornecedor
BEFORE INSERT ON public.produtos_filial
FOR EACH ROW
EXECUTE FUNCTION public.fn_gera_idfornecedor_produto();
