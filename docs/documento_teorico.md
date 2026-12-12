# Documento teórico y metodológico
## Mortalidad y primas de seguros de vida con SQL

**Autor:** Jaime Patricio Guido Rivera · **Gestor:** MySQL 8.0 · **Enfoque:** cálculo actuarial (vida)

---

## 1. ¿Por qué? (problemática y contexto)

El precio de un seguro de vida depende de la probabilidad de que el asegurado fallezca en cada
edad. Esa información vive en **tablas de mortalidad**, y los cálculos suelen hacerse en hojas de
cálculo desconectadas de los datos de la cartera, lo que genera errores, falta de trazabilidad y
dificultad para recalcular cuando cambia la tabla o la tasa técnica.

Llevar el cálculo a una **base de datos relacional** permite que tabla de mortalidad, parámetros
y pólizas convivan, que los cálculos sean auditables (cada resultado sale de una consulta) y que
la emisión de pólizas sea consistente gracias a restricciones y transacciones.

## 2. ¿Para qué? (objetivo e impacto)

**Objetivo general.** Calcular primas netas y reservas de seguros de vida entera y temporales
directamente en MySQL a partir de una tabla de mortalidad y una tasa de interés técnica.

**Objetivos específicos.**
1. Modelar mortalidad, parámetros, asegurados y pólizas con integridad referencial.
2. Obtener $l_x$, $d_x$ y las funciones de conmutación con funciones de ventana.
3. Calcular primas únicas y niveladas, esperanza de vida y probabilidades de supervivencia.
4. Calcular una reserva matemática prospectiva y el costo esperado de siniestros de la cartera.
5. Automatizar la emisión de pólizas con una función y un procedimiento transaccional.

**Impacto.** Un flujo reproducible y auditable de tarificación, donde cambiar la tabla o la tasa
recalcula todo sin tocar fórmulas manualmente.

## 3. ¿Cómo? (fundamento teórico y metodología)

### 3.1 Tabla de vida

Sea $q_x$ la probabilidad de que una persona de edad $x$ muera antes de cumplir $x+1$, y $l_0$ la
raíz (aquí 100,000). Entonces

$$l_{x+1}=l_x(1-q_x),\qquad d_x=l_x\,q_x,\qquad {}_np_x=\frac{l_{x+n}}{l_x}.$$

En SQL, $l_x=l_0\prod_{k<x}(1-q_k)=l_0\exp\!\big(\sum_{k<x}\ln(1-q_k)\big)$, que se implementa con
`SUM(LN(1-qx)) OVER (ORDER BY edad ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)`.

### 3.2 Modelo de mortalidad sintético

Se usa la ley de **Gompertz-Makeham**: $\mu_x=A+Bc^x$, con $q_x = 1-\exp\!\big(-\int_0^1\mu_{x+t}dt\big)$.
Con $A=0.0005$, $B=0.00003$, $c=1.10$ y edad límite $\omega=110$ ($q_{110}=1$). Se eligió una ley
paramétrica para que los datos sean de autoría propia, reproducibles y sin depender de tablas con licencia.

### 3.3 Funciones de conmutación

Con $v=1/(1+i)$ e $i=5\%$:

$$D_x=v^x l_x,\quad C_x=v^{x+1}d_x,\quad N_x=\sum_{k\ge x}D_k,\quad M_x=\sum_{k\ge x}C_k.$$

### 3.4 Principio de equivalencia y primas netas

La prima neta iguala el valor presente esperado de los pagos del asegurador con el de las primas:

| Concepto | Fórmula |
|---|---|
| Prima única, vida entera | $A_x=M_x/D_x$ |
| Anualidad anticipada vitalicia | $\ddot a_x=N_x/D_x$ |
| Prima anual nivelada, vida entera | $P_x=A_x/\ddot a_x=M_x/N_x$ |
| Prima anual nivelada, temporal $n$ años | $\dfrac{M_x-M_{x+n}}{N_x-N_{x+n}}$ |
| Esperanza de vida abreviada | $e_x=\sum_{k\ge1}l_{x+k}/l_x$ |
| Reserva prospectiva en $t$ (vida entera) | ${}_tV=S\,(A_{x+t}-P_x\,\ddot a_{x+t})$ |

La prima de una póliza es la prima unitaria por la suma asegurada $S$. Son primas **netas**:
no incluyen gastos, comisiones ni utilidad.

### 3.5 Metodología paso a paso

1. Definir el esquema y las restricciones (`sql/01_esquema.sql`).
2. Generar y cargar la tabla de mortalidad (`scripts/`, `sql/02_datos.sql`).
3. Construir las vistas $l_x \to D_x,C_x \to N_x,M_x$ (`sql/03_vistas_conmutacion.sql`).
4. Calcular indicadores con consultas (`sql/04_calculos_actuariales.sql`).
5. Encapsular la prima en una función y la emisión en un procedimiento transaccional (`sql/05_...`).
6. **Validación:** los resultados se compararon con un cálculo independiente en Python (coinciden a 6 decimales).

## 4. Resultados

Esperanza de vida abreviada al nacer: 76.51 años. Probabilidad de que una persona de 30 años
sobreviva 20 años: 0.9594. Prima anual de vida entera a los 65: 3.95 % de la suma asegurada.
Reserva a 10 años de una vida entera emitida a los 50 con $S$ = 500,000: \$80,019.34. Costo esperado
de siniestros del primer año de la cartera de ejemplo: \$17,033.98.

## 5. Limitaciones

- Tabla sintética: sirve para demostrar el método, no para tarificar un producto real.
- Primas netas y tasa de interés constante; no hay gastos, recargos, ni distinción por sexo o tabaquismo.
- Edades enteras: no se interpolan fracciones de año ni pagos fraccionados.
- Un único sistema de $q_x$; no se modelan mejoras de mortalidad en el tiempo.

## 6. Referencias

- Bowers, N. L., et al. (1997). *Actuarial Mathematics* (2.ª ed.). Society of Actuaries.
- Gerber, H. U. (1995). *Life Insurance Mathematics* (3.ª ed.). Springer.
- Oracle. (s. f.). *MySQL 8.0 Reference Manual: Window Functions*. https://dev.mysql.com/doc/refman/8.0/en/window-functions.html
