SELECT * FROM cambiomoneda C
JOIN moneda M ON M.id = C.idmoneda
WHERE C.fecha = '2025-24'