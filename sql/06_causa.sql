-- Pergunta 3: o atraso vem de despacho lento, transporte lento ou prazo prometido curto?
-- 3a) Compara as médias (em dias) entre entregas atrasadas e no prazo.

SELECT
    CASE WHEN atrasou = 1 THEN 'Atrasou' ELSE 'No prazo' END AS situacao,
    COUNT (*) AS entregas,
    CAST (AVG (prazo_prometido_dias * 1.0) AS DECIMAL (5, 1)) AS prazo_prometido_medio,
    CAST (AVG (tempo_despacho_dias * 1.0) AS DECIMAL (5, 1)) AS despacho_medio,
    CAST (AVG (tempo_transporte_dias * 1.0) AS DECIMAL (5, 1)) AS transporte_medio,
    CAST (AVG (despacho_fora_prazo * 1.0) * 100 AS DECIMAL (5, 2)) AS pct_despacho_fora_prazo
FROM vw_entregas
GROUP BY CASE WHEN atrasou = 1 THEN 'Atrasou' ELSE 'No prazo' END;

-- O atraso vem principalmente do transporte (+20 dias em média). O despacho contribui (+3 dias; 28% das atrasadas saem fora do prazo). O prazo prometido não é a causa.

-- 3b) O transporte é lento para onde?

-- 3b: o transporte é lento para onde?
-- Folga = prazo prometido - despacho - transporte (quanto sobrou do prazo)

SELECT
    uf_cliente,
    COUNT (*) AS entregas,
    CAST (AVG (atrasou * 1.0) * 100 AS DECIMAL (5, 2)) AS pct_atraso,
    CAST (AVG (prazo_prometido_dias * 1.0) AS DECIMAL (5, 1)) AS prazo_prometido_medio,
    CAST (AVG (tempo_despacho_dias * 1.0) AS DECIMAL (5, 1)) AS despacho_medio,
    CAST (AVG (tempo_transporte_dias * 1.0) AS DECIMAL (5, 1)) AS transporte_medio,
    CAST (STDEV (tempo_transporte_dias) AS DECIMAL (5, 1)) AS transporte_desvio,
    CAST (AVG ((prazo_prometido_dias - tempo_despacho_dias - tempo_transporte_dias) * 1.0) AS DECIMAL (5, 1)) AS folga_media
FROM vw_entregas
GROUP BY uf_cliente
HAVING COUNT (*) >= 100
ORDER BY pct_atraso DESC;

-- O atraso nasce no transporte (+20 dias nas atrasadas) por causa de imprevisibilidade, e não por lentidão média. 
-- A folga do prazo é parecida em quase todo o país (~11 dias), mas para RJ e Nordeste o transporte varia muito mais, e a folga não cobre.
-- Desvio de 10 a 16 dias, contra 5,7 em SP, e a folga não cobre.
-- O despacho é ~3 dias em todo lugar, e quando atrasa, é problema do vendedor, não da região.