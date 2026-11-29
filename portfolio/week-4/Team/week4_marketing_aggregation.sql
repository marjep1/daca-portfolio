-- Turunduskanalite koondandmed perioodis 2023-2024
WITH kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN LOWER(TRIM(source)) IN ('google', 'google_ads')
                THEN 'google_ads'
            WHEN LOWER(TRIM(source)) IN ('google organic', 'google_organic')
                THEN 'google_organic'
            WHEN LOWER(TRIM(source)) IN ('fb', 'facebook', 'facebook ads',
                                         'facebook_ads', 'fb_ads')
                THEN 'facebook'
            WHEN LOWER(TRIM(source)) IN ('ig', 'instagram', 'instagram_ads',
                                         'ig_ads')
                THEN 'instagram'
            WHEN LOWER(TRIM(source)) = 'email_campaign'
                THEN 'email'
            ELSE LOWER(TRIM(source))
        END AS kanal_puhas
    FROM web_logs
    WHERE customer_id IS NOT NULL
      AND source IS NOT NULL
),
kliendi_kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN COUNT(DISTINCT kanal_puhas) = 1
                THEN MIN(kanal_puhas)
            ELSE 'mitu kanalit'
        END AS kanal
    FROM kanal
    GROUP BY customer_id
)
SELECT
    COALESCE(k.kanal, 'veebilogis puudub') AS kanal,
    COUNT(DISTINCT s.customer_id) AS klientide_arv,
    COUNT(*) AS muugikirjete_arv,
    ROUND(SUM(s.total_price), 2) AS muugitulu,
    ROUND(AVG(s.total_price), 2) AS keskmine_muugikirje
FROM sales s
LEFT JOIN kliendi_kanal k
    ON s.customer_id = k.customer_id
WHERE s.sale_date >= '2023-01-01'
  AND s.sale_date < '2025-01-01'
GROUP BY COALESCE(k.kanal, 'veebilogis puudub')
ORDER BY muugitulu DESC;

-- Müügikäibe kontroll
SELECT
    COUNT(*) AS muugikirjete_arv,
    COUNT(DISTINCT customer_id) AS klientide_arv,
    ROUND(SUM(total_price), 2) AS kogu_muugitulu
FROM sales
WHERE sale_date >= '2023-01-01'
  AND sale_date < '2025-01-01';

-- Müügitulu kliendi kohta perioodis 2023-2024
WITH kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN LOWER(TRIM(source)) IN ('google', 'google_ads')
                THEN 'google_ads'
            WHEN LOWER(TRIM(source)) IN ('google organic', 'google_organic')
                THEN 'google_organic'
            WHEN LOWER(TRIM(source)) IN ('fb', 'facebook', 'facebook ads',
                                         'facebook_ads', 'fb_ads')
                THEN 'facebook'
            WHEN LOWER(TRIM(source)) IN ('ig', 'instagram', 'instagram_ads',
                                         'ig_ads')
                THEN 'instagram'
            WHEN LOWER(TRIM(source)) = 'email_campaign'
                THEN 'email'
            ELSE LOWER(TRIM(source))
        END AS kanal_puhas
    FROM web_logs
    WHERE customer_id IS NOT NULL
      AND source IS NOT NULL
),
kliendi_kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN COUNT(DISTINCT kanal_puhas) = 1
                THEN MIN(kanal_puhas)
            ELSE 'mitu kanalit'
        END AS kanal
    FROM kanal
    GROUP BY customer_id
),
muugi_andmed AS (
    SELECT
        COALESCE(k.kanal, 'veebilogis puudub') AS kanal,
        s.customer_id,
        s.total_price
    FROM sales s
    LEFT JOIN kliendi_kanal k
        ON s.customer_id = k.customer_id
    WHERE s.sale_date >= '2023-01-01'
      AND s.sale_date < '2025-01-01'
),
kanali_muuk AS (
    SELECT
        kanal,
        COUNT(*) AS muugikirjete_arv,
        ROUND(SUM(total_price), 2) AS muugitulu
    FROM muugi_andmed
    GROUP BY kanal
    HAVING COUNT(*) > 10
),
kanali_kliendid AS (
    SELECT
        kanal,
        COUNT(DISTINCT customer_id) AS klientide_arv
    FROM muugi_andmed
    GROUP BY kanal
)
SELECT
    m.kanal,
    k.klientide_arv,
    m.muugikirjete_arv,
    m.muugitulu,
    ROUND(m.muugitulu / NULLIF(k.klientide_arv, 0), 2)
        AS muugitulu_kliendi_kohta
FROM kanali_muuk m
JOIN kanali_kliendid k
    ON m.kanal = k.kanal
ORDER BY muugitulu_kliendi_kohta DESC;

-- Müügikäibed ja kirjed kuude lõikes 2023-2024
WITH kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN LOWER(TRIM(source)) IN ('google', 'google_ads')
                THEN 'google_ads'
            WHEN LOWER(TRIM(source)) IN ('google organic', 'google_organic')
                THEN 'google_organic'
            WHEN LOWER(TRIM(source)) IN ('fb', 'facebook', 'facebook ads',
                                         'facebook_ads', 'fb_ads')
                THEN 'facebook'
            WHEN LOWER(TRIM(source)) IN ('ig', 'instagram', 'instagram_ads',
                                         'ig_ads')
                THEN 'instagram'
            WHEN LOWER(TRIM(source)) = 'email_campaign'
                THEN 'email'
            ELSE LOWER(TRIM(source))
        END AS kanal_puhas
    FROM web_logs
    WHERE customer_id IS NOT NULL
      AND source IS NOT NULL
),
kliendi_kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN COUNT(DISTINCT kanal_puhas) = 1
                THEN MIN(kanal_puhas)
            ELSE 'mitu kanalit'
        END AS kanal
    FROM kanal
    GROUP BY customer_id
),
muugi_andmed AS (
    SELECT
        COALESCE(k.kanal, 'veebilogis puudub') AS kanal,
        s.customer_id,
        s.sale_date,
        s.total_price
    FROM sales s
    LEFT JOIN kliendi_kanal k
        ON s.customer_id = k.customer_id
    WHERE s.sale_date >= '2023-01-01'
      AND s.sale_date < '2025-01-01'
)
SELECT
    kanal,
    DATE_TRUNC('month', sale_date)::date AS kuu,
    COUNT(*) AS muugikirjete_arv,
    COUNT(DISTINCT customer_id) AS klientide_arv,
    ROUND(SUM(total_price), 2) AS muugitulu
FROM muugi_andmed
GROUP BY
    kanal,
    DATE_TRUNC('month', sale_date)
ORDER BY
    kuu,
    muugitulu DESC;

-- Müügikanalite aastane võrdlus perioodis 2023-2024
WITH kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN LOWER(TRIM(source)) IN ('google', 'google_ads')
                THEN 'google_ads'
            WHEN LOWER(TRIM(source)) IN ('google organic', 'google_organic')
                THEN 'google_organic'
            WHEN LOWER(TRIM(source)) IN ('fb', 'facebook', 'facebook ads',
                                         'facebook_ads', 'fb_ads')
                THEN 'facebook'
            WHEN LOWER(TRIM(source)) IN ('ig', 'instagram', 'instagram_ads',
                                         'ig_ads')
                THEN 'instagram'
            WHEN LOWER(TRIM(source)) = 'email_campaign'
                THEN 'email'
            ELSE LOWER(TRIM(source))
        END AS kanal_puhas
    FROM web_logs
    WHERE customer_id IS NOT NULL
      AND source IS NOT NULL
),
kliendi_kanal AS (
    SELECT
        customer_id,
        CASE
            WHEN COUNT(DISTINCT kanal_puhas) = 1
                THEN MIN(kanal_puhas)
            ELSE 'mitu kanalit'
        END AS kanal
    FROM kanal
    GROUP BY customer_id
),
muugi_andmed AS (
    SELECT
        COALESCE(k.kanal, 'veebilogis puudub') AS kanal,
        s.customer_id,
        s.sale_date,
        s.total_price
    FROM sales s
    LEFT JOIN kliendi_kanal k
        ON s.customer_id = k.customer_id
    WHERE s.sale_date >= '2023-01-01'
      AND s.sale_date < '2025-01-01'
)
SELECT
    kanal,
    EXTRACT(YEAR FROM sale_date)::integer AS aasta,
    COUNT(DISTINCT customer_id) AS klientide_arv,
    COUNT(*) AS muugikirjete_arv,
    ROUND(SUM(total_price), 2) AS muugitulu,
    ROUND(AVG(total_price), 2) AS keskmine_muugikirje
FROM muugi_andmed
GROUP BY
    kanal,
    EXTRACT(YEAR FROM sale_date)
ORDER BY
    kanal,
    aasta;