-- Verificar si existe la moneda PEN(sol peruano)
SELECT 
    Id,
    Moneda,
    Sigla,
    Simbolo,
    Emisor
FROM Moneda
WHERE Sigla = 'PEN';

-- Insertar o actualizar cambios de moneda para PEN
INSERT INTO CambioMoneda (IdMoneda, Fecha, Cambio)
VALUES
    (112, '2026-03-01', 0.27),
    (112, '2026-03-02', 0.28),
    (112, '2026-03-03', 0.35)

ON CONFLICT (IdMoneda, Fecha)
DO UPDATE
SET Cambio = EXCLUDED.Cambio;

-- Verificar cambios registrados para PEN
SELECT 
    M.Sigla,
    M.Moneda,
    C.Fecha,
    C.Cambio
FROM CambioMoneda C
JOIN Moneda M
    ON C.IdMoneda = M.Id
WHERE M.Sigla = 'PEN'
ORDER BY C.Fecha;

-- Verificar cambios registrados en el rango de fechas
SELECT 
    M.Sigla,
    M.Moneda,
    COUNT(C.Id) AS cantidad_cambios,
    MIN(C.Fecha) AS primera_fecha,
    MAX(C.Fecha) AS ultima_fecha
FROM CambioMoneda C
JOIN Moneda M
    ON C.IdMoneda = M.Id
WHERE M.Sigla = 'PEN'
  AND C.Fecha BETWEEN '2026-03-01' AND '2026-03-31'
GROUP BY M.Sigla, M.Moneda;

-- Verificar que no existan registros duplicados
SELECT 
    IdMoneda,
    Fecha,
    COUNT(*) AS cantidad_registros
FROM CambioMoneda
WHERE IdMoneda = 112
GROUP BY IdMoneda, Fecha
HAVING COUNT(*) > 1;

--Verificar los Id de las 4 monedas
SELECT 
    Id,
    Moneda,
    Sigla
FROM Moneda
WHERE Sigla IN ('PEN', 'EUR', 'USD', 'COP')
ORDER BY Sigla;

-- Insertar o actualizar cambios de moneda
INSERT INTO CambioMoneda (IdMoneda, Fecha, Cambio)
VALUES
    (35,  '2026-03-01', 4100.50), -- COP
    (49,  '2026-03-01', 0.92),    -- EUR
    (112, '2026-03-01', 0.27),    -- PEN
    (149, '2026-03-01', 1.00),    -- USD

    (35,  '2026-03-02', 4112.80),
    (49,  '2026-03-02', 0.93),
    (112, '2026-03-02', 0.28),
    (149, '2026-03-02', 1.00),

    (35,  '2026-03-03', 4098.40),
    (49,  '2026-03-03', 0.91),
    (112, '2026-03-03', 0.35),
    (149, '2026-03-03', 1.00)

ON CONFLICT (IdMoneda, Fecha)
DO UPDATE
SET Cambio = EXCLUDED.Cambio;

-- Verificar cambios registrados para las monedas seleccionadas
SELECT 
    M.Sigla,
    M.Moneda,
    C.Fecha,
    C.Cambio
FROM CambioMoneda C
JOIN Moneda M
    ON C.IdMoneda = M.Id
WHERE M.Sigla IN ('COP', 'EUR', 'PEN', 'USD')
  AND C.Fecha BETWEEN '2026-03-01' AND '2026-03-03'
ORDER BY M.Sigla, C.Fecha;

-- Verificar que no existan registros duplicados
SELECT 
    M.Sigla,
    C.Fecha,
    COUNT(*) AS cantidad_registros
FROM CambioMoneda C
JOIN Moneda M
    ON C.IdMoneda = M.Id
WHERE M.Sigla IN ('COP', 'EUR', 'PEN', 'USD')
  AND C.Fecha BETWEEN '2026-03-01' AND '2026-03-03'
GROUP BY M.Sigla, C.Fecha
HAVING COUNT(*) > 1;

-- consultar una moneda que no exista
SELECT *
FROM Moneda
WHERE Sigla = 'BTC';

-- Insertar o actualizar moneda BTC
INSERT INTO Moneda (
    Moneda,
    Sigla,
    Simbolo,
    Emisor
)
VALUES (
    'Bitcoin',
    'BTC',
    '₿',
    'Blockchain'
)

ON CONFLICT (Moneda)
DO UPDATE
SET
    Sigla = EXCLUDED.Sigla,
    Simbolo = EXCLUDED.Simbolo,
    Emisor = EXCLUDED.Emisor;

-- Reiniciar secuencia de la tabla Moneda
SELECT setval(
    pg_get_serial_sequence('moneda', 'id'),
    (SELECT MAX(Id) FROM moneda)
);

-- Verificar moneda BTC
SELECT 
    Id,
    Moneda,
    Sigla,
    Simbolo,
    Emisor
FROM Moneda
WHERE Sigla = 'BTC';

-- Insertar o actualizar cambios diarios para los últimos 2 meses
INSERT INTO CambioMoneda (
    IdMoneda,
    Fecha,
    Cambio
)

SELECT
    M.Id,
    F.Fecha,

    CASE
        WHEN M.Sigla = 'COP' THEN 4000 + EXTRACT(DAY FROM F.Fecha) * 5
        WHEN M.Sigla = 'EUR' THEN 0.90 + EXTRACT(DAY FROM F.Fecha) * 0.001
        WHEN M.Sigla = 'PEN' THEN 0.25 + EXTRACT(DAY FROM F.Fecha) * 0.001
        WHEN M.Sigla = 'USD' THEN 1.00
    END AS Cambio

FROM Moneda M

CROSS JOIN (

    SELECT generate_series(
        '2026-03-01'::date,
        '2026-04-30'::date,
        interval '1 day'
    )::date AS Fecha

) F

WHERE M.Sigla IN ('COP', 'EUR', 'PEN', 'USD')

ON CONFLICT (IdMoneda, Fecha)
DO UPDATE
SET Cambio = EXCLUDED.Cambio;

-- Resumen de cambios registrados por moneda
SELECT 
    M.Sigla,
    M.Moneda,
    COUNT(C.Id) AS cantidad_cambios,
    MIN(C.Fecha) AS primera_fecha,
    MAX(C.Fecha) AS ultima_fecha
FROM CambioMoneda C
JOIN Moneda M
    ON C.IdMoneda = M.Id
WHERE M.Sigla IN ('COP', 'EUR', 'PEN', 'USD')
GROUP BY M.Sigla, M.Moneda
ORDER BY M.Sigla;