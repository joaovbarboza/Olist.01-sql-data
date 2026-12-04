-- Qual é o prazo médio real de entrega (em dias) e a taxa de pedidos entregues no prazo
--  vs. em atraso, e como isso se comporta por estado do cliente (customer_state)
-- order_delivered_customer_date -	order_estimated_delivery_date

-- Qual é o prazo médio real de entrega (em dias) e a diferença face à data estimada por estado do cliente?

WITH tab_sumario AS (
    SELECT
        t2.customer_state,
        COUNT(DISTINCT t1.order_id) AS qtde_pedidos,
        ROUND(AVG(JULIANDAY(t1.order_delivered_customer_date) - JULIANDAY(t1.order_purchase_timestamp)), 1) AS prazo_medio_dias,
        ROUND(AVG(JULIANDAY(t1.order_delivered_customer_date) - JULIANDAY(t1.order_estimated_delivery_date)), 1) AS diff_estimada_dias
    FROM orders AS t1
    LEFT JOIN customers AS t2
        ON t1.customer_id = t2.customer_id
    WHERE t1.order_status = 'delivered'
      AND t1.order_delivered_customer_date IS NOT NULL
      AND t1.order_purchase_timestamp IS NOT NULL
      AND t1.order_estimated_delivery_date IS NOT NULL
    GROUP BY t2.customer_state
)
SELECT
    customer_state,
    qtde_pedidos,   
    prazo_medio_dias,
    diff_estimada_dias,
    CASE
        WHEN diff_estimada_dias > 0 THEN 'Atraso médio'
        ELSE 'Dentro ou antes do prazo'
    END AS status_prazo
FROM tab_sumario
GROUP BY customer_state
ORDER BY prazo_medio_dias DESC
