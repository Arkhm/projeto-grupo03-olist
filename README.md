# Projeto Final — Pipeline de Dados: Grupo 3 · E-commerce (Olist)

Data Science · Engenharia de Software · UniEVANGÉLICA · 3ª VA

## Tema e pergunta-guia

**Tema:** e-commerce brasileiro, com pedidos reais do marketplace Olist (2016–2018). É o mesmo dataset do nosso trabalho de limpeza de dados (pilar: duplicidades).

**Pergunta-guia:** *o atraso na entrega derruba a nota da avaliação? Em quais estados e categorias?*

**Resposta curta:** sim. Um pedido atrasado perde cerca de **2 pontos** na nota (4,29 → 2,27). O atraso se concentra no **Nordeste** (AL, MA, SE), nas rotas **Sudeste → Nordeste**, em categorias como **áudio** e **casa_conforto** e em poucos vendedores.

## Vídeo do pitch

[Assistir ao pitch do Grupo 3 no Google Drive](https://drive.google.com/file/d/1EaLGDI76BQmfMUAVDi9e0nwHVHWDG3T9/view?usp=sharing)

## Entregáveis

| Entregável | Arquivo |
|---|---|
| Resumo executivo (1 página) | [`docs/resumo_executivo.pdf`](docs/resumo_executivo.pdf) |
| Slides do pitch | [`docs/pitch_slides.pdf`](docs/pitch_slides.pdf) |
| Painel final | [`figuras/painel_final.png`](figuras/painel_final.png) |
| Diagrama do fluxo do pipeline | [`docs/fluxo_pipeline.png`](docs/fluxo_pipeline.png) |
| Dicionário de dados | [`docs/dicionario_dados.md`](docs/dicionario_dados.md) |
| Consultas SQL | [`sql/consultas.sql`](sql/consultas.sql) e [`sql/view_final.sql`](sql/view_final.sql) |
| Banco SQLite | [`dados/projeto.db`](dados/projeto.db) (recriado pelo notebook 02) |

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
│   └── projeto.db     # banco SQLite (estados, pedidos, itens) + VIEW vw_entregas_avaliadas
├── notebooks/
│   ├── 01_extracao_integracao.ipynb   # extração, limpeza, chaves e junções (merge, join, concat)
│   ├── 02_etl_sql.ipynb               # cria o projeto.db, a VIEW final, roda as consultas e confere com Pandas
│   └── 03_eda_visualizacao.ipynb      # perguntas/hipóteses, EDA, antes e depois, painel final e recomendações
├── sql/
│   ├── consultas.sql                  # consultas Q1–Q10 da pergunta-guia
│   └── view_final.sql                 # VIEW vw_entregas_avaliadas (base do notebook 03)
├── figuras/                           # gráficos em PNG + painel_final.png
└── docs/
    ├── dicionario_dados.md
    ├── fluxo_pipeline.png             # diagrama do fluxo do pipeline
    ├── resumo_executivo.pdf
    └── pitch_slides.pdf
```

## Como rodar

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate | Bash/Zsh: source .venv/bin/activate | Fish: source .venv/bin/activate.fish
pip install -r requirements.txt
jupyter notebook notebooks/01_extracao_integracao.ipynb   # Kernel → Restart & Run All
jupyter notebook notebooks/02_etl_sql.ipynb               # depois do 01
jupyter notebook notebooks/03_eda_visualizacao.ipynb      # depois do 02
```

O notebook 01 lê os arquivos de `dados/brutos/` com caminhos relativos e grava o resultado em `dados/tratados/`. O 02 lê `dados/tratados/`, recria `dados/projeto.db`, cria a VIEW de `sql/view_final.sql` e executa as consultas de `sql/consultas.sql`. O 03 lê só a VIEW `vw_entregas_avaliadas` do banco e grava os gráficos em `figuras/`.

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

## Perguntas, hipóteses e painel (CP3)

**Público-alvo:** equipe de operações e logística da Olist.
**Big Idea:** *cumprir o prazo vale mais do que entregar rápido: um pedido atrasado perde ~2 pontos na nota, e o atraso se concentra em rotas Sudeste → Nordeste e em poucas categorias e vendedores.*

| # | Pergunta | Status |
|---|---|---|
| P1 | O atraso derruba a nota? | ✅ confirmada (4,29 × 2,27; 8+ dias de atraso → nota ≈ 1,7) |
| P2 | Norte e Nordeste atrasam mais? | ❔ inconclusiva (Nordeste 12,5% confirma; Norte 8,3% não) |
| P3 | Categorias atrasam diferente, mas a nota cai parecido? | ✅ confirmada (atraso de 4,2% a 11,7%; queda da nota de 1,4 a 2,5) |
| P4 | Vendedor e cliente em regiões diferentes atrasa mais? | ✅ confirmada (16,0 × 10,4 dias) |
| P5 | Picos de venda pioram o atraso? | ❔ inconclusiva (Black Friday 12%, mas o pior foi mar/2018 com 18,7%) |

Mais duas perguntas extras (peso do produto e pedidos com 2+ itens) estão no notebook 03.

## Recomendações (entrega final)

1. **Prometer o que dá para cumprir:** recalibrar a data prometida por rota com o histórico real. Chegar adiantado não sobe a nota; em fev–mar/2018 o prazo prometido encurtou enquanto a entrega ficou mais lenta, e o atraso chegou a 19%.
2. **Priorizar a rota Sudeste → Nordeste** (≈ 13% de atraso): estoque ou vendedores mais perto, ou transportadora alternativa.
3. **Acompanhar os 20 vendedores** que concentram ≈ 25% dos pedidos atrasados.
4. **Alertar nas categorias críticas** (áudio, casa_conforto, móveis de escritório, itens de 10 kg+).
5. **Medir o efeito** todo mês no painel (atraso e nota por rota e por vendedor).

**Limitações:** correlação não é causalidade; dados de 2016–2018 de um único marketplace; categoria, vendedor e peso vêm do 1º item do pedido; pedidos não entregues ficam fora da medida de atraso.

## Status

- [x] **CP1:** fontes escolhidas, extraídas e limpas; chaves harmonizadas; junções (`merge` `left`/`inner`, `join` e `concat`) validadas com `indicator=True` e `validate=`; linhas antes/depois e registros sem par explicados.
- [x] **CP2:** banco SQLite com PK/FK/índices, carga validada (contagens, órfãos, `foreign_key_check`) e 6 consultas comentadas.
- [x] **CP3:** 10 consultas (JOIN, LEFT JOIN, GROUP BY/HAVING, CASE, subconsulta, CTE, funções de janela), VIEW final `vw_entregas_avaliadas`, conferência da Q1 com Pandas; público-alvo, Big Idea, 5 perguntas com hipóteses e status, análises univariada e bivariada, gráficos em `figuras/` e rascunho do painel.
- [x] **Entrega final:** notebook 03 com 10 gráficos (barras, barras empilhadas, histograma, dispersão, boxplot, linha), exercício de antes e depois, painel final, recomendações e limitações; diagrama do pipeline; resumo executivo e slides do pitch em `docs/`.
- [x] Vídeo do pitch (link na seção [Vídeo do pitch](#vídeo-do-pitch))
