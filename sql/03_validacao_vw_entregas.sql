

SELECT
    COUNT (*) AS linhas,
    COUNT (DISTINCT order_id) AS pedidos,
    COUNT (DISTINCT CONCAT (order_id, seller_id)) AS pares_pedido_vendedor,
    SUM (CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) AS sem_avaliacao,
    AVG (atrasou * 1.0) AS pct_atraso
FROM vw_entregas