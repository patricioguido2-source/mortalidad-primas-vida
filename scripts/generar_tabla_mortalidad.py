"""Genera una tabla de mortalidad SINTÉTICA con la ley de Gompertz-Makeham.

mu_x = A + B * c^x   (fuerza de mortalidad)
q_x  = 1 - exp(-(A + B * c^x * (c - 1) / ln c))   (probabilidad de muerte entre x y x+1)

Uso (desde la raíz del proyecto):  python scripts/generar_tabla_mortalidad.py
Salida: data/tabla_mortalidad.csv  y  sql/02_datos.sql (parte de la tabla)
Solo usa la biblioteca estándar de Python 3.8+.
"""
import math
from pathlib import Path

A, B, C = 0.0005, 0.00003, 1.10
OMEGA = 110
raiz = Path(__file__).resolve().parent.parent

filas = []
for x in range(OMEGA + 1):
    q = 1.0 if x == OMEGA else 1 - math.exp(-(A + B * C**x * (C - 1) / math.log(C)))
    filas.append((x, round(q, 10)))

(raiz / "data").mkdir(exist_ok=True)
with open(raiz / "data" / "tabla_mortalidad.csv", "w", encoding="utf-8") as f:
    f.write("edad,qx\n")
    for x, q in filas:
        f.write(f"{x},{q:.10f}\n")

valores = ",\n".join(f"({x},{q:.10f})" for x, q in filas)
(raiz / "sql" / "_insert_mortalidad.sql").write_text(
    "INSERT INTO tabla_mortalidad (edad, qx) VALUES\n" + valores + ";\n", encoding="utf-8")
print("Tabla generada con", len(filas), "edades")
