/*
===============================================================================
PROJETO: Diagnóstico Comercial & Eficiência Operacional - E-commerce (Olist)
QUERY 01: Evolução Mensal de Faturamento, Pedidos e Ticket Médio (MoM)
PERGUNTA DE NEGÓCIO: Como a receita real evoluiu mês a mês e onde há anomalias?
REGRAS DE NEGÓCIO: 
  - Considerar apenas pedidos com status 'delivered' (receita efetivada).
  - Separar receita de produto (price) de frete (freight_value).
===============================================================================
*/

WITH tab_sumario AS (
SELECT COUNT(distinct t1.order_id) AS qtd_pedidos,
       strftime('%Y-%m', t1.order_purchase_timestamp) AS mes_ano,
       ROUND(SUM(t2.price) / COUNT(distinct t1.order_id), 2) AS ticket_medio,
       ROUND(SUM(t2.price), 2) AS receita_ordem,
       ROUND(SUM(t2.freight_value), 2) AS receita_frete
FROM orders AS t1
INNER JOIN order_items AS t2
ON t1.order_id = t2.order_id

WHERE t1.order_status = 'delivered'

GROUP BY mes_ano
)

SELECT mes_ano,
       qtd_pedidos,
       ticket_medio,
       receita_ordem,
       LAG(receita_ordem) OVER (ORDER BY mes_ano) AS receita_ordem_anterior,
       ROUND((receita_ordem - LAG(receita_ordem) OVER (ORDER BY mes_ano)) 
       / LAG(receita_ordem) OVER (ORDER BY mes_ano) * 100, 2) AS variacao_percentual
FROM tab_sumario

ORDER BY mes_ano 