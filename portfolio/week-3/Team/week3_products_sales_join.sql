-- Tooted millel pole müügikirjed
SELECT
    p.product_name,
    p.category,
    p.subcategory,
    p.retail_price,
    s.sale_id
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
WHERE s.sale_id IS NULL;

-- Müümata toodete koguarv
SELECT COUNT(*) AS müümata_tooteid
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
WHERE s.sale_id IS NULL;

-- Kõige suurema müüguküibega tooted
SELECT
    p.product_name,
    p.category,
    p.subcategory,
    COUNT(s.sale_id) AS muuudud_kordi,
    SUM(s.total_price) AS kogumyyk
FROM products p
INNER JOIN sales s
    ON p.product_id = s.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory
ORDER BY kogumyyk DESC
LIMIT 10;

-- Suurima käibega kategooriad
SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS tooteid,
    COUNT(s.sale_id) AS muuke,
    SUM(s.total_price) AS kogumyyk
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY kogumyyk DESC;

-- Madala laoseisuga tooted
SELECT
    p.product_name,
    p.category,
    i.location,
    i.quantity_available,
    i.reorder_point,
    CASE
        WHEN i.product_id IS NULL THEN 'LAOSEIS PUUDUB'
        WHEN i.quantity_available <= i.reorder_point
            THEN 'TELLI JUURDE'
        ELSE 'OK'
    END AS staatus
FROM products p
LEFT JOIN inventory i
    ON p.product_id = i.product_id
ORDER BY i.quantity_available ASC;

-- Laoseisu uuendamise vajadus
WITH product_sales AS (
    SELECT
        product_id,
        COUNT(sale_id) AS muugikordi,
        SUM(total_price) AS kogumyyk
    FROM sales
    GROUP BY product_id
)
SELECT
    p.product_name,
    p.category,
    ps.muugikordi,
    ps.kogumyyk,
    i.location,
    i.quantity_available,
    i.reorder_point
FROM products p
INNER JOIN product_sales ps
    ON p.product_id = ps.product_id
INNER JOIN inventory i
    ON p.product_id = i.product_id
WHERE i.quantity_available <= i.reorder_point
ORDER BY ps.kogumyyk DESC
LIMIT 10;

-- Müümata tooted mis on laos
SELECT
    p.product_name,
    p.category,
    p.retail_price,
    i.quantity_available,
    (p.retail_price * i.quantity_available) AS kinni_olev_raha
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
LEFT JOIN inventory i
    ON p.product_id = i.product_id
WHERE s.sale_id IS NULL
    AND i.quantity_available > 0
ORDER BY kinni_olev_raha DESC;

-- Kõige suurme käibega tooted parandatud tükiline analüüs
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(s.quantity) AS muudud_tukkide_arv,
    SUM(s.total_price) AS kogumuuk
FROM products p
INNER JOIN sales s
    ON p.product_id = s.product_id
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY muudud_tukkide_arv DESC
-- ORDER BY kogumuuk DESC
LIMIT 10;

-- Kategooriate analüüs
SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS tooteid,
    SUM(s.quantity) AS muuke,
    SUM(s.total_price) AS kogumuuk
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
GROUP BY p.category
--ORDER BY kogumuuk DESC
ORDER BY muuke DESC;

-- Juurde tellitavad tooted ja millisesse lattu
SELECT
    COUNT(DISTINCT p.product_id) AS tooteid_tellimiseks,
    COUNT(DISTINCT i.location) AS ladusid,
    COUNT(*) AS tellimist_vajavaid_laokirjeid
FROM products p
LEFT JOIN inventory i
    ON p.product_id = i.product_id
WHERE i.quantity_available <= i.reorder_point;

-- Edasijõudnute ülesanne
SELECT
    p.product_name,
    p.category,
    p.retail_price,
    i.quantity_available,
    (p.retail_price * i.quantity_available) AS kinni_olev_raha
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
LEFT JOIN inventory i
    ON p.product_id = i.product_id
WHERE s.sale_id IS NULL
    AND i.quantity_available > 0
ORDER BY kinni_olev_raha DESC;

-- Mitu toodet ja mitmesse lattu tuleks juurde tellida
SELECT
    COUNT(DISTINCT p.product_id) AS tooteid_tellimiseks,
    COUNT(DISTINCT i.location) AS ladusid,
    COUNT(*) AS tellimist_vajavaid_laokirjeid
FROM products p
LEFT JOIN inventory i
    ON p.product_id = i.product_id
WHERE i.quantity_available <= i.reorder_point;

-- Tooted,  mida pole müüdud
SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.subcategory,
    p.retail_price
FROM products p
LEFT JOIN sales s
    ON p.product_id = s.product_id
WHERE s.sale_id IS NULL
ORDER BY p.product_name;


SELECT
    SUM(p.retail_price * i.quantity_available) AS laoseisu_vaartus
FROM products p
INNER JOIN inventory i
    ON p.product_id = i.product_id;

-- müümata toodete analüüs

-- edasi
WITH myymata_tooted AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.subcategory,
        p.retail_price
    FROM products p
    LEFT JOIN sales s
        ON p.product_id = s.product_id
    WHERE s.sale_id IS NULL
)
SELECT
    LOWER(TRIM(product_name)) AS toote_nimi,
    category,
    subcategory,
    retail_price,
    COUNT(*) AS kirjete_arv,
    STRING_AGG(product_id::TEXT, ', ') AS product_id_d
FROM myymata_tooted
GROUP BY
    LOWER(TRIM(product_name)),
    category,
    subcategory,
    retail_price
HAVING COUNT(*) > 1
ORDER BY kirjete_arv DESC;

-- Toodete duplikaadid
SELECT
    LOWER(TRIM(product_name)) AS toote_nimi,
    COUNT(*) AS kirjete_arv,
    STRING_AGG(product_id::TEXT, ', ') AS product_id_d
FROM products
GROUP BY LOWER(TRIM(product_name))
HAVING COUNT(*) > 1
ORDER BY kirjete_arv DESC;

-- duplikaatsete toodete andmed
SELECT *
FROM products
WHERE LOWER(TRIM(product_name)) IN (
    SELECT LOWER(TRIM(product_name))
    FROM products
    GROUP BY LOWER(TRIM(product_name))
    HAVING COUNT(*) > 1
)
ORDER BY LOWER(TRIM(product_name)), product_id;

-- kontrollime duplikaatide müüke
WITH duplikaadid AS (
    SELECT
        product_name,
        category,
        subcategory,
        supplier,
        cost_price,
        retail_price,
        eco_certified,
        created_at
    FROM products
    GROUP BY
        product_name,
        category,
        subcategory,
        supplier,
        cost_price,
        retail_price,
        eco_certified,
        created_at
    HAVING COUNT(*) > 1
)
SELECT
    p.product_name,
    p.product_id,
    COUNT(s.sale_id) AS muugikirjeid,
    COALESCE(SUM(s.quantity), 0) AS muudud_tukid,
    COALESCE(SUM(s.total_price), 0) AS kogumuuk
FROM products p
JOIN duplikaadid d
    ON p.product_name = d.product_name
    AND p.category = d.category
    AND p.subcategory = d.subcategory
    AND p.supplier = d.supplier
    AND p.cost_price = d.cost_price
    AND p.retail_price = d.retail_price
    AND p.eco_certified = d.eco_certified
    AND p.created_at = d.created_at
LEFT JOIN sales s
    ON p.product_id = s.product_id
GROUP BY p.product_name, p.product_id
ORDER BY p.product_name, p.product_id;