[README.md](https://github.com/user-attachments/files/36253887/README.md)
# mortalidad-primas-vida# Proyecto 2 · Tabla de mortalidad y primas de seguros de vida en SQL

Calcula en **MySQL 8.0** la tabla de vida ($l_x$, $d_x$), las **funciones de conmutación**
($D_x, N_x, C_x, M_x$), primas netas de seguros de **vida entera** y **temporal**, reservas
matemáticas y el costo esperado de siniestros de una cartera, usando funciones de ventana.

> Enfoque profesional: **cálculo actuarial (vida)**.

## Contenido

| Carpeta / archivo | Descripción |
|---|---|
| `docs/documento_teorico.md` | Porqué, para qué y cómo: mortalidad, conmutación, principio de equivalencia |
| `scripts/generar_tabla_mortalidad.py` | Genera la tabla sintética de Gompertz-Makeham (Python 3.8+, sin librerías externas) |
| `data/tabla_mortalidad.csv` | Insumo: edad y $q_x$ (111 filas, edades 0–110) |
| `sql/01_esquema.sql` | Base `Actuarial_Vida`: parámetros, mortalidad, asegurados y pólizas (con `CHECK`) |
| `sql/02_datos.sql` | Parámetros (i = 5 %), tabla de mortalidad y 6 pólizas de ejemplo |
| `sql/03_vistas_conmutacion.sql` | Vistas con $l_x$, $D_x$, $N_x$, $M_x$ calculadas con `SUM() OVER` |
| `sql/04_calculos_actuariales.sql` | Esperanza de vida, probabilidades, primas únicas y niveladas, reserva, costo esperado |
| `sql/05_funciones_y_emision.sql` | Función `prima_anual_unitaria`, procedimiento transaccional `emitir_poliza`, índices |
| `sql/00_ejecutar_todo.sql` | Ejecuta todo en orden |

## Requisitos

- MySQL Server **8.0+** (funciones de ventana y `CHECK`).
- Cliente `mysql`, MySQL Workbench o DBeaver.
- *(Opcional)* Python 3.8+ para regenerar la tabla de mortalidad.

## Cómo ejecutarlo (paso a paso)

1. Clona el repositorio y entra a `sql/`:
   ```bash
   git clone https://github.com/<tu-usuario>/<nombre-del-repo>.git
   cd <nombre-del-repo>/sql
   ```
2. Ejecuta todos los scripts (pide contraseña):
   ```bash
   mysql -u root -p < 00_ejecutar_todo.sql
   ```
   Debe ejecutarse desde `sql/` (usa rutas relativas). El script `01` recrea la base `Actuarial_Vida`.
3. *(Opcional)* Regenerar los datos desde la raíz del proyecto:
   ```bash
   python scripts/generar_tabla_mortalidad.py
   ```
   Actualiza `data/tabla_mortalidad.csv`; después vuelve a insertar la tabla en `sql/02_datos.sql`.

## Resultados de referencia (i = 5 %)

| Concepto | Valor |
|---|---|
| Esperanza de vida abreviada a los 0 años | 76.51 |
| $_{20}p_{30}$ | 0.959390 |
| Prima anual nivelada, vida entera a los 65 (por 1 de suma) | 0.039541 |
| Prima anual temporal 20 años, edad 35 (por 1) | 0.002530 |
| Reserva a 10 años, vida entera emitida a los 50 ($S$ = 500,000) | \$80,019.34 |

Estos valores se verificaron de forma independiente con un cálculo en Python.

## Aviso sobre los datos

La tabla de mortalidad es **sintética** (ley de Gompertz-Makeham con A = 0.0005, B = 0.00003,
c = 1.10). Es adecuada para demostrar la metodología, **no** para tarificar. En un caso real se
usaría una tabla oficial (p. ej. las publicadas por la CNSF en México) sustituyendo `data/tabla_mortalidad.csv`.

## Autor

Jaime Patricio Guido Rivera
