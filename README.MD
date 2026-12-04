# Diagnóstico Comercial & Eficiência Operacional — E-commerce (Olist)

Análise exploratória e diagnóstico de negócios utilizando **SQL (SQLite)** para avaliar saúde financeira, concentração de portfólio, comportamento de pagamento, retenção de clientes e eficiência logística de uma operação de e-commerce brasileiro.

---

## Contexto e Objetivo do Projeto

Em operações de varejo e e-commerce, acompanhar apenas o faturamento bruto esconde riscos operacionais como dependência de poucas categorias, queda de conversão por frete elevado e falta de recompra.

Este projeto simula um **diagnóstico de consultoria comercial** sobre dados reais da plataforma Olist (99 mil+ pedidos), estruturando os arquivos brutos (`.csv`) em um banco de dados relacional (`olist.db`) e respondendo a **5 perguntas estratégicas de negócio**:

1. **Saúde Financeira e Crescimento (MoM):** Como a receita real evoluiu mês a mês e onde estão os picos sazonais e anomalias?
2. **Pareto de Portfólio (Curva ABC):** Quais categorias concentram 80% do faturamento e onde há risco de dependência?
3. **Eficiência de Pagamentos:** Qual o impacto dos meios de pagamento e do parcelamento no ticket médio e nos cancelamentos?
4. **Retenção e Recorrência (LTV):** Qual o percentual real de recompra da base de clientes?
5. **Concentração Geográfica e Custo de Frete:** Em quais estados o frete pesa mais sobre o valor do produto?

---

## Ferramentas e Arquitetura

* **Banco de Dados:** SQLite (`olist.db` construído via ETL manual a partir dos CSVs originais)
* **ETL / Modelagem:** DB Browser for SQLite
* **Ambiente de Desenvolvimento:** Visual Studio Code
* **Técnicas SQL Aplicadas:** CTEs (`WITH`), Window Functions (`LAG`, `SUM() OVER`, `RANK`), Agregações Condicionais, `JOINs` relacionais e regras de negócio.

---
Principais Achados & Diagnóstico por Pergunta

### 1. Saúde Financeira e Evolução Mensal (MoM)

* **Principais Insights:**
  * **Anomalias no início da série (Set/2016 – Jan/2017):** Baixo volume inicial e lacuna em Nov/2016 geram distorções percentuais nos primeiros meses, exigindo isolamento para análises de tendência.
  * **Crescimento sustentado em 2017:** A operação sai de R$ 234,2 mil em Fev/2017 para R$ 648,2 mil em Out/2017.
  * **Efeito Black Friday:** Pico histórico em **Nov/2017 (R$ 987,8 mil, +52,4% MoM)**, seguido de acomodação esperada em Dez/2017 (-26,5%).
  * **Maturação em 2018:** Estabilização em patamar elevado (acima de R$ 820 mil/mês entre Jan e Mai/2018), porém com desaceleração na taxa de crescimento percentual (+2,1% em Abr e +0,4% em Mai), indicando necessidade de novas alavancas de aquisição ou retenção.

```sql
WITH tab_sumario AS (
SELECT COUNT(distinct t1.order_id) AS qtd_pedidos, -- total de pedidos
       strftime('%Y-%m', t1.order_purchase_timestamp) AS mes_ano, -- separando mes e ano para cálculo com data
       ROUND(SUM(t2.price) / COUNT(distinct t1.order_id), 2) AS ticket_medio, -- media do preço total
       ROUND(SUM(t2.price), 2) AS receita_ordem, -- receita total
       ROUND(SUM(t2.freight_value), 2) AS receita_frete -- receita do frete total
FROM orders AS t1
INNER JOIN order_items AS t2
ON t1.order_id = t2.order_id

WHERE t1.order_status = 'delivered' -- filtrando apenas os pedidos enviados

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
```

### Resultado:

| Mês/Ano | Pedidos | Ticket Médio | Receita Produtos | Receita Anterior | Var. MoM (%) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 2016-09 | - | - | R$ 134,97 | - | - |
| 2016-10 | - | - | R$ 40.325,11 | R$ 134,97 | +29777,09% |
| 2016-12 | - | - | R$ 10,90 | R$ 40.325,11 | -99,97% |
| 2017-01 | - | - | R$ 111.798,36 | R$ 10,90 | +1025573,03% |
| 2017-02 | - | - | R$ 234.223,40 | R$ 111.798,36 | +109,51% |
| 2017-03 | - | - | R$ 359.198,85 | R$ 234.223,40 | +53,36% |
| 2017-04 | - | - | R$ 340.669,68 | R$ 359.198,85 | -5,16% |
| 2017-05 | - | - | R$ 489.338,25 | R$ 340.669,68 | +43,64% |
| 2017-06 | - | - | R$ 421.923,37 | R$ 489.338,25 | -13,78% |
| 2017-07 | - | - | R$ 481.604,52 | R$ 421.923,37 | +14,15% |
| 2017-08 | - | - | R$ 554.699,70 | R$ 481.604,52 | +15,18% |
| 2017-09 | - | - | R$ 607.399,67 | R$ 554.699,70 | +9,50% |
| 2017-10 | - | - | R$ 648.247,65 | R$ 607.399,67 | +6,73% |
| 2017-11 | - | - | R$ 987.765,37 | R$ 648.247,65 | +52,37% |
| 2017-12 | - | - | R$ 726.033,19 | R$ 987.765,37 | -26,50% |
| 2018-01 | - | - | R$ 924.645,00 | R$ 726.033,19 | +27,36% |
| 2018-02 | - | - | R$ 826.437,13 | R$ 924.645,00 | -10,62% |
| 2018-03 | - | - | R$ 953.356,25 | R$ 826.437,13 | +15,36% |
| 2018-04 | - | - | R$ 973.534,09 | R$ 953.356,25 | +2,12% |
| 2018-05 | - | - | R$ 977.544,69 | R$ 973.534,09 | +0,41% |

### 2. Pareto de Portfólio — Curva ABC de Categorias

* **Regra de Negócio:** Considerados apenas pedidos entregues (`delivered`); produtos sem classificação cadastrada foram agrupados em `sem_categoria` via `COALESCE`. Faixas definidas em **Curva A** (até 80% acumulado), **Curva B** (80% a 95%) e **Curva C** (acima de 95%).

* **Principais Insights:**

  * **Concentração no Topo (Curva A):** Apenas **17 categorias** concentram **79,69%** de todo o faturamento da operação. As **5 primeiras** (`beleza_saude`, `relogios_presentes`, `cama_mesa_banho`, `esporte_lazer` e `informatica_acessorios`) respondem sozinhas por **39,83%** da receita total.
  * **Volume vs. Alto Ticket:** Enquanto `cama_mesa_banho` lidera em volume operacional (9.272 pedidos; ticket de R$ 93,44), `beleza_saude` lidera em faturamento (R$ 1,23 milhão) e `pcs` entra na Curva A com apenas 177 pedidos graças ao ticket médio elevado (**R$ 1.098,92**).
  * **Oportunidade de Saneamento Cadastral:** Produtos classificados como `sem_categoria` movimentaram **R$ 170,7 mil** em 1.392 pedidos (1,29% da receita, na Curva B), evidenciando a necessidade de regras obrigatórias de catalogação no ERP.

```sql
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
```

#### Top 17 Categorias — Curva A (79,69% do Faturamento)

| Rank | Categoria | Pedidos | Itens | Ticket Médio | Faturamento | Participação (%) | Acumulado (%) | Curva |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 1 | `beleza_saude` | 8.647 | 9.465 | R$ 130,28 | R$ 1.233.131,72 | 9,33% | 9,33% | A |
| 2 | `relogios_presentes` | 5.495 | 5.859 | R$ 199,04 | R$ 1.166.176,98 | 8,82% | 18,15% | A |
| 3 | `cama_mesa_banho` | 9.272 | 10.953 | R$ 93,44 | R$ 1.023.434,76 | 7,74% | 25,89% | A |
| 4 | `esporte_lazer` | 7.530 | 8.431 | R$ 113,25 | R$ 954.852,55 | 7,22% | 33,11% | A |
| 5 | `informatica_acessorios` | 6.530 | 7.644 | R$ 116,26 | R$ 888.724,61 | 6,72% | 39,83% | A |
| 6 | `moveis_decoracao` | 6.307 | 8.160 | R$ 87,25 | R$ 711.927,69 | 5,38% | 45,22% | A |
| 7 | `utilidades_domesticas` | 5.743 | 6.795 | R$ 90,60 | R$ 615.628,69 | 4,66% | 49,87% | A |
| 8 | `cool_stuff` | 3.559 | 3.718 | R$ 164,12 | R$ 610.204,10 | 4,62% | 54,49% | A |
| 9 | `automotivo` | 3.810 | 4.140 | R$ 139,85 | R$ 578.966,65 | 4,38% | 58,87% | A |
| 10 | `brinquedos` | 3.804 | 4.030 | R$ 116,94 | R$ 471.286,48 | 3,56% | 62,43% | A |
| 11 | `ferramentas_jardim` | 3.448 | 4.268 | R$ 110,24 | R$ 470.495,28 | 3,56% | 65,99% | A |
| 12 | `bebes` | 2.809 | 2.982 | R$ 134,28 | R$ 400.421,84 | 3,03% | 69,02% | A |
| 13 | `perfumaria` | 3.086 | 3.340 | R$ 116,81 | R$ 390.144,65 | 2,95% | 71,97% | A |
| 14 | `telefonia` | 4.093 | 4.430 | R$ 69,95 | R$ 309.860,23 | 2,34% | 74,31% | A |
| 15 | `moveis_escritorio` | 1.254 | 1.668 | R$ 160,76 | R$ 268.154,31 | 2,03% | 76,34% | A |
| 16 | `papelaria` | 2.264 | 2.466 | R$ 90,75 | R$ 223.788,69 | 1,69% | 78,03% | A |
| 17 | `pcs` | 177 | 199 | R$ 1.098,92 | R$ 218.684,14 | 1,65% | 79,69% | A |

### 3. Eficiência de Pagamentos e Parcelamento

* **Regra de Negócio:** Considerados apenas pedidos entregues (`delivered`), excluindo registros residuais sem classificação (`payment_type <> 'not_defined'`). Utilizado `COUNT(DISTINCT order_id)` para evitar duplicidade em pedidos pagos com múltiplos meios (ex.: voucher + cartão) e `SUM() OVER ()` para calcular o percentual de participação sobre a receita total.

* **Principais Insights:**

  * **Hegemonia do Cartão de Crédito:** Concentra **74.304 pedidos** e **R$ 12,10 milhões** (**78,46%** da receita total), consolidando-se como o principal motor de conversão e faturamento do e-commerce.
  * **Impacto do Parcelamento:** A média de **3,5 parcelas** no cartão eleva o ticket médio para **R$ 162,24** — **12,4% acima** do ticket do boleto (R$ 144,33) e **15,7% acima** do débito (R$ 140,26).
  * **Papel do Boleto e Vouchers:** O boleto responde por **17,96%** da receita (**R$ 2,77 milhões** em 19.191 pedidos), enquanto os vouchers registram **2,22%** da receita (**R$ 343,0 mil**) e ticket médio de **R$ 62,45**, refletindo o uso de créditos promocionais ou composições parciais de pagamento.

  ```sql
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

#### Desempenho por Meio de Pagamento

| Meio de Pagamento | Pedidos | Receita Total | Participação (%) | Ticket Médio | Média de Parcelas |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `credit_card` | 74.304 | R$ 12.101.094,88 | 78,46% | R$ 162,24 | 3,5 |
| `boleto` | 19.191 | R$ 2.769.932,58 | 17,96% | R$ 144,33 | 1,0 |
| `voucher` | 3.679 | R$ 343.013,19 | 2,22% | R$ 62,45 | 1,0 |
| `debit_card` | 1.485 | R$ 208.421,12 | 1,35% | R$ 140,26 | 1,0 |

### 4. Distribuição de Parcelas e Ticket Médio no Cartão de Crédito

* **Regra de Negócio:** Considerados apenas pedidos entregues (`delivered`) pagos com `credit_card`. Estruturada CTE (`tab_sumario`) com `SUM(...) OVER ()` e `SUM(...) OVER (ORDER BY receita_total DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` para participação e acumulado, classificando o número de parcelas via `CASE WHEN` no `SELECT` externo.

* **Principais Insights:**
  * **Volume em 1x vs. Valor em Parcelamentos Maiores:** O pagamento à vista (`1x`) lidera em volume (**24.711 pedidos**) e receita (**R$ 2,37 milhões** / **19,56%**), mas com ticket médio baixo (**R$ 95,60**). Já `10x` gera **R$ 2,11 milhões** (**17,47%**) com ticket médio mais de **4x superior** (**R$ 410,54**).
  * **Alta Concentração nas Principais Quantidades:** As 6 maiores quantidades de parcelas em receita (`1x`, `10x`, `2x`, `3x`, `8x` e `4x`) somam **88,38%** do faturamento no cartão de crédito, enquanto parcelamentos acima de `12x` têm peso marginal na receita total e contam com 2 registros residuais com `0` parcelas a monitorar na qualidade dos dados.

```sql
WITH tab_sumario AS (
SELECT t2.payment_installments,
       COUNT(DISTINCT t1.order_id) AS qtde_pedidos, -- total de pedidos
       ROUND(SUM(t2.payment_value), 2) AS receita_total, -- receita total
       ROUND(AVG(t2.payment_value), 2) AS ticket_medio, -- ticket medio 
       ROUND(SUM(t2.payment_value) / SUM(SUM(t2.payment_value)) OVER () * 100, 2) AS percentual, -- percentual total por quantidade de parcela
       ROUND(SUM(SUM(t2.payment_value)) OVER (ORDER BY SUM(t2.payment_value) DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) / SUM(SUM(t2.payment_value)) OVER () * 100, 2) AS percentual_Acumulado -- percentual acumulado por parcelas
FROM orders AS t1
INNER JOIN orders_payments AS t2
ON t1.order_id = t2.order_id

WHERE t1.order_status = 'delivered' AND t2.payment_type = 'credit_card' -- filtrando pedidos entregues e cartao de credito como tipo de pagamento

GROUP BY t2.payment_installments

ORDER BY receita_total DESC
)

SELECT *,
      CASE WHEN payment_installments = 1 THEN 'a vista'
      WHEN payment_installments BETWEEN 2 AND 10 THEN 'curto prazo'
      WHEN payment_installments BETWEEN 11 AND 20 THEN 'medio prazo'
      WHEN payment_installments BETWEEN 21 AND 30 THEN 'longo prazo' -- CASE WHEN para filtrar a quantidade de parcela
      ELSE 'muito longo prazo' END as faixas_parcelas
FROM tab_sumario
```

#### Principais Quantidades de Parcelas por Receita no Cartão de Crédito

| Parcelas | Pedidos | Receita Total | Ticket Médio | Participação (%) | Acumulado (%) | Faixa de Parcelas |
| :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `1` | 24.711 | R$ 2.366.960,73 | R$ 95,60 | 19,56% | 19,56% | À vista |
| `10` | 5.137 | R$ 2.114.267,90 | R$ 410,54 | 17,47% | 37,03% | Curto prazo (2–10x) |
| `2` | 12.052 | R$ 1.528.581,69 | R$ 126,59 | 12,63% | 49,66% | Curto prazo (2–10x) |
| `3` | 10.147 | R$ 1.443.288,05 | R$ 142,00 | 11,93% | 61,59% | Curto prazo (2–10x) |
| `8` | 4.122 | R$ 1.266.801,58 | R$ 306,29 | 10,47% | 72,06% | Curto prazo (2–10x) |
| `4` | 6.882 | R$ 1.127.647,37 | R$ 163,64 | 9,32% | 81,38% | Curto prazo (2–10x) |
| `5` | 5.090 | R$ 928.837,73 | R$ 182,30 | 7,68% | 89,05% | Curto prazo (2–10x) |
| `6` | 3.800 | R$ 793.288,80 | R$ 208,54 | 6,56% | 95,61% | Curto prazo (2–10x) |
| `7` | 1.560 | R$ 290.643,18 | R$ 185,95 | 2,40% | 98,01% | Curto prazo (2–10x) |
| `9` | 618 | R$ 122.346,20 | R$ 197,97 | 1,01% | 99,02% | Curto prazo (2–10x) |


### 5. Performance Logística e Prazo Médio de Entrega por Estado

* **Regra de Negócio:** Considerados apenas pedidos entregues (`delivered`) com datas válidas (`IS NOT NULL`), cruzando `orders` e `customers` por `customer_id`. Calculado o prazo real (`order_delivered_customer_date - order_purchase_timestamp`) e a diferença face ao prazo prometido (`order_delivered_customer_date - order_estimated_delivery_date`) via `JULIANDAY` dentro da CTE `tab_sumario`.

* **Principais Insights:**

  * **Maior Tempo de Trânsito no Norte e Nordeste:** Estados mais distantes dos grandes centros de distribuição lideram o tempo médio total de entrega, com destaque para **RR** (**29,4 dias**), **AP** (**27,2 dias**), **AM** (**26,4 dias**) e **AL** (**24,5 dias**)
  * **Folga na Estimativa Prometida:** Mesmo nos estados com maior prazo real, a diferença média em relação à data estimada permanece negativa (ex.: **-16,6 dias** em RR, **-19,1 dias** em AP e **-20,1 dias** em AC), indicando que a malha logística embute margens de segurança conservadoras na promessa de entrega ao consumidor.

  ```sql
  WITH tab_sumario AS(
    SELECT
        t2.customer_state,
        COUNT(DISTINCT t1.order_id) AS qtde_pedidos, -- total de pedidos
        ROUND(AVG(JULIANDAY(t1.order_delivered_customer_date) - JULIANDAY(t1.order_purchase_timestamp)), 1) AS prazo_medio_dias, -- cálculo de media dos dias
        ROUND(AVG(JULIANDAY(t1.order_delivered_customer_date) - JULIANDAY(t1.order_estimated_delivery_date)), 1) AS diff_estimada_dias -- calculo media datas esperadas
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

#### Top 10 Estados com Maior Prazo Médio Real de Entrega

| Estado | Pedidos Entregues | Prazo Médio Real (dias) | Diferença vs. Estimada (dias) | Status Médio do Prazo |
| :---: | :---: | :---: | :---: | :--- |
| `RR` | 41 | 29,4 | -16,6 | Dentro ou antes do prazo |
| `AP` | 67 | 27,2 | -19,1 | Dentro ou antes do prazo |
| `AM` | 145 | 26,4 | -18,9 | Dentro ou antes do prazo |
| `AL` | 397 | 24,5 | -8,0 | Dentro ou antes do prazo |
| `PA` | 946 | 23,8 | -13,4 | Dentro ou antes do prazo |
| `MA` | 717 | 21,6 | -8,9 | Dentro ou antes do prazo |
| `SE` | 335 | 21,5 | -9,3 | Dentro ou antes do prazo |
| `CE` | 1.279 | 21,3 | -10,1 | Dentro ou antes do prazo |
| `AC` | 80 | 21,0 | -20,1 | Dentro ou antes do prazo |
| `PB` | 517 | 20,4 | -12,6 | Dentro ou antes do prazo |