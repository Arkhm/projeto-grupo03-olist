-- Consultas SQL do projeto (CP2 - Semana 17)
--
-- Banco: dados/projeto.db (SQLite), criado pelo notebooks/02_etl_sql.ipynb.
-- Tabelas:
--   estados (sigla PK, nome, regiao)                    <- API de Localidades do IBGE
--   pedidos (order_id PK, 1 linha por pedido)           <- dados/tratados/pedidos_integrado.csv
--   itens   (order_id + order_item_id PK, 1 por item)   <- dados/tratados/itens_integrado.csv
--
-- Convencoes: atrasado = 1 quando a entrega passou da data prometida (atraso_dias > 0).
-- So pedidos entregues (order_status = 'delivered') tem atraso medido, e so os
-- avaliados tem nota; por isso quase todas as consultas filtram esses dois casos.
-- Cada consulta comeca com "-- Q<n>." para o notebook conseguir separa-las.


-- Q1. Pergunta-guia: o atraso na entrega derruba a nota da avaliacao?
-- Compara pedidos entregues no prazo x atrasados: quantidade, nota media
-- e % de notas baixas (1 ou 2).
SELECT
    CASE WHEN atrasado = 1 THEN 'atrasado' ELSE 'no prazo' END              AS entrega,
    COUNT(*)                                                                  AS pedidos,
    ROUND(AVG(review_score), 2)                                               AS nota_media,
    ROUND(100.0 * AVG(CASE WHEN review_score <= 2 THEN 1.0 ELSE 0 END), 1)    AS pct_nota_1_ou_2
FROM pedidos
WHERE order_status = 'delivered'
  AND atraso_dias IS NOT NULL
  AND review_score IS NOT NULL
GROUP BY entrega
ORDER BY entrega DESC;


-- Q2. Dose-resposta: quanto MAIOR o atraso, menor a nota?
-- Faixas de atraso_dias (negativo = chegou antes do prometido).
SELECT
    CASE
        WHEN atraso_dias <= -15 THEN '1. 15+ dias adiantado'
        WHEN atraso_dias <= -8  THEN '2. 8-14 dias adiantado'
        WHEN atraso_dias <= 0   THEN '3. 0-7 dias adiantado'
        WHEN atraso_dias <= 3   THEN '4. 1-3 dias atrasado'
        WHEN atraso_dias <= 7   THEN '5. 4-7 dias atrasado'
        WHEN atraso_dias <= 14  THEN '6. 8-14 dias atrasado'
        ELSE                         '7. 15+ dias atrasado'
    END                                                                       AS faixa_atraso,
    COUNT(*)                                                                  AS pedidos,
    ROUND(AVG(review_score), 2)                                               AS nota_media,
    ROUND(100.0 * AVG(CASE WHEN review_score <= 2 THEN 1.0 ELSE 0 END), 1)    AS pct_nota_1_ou_2
FROM pedidos
WHERE order_status = 'delivered'
  AND atraso_dias IS NOT NULL
  AND review_score IS NOT NULL
GROUP BY faixa_atraso
ORDER BY faixa_atraso;


-- Q3. Em quais ESTADOS? Taxa de atraso e queda da nota por UF do cliente.
-- JOIN com a tabela do IBGE para nome e regiao. Minimo de 30 pedidos
-- atrasados por UF, para a media nao ficar instavel.
SELECT
    p.customer_state                                                          AS uf,
    e.nome                                                                    AS estado,
    e.regiao,
    COUNT(*)                                                                  AS pedidos,
    ROUND(100.0 * AVG(p.atrasado), 1)                                         AS pct_atrasados,
    ROUND(AVG(CASE WHEN p.atrasado = 0 THEN p.review_score END), 2)           AS nota_no_prazo,
    ROUND(AVG(CASE WHEN p.atrasado = 1 THEN p.review_score END), 2)           AS nota_atrasado,
    ROUND(AVG(CASE WHEN p.atrasado = 0 THEN p.review_score END)
        - AVG(CASE WHEN p.atrasado = 1 THEN p.review_score END), 2)           AS queda_nota
