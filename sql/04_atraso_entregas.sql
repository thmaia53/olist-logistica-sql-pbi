

-- Pergunta 1: o atraso derruba a satisfação?
-- Compara volume, nota média e % de notas ruins (1 ou 2) entre no prazo e atrasadas.

SELECT
    CASE WHEN atrasou = 1 THEN 'Atrasou' ELSE 'No prazo' END AS situacao,
    COUNT (*) AS entregas,
    CAST (COUNT (*) * 100.0 / SUM (COUNT (*)) OVER () AS DECIMAL (5, 2)) AS pct_entregas,
    CAST (AVG (review_score * 1.0) AS DECIMAL (3, 2)) AS nota_media,
    CAST (AVG (CASE WHEN review_score <= 2 THEN 1.0 ELSE 0 END) * 100 AS DECIMAL (5, 2)) AS pct_notas_ruins
FROM vw_entregas
WHERE review_score IS NOT NULL
GROUP BY CASE WHEN atrasou = 1 THEN 'Atrasou' ELSE 'No prazo' END

-- O atraso atinge só 6,6% das entregas, mas nessas entregas a maioria dos clientes fica insatisfeita.