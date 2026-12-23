-- PostgreSQL. Реконструкция учебной витрины по скриншотам кейса.
-- Период относится к релизу игры. Верхняя граница не включается.
WITH games_base AS (
    SELECT game_id, release_date, title, platform, developers,
           publishers, genres, supported_languages
    FROM games
    WHERE release_date >= DATE '2023-01-01'
      AND release_date < DATE '2025-01-01'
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
LEFT JOIN achievements AS a ON a.game_id = g.game_id;