FROM pedidos p
JOIN estados e ON e.sigla = p.customer_state
WHERE p.order_status = 'delivered'
  AND p.atraso_dias IS NOT NULL
  AND p.review_score IS NOT NULL
GROUP BY p.customer_state, e.nome, e.regiao
HAVING SUM(p.atrasado) >= 30
ORDER BY pct_atrasados DESC;


-- Q4. Mesma visao por REGIAO do cliente (IBGE).
-- atraso_medio_dias negativo = em media o pedido chega antes da data prometida.
SELECT
    e.regiao,
    COUNT(*)                                                                  AS pedidos,
    ROUND(100.0 * AVG(p.atrasado), 1)                                         AS pct_atrasados,
    ROUND(AVG(p.atraso_dias), 1)                                              AS atraso_medio_dias,
    ROUND(AVG(p.review_score), 2)                                             AS nota_media,
    ROUND(AVG(CASE WHEN p.atrasado = 0 THEN p.review_score END)
        - AVG(CASE WHEN p.atrasado = 1 THEN p.review_score END), 2)           AS queda_nota
FROM pedidos p
JOIN estados e ON e.sigla = p.customer_state
WHERE p.order_status = 'delivered'
  AND p.atraso_dias IS NOT NULL
  AND p.review_score IS NOT NULL
GROUP BY e.regiao
ORDER BY pct_atrasados DESC;


-- Q5. Em quais CATEGORIAS? Top 15 por taxa de atraso.
-- Categoria do 1o item do pedido; so entram as que tem pelo menos 30 pedidos atrasados.
SELECT
    p.categoria,
    COUNT(*)                                                                  AS pedidos,
    ROUND(100.0 * AVG(p.atrasado), 1)                                         AS pct_atrasados,
    ROUND(AVG(CASE WHEN p.atrasado = 0 THEN p.review_score END), 2)           AS nota_no_prazo,
    ROUND(AVG(CASE WHEN p.atrasado = 1 THEN p.review_score END), 2)           AS nota_atrasado,
    ROUND(AVG(CASE WHEN p.atrasado = 0 THEN p.review_score END)
        - AVG(CASE WHEN p.atrasado = 1 THEN p.review_score END), 2)           AS queda_nota
FROM pedidos p
WHERE p.order_status = 'delivered'
  AND p.atraso_dias IS NOT NULL
  AND p.review_score IS NOT NULL
  AND p.categoria IS NOT NULL
GROUP BY p.categoria
HAVING SUM(p.atrasado) >= 30
ORDER BY pct_atrasados DESC
LIMIT 15;


-- Q6. A distancia pesa? Vendedor e cliente na mesma regiao x regioes diferentes.
-- Usa a tabela itens (1o item de cada pedido) para pegar a regiao do vendedor.
SELECT
    CASE WHEN i.seller_regiao = p.regiao THEN 'mesma regiao' ELSE 'outra regiao' END AS rota,
    COUNT(*)                                                                  AS pedidos,
    ROUND(AVG(julianday(p.order_delivered_customer_date)
            - julianday(p.order_purchase_timestamp)), 1)                      AS dias_ate_entregar,
    ROUND(100.0 * AVG(p.atrasado), 1)                                         AS pct_atrasados,
    ROUND(AVG(p.review_score), 2)                                             AS nota_media
FROM pedidos p
JOIN itens i ON i.order_id = p.order_id AND i.order_item_id = 1
WHERE p.order_status = 'delivered'
  AND p.atraso_dias IS NOT NULL
  AND p.review_score IS NOT NULL
  AND i.seller_regiao IS NOT NULL
GROUP BY rota
ORDER BY rota;


