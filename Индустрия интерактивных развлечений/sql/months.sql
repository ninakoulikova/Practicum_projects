-- Варианты для одиночного фильтра month_start. Формат совпадает с YoY.
SELECT TO_CHAR(m, 'YYYY-MM-DD') AS month_start
FROM GENERATE_SERIES(
    TIMESTAMP '2007-01-01', TIMESTAMP '2024-12-01', INTERVAL '1 month'
) AS months(m)
ORDER BY m DESC;
