"""Gráficos e intervalo de confiança | Charts and confidence interval. Rode depois do run.py | Run after run.py."""
import os
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import psycopg2

ROOT = Path(__file__).parent
R, IMG = ROOT / "results", ROOT / "images"
IMG.mkdir(exist_ok=True)
BLUE, ORANGE, INK, GRID = "#2a78d6", "#d95926", "#3a3a38", "#e6e6e3"
plt.rcParams.update({"font.family": ["Inter", "DejaVu Sans"], "font.size": 11, "text.color": INK,
                     "axes.labelcolor": INK, "xtick.color": INK, "ytick.color": INK, "axes.edgecolor": "#b5b5b0",
                     "axes.spines.top": False, "axes.spines.right": False, "axes.axisbelow": True})


def save(fig, ax, title, name):
    ax.set_title(title, loc="left", fontweight="bold", fontsize=13, pad=14)
    fig.tight_layout()
    fig.savefig(IMG / name, dpi=160)
    plt.close(fig)


def survey_chart():
    d = pd.read_csv(R / "09_same_days_late.csv").query("sort_key <= 8 and n_before >= 20 and n_after >= 20")
    fig, ax = plt.subplots(figsize=(8, 4.4))
    for col, color, label in [("score_after_package", BLUE, "Já com o pacote\nWith the package"),
                              ("score_before_package", ORANGE, "Ainda sem o pacote\nStill without it")]:
        ax.plot(d.sort_key, d[col], color=color, lw=2, marker="o", ms=7, mec="white", mew=1.5)
        ax.text(8.15, d[col].iloc[-1], label, va="center", fontsize=10.5)
    ax.set(ylim=(1, 5), xlim=(1.8, 9.9), xticks=range(2, 9), yticks=range(1, 6),
           xlabel="Dias de atraso / Days late", ylabel="Nota média / Average score")
    ax.grid(axis="y", color=GRID)
    save(fig, ax, "Com o mesmo atraso, quem ainda espera o pacote dá nota bem menor\n"
                  "With the same delay, customers still waiting give much lower scores", "nota_antes_depois.png")


def promise_chart():
    d = pd.read_csv(R / "06_wait_or_broken_promise.csv")
    x = np.arange(len(d))
    fig, ax = plt.subplots(figsize=(8, 4.4))
    for off, col, color, label in [(-.2, "score_on_time", BLUE, "No prazo / On time"),
                                   (.2, "score_late", ORANGE, "Atrasado / Late")]:
        b = ax.bar(x + off, d[col], .37, color=color, label=label)
        ax.bar_label(b, fmt="%.1f", padding=2, fontsize=9.5)
    ax.set(ylim=(0, 5.6), yticks=range(6), xticks=x, xticklabels=d.days_to_deliver, ylabel="Nota média / Average score",
           xlabel="Dias até a entrega / Days to deliver")
    ax.grid(axis="y", color=GRID)
    ax.legend(frameon=False, ncol=2, loc="upper right", bbox_to_anchor=(1, 1.04))
    save(fig, ax, "A promessa quebrada pesa mais do que a espera\n"
                  "A broken promise hurts more than the wait", "promessa_ou_espera.png")


def routes_chart():
    d = pd.read_csv(R / "11_priority_routes.csv").iloc[::-1].reset_index(drop=True)
    con = psycopg2.connect(os.environ.get("DATABASE_URL", "dbname=olist"))
    cur = con.cursor()
    cur.execute("SELECT 100 * AVG(is_late::int) FROM marts.deliveries WHERE purchase_date >= '2018-03-01'")
    avg = float(cur.fetchone()[0])
    con.close()
    fig, ax = plt.subplots(figsize=(8, 5))
    ax.hlines(d.index, d.late_pct_before, d.late_pct_after, color="#cfcfca", lw=2)
    ax.plot(d.late_pct_before, d.index, "o", color="#9a9a94", ms=8, label="Set 2017 a fev 2018 / Sep 2017 to Feb 2018")
    ax.plot(d.late_pct_after, d.index, "o", color=BLUE, ms=8, label="Mar a ago 2018 / Mar to Aug 2018")
    ax.axvline(avg, color=INK, lw=1, ls=(0, (4, 3)))
    ax.text(avg - .3, -.85, f"Média / Average: {avg:.1f}%", fontsize=9.5, ha="right")
    ax.set(yticks=d.index, yticklabels=d.route, xlim=(0, 30), ylim=(-1.2, 9.6),
           xlabel="Pedidos atrasados (%) / Late orders (%)")
    ax.grid(axis="x", color=GRID)
    ax.legend(frameon=False, loc="upper center", bbox_to_anchor=(.5, -.14), ncol=2, fontsize=9.5)
    save(fig, ax, "Sete das dez rotas escolhidas continuaram bem acima da média\n"
                  "Seven of the ten chosen routes stayed well above average", "rotas.png")


def confidence_interval(rounds=2000):
    """Sorteia de novo os pedidos em cada dia de atraso | Resamples the orders within each day of delay."""
    con = psycopg2.connect(os.environ.get("DATABASE_URL", "dbname=olist"))
    cur = con.cursor()
    cur.execute("""SELECT delivered_date - promised_date, answered_date < delivered_date, review_score
                   FROM marts.deliveries WHERE is_late AND review_score IS NOT NULL ORDER BY order_id""")
    d = pd.DataFrame(cur.fetchall(), columns=["day", "before", "score"])
    con.close()
    rng, total, weight = np.random.default_rng(42), np.zeros(rounds), 0
    for _, g in d.groupby("day"):
        b, a = g.score[g.before].to_numpy(float), g.score[~g.before].to_numpy(float)
        if len(b) and len(a):
            gap = rng.choice(a, (rounds, len(a))).mean(1) - rng.choice(b, (rounds, len(b))).mean(1)
            total += gap * len(b)
            weight += len(b)
    low, high = np.percentile(total / weight, [2.5, 97.5])
    text = f"gap in points, 95% interval: {low:.2f} to {high:.2f}"
    (R / "09_confidence_interval.txt").write_text(text + "\n")
    print(text)


if __name__ == "__main__":
    survey_chart(), promise_chart(), routes_chart(), confidence_interval()
