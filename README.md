# 📦 Late Deliveries in E-commerce with PostgreSQL | Atrasos de entrega no e-commerce com PostgreSQL

[English](#english) | [Português](#português)

## English

When an online order arrives late, the review score collapses. The question in this project is: **what exactly are customers punishing, and what should the company fix first?**

I analyzed **95,195 real deliveries** from Olist, a Brazilian marketplace, using PostgreSQL.

**Tools:** SQL (PostgreSQL), Python, Pandas and Matplotlib

### 🔍 Answer

**The survey reaches late customers before the package does.** In late orders, 64% of the reviews were answered while the customer was still waiting. Those reviews average 1.6 stars out of 5.

Comparing orders with **the same number of days late**, customers who already had the package gave **3.1**. The gap is 1.5 points (95% interval: 1.3 to 1.7).

![Score with and without the package](images/nota_antes_depois.png)

### ✅ What I would do

1. **Test a new survey date.** Send it only after delivery to half of the customers, chosen at random, and compare. Today the score mixes the product with the anger of still waiting.
2. **Contact the customer when the promised date passes.** That is when the bad review is written: the survey usually goes out two days later.
3. **Start with the São Paulo to Rio de Janeiro route.** It has the most late orders above what would be expected.
4. **Do not shorten the promised date yet.** I tested it, and it did not pay off (see below).

### 🗄️ What the SQL analysis showed

- **A broken promise hurts more than the wait.** Orders that took 22 to 28 days and arrived on time scored 4.0. Orders that took 8 to 14 days and arrived late scored 3.3.
- **Most delays start after the seller ships.** In 72% of late orders, the seller shipped on time. Even so, when the seller ships late, the risk goes from 5% to 21%.
- **Some routes are a lasting problem.** I chose ten routes using data up to February 2018 and checked them in the following six months. Seven stayed well above average, and three went back to normal.

![Broken promise or wait](images/promessa_ou_espera.png)

![Routes](images/rotas.png)

### 🧮 Can the company promise fewer days?

On average, Olist promised 24 days and delivered in 13, so it looks like there is room. But 1 in 20 orders takes 29 days or more, and the average hides that.

I simulated a new rule: each month, each route's promise is based on its previous six months, using only what was already known at the time.

| January to August 2018 | Average promise | Late orders |
|---|---|---|
| Real promise | 23.4 days | 7.8% |
| New rule, 88% of past orders covered | 22.0 days | 9.8% |
| New rule, 91% of past orders covered | 24.1 days | 7.6% |

**With a similar share of late orders, the new rule does not promise fewer days.** In 2017 it did worse than the real promise.

### 🧪 How I did it

1. **Raw:** five tables loaded exactly as Olist published them.
2. **Staging:** correct data types and one row per order, keeping the latest review.
3. **Tests:** seven checks for repeated keys, missing links, invalid values and lost rows. If one fails, the process stops.
4. **Marts:** one final table with one row per delivery.
5. **Analysis:** eight queries with CTEs, window functions, `FILTER`, `PERCENTILE_CONT` and `GROUPING SETS`.

All queries are in the [`sql`](sql) folder, and their results are in [`results`](results).

### ⚠️ Limitations

- The data shows association, not proof of cause. Unhappy customers may simply answer faster. That is why the first recommendation is a test.
- The orders are from September 2016 to August 2018 and are a sample published by Olist. The company may work differently today.
- I left out 1,275 delivered orders with more than one seller, because the delay could not be assigned to one of them, and 8 with no delivery date.
- "Seller shipped on time" does not prove the carrier was at fault. The data has no reason for each delay.
- The simulation does not measure how a different promise would change sales.

### ▶️ How to run

You need [PostgreSQL](https://www.postgresql.org/download/) and a database named `olist`.

```bash
pip install -r requirements.txt
# Windows PowerShell: $env:DATABASE_URL = "postgresql://postgres:PASSWORD@localhost:5432/olist"
export DATABASE_URL="postgresql://postgres:PASSWORD@localhost:5432/olist"
python run.py
python charts.py
```

`run.py` downloads the data from Olist's repository (about 60 MB), builds the tables, runs the tests and saves the results.

---

## Português

Quando uma compra online atrasa, a nota do cliente despenca. A pergunta deste projeto é: **o que o cliente está punindo, e o que a empresa deve corrigir primeiro?**

Analisei **95.195 entregas reais** da Olist, um marketplace brasileiro, com PostgreSQL.

**Ferramentas:** SQL (PostgreSQL), Python, Pandas e Matplotlib

### 🔍 Resposta

**A pesquisa chega ao cliente atrasado antes do pacote.** Nos pedidos com atraso, 64% das avaliações foram respondidas com o cliente ainda esperando. A nota média delas é 1,6 de 5.

Comparando pedidos com **o mesmo número de dias de atraso**, quem já estava com o pacote deu **3,1**. A diferença é de 1,5 ponto (intervalo de 95%: 1,3 a 1,7).

Os gráficos estão na [versão em inglês](#-answer), com textos nos dois idiomas.

### ✅ O que eu faria

1. **Testar outra data para a pesquisa.** Enviar só depois da entrega para metade dos clientes, escolhida por sorteio, e comparar. Hoje a nota mistura o produto com a raiva de ainda estar esperando.
2. **Avisar o cliente quando o prazo vencer.** É nessa hora que a nota ruim é escrita: a pesquisa costuma sair dois dias depois.
3. **Começar pela rota de São Paulo para o Rio de Janeiro.** É a que tem mais atrasos acima do esperado.
4. **Ainda não encurtar o prazo prometido.** Eu testei, e não compensou (veja abaixo).

### 🗄️ O que a análise em SQL mostrou

- **A promessa quebrada pesa mais do que a espera.** Pedidos que levaram de 22 a 28 dias e chegaram no prazo tiveram nota 4,0. Pedidos que levaram de 8 a 14 dias e atrasaram tiveram 3,3.
- **A maioria dos atrasos nasce depois que o vendedor envia.** Em 72% dos pedidos atrasados, o vendedor enviou no prazo. Mesmo assim, quando ele envia tarde, o risco vai de 5% para 21%.
- **Algumas rotas são um problema duradouro.** Escolhi dez rotas com dados até fevereiro de 2018 e conferi nos seis meses seguintes. Sete continuaram bem acima da média, e três voltaram ao normal.

### 🧮 Dá para prometer menos dias?

Em média, a Olist prometia 24 dias e entregava em 13, então parece que sobra espaço. Mas 1 em cada 20 pedidos leva 29 dias ou mais, e a média esconde isso.

Simulei uma regra nova: todo mês, o prazo de cada rota é calculado com os seis meses anteriores, usando só o que já se sabia na época.

| Janeiro a agosto de 2018 | Prazo médio prometido | Pedidos atrasados |
|---|---|---|
| Prazo real | 23,4 dias | 7,8% |
| Regra nova, cobrindo 88% dos pedidos passados | 22,0 dias | 9,8% |
| Regra nova, cobrindo 91% dos pedidos passados | 24,1 dias | 7,6% |

**Com uma parcela parecida de atrasos, a regra nova não promete menos dias.** Em 2017, ela foi pior do que o prazo real.

### 🧪 Como fiz

1. **Raw:** cinco tabelas carregadas exatamente como a Olist publicou.
2. **Staging:** tipos de dados corretos e uma linha por pedido, com a avaliação mais recente.
3. **Testes:** sete verificações de chaves repetidas, ligações faltando, valores inválidos e linhas perdidas. Se uma falhar, o processo para.
4. **Marts:** uma tabela final, com uma linha por entrega.
5. **Análise:** oito consultas com CTEs, funções de janela, `FILTER`, `PERCENTILE_CONT` e `GROUPING SETS`.

As consultas estão na pasta [`sql`](sql), e os resultados, em [`results`](results).

### ⚠️ Limites da análise

- Os dados mostram associação, e não prova de causa. Clientes irritados podem simplesmente responder mais rápido. Por isso a primeira recomendação é um teste.
- Os pedidos são de setembro de 2016 a agosto de 2018, em uma amostra publicada pela Olist. Hoje a empresa pode funcionar de outro jeito.
- Deixei de fora 1.275 pedidos entregues com mais de um vendedor, porque não dá para atribuir o atraso a um deles, e 8 sem data de entrega.
- "O vendedor enviou no prazo" não prova culpa da transportadora. A base não traz o motivo de cada atraso.
- A simulação não mede como um prazo diferente mudaria as vendas.

### ▶️ Como rodar

É preciso ter o [PostgreSQL](https://www.postgresql.org/download/) e um banco chamado `olist`.

```bash
pip install -r requirements.txt
# No PowerShell do Windows: $env:DATABASE_URL = "postgresql://postgres:SENHA@localhost:5432/olist"
export DATABASE_URL="postgresql://postgres:SENHA@localhost:5432/olist"
python run.py
python charts.py
```

O `run.py` baixa os dados do repositório da Olist (cerca de 60 MB), monta as tabelas, roda os testes e salva os resultados.

---

## 📚 Data source | Fonte dos dados

[olist/work-at-olist-data](https://github.com/olist/work-at-olist-data), published by Olist under the MIT License | publicado pela Olist com licença MIT.

## 👤 Contact | Contato

**Osni Filipo** | [LinkedIn](https://www.linkedin.com/in/osni-filipo/) | [GitHub](https://github.com/OsniFilipo)
