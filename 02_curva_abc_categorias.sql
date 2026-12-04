/*
===============================================================================
PROJETO: Diagnóstico Comercial & Eficiência Operacional - E-commerce (Olist)
QUERY 02: Análise de Portfólio - Curva ABC (Pareto de Categorias)
PERGUNTA DE NEGÓCIO: Quais categorias concentram 80% do faturamento e onde há 
                     risco de dependência ou oportunidade na cauda longa?
REGRAS DE NEGÓCIO: 
  - Considerar apenas pedidos com status 'delivered'.
  - Agrupar produtos sem categoria preenchida como 'sem_categoria'.
  - Classificação ABC: A (até 80% acumulado), B (80% a 95%), C (acima de 95%).
===============================================================================
*/
-- orders > order_items > products 

WITH tab_sumario AS (
SELECT COUNT(DISTINCT t1.order_id) AS qtde_pedidos, -- quantidade total de pedidos
       COUNT(t2.order_item_id) AS qtde_itens, -- quantidade total de itens vendidos
       ROUND(SUM(t2.price), 2) AS faturamento, -- soma do faturamento total
       ROUND(AVG(t2.price), 2) AS ticket_medio, -- média do faturamento por item
       COALESCE(t3.product_category_name, 'sem_categoria') AS product_category -- nomeando linhas vazias na coluna de categoria
FROM orders AS t1
INNER JOIN order_items AS t2 -- inner join para garantir que apenas pedidos com itens sejam considerados
ON t1.order_id = t2.order_id
LEFT JOIN products AS t3 -- left join para pegar tudo na tabela produtos
ON t2.product_id = t3.product_id

WHERE order_status = 'delivered' -- filtrando apenas pedidos entregues

GROUP BY product_category -- agrupando por categoria de produto
ORDER BY faturamento DESC -- ordenando por faturamento 
),

tab_calculo AS (
SELECT product_category,
       qtde_pedidos,
       qtde_itens,
       ticket_medio,
       faturamento,
       ROUND((faturamento / SUM(faturamento) OVER ()) * 100, 2) AS pct_participacao, -- cálculo na participação percentual de cada categoria
        ROUND(
            (SUM(faturamento) OVER (
                ORDER BY faturamento DESC 
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) / SUM(faturamento) OVER ()) * 100, 
        2) AS pct_acumulado -- cálculo de percentual acumulado de faturamento 
FROM tab_sumario
)

SELECT *,
       CASE WHEN pct_acumulado <= 80 THEN 'A' -- classificando categoria em A
       WHEN pct_acumulado > 80 AND pct_acumulado <= 95 THEN 'B' -- classificando categoria em B
       ELSE 'C' END AS curva_abc -- classificando o restante em C
FROM tab_calculo
