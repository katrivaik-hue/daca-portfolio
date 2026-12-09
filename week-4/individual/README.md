# Week 4 – SQL agregatsioonid
## Minu roll

Minu roll grupitöös oli Roll C: inventuuristatistika.

Analüüsisin:

- tootekategooriate sortimenti ja hinnataset;
- müüdud koguseid ja laoseisu kategooriate kaupa;
- laoseisu suhet müüdud kogustesse;
- kategooriate müügikatet ja müügikatte protsenti;
- suure laoseisu ja väikese müügiga tooteid;
- laoseisu suhet reorder point'iga;
- laoseisu ja inventory_movements andmete kooskõla.

## Peamised järeldused
Kõige suurema müügikatte annavad meeste riided (271 240 €) ja jalanõud (267 289 €), protsentuaalselt on suurima müügikattega aksessuaarid (34,9%). Tähelepanu vajavad suure laoseisu ja väikese müügiga tooted: TOP 10 toodete laoseis ületab senist müüdud kogust ligikaudu 177–296 korda ning reorder point'i kuni 137 korda. Täiendav andmekvaliteedi kontroll näitas, et laoseis ja registreeritud laoliikumised ei ole alati omavahel kooskõlas – näiteks toote 1301 laoseis on 10 374 tk, kuid registreeritud laoliikumiste netomuutus vaid +295 tk. Seetõttu tuleks enne varude juhtimise kohta lõplike järelduste tegemist kontrollida inventory ja inventory_movements andmete täielikkust ning seejärel üle vaadata suure laovaruga toodete juurdetellimine.

## Failid
- week4 inventuuristatistika, SQL päringud
- Tiimitöö slaid

