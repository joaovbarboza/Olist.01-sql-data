-- "Quantos pedidos entregues existem e qual o valor total pago por forma de pagamento?"

SELECT t2.payment_type,
       COUNT(DISTINCT t1.order_id) AS qtede_pedidos, -- qtde total de pedidos
       ROUND(SUM(t2.payment_value), 2) AS receita_total, -- valor total pago pela forma de pagamento
       ROUND(AVG(t2.payment_value), 2) AS ticket_medio, -- valor médio pago por pedido
       ROUND(AVG(t2.payment_installments), 2) AS media_parcelas, -- valor médio de parcelas por pedido
       ROUND(SUM(t2.payment_value) / SUM(SUM(t2.payment_value)) OVER () * 100, 2) AS percentual -- percentual da receita total
FROM orders AS t1
INNER JOIN orders_payments AS t2 -- inner join por conta de pedidos entregues e formas de pagamentos definidos 
ON t1.order_id = t2.order_id

WHERE t1.order_status = 'delivered' AND t2.payment_type <> 'not_defined' -- filtra apenas pedidos entregues e formas de pagamentos definidas 

GROUP BY payment_type
ORDER BY receita_total DESC
