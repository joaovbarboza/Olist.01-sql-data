-- Como o número de parcelas (payment_installments) se distribui nos pedidos
--  entregues pagos com cartão de crédito,
-- e qual o valor total e ticket médio em cada faixa/quantidade de parcelas?"

WITH tab_sumario AS (
SELECT t2.payment_installments,
       COUNT(DISTINCT t1.order_id) AS qtde_pedidos,
       ROUND(SUM(t2.payment_value), 2) AS receita_total,
       ROUND(AVG(t2.payment_value), 2) AS ticket_medio,
       ROUND(SUM(t2.payment_value) / SUM(SUM(t2.payment_value)) OVER () * 100, 2) AS percentual,
       ROUND(SUM(SUM(t2.payment_value)) OVER (ORDER BY SUM(t2.payment_value) DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) / SUM(SUM(t2.payment_value)) OVER () * 100, 2) AS percentual_Acumulado
FROM orders AS t1
INNER JOIN orders_payments AS t2
ON t1.order_id = t2.order_id

WHERE t1.order_status = 'delivered' AND t2.payment_type = 'credit_card' 

GROUP BY t2.payment_installments

ORDER BY receita_total DESC
)

SELECT *,
      CASE WHEN payment_installments = 1 THEN 'a vista'
      WHEN payment_installments BETWEEN 2 AND 10 THEN 'curto prazo'
      WHEN payment_installments BETWEEN 11 AND 20 THEN 'medio prazo'
      WHEN payment_installments BETWEEN 21 AND 30 THEN 'longo prazo'
      ELSE 'muito longo prazo' END as faixas_parcelas
FROM tab_sumario