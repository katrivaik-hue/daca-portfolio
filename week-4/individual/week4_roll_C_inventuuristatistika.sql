--ÜLESANNE	Analüüsi tootekategooriaid, laoseisu ja müüdud vs laos suhteid. Kasuta GROUP BY, HAVING ja window functions, et leida probleemsed kategooriad.
--SISEND	Tabelid: products, sales
--VÄLJUND	3 SQL päringut + kokkuvõtlik tabel (kategooriate raport + soovitused)


--Kristi tahab juhatuse koosolekuks numbreid. Keskmine tellimusväärtus, top kategooriad, müügitrendid — KIIRESTI! Iga domeen peab andma oma koondnumbrid. Ma tahan näha GROUP BY, HAVING ja CTE-dega ehitatud raporteid

--1. Tootekategooriate koondandmed. Koosta ülevaade kategooriate kaupa:

SELECT
  p.category,
  COUNT(DISTINCT p.product_id) AS tooteid,
  ROUND(AVG(p.retail_price), 2) AS keskmine_hind,
  MIN(p.retail_price) AS min_hind,
  MAX(p.retail_price) AS max_hind
FROM products p
GROUP BY p.category
ORDER BY tooteid DESC;

--tulemus - Kõige rohkem on sortimendis meeste riideid: 82 erinevat toodet keskmise hinnaga 189,91 €. Järgnevad jalanõud 73 tootega, mille keskmine hind 214,10 €. 
--Laste- ja naisteriiete kategoorias on mõlemas 70 toodet ning aksessuaaride kategoorias 67 toodet. Kõrgeim keskmine hind on jalanõudel (214,10 €) ja madalaim laste riietel (85,30 €).

select * 
from inventory;

--nüüd vaatan, kui palju on olemasolevate toodete laoseis:

SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS tooteid,
    SUM(i.quantity_available) AS laoseis
FROM products p
LEFT JOIN inventory i 
    ON p.product_id = i.product_id
GROUP BY p.category
ORDER BY laoseis DESC;

--sain kõigi 5 kategooriale laoseisud tk-des

-- 2. Müüdud vs laos — kirjuta ise, ühendades products + sales: - GROUP BY category    - SUM(quantity) müüdud toodete kohta    - HAVING: kategooriad, kus müüdud > vali ise piir    
-- Lisa: keskmine müüdud kogus toote kohta

SELECT
    p.category,
    SUM(s.quantity) AS müüdud_tk
FROM products p
JOIN sales s
    ON p.product_id = s.product_id
GROUP BY p.category
HAVING SUM(s.quantity) > 1000
ORDER BY müüdud_tk DESC;

--siin sain müüdud tk arvu kategooriate kaupa

--vaatan, kui palju on keskmine müüdud kogus

SELECT
    p.category,
    SUM(s.quantity) AS müüdud_tk,
    ROUND(AVG(s.quantity), 2) AS keskmine_müüdud_kogus
FROM products p
JOIN sales s
    ON p.product_id = s.product_id
GROUP BY p.category
HAVING SUM(s.quantity) > 1000
ORDER BY müüdud_tk DESC;

--edasi vaatan kategooriate kaupa müüdud tk vs laos tk .

WITH muuk AS (
    SELECT
        product_id,
        SUM(quantity) AS myydud_tk
    FROM sales
    GROUP BY product_id
),
laoseis AS (
    SELECT
        product_id,
        SUM(quantity_available) AS laos_tk
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS tooteid,
    SUM(m.myydud_tk) AS myydud_tk,
    SUM(l.laos_tk) AS laos_tk
FROM products p
LEFT JOIN muuk m
    ON p.product_id = m.product_id
LEFT JOIN laoseis l
    ON p.product_id = l.product_id
GROUP BY p.category
ORDER BY myydud_tk DESC;

--arvutan mitu % on laoseis vs müüdud tk

WITH muuk AS (
    SELECT
        product_id,
        SUM(quantity) AS myydud_tk
    FROM sales
    GROUP BY product_id
),
laoseis AS (
    SELECT
        product_id,
        SUM(quantity_available) AS laos_tk
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.category,
    COUNT(DISTINCT p.product_id) AS tooteid,
    SUM(m.myydud_tk) AS myydud_tk,
    SUM(l.laos_tk) AS laos_tk,
    ROUND(
        SUM(l.laos_tk)::numeric / NULLIF(SUM(m.myydud_tk), 0) * 100,
        2
    ) AS laoseis_vs_myydud_protsent
FROM products p
LEFT JOIN muuk m
    ON p.product_id = m.product_id
LEFT JOIN laoseis l
    ON p.product_id = l.product_id
GROUP BY p.category
ORDER BY myydud_tk DESC;

--Järeldus: laoseis ületab müüki 15–25 korda. Tundub, et varutakse järgmiseks jääajaks. 

--Toodete järjestus kategooria sees — kasuta window function'i:

SELECT
  p.product_name,
  p.category,
  p.retail_price,
  ROW_NUMBER() OVER (
    PARTITION BY p.category
    ORDER BY p.retail_price DESC
  ) AS koht_kategoorias
FROM products p;

--vaatan, millised tooted on kõige kasumlikumad

SELECT
    p.category,
    SUM(s.quantity) AS myydud_tk,
    ROUND(SUM(s.quantity * p.retail_price), 2) AS myygitulu,
    ROUND(SUM(s.quantity * p.cost_price), 2) AS omahind,
    ROUND(
        SUM(s.quantity * (p.retail_price - p.cost_price)),
        2
    ) AS kasum
FROM products p
JOIN sales s
    ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY kasum DESC;

--siin sain tulemuseks müügikatte kategooriate kaupa.Siinkohal tulba pealkirjaks kasum

--nüüd uurin ka % kasumlikkust

SELECT
    p.category,
    SUM(s.quantity) AS myydud_tk,
    ROUND(SUM(s.quantity * p.retail_price), 2) AS myygitulu,
    ROUND(SUM(s.quantity * p.cost_price), 2) AS omahind,
    ROUND(
        SUM(s.quantity * (p.retail_price - p.cost_price)),
        2
    ) AS myygikate,
    ROUND(
        SUM(s.quantity * (p.retail_price - p.cost_price))
        / NULLIF(SUM(s.quantity * p.retail_price), 0)
        * 100,
        2
    ) AS myygikate_protsent
FROM products p
JOIN sales s
    ON p.product_id = s.product_id
GROUP BY p.category
ORDER BY myygikate DESC;

--millised tooted vajavad tähelepanu? Vaatan tooteod, mille laoseis on suur, kuid mida on võrreldes laoseisuga vähe müüdud.

WITH muuk AS (
    SELECT
        product_id,
        SUM(quantity) AS myydud_tk
    FROM sales
    GROUP BY product_id
),
laoseis AS (
    SELECT
        product_id,
        SUM(quantity_available) AS laos_tk
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    p.category,
    m.myydud_tk,
    l.laos_tk,
    ROUND(
        l.laos_tk::numeric / NULLIF(m.myydud_tk, 0) * 100,
        2
    ) AS laoseis_vs_myydud_protsent
FROM products p
LEFT JOIN muuk m
    ON p.product_id = m.product_id
LEFT JOIN laoseis l
    ON p.product_id = l.product_id
WHERE m.myydud_tk > 0
ORDER BY laoseis_vs_myydud_protsent DESC;

-- sain tulemuseks iga toote võrluse müüdud, laos vs laoseis vs müük % tulemuse

--edasi uurin top 10 kõige suurema % laovaruga toote reorder pointi

WITH muuk AS (
    SELECT
        product_id,
        SUM(quantity) AS myydud_tk
    FROM sales
    GROUP BY product_id
),
laoseis AS (
    SELECT
        product_id,
        SUM(quantity_available) AS laos_tk,
        SUM(reorder_point) AS reorder_point
    FROM inventory
    GROUP BY product_id
)

SELECT
    p.product_id,
    p.product_name,
    p.category,
    m.myydud_tk,
    l.laos_tk,
    l.reorder_point,
    ROUND(
        l.laos_tk::numeric / NULLIF(m.myydud_tk, 0) * 100,
        2
    ) AS laoseis_vs_myydud_protsent,
    ROUND(
        l.laos_tk::numeric / NULLIF(l.reorder_point, 0),
        2
    ) AS laoseis_vs_reorder_kordaja
FROM products p
JOIN muuk m
    ON p.product_id = m.product_id
JOIN laoseis l
    ON p.product_id = l.product_id
WHERE m.myydud_tk > 0
ORDER BY laoseis_vs_myydud_protsent DESC
limit 10;


--järeldus - Reorder point'i ja tegeliku laoseisu väga suur erinevus vajab täiendavat kontrolli, kuid olemasolevate andmete põhjal ei saa järeldada, et probleem tuleneb juurdetellimise protsessist.

select *
from inventory_movements;

--tekkis kahtlus, kas laoseisud on õiged. Vaatan inventory movements tabelit ja uurin kõige hullema laoseisuga toote (id 1301) liikumisi laost.

SELECT
    product_id,
    location,
    movement_type,
    quantity,
    timestamp,
    reference
FROM inventory_movements
WHERE product_id = 1301
ORDER BY timestamp;

SELECT
    product_id,
    location,
    movement_type,
    quantity,
    timestamp,
    reference
FROM inventory_movements
WHERE product_id = 1301
ORDER BY reference;

--edasi uurin, kas ühe PO referentsi esineb inventory_movements tabelis rohkem kui üks kord ja seda lattu arvele võtmise vaates

SELECT
    reference,
    COUNT(*) AS kordade_arv,
    SUM(quantity) AS kogus_kokku
FROM inventory_movements
WHERE movement_type = 'IN'
  AND reference LIKE 'PO-%'
GROUP BY reference
HAVING COUNT(*) > 1
ORDER BY kordade_arv DESC;

--tulemus - paljudel PO-del topelt IN võtmine

--edasi kontrollin, kas on reaalseid duplkaate, sest ühel PO-l võib olla osatarneid

SELECT
    reference,
    product_id,
    location,
    quantity,
    timestamp,
    COUNT(*) AS kordade_arv
FROM inventory_movements
WHERE movement_type = 'IN'
  AND reference LIKE 'PO-%'
GROUP BY
    reference,
    product_id,
    location,
    quantity,
    timestamp
HAVING COUNT(*) > 1
ORDER BY kordade_arv DESC;

--tulemus: Success. No rows returned. Et ehk reaalseid duplikaate meil pole. 

--kontrollin kogu sissetulekut vs väljaminekut ühe toote (1301) kohta

SELECT
    movement_type,
    COUNT(*) AS liikumisi,
    SUM(quantity) AS kogus
FROM inventory_movements
WHERE product_id = 1301
GROUP BY movement_type;

--tulemus annab kahtluse, et laoseis on vale ja lisan laoseisu ka kõrvele:

WITH laoseis AS (
    SELECT
        product_id,
        SUM(quantity_available) AS laos_tk
    FROM inventory
    GROUP BY product_id
)

SELECT
    im.movement_type,
    COUNT(*) AS liikumisi,
    SUM(im.quantity) AS kogus,
    l.laos_tk AS praegune_laoseis
FROM inventory_movements im
JOIN laoseis l
    ON im.product_id = l.product_id
WHERE im.product_id = 1301
GROUP BY im.movement_type, l.laos_tk
ORDER BY im.movement_type;

--Laoseis ja laoliikumiste ajalugu ei ole omavahel kooskõlas: toote praegune laoseis on 10 374 tk, kuid registreeritud liikumiste netomuutus on vaid +295 tk. See viitab sellele, et liikumiste ajalugu ei ole 
--täielik, tabelid kajastavad erinevaid perioode või laoseis sisaldab algsaldot, mida liikumiste tabelis ei ole.
