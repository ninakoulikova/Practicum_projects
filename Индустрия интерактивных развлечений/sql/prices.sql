-- Дополнительная витрина для проверки цен. Одна строка на наблюдение цены.
-- Пропуски не приравниваются к бесплатным играм. Нулевые цены сохраняются.
SELECT g.game_id, g.title, g.release_date, g.platform, g.genres,
       g.developers, g.publishers, g.supported_languages,
       pr.price_id, pr.date_acquired, pr.rub AS rub_clean
FROM games AS g
JOIN prices AS pr ON pr.game_id = g.game_id
WHERE pr.rub IS NOT NULL;
