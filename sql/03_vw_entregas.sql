-- 03_vw_entregas.sql
-- Tabela de análise: uma linha por pedido × vendedor.
-- Recorte: pedidos entregues com data de entrega preenchida.

CREATE OR ALTER VIEW vw_entregas AS

WITH review_unica AS (
    -- Uma avaliação por pedido: a mais recente (547 pedidos têm mais de uma)
    SELECT
        order_id,
        review_score,
        ROW_NUMBER () OVER (
            PARTITION BY order_id
            ORDER BY review_answer_timestamp DESC
        ) AS ordem
    FROM order_reviews
),

categoria_principal AS (
    -- Uma categoria por pedido × vendedor: a do item mais caro
    SELECT
        oi.order_id,
        oi.seller_id,
        COALESCE (t.product_category_name_english, 'sem_categoria') AS categoria,
        ROW_NUMBER () OVER (
            PARTITION BY oi.order_id, oi.seller_id
            ORDER BY oi.price DESC
        ) AS ordem
    FROM order_items AS oi
    LEFT JOIN products AS p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation AS t
        ON p.product_category_name = t.product_category_name
),

itens_vendedor AS (
    -- Grão pedido × vendedor
    SELECT
        order_id,
        seller_id,
        COUNT (*) AS qtd_itens,
        SUM (price) AS valor_itens,
        SUM (freight_value) AS valor_frete,
        MAX (shipping_limit_date) AS dt_limite_despacho
    FROM order_items
    GROUP BY order_id, seller_id
)

SELECT
    -- Identificação
    iv.order_id,
    iv.seller_id,
    s.seller_state AS uf_vendedor,
    c.customer_state AS uf_cliente,
    s.seller_state + '-' + c.customer_state AS rota,
    cp.categoria,

    -- Valores
    iv.qtd_itens,
    iv.valor_itens,
    iv.valor_frete,

    -- Datas
    o.order_purchase_timestamp AS dt_compra,
    iv.dt_limite_despacho,
    o.order_delivered_carrier_date AS dt_despacho,
    o.order_delivered_customer_date AS dt_entrega,
    o.order_estimated_delivery_date AS dt_prevista,

    -- Tempos (em dias)
    DATEDIFF (DAY, o.order_purchase_timestamp, o.order_estimated_delivery_date) AS prazo_prometido_dias,
    DATEDIFF (DAY, o.order_purchase_timestamp, o.order_delivered_carrier_date) AS tempo_despacho_dias,
    DATEDIFF (DAY, o.order_delivered_carrier_date, o.order_delivered_customer_date) AS tempo_transporte_dias,
    DATEDIFF (DAY, o.order_purchase_timestamp, o.order_delivered_customer_date) AS tempo_total_dias,

    -- Atraso
    DATEDIFF (DAY, o.order_estimated_delivery_date, o.order_delivered_customer_date) AS dias_atraso,
    CASE
        WHEN CAST (o.order_delivered_customer_date AS DATE) > CAST (o.order_estimated_delivery_date AS DATE) THEN 1
        ELSE 0
    END AS atrasou,
    CASE
        WHEN o.order_delivered_carrier_date > iv.dt_limite_despacho THEN 1
        ELSE 0
    END AS despacho_fora_prazo,

    -- Satisfação
    r.review_score

FROM itens_vendedor AS iv
INNER JOIN orders AS o
    ON iv.order_id = o.order_id
INNER JOIN customers AS c
    ON o.customer_id = c.customer_id
INNER JOIN sellers AS s
    ON iv.seller_id = s.seller_id
LEFT JOIN categoria_principal AS cp
    ON iv.order_id = cp.order_id
    AND iv.seller_id = cp.seller_id
    AND cp.ordem = 1
LEFT JOIN review_unica AS r
    ON iv.order_id = r.order_id
    AND r.ordem = 1
WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL