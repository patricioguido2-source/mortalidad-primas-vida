-- Script 04: cálculos actuariales con consultas SQL
USE Actuarial_Vida;

-- 4.1 Esperanza de vida abreviada e_x = sum_{k>=1} l_{x+k} / l_x
SELECT a.edad,
       ROUND((SELECT SUM(b.lx) FROM vista_lx b WHERE b.edad > a.edad) / a.lx, 2) AS esperanza_vida_abreviada
FROM vista_lx a WHERE a.edad IN (0,20,40,60,80) ORDER BY a.edad;

-- 4.2 Probabilidad de que una persona de 30 años sobreviva 20 años: 20p30 = l50 / l30
SELECT ROUND(b.lx / a.lx, 6) AS p_sobrevivir_20_anios_desde_30
FROM vista_lx a JOIN vista_lx b ON a.edad = 30 AND b.edad = 50;

-- 4.3 Probabilidad de morir entre los 40 y los 50 años: (l40 - l50) / l40
SELECT ROUND((a.lx - b.lx) / a.lx, 6) AS p_morir_entre_40_y_50
FROM vista_lx a JOIN vista_lx b ON a.edad = 40 AND b.edad = 50;

-- 4.4 Primas netas por unidad de suma asegurada, para varias edades
--     A_x = Mx/Dx (prima única, vida entera)    ä_x = Nx/Dx (anualidad anticipada)
--     P_x = Mx/Nx (prima anual nivelada, vida entera)
SELECT edad,
       ROUND(Mx / Dx, 6) AS prima_unica_vida_entera,
       ROUND(Nx / Dx, 4) AS anualidad_anticipada,
       ROUND(Mx / Nx, 6) AS prima_anual_vida_entera
FROM vista_conmutacion WHERE edad IN (25,35,45,55,65) ORDER BY edad;

-- 4.5 Seguro temporal a 20 años: prima anual nivelada = (Mx - M_{x+20}) / (Nx - N_{x+20})
SELECT a.edad,
       ROUND((a.Mx - b.Mx) / (a.Nx - b.Nx), 6) AS prima_anual_temporal_20
FROM vista_conmutacion a JOIN vista_conmutacion b ON b.edad = a.edad + 20
WHERE a.edad IN (25,35,45,55) ORDER BY a.edad;

-- 4.6 Prima anual neta de cada póliza de la cartera (sin gastos ni recargos)
SELECT pv.id_poliza, s.nombre, pv.tipo, pv.plazo, pv.edad_emision, pv.suma_asegurada,
       ROUND(pv.suma_asegurada * CASE pv.tipo
            WHEN 'VIDA_ENTERA' THEN c.Mx / c.Nx
            ELSE (c.Mx - f.Mx) / (c.Nx - f.Nx) END, 2) AS prima_anual_neta
FROM polizas_vida pv
JOIN asegurados s ON s.id_asegurado = pv.id_asegurado
JOIN vista_conmutacion c ON c.edad = pv.edad_emision
LEFT JOIN vista_conmutacion f ON f.edad = pv.edad_emision + pv.plazo;

-- 4.7 Reserva matemática prospectiva de una vida entera emitida a los 50, al cumplirse t = 10 años
--     tV = S * (A_{x+t} - P_x * ä_{x+t})
SELECT ROUND(500000 * (b.Mx / b.Dx - (a.Mx / a.Nx) * (b.Nx / b.Dx)), 2) AS reserva_t10_vida_entera_50
FROM vista_conmutacion a JOIN vista_conmutacion b ON a.edad = 50 AND b.edad = 60;

-- 4.8 Capital en riesgo y costo esperado de siniestros del primer año de la cartera: sum S * q_x
SELECT ROUND(SUM(pv.suma_asegurada * m.qx), 2) AS costo_esperado_primer_anio
FROM polizas_vida pv JOIN tabla_mortalidad m ON m.edad = pv.edad_emision;
