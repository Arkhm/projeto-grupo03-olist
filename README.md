# Projeto Final — Pipeline de Dados: Grupo 3 · E-commerce (Olist)

Data Science · Engenharia de Software · UniEVANGÉLICA · 3ª VA

## Tema e pergunta-guia

**Tema:** e-commerce brasileiro, com pedidos reais do marketplace Olist (2016–2018). É o mesmo dataset do nosso trabalho de limpeza de dados (pilar: duplicidades).

**Pergunta-guia:** *o atraso na entrega derruba a nota da avaliação? Em quais estados e categorias?*

## Integrantes

| Nome | Matrícula |
|---|---|
| Jonatas Camargo Brandão | 2312616 |
| Juliano Aparecido Bernardo Quirino Junior | 2311420 |
| Kayran Henrique Reis Teixeira | 2310370 |
| Victor Hugo Aquino dos Santos | 2310096 |
| Wanderley Pereira de Souza Neto | 2313397 |

## Fontes de dados

| | Fonte | Publicador | Link | Formato | Data da coleta |
|---|---|---|---|---|---|
| **Principal** | Brazilian E-Commerce Public Dataset: pedidos (`olist_orders`), clientes (`olist_customers`), itens (`olist_order_items`) e avaliações (`olist_order_reviews`) | Olist | <https://github.com/olist/work-at-olist-data/tree/master/datasets> (o mesmo dataset está no [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)) | CSV | 02/12/2026 |
| **Nova 1** | Produtos (`olist_products_dataset.csv`) | Olist | <https://github.com/olist/work-at-olist-data/blob/master/datasets/olist_products_dataset.csv> | CSV | 02/12/2026 |
| **Nova 2** | Tradução das categorias (`product_category_name_translation.csv`) | Olist | <https://github.com/olist/work-at-olist-data/blob/master/datasets/product_category_name_translation.csv> | CSV | 02/12/2026 |
| **Nova 3** | Vendedores (`olist_sellers_dataset.csv`) | Olist | <https://github.com/olist/work-at-olist-data/blob/master/datasets/olist_sellers_dataset.csv> | CSV | 02/12/2026 |
| **Nova 4** | API de Localidades: UF → região | **IBGE** (publicador diferente) | <https://servicodados.ibge.gov.br/api/v1/localidades/estados> | JSON (API) | 02/12/2026 |

Todas as fontes são as sugeridas no enunciado para o Grupo 3 (demais CSVs do Olist + API de Localidades do IBGE). Os arquivos brutos estão em [`dados/brutos/`](dados/brutos/), e a resposta da API do IBGE foi salva em `dados/brutos/ibge_estados.json`.

**Chaves de junção:** `product_id`, `product_category_name`, `seller_id`, `customer_id`, `order_id` e UF (`customer_state` / `seller_state` × `sigla` do IBGE).

## Estrutura

```
projeto-grupo03/
├── README.md
├── requirements.txt
├── dados/
│   ├── brutos/        # CSVs da Olist + JSON da API do IBGE
│   ├── tratados/      # pedidos_integrado.csv e itens_integrado.csv
│   └── projeto.db     # CP2: banco SQLite (estados, pedidos, itens)
├── notebooks/
│   ├── 01_extracao_integracao.ipynb   # CP1: extração, limpeza, chaves e junções (merge, join, concat)
│   ├── 02_etl_sql.ipynb               # CP2: cria o projeto.db, valida a carga e roda as consultas
│   └── 03_eda_visualizacao.ipynb      # (CP3)
├── sql/consultas.sql                  # CP2: consultas Q1–Q6 da pergunta-guia
├── figuras/
└── docs/dicionario_dados.md
```

## Como rodar

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate | Bash/Zsh: source .venv/bin/activate | Fish: source .venv/bin/activate.fish
pip install -r requirements.txt
jupyter notebook notebooks/01_extracao_integracao.ipynb   # Kernel → Restart & Run All
jupyter notebook notebooks/02_etl_sql.ipynb               # depois do 01
```

O notebook 01 lê os arquivos de `dados/brutos/` com caminhos relativos e grava o resultado em `dados/tratados/`. O 02 lê `dados/tratados/`, recria `dados/projeto.db` e executa as consultas de `sql/consultas.sql`.

## Primeiros resultados (CP2)

Base: 95.824 pedidos entregues e avaliados.

| Entrega | Pedidos | Nota média | Notas 1 ou 2 |
|---|---|---|---|
| No prazo | 89.443 | 4,29 | 9,3% |
| Atrasado | 6.381 | 2,27 | 62,4% |

- **Sim, o atraso derruba a nota:** cerca de 2 pontos a menos. Com 8 dias ou mais de atraso, ~80% das notas são 1 ou 2.
- **Estados:** a taxa de atraso é maior no Nordeste (AL 20,8%, MA 17,1%, SE 15,0%) e menor em PR, SP e MG (~4–4,5%).
- **Categorias:** áudio (11,7%), casa_conforto (9,5%), móveis de escritório e bebês (8,0%) lideram em atraso.
- **Distância:** quando vendedor e cliente estão em regiões diferentes, a entrega leva 16,0 dias, contra 10,4 dias na mesma região.

## Status

- [x] **CP1:** fontes escolhidas, extraídas e limpas; chaves harmonizadas; junções (`merge` `left`/`inner`, `join` e `concat`) validadas com `indicator=True` e `validate=`; linhas antes/depois e registros sem par explicados.
- [x] **CP2:** banco SQLite com PK/FK/índices, carga validada (contagens, órfãos, `foreign_key_check`) e 6 consultas comentadas.
- [ ] CP3: perguntas, hipóteses e rascunho do painel
- [ ] Entrega final: resumo executivo e vídeo do pitch (link aqui)
