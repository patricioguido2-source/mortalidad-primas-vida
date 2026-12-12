-- Script 03: columnas de conmutación mediante funciones de ventana
--   l_x = l_0 * prod_{k<x} (1 - q_k)     muertes (d_x) = l_x * q_x
--   D_x = v^x l_x    C_x = v^(x+1) d_x
--   N_x = sum_{k>=x} D_k    M_x = sum_{k>=x} C_k
USE Actuarial_Vida;

CREATE OR REPLACE VIEW vista_lx AS
SELECT t.edad, t.qx,
       p.radix * EXP(COALESCE(SUM(LN(1 - LEAST(t.qx, 0.9999999999)))
            OVER (ORDER BY t.edad ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0)) AS lx
FROM tabla_mortalidad t CROSS JOIN parametros p;

CREATE OR REPLACE VIEW vista_dx AS
SELECT l.edad, l.qx, l.lx, l.lx * l.qx AS muertes,
       POW(1/(1+p.tasa_interes), l.edad)     * l.lx        AS Dx,
       POW(1/(1+p.tasa_interes), l.edad + 1) * l.lx * l.qx AS Cx
FROM vista_lx l CROSS JOIN parametros p;

CREATE OR REPLACE VIEW vista_conmutacion AS
SELECT edad, qx, lx, muertes, Dx, Cx,
       SUM(Dx) OVER (ORDER BY edad DESC) AS Nx,
       SUM(Cx) OVER (ORDER BY edad DESC) AS Mx
FROM vista_dx;

-- Comprobación: l_0 = 100000 y la tabla se agota en la edad límite (MySQL no distingue d_x de D_x: la columna d_x se llama "muertes")
SELECT edad, ROUND(qx,6) qx, ROUND(lx,2) lx, ROUND(muertes,2) muertes FROM vista_conmutacion
WHERE edad IN (0,30,60,90,110) ORDER BY edad;
