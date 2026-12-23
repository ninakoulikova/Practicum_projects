-- Выражения для сохранённых метрик Apache Superset.
-- Каждое выражение копируется отдельно, имя указано в комментарии.
-- Первые две метрики для prices или games, следующие семь для games.
-- rare_achievement_share уже выражена в процентах (0–100).
-- Последняя метрика для players_yoy, формат .1%, группировка month_start + platform.

-- median_rub_price
PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY rub_clean)

-- avg_rub_price
AVG(rub_clean)

-- achievement_amount
COUNT(DISTINCT achievement_id)

-- rare_achievement_share
100.0 * COUNT(DISTINCT CASE WHEN rarity = 'Platinum' THEN achievement_id END) / NULLIF(COUNT(DISTINCT achievement_id), 0)

-- developers_amount
COUNT(DISTINCT developers)

-- publishers_amount
COUNT(DISTINCT publishers)

-- games_amount
COUNT(DISTINCT game_id)

-- players_amount
COUNT(DISTINCT player_id)

-- installs_amount
COUNT(DISTINCT install_id)

-- players_yoy
1.0 * (MAX(players_now) - MAX(players_year_ago)) / NULLIF(MAX(players_year_ago), 0)
