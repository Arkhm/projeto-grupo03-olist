# Dicionário de dados (CP1 → CP3)

Tabela final: `dados/tratados/pedidos_integrado.csv` (1 linha por pedido, 99.441 linhas).

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| order_id | texto | olist_orders | Identificador do pedido (chave) |
| order_status | texto | olist_orders | Situação do pedido (delivered, canceled…) |
| order_purchase_timestamp | data/hora | olist_orders | Momento da compra |
| order_approved_at | data/hora | olist_orders | Aprovação do pagamento |
| order_delivered_carrier_date | data/hora | olist_orders | Entrega à transportadora |
| order_delivered_customer_date | data/hora | olist_orders | Entrega ao cliente |
| order_estimated_delivery_date | data | olist_orders | Data prometida de entrega |
| atraso_dias | inteiro | calculada | Entrega − data prometida, em dias (positivo = atrasou) |
| atrasado | booleano | calculada | `atraso_dias > 0` |
| review_score | inteiro (1–5) | olist_order_reviews | Nota da avaliação mais recente do pedido |
| review_creation_date | data/hora | olist_order_reviews | Envio da pesquisa de avaliação ao cliente |
| customer_id | texto | olist_customers | Cliente do pedido |
| customer_unique_id | texto | olist_customers | Pessoa (repete quando o cliente volta a comprar) |
| customer_zip_code_prefix | texto (5 dígitos) | olist_customers | Prefixo do CEP do cliente (zero à esquerda restaurado) |
| customer_city | texto | olist_customers | Cidade do cliente |
| customer_state | texto (UF) | olist_customers | UF do cliente |
| uf_nome | texto | IBGE | Nome da UF do cliente |
| regiao | texto | IBGE | Região do cliente |
| qtd_itens | inteiro | olist_order_items (agregado) | Itens no pedido |
| valor_produtos | decimal (R$) | olist_order_items (agregado) | Soma dos preços |
| valor_frete | decimal (R$) | olist_order_items (agregado) | Soma dos fretes |
| categoria / categoria_en | texto | olist_products + tradução | Categoria do 1º item (PT / EN) |
| seller_state / seller_regiao | texto | olist_sellers + IBGE | UF e região do vendedor do 1º item |

Tabela de itens: `dados/tratados/itens_integrado.csv` (1 linha por item de pedido, 112.650 linhas).

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| order_id | texto | olist_order_items | Pedido do item (chave para `pedidos_integrado`) |
| order_item_id | inteiro | olist_order_items | Número sequencial do item dentro do pedido |
| product_id | texto | olist_order_items | Produto vendido (chave para produtos) |
| seller_id | texto | olist_order_items | Vendedor do item (chave para vendedores) |
| shipping_limit_date | data/hora | olist_order_items | Prazo para o vendedor despachar o item |
| price | decimal (R$) | olist_order_items | Preço do item |
| freight_value | decimal (R$) | olist_order_items | Frete do item |
| product_category_name | texto | olist_products | Categoria em português (`sem_categoria` quando ausente) |
| product_category_name_english | texto | tradução das categorias | Categoria em inglês (usa o nome em PT quando não há tradução) |
| product_name_length / product_description_length | inteiro | olist_products | Tamanho do nome e da descrição (colunas `lenght` renomeadas) |
| product_photos_qty | inteiro | olist_products | Quantidade de fotos do anúncio |
| product_weight_g | decimal (g) | olist_products | Peso do produto |
| product_length_cm / product_height_cm / product_width_cm | decimal (cm) | olist_products | Dimensões do produto |
| seller_zip_code_prefix | texto (5 dígitos) | olist_sellers | Prefixo do CEP do vendedor (zero à esquerda restaurado) |
| seller_city | texto | olist_sellers | Cidade do vendedor (minúsculas, sem acento) |
| seller_state | texto (UF) | olist_sellers | UF do vendedor |
| seller_uf_nome / seller_regiao | texto | IBGE | Nome da UF e região do vendedor |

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

## VIEW final (CP3): `vw_entregas_avaliadas`

Definida em `sql/view_final.sql` e criada pelo notebook 02. É a única fonte do notebook 03 e do painel: 1 linha por pedido entregue, com atraso medido e avaliado (95.824 linhas).

| Coluna | Tipo | Origem | Descrição |
|---|---|---|---|
| order_id | texto | pedidos | Pedido (único na VIEW) |
| order_purchase_timestamp | texto ISO | pedidos | Momento da compra |
| mes | texto `AAAA-MM` | calculada | Mês da compra |
| dias_ate_entregar | decimal | calculada | Entrega ao cliente − compra, em dias |
| atraso_dias / atrasado | decimal / 0-1 | pedidos | Como na tabela `pedidos` |
| review_score | inteiro (1–5) | pedidos | Nota da avaliação |
| uf / estado / regiao | texto | pedidos + estados (IBGE) | UF, nome e região do cliente |
| categoria | texto | pedidos | Categoria do 1º item |
| qtd_itens / valor_produtos / valor_frete | inteiro / R$ / R$ | pedidos | Como na tabela `pedidos` |
| seller_id / seller_state / seller_regiao | texto | itens (1º item) | Vendedor do 1º item, UF e região |
| product_weight_g | decimal (g) | itens (1º item) | Peso do produto do 1º item |

## Fluxo dos dados

Diagrama em imagem: [`fluxo_pipeline.png`](fluxo_pipeline.png).

![Fluxo do pipeline](fluxo_pipeline.png)

Versão em texto:

```
dados/brutos/                                   notebooks/01_extracao_integracao.ipynb
  olist_orders, customers, order_items,   ──►   limpeza, chaves, merge/join/concat
  order_reviews, products, sellers,                      │
  category_translation (CSV)                             ▼
  ibge_estados.json (API IBGE)                  dados/tratados/
                                                  pedidos_integrado.csv, itens_integrado.csv
                                                         │
                                                         ▼   notebooks/02_etl_sql.ipynb
                                                dados/projeto.db (SQLite)
                                                  estados ──< pedidos ──< itens
                                                  + VIEW vw_entregas_avaliadas
                                                  + consultas Q1–Q10 (sql/consultas.sql)
                                                         │
                                                         ▼   notebooks/03_eda_visualizacao.ipynb
                                                figuras/*.png + painel_rascunho.png
```
