
-- Pergunta 2: onde o atraso se concentra? (vendedor, rota, destino, origem, categoria)


--  2a) O atraso se concentra em poucos vendedores?

WITH atraso_vendedor AS (
    -- Entregas e atrasos de cada vendedor
    SELECT
        seller_id,
        uf_vendedor,
        COUNT (*) AS entregas,
        SUM (atrasou) AS atrasos
    FROM vw_entregas
    GROUP BY seller_id, uf_vendedor
),

pareto AS (
    -- Ranking e acumulado
    SELECT
        seller_id,
        uf_vendedor,
        entregas,
        atrasos,
        CAST (atrasos * 100.0 / entregas AS DECIMAL (5, 2)) AS pct_atraso_vendedor,
        ROW_NUMBER () OVER (ORDER BY atrasos DESC, seller_id) AS posicao,
        SUM (atrasos) OVER (
            ORDER BY atrasos DESC, seller_id
            ROWS UNBOUNDED PRECEDING
        ) * 100.0 / SUM (atrasos) OVER () AS pct_acumulado
    FROM atraso_vendedor
    WHERE atrasos > 0
);

SELECT
    posicao,
    seller_id,
    uf_vendedor,
    entregas,
    atrasos,
    pct_atraso_vendedor,
    CAST (pct_acumulado AS DECIMAL (5, 2)) AS pct_acumulado
FROM pareto
ORDER BY posicao;

-- Total de vendedores únicos.
SELECT
    COUNT (DISTINCT seller_id) AS vendedores
FROM vw_entregas;


-- Então são 98 de 2.970 vendedores, 3,3% do total, responsáveis por metade dos atrasos.

-- 2b) O atraso se concentra em poucas rotas (UF vendedor → UF cliente)?

WITH atraso_rota AS (
    SELECT
        rota,
        COUNT (*) AS entregas,
        SUM (atrasou) AS atrasos
    FROM vw_entregas
    GROUP BY rota
),

pareto AS (
    SELECT
        rota,
        entregas,
        atrasos,
        CAST (atrasos * 100.0 / entregas AS DECIMAL (5, 2)) AS pct_atraso_rota,
        ROW_NUMBER () OVER (ORDER BY atrasos DESC, rota) AS posicao,
        SUM (atrasos) OVER (
            ORDER BY atrasos DESC, rota
            ROWS UNBOUNDED PRECEDING
        ) * 100.0 / SUM (atrasos) OVER () AS pct_acumulado
    FROM atraso_rota
    WHERE atrasos > 0
)

SELECT
    posicao,
    rota,
    entregas,
    atrasos,
    pct_atraso_rota,
    CAST (pct_acumulado AS DECIMAL (5, 2)) AS pct_acumulado
FROM pareto
ORDER BY posicao;

-- 2c) O atraso depende do destino? Taxa de atraso por UF do cliente

SELECT
    uf_cliente,
    COUNT (*) AS entregas,
    SUM (atrasou) AS atrasos,
    CAST (AVG (atrasou * 1.0) * 100 AS DECIMAL (5, 2)) AS pct_atraso
FROM vw_entregas
GROUP BY uf_cliente
HAVING COUNT (*) >= 100
ORDER BY pct_atraso DESC;

-- 2d) Taxa de atraso por UF do vendedor

SELECT
    uf_vendedor,
    COUNT (*) AS entregas,
    SUM (atrasou) AS atrasos,
    CAST (AVG (atrasou * 1.0) * 100 AS DECIMAL (5, 2)) AS pct_atraso
FROM vw_entregas
GROUP BY uf_vendedor
HAVING COUNT (*) >= 100
ORDER BY pct_atraso DESC;

-- O atraso depende do destino, o Nordeste tem as maiores taxas (até 21%) e o RJ concentra o maior volume de atrasos (1.500, taxa de 12%). A UF de origem varia pouco.

-- 2e) O atraso depende da categoria do produto?

SELECT
    categoria,
    COUNT (*) AS entregas,
    SUM (atrasou) AS atrasos,
    CAST (AVG (atrasou * 1.0) * 100 AS DECIMAL (5, 2)) AS pct_atraso
FROM vw_entregas
GROUP BY categoria
HAVING COUNT (*) >= 100
ORDER BY pct_atraso DESC;

-- A taxa de atraso varia pouco entre categorias, não é prioridade.