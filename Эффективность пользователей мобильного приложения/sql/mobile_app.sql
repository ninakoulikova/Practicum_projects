-- PostgreSQL | Учебная схема bi_practicum
-- Исходная логика сохранена. Расходы повторяются в строках одного канала за день.
-- Для итоговых расходов используйте pa_costs до соединения.

WITH ses_or AS (
    SELECT
        CAST(COALESCE(ord.event_dt, ses.session_start) AS date) AS event_dt,
        COALESCE(ord.user_id, ses.user_id) AS user_id,
        ord.order_id,
        COALESCE(ses.channel, 'N/A') AS channel,
        ord.revenue,
        device,
        AVG(
            DATE_PART('minute', session_end - session_start)
            + DATE_PART('hour', session_end - session_start) * 60
        ) AS session_length
    FROM bi_practicum.pa_orders ord
    FULL JOIN bi_practicum.pa_sessions ses
        ON ord.event_dt BETWEEN ses.session_start AND ses.session_end
        AND ord.user_id = ses.user_id
    GROUP BY
        CAST(COALESCE(ord.event_dt, ses.session_start) AS date),
        COALESCE(ord.user_id, ses.user_id),
        ord.order_id,
        COALESCE(ses.channel, 'N/A'),
        ord.revenue,
        device
)

SELECT
    COALESCE(ses_or.event_dt, pa_costs.dt) AS event_dt,
    session_length,
    order_id,
    user_id,
    COALESCE(ses_or.channel, pa_costs.channel) AS channel,
    COALESCE(pa_costs.ad_category, 'N/A') AS ad_category,
    device,
    pa_costs.costs,
    ses_or.revenue
FROM ses_or
FULL JOIN bi_practicum.pa_costs
    ON ses_or.channel = pa_costs.channel
    AND ses_or.event_dt = pa_costs.dt;
