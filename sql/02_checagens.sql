-- Recorte: pedidos com order_status = 'delivered' e data de entrega preenchida, total de 96.470.
-- Grão: uma linha por pedido × vendedor, porque 1.278 pedidos têm mais de um vendedor.
-- Avaliação: quando o pedido tiver mais de uma, usar a mais recente (pelo review_answer_timestamp). Premissa: a nota é do pedido, então se repete entre os vendedores do mesmo pedido.
-- Cadastro: as 2 categorias sem tradução foram inseridas.





-- Distribuição de pedidos por status

SELECT
    order_status,
    COUNT (*) AS qtd_pedidos,
    CAST (
        COUNT (*) * 100.0 / SUM (COUNT (*)) OVER ()
        AS DECIMAL (5, 2)
    ) AS pct_pedidos
FROM orders
GROUP BY order_status
ORDER BY qtd_pedidos DESC


-- Pedidos marcados como entregues, mas sem data de entrega

SELECT
    COUNT (*) AS qtd_pedidos
FROM orders
WHERE order_status = 'delivered'
    AND order_delivered_customer_date IS NULL


-- Pedidos com mais de um vendedor

SELECT
    COUNT (*) AS qtd_pedidos_multivendedor
FROM (
    SELECT
        order_id
    FROM order_items
    GROUP BY order_id
    HAVING COUNT (DISTINCT seller_id) > 1
) AS multi


-- Pedidos com mais de uma avaliação

SELECT
    COUNT (*) AS qtd_pedidos_multiavaliacoes
FROM (
    SELECT
        order_id
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT (DISTINCT review_id) > 1
) AS multi