{# Независимый датасет. Фильтр month_start принимает одно значение YYYY-MM-DD. #}
{% set months = filter_values('month_start', remove_filter=True) %}
WITH selected AS (
    SELECT month_start, month_start::date AS current_month
    FROM (
        SELECT TO_CHAR(m, 'YYYY-MM-DD') AS month_start
        FROM GENERATE_SERIES(
            TIMESTAMP '2007-01-01', TIMESTAMP '2024-12-01', INTERVAL '1 month'
        ) AS calendar(m)
    ) AS choices
    {% if months %}
    WHERE month_start IN {{ months | where_in }}
    {% else %}
    WHERE month_start = '2024-12-01'
    {% endif %}
),
releases AS (
    SELECT s.month_start, g.platform, g.game_id,
           CASE WHEN g.release_date >= s.current_month
                THEN 'current' ELSE 'previous' END AS period_key
    FROM selected AS s
    JOIN games AS g ON (
        (g.release_date >= s.current_month
         AND g.release_date < s.current_month + INTERVAL '1 month')
        OR
        (g.release_date >= s.current_month - INTERVAL '1 year'
         AND g.release_date < s.current_month - INTERVAL '1 year' + INTERVAL '1 month')
    )
)
-- Один игрок может установить несколько игр. Считаем его один раз за период.
SELECT r.month_start, r.platform,
       COUNT(DISTINCT CASE WHEN r.period_key = 'current' THEN pg.player_id END) AS players_now,
       COUNT(DISTINCT CASE WHEN r.period_key = 'previous' THEN pg.player_id END) AS players_year_ago
FROM releases AS r
LEFT JOIN players_games AS pg ON pg.game_id = r.game_id
GROUP BY r.month_start, r.platform
