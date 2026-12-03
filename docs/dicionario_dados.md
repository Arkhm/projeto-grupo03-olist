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

## Banco SQLite (CP2): `dados/projeto.db`

Criado por `notebooks/02_etl_sql.ipynb` a partir das tabelas tratadas. O arquivo é recriado do zero a cada execução.

```
estados (sigla PK) ──< pedidos (customer_state FK, seller_state FK)
pedidos (order_id PK) ──< itens (order_id FK)
```

| Tabela | Chave primária | Linhas | Origem |
|---|---|---|---|
| `estados` | `sigla` | 27 | API de Localidades do IBGE (`sigla`, `nome`, `regiao`) |
| `pedidos` | `order_id` | 99.441 | `pedidos_integrado.csv` (colunas da tabela acima) |
| `itens` | `order_id` + `order_item_id` | 112.650 | `itens_integrado.csv` (item, produto e vendedor) |

Diferenças de tipo em relação ao CSV:
- `atrasado` é `INTEGER` 0/1 (`AVG(atrasado)` = taxa de atraso) e fica **nulo** quando o pedido não foi entregue.
- Datas são `TEXT` no formato ISO `AAAA-MM-DD HH:MM:SS`, compatível com `julianday()` e `date()`.
- `review_score` tem `CHECK` entre 1 e 5.

Índices: `pedidos(order_status)`, `pedidos(customer_state)`, `pedidos(categoria)`, `itens(seller_id)` e `itens(product_id)`.

Base das análises da pergunta-guia: pedidos **entregues**, com atraso medido **e** avaliados (95.824 pedidos).

*Será completado no CP3, junto com o diagrama do fluxo.*