-- Q7. Ranking das UFs DENTRO de cada regiao (CTE + funcao de janela).
-- RANK() OVER (PARTITION BY regiao) mostra qual estado puxa o atraso de cada
-- regiao, e a diferenca para a media da propria regiao.
WITH por_uf AS (
    SELECT
        e.regiao,
        p.customer_state                                                      AS uf,
        COUNT(*)                                                              AS pedidos,
        100.0 * AVG(p.atrasado)                                               AS pct_atrasados
    FROM pedidos p
    JOIN estados e ON e.sigla = p.customer_state
    WHERE p.order_status = 'delivered'
      AND p.atraso_dias IS NOT NULL
      AND p.review_score IS NOT NULL
    GROUP BY e.regiao, p.customer_state
)
SELECT
    regiao,
    uf,
    pedidos,
    ROUND(pct_atrasados, 1)                                                   AS pct_atrasados,
    RANK() OVER (PARTITION BY regiao ORDER BY pct_atrasados DESC)             AS posicao_na_regiao,
    ROUND(pct_atrasados - AVG(pct_atrasados) OVER (PARTITION BY regiao), 1)   AS dif_media_regiao
FROM por_uf
ORDER BY regiao, posicao_na_regiao;


-- Q8. Categorias que atrasam ACIMA da media nacional (subconsulta).
-- Usa a VIEW final vw_entregas_avaliadas (sql/view_final.sql). A subconsulta
-- no HAVING calcula a taxa de atraso do Brasil todo.
SELECT
    categoria,
    COUNT(*)                                                                  AS pedidos,
    ROUND(100.0 * AVG(atrasado), 1)                                           AS pct_atrasados,
    ROUND(100.0 * AVG(atrasado)
        - (SELECT 100.0 * AVG(atrasado) FROM vw_entregas_avaliadas), 1)       AS pontos_acima_media,
    ROUND(AVG(review_score), 2)                                               AS nota_media
FROM vw_entregas_avaliadas
WHERE categoria IS NOT NULL
GROUP BY categoria
HAVING COUNT(*) >= 500
   AND AVG(atrasado) > (SELECT AVG(atrasado) FROM vw_entregas_avaliadas)
ORDER BY pct_atrasados DESC;


-- Q9. Concentracao: poucos vendedores respondem por boa parte dos atrasos?
-- CTE com atrasos por vendedor (1o item do pedido) + soma acumulada com janela.
WITH atrasos_vendedor AS (
    SELECT
        seller_id,
        seller_state,
        COUNT(*)                                                              AS pedidos,
        SUM(atrasado)                                                         AS pedidos_atrasados
    FROM vw_entregas_avaliadas
    WHERE seller_id IS NOT NULL
    GROUP BY seller_id, seller_state
)
SELECT
    ROW_NUMBER() OVER (ORDER BY pedidos_atrasados DESC, seller_id)            AS posicao,
    seller_id,
    seller_state,
    pedidos,
    pedidos_atrasados,
    ROUND(100.0 * pedidos_atrasados / pedidos, 1)                             AS pct_atrasados,
    ROUND(100.0 * SUM(pedidos_atrasados) OVER (ORDER BY pedidos_atrasados DESC, seller_id
                                               ROWS UNBOUNDED PRECEDING)
          / SUM(pedidos_atrasados) OVER (), 1)                                AS pct_acumulado_atrasos
FROM atrasos_vendedor
ORDER BY posicao
LIMIT 20;


-- Q10. E os pedidos que NAO entram na base? Nota por situacao do pedido.
-- LEFT JOIN com itens: pedidos sem nenhum item (ex.: indisponivel) continuam
-- na contagem com qtd 0, em vez de sumirem como num INNER JOIN.
SELECT
    p.order_status,
    COUNT(DISTINCT p.order_id)                                                AS pedidos,
    SUM(CASE WHEN i.order_id IS NULL THEN 1 ELSE 0 END)                       AS pedidos_sem_item,
    ROUND(AVG(p.review_score), 2)                                             AS nota_media,
    ROUND(100.0 * AVG(CASE WHEN p.review_score <= 2 THEN 1.0 ELSE 0 END), 1)  AS pct_nota_1_ou_2
FROM pedidos p
LEFT JOIN itens i ON i.order_id = p.order_id AND i.order_item_id = 1
GROUP BY p.order_status
ORDER BY pedidos DESC;
