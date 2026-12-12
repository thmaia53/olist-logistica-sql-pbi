USE olist

SELECT
    'orders' AS tabela,
    COUNT (*) AS linhas
FROM orders

UNION ALL

SELECT
    'customers' AS tabela,
    COUNT (*) AS linhas
FROM customers

UNION ALL

SELECT
    'order_items' AS tabela,
    COUNT (*) AS linhas
FROM order_items

UNION ALL

SELECT
    'order_payments' AS tabela,
    COUNT (*) AS linhas
FROM order_payments

UNION ALL

SELECT
    'order_reviews' AS tabela,
    COUNT (*) AS linhas
FROM order_reviews

UNION ALL

SELECT
    'products' AS tabela,
    COUNT (*) AS linhas
FROM products

UNION ALL

SELECT
    'sellers' AS tabela,
    COUNT (*) AS linhas
FROM sellers

UNION ALL

SELECT
    'geolocation' AS tabela,
    COUNT (*) AS linhas
FROM geolocation

UNION ALL

SELECT
    'category_translation' AS tabela,
    COUNT (*) AS linhas
FROM category_translation

ORDER BY linhas DESC