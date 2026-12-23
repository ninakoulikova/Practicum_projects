{% set period = get_time_filter('release_date', remove_filter=True) %}
{% set platforms = filter_values('platform', remove_filter=True) %}
-- PostgreSQL. Реконструкция учебной витрины по скриншотам кейса.
-- Период относится к релизу игры. Верхняя граница не включается.
WITH games_base AS (
    SELECT game_id, release_date, title, platform, developers,
           publishers, genres, supported_languages
    FROM games
    WHERE 1 = 1
    {% if period.from_expr or period.to_expr %}
        {% if period.from_expr %}
        AND release_date >= {{ period.from_expr }}
        {% endif %}
        {% if period.to_expr %}
        AND release_date < {{ period.to_expr }}
        {% endif %}
    {% else %}
        AND release_date >= DATE '2023-01-01'
        AND release_date < DATE '2025-01-01'
    {% endif %}
    {% if platforms %}
        AND platform IN {{ platforms | where_in }}
    {% endif %}
)
SELECT
    g.game_id,
    g.release_date,
    g.title,
    g.platform,
    g.developers,
    g.publishers,
    g.genres,
    g.supported_languages,
    pr.date_acquired,  -- дата наблюдения цены
    COALESCE(pr.rub, 0) AS rub_clean,
    pg.player_id,
    -- Разделитель различает пары (1, 23) и (12, 3).
    -- Для игры без игрока оставляем NULL, чтобы не считать её установкой.
    CASE WHEN pg.player_id IS NOT NULL
         THEN CONCAT(pg.game_id, ':', pg.player_id)
    END AS install_id,
    a.achievement_id,
    a.title AS achievement_title,
    a.description,
    a.rarity,
    p.nickname,
    p.country
FROM games_base AS g
-- Несколько цен, игроков и наград дают все сочетания внутри игры.
-- Для статистики цен используйте отдельную выборку prices.sql.
LEFT JOIN prices AS pr ON pr.game_id = g.game_id
LEFT JOIN players_games AS pg ON pg.game_id = g.game_id
LEFT JOIN players AS p ON p.player_id = pg.player_id
LEFT JOIN achievements AS a ON a.game_id = g.game_id
