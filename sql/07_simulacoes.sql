-- Pergunta 4: quanto a nota melhoraria se todos os atrasos fossem resolvidos?
-- Premissa: uma entrega atrasada, se chegasse no prazo, teria a nota média das entregas no prazo do mesmo estado de destino.

WITH nota_no_prazo_uf AS (
    -- Nota média das entregas no prazo, por estado de destino
    SELECT
        uf_cliente,
        AVG (review_score * 1.0) AS nota_no_prazo
    FROM vw_entregas
    WHERE atrasou = 0
        AND review_score IS NOT NULL
    GROUP BY uf_cliente
)

SELECT
    CAST (AVG (e.review_score * 1.0) AS DECIMAL (4, 2)) AS nota_atual,
    CAST (AVG (
        CASE
            WHEN e.atrasou = 1 THEN n.nota_no_prazo
            ELSE e.review_score
        END
    ) AS DECIMAL (4, 2)) AS nota_simulada
FROM vw_entregas AS e
INNER JOIN nota_no_prazo_uf AS n
    ON e.uf_cliente = n.uf_cliente
WHERE e.review_score IS NOT NULL;


-- 4b) Cenários realistas (vendedores críticos x destinos críticos x teto)

WITH nota_no_prazo_uf AS (
    SELECT
        uf_cliente,
        AVG (review_score * 1.0) AS nota_no_prazo
    FROM vw_entregas
    WHERE atrasou = 0
        AND review_score IS NOT NULL
    GROUP BY uf_cliente
),

vendedores_criticos AS (
    -- Os 98 vendedores que somam 50% dos atrasos (pergunta 2a)
    SELECT
        seller_id
    FROM (
        SELECT
            seller_id,
            ROW_NUMBER () OVER (ORDER BY SUM (atrasou) DESC, seller_id) AS posicao
        FROM vw_entregas
        GROUP BY seller_id
    ) AS ranking
    WHERE posicao <= 98
),

base AS (
    -- Marca cada entrega: é de vendedor crítico? vai para destino crítico?
    SELECT
        e.atrasou,
        e.review_score,
        n.nota_no_prazo,
        CASE WHEN v.seller_id IS NOT NULL THEN 1 ELSE 0 END AS vendedor_critico,
        CASE WHEN e.uf_cliente IN ('RJ', 'AL', 'MA', 'SE', 'PI', 'CE', 'BA', 'PB', 'PE', 'RN') THEN 1 ELSE 0 END AS destino_critico
    FROM vw_entregas AS e
    INNER JOIN nota_no_prazo_uf AS n
        ON e.uf_cliente = n.uf_cliente
    LEFT JOIN vendedores_criticos AS v
        ON e.seller_id = v.seller_id
    WHERE e.review_score IS NOT NULL
)

SELECT
    CAST (AVG (review_score * 1.0) AS DECIMAL (4, 2)) AS nota_atual,
    CAST (AVG (CASE WHEN atrasou = 1 AND vendedor_critico = 1 THEN nota_no_prazo ELSE review_score END) AS DECIMAL (4, 2)) AS cenario_vendedores,
    CAST (AVG (CASE WHEN atrasou = 1 AND destino_critico = 1 THEN nota_no_prazo ELSE review_score END) AS DECIMAL (4, 2)) AS cenario_destinos,
    CAST (AVG (CASE WHEN atrasou = 1 AND (vendedor_critico = 1 OR destino_critico = 1) THEN nota_no_prazo ELSE review_score END) AS DECIMAL (4, 2)) AS cenario_combinado,
    CAST (AVG (CASE WHEN atrasou = 1 THEN nota_no_prazo ELSE review_score END) AS DECIMAL (4, 2)) AS teto
FROM base;