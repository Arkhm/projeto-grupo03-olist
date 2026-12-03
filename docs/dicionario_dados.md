# Dicionário de dados (versão inicial, CP1)

Tabela final: `dados/tratados/pedidos_integrado.csv` (1 linha por pedido, 99.441 linhas).

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| order_id | texto | olist_orders | Identificador do pedido (chave) |
| order_status | texto | olist_orders | Situação do pedido (delivered, canceled…) |
| order_purchase_timestamp | data/hora | olist_orders | Momento da compra |
| order_delivered_customer_date | data/hora | olist_orders | Entrega ao cliente |
| order_estimated_delivery_date | data | olist_orders | Data prometida de entrega |
| atraso_dias | inteiro | calculada | Entrega − data prometida, em dias (positivo = atrasou) |
| atrasado | booleano | calculada | `atraso_dias > 0` |
| review_score | inteiro (1–5) | olist_order_reviews | Nota da avaliação mais recente do pedido |
| customer_id | texto | olist_customers | Cliente do pedido |
| customer_unique_id | texto | olist_customers | Pessoa (repete quando o cliente volta a comprar) |
| customer_state | texto (UF) | olist_customers | UF do cliente |
| uf_nome | texto | IBGE | Nome da UF do cliente |
| regiao | texto | IBGE | Região do cliente |
| qtd_itens | inteiro | olist_order_items (agregado) | Itens no pedido |
| valor_produtos | decimal (R$) | olist_order_items (agregado) | Soma dos preços |
| valor_frete | decimal (R$) | olist_order_items (agregado) | Soma dos fretes |
| categoria / categoria_en | texto | olist_products + tradução | Categoria do 1º item (PT / EN) |
| seller_state / seller_regiao | texto | olist_sellers + IBGE | UF e região do vendedor do 1º item |

*Será completado nos próximos checkpoints, junto com o diagrama do fluxo.*
