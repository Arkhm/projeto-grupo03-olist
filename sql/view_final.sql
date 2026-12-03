-- VIEW final do projeto (CP3 - Semana 18)
--
-- vw_entregas_avaliadas: base de todas as analises da pergunta-guia.
-- 1 linha por pedido ENTREGUE, com atraso medido E avaliado (95.824 pedidos).
-- Junta pedidos + estados (regiao do cliente, IBGE) + itens (1o item: regiao do
-- vendedor e peso do produto) e ja traz colunas calculadas (mes, dias ate entregar),
-- para o notebook 03 e o painel lerem direto daqui sem repetir filtros.

DROP VIEW IF EXISTS vw_entregas_avaliadas;

CREATE VIEW vw_entregas_avaliadas AS
SELECT
    p.order_id,
    p.order_purchase_timestamp,
    substr(p.order_purchase_timestamp, 1, 7)                                  AS mes,
    julianday(p.order_delivered_customer_date)
        - julianday(p.order_purchase_timestamp)                               AS dias_ate_entregar,
    p.atraso_dias,
    p.atrasado,
    p.review_score,
    p.customer_state                                                          AS uf,
    e.nome                                                                    AS estado,
    e.regiao,
    p.categoria,
    p.qtd_itens,
    p.valor_produtos,
    p.valor_frete,
    i.seller_id,
    i.seller_state,
    i.seller_regiao,
    i.product_weight_g
FROM pedidos p
JOIN estados e   ON e.sigla = p.customer_state
LEFT JOIN itens i ON i.order_id = p.order_id AND i.order_item_id = 1
WHERE p.order_status = 'delivered'
  AND p.atraso_dias IS NOT NULL
  AND p.review_score IS NOT NULL;
