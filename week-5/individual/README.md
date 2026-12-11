# Week 5 - Power BI dashboard 

## Minu roll

Roll B: Turundus ja müügikanalid

#### Töö eesmärk

Analüüsida UrbanStyle'i müügikanaleid ja klientide registreerumisi Power BI abil. Eesmärk oli luua interaktiivne juhtimislaud, mis annab ülevaate olulisematest ärinäitajatest ning aitab teha andmepõhiseid otsuseid.

## Kasutatud tööriistad

- Supabase (PostgreSQL) – andmeallikas ja andmete ettevalmistamine
- Power BI Desktop – andmemudeli loomine, DAX-arvutused ja visualiseerimine
- Power Query – andmete importimine
- GitHub – töö dokumenteerimine ja portfoolio

## Andmete ettevalmistamine ja modelleerimine

Power BI-sse imporditi viis Supabase'i tabelit:

- sales
- customers
- products
- promotions
- web_logs

Kontrollisin tabelitevahelisi seoseid ning lõin ühise kalendritabeli ajapõhise analüüsi võimaldamiseks.

Kasutasin DAX-i funktsioone CALCULATE, DISTINCTCOUNT, USERELATIONSHIP ja AVERAGEX, et arvutada uute klientide registreerumisi ja nende kuu keskmist.

## Loodud juhtimislaud

### 1. Müügikäive kanalite lõikes

- Füüsilise poe ja veebipoe käibe võrdlus.
- Käibe suurusest sõltuv värvigradient.
- Valitud perioodi müügikäibe KPI.

### 2. Registreerunud klientide arv kuude lõikes

- Uute klientide registreerumise trend.
- Keskmise väärtuse võrdlusjoon.
- Kuu keskmise registreerumiste arvu KPI.

### 3. Interaktiivsus

- Aastate valik nuppfiltriga.
- Ühine kalendritabel erinevate kuupäevaväljade analüüsimiseks.
- Mõlemad graafikud ja KPI-d reageerivad valitud perioodile.

## Kujunduspõhimõtted

Kasutasin UrbanStyle'i värvipaletti:

- Türkiisroheline: #009B8D
- Tumesinine: #1A1A2E
- Valge taust: #FFFFFF
- Hele türkiisroheline: #B2E5DF


## Väljakutsed ja õpikogemus

Kõige keerulisemaks osutus ühise ajafiltri loomine müügiandmete ja klientide registreerumiste jaoks.

Probleemi lahendamiseks:

- Lõin kalendritabeli.
- Seadistasin aktiivsed ja mitteaktiivsed tabeliseosed.
- Kasutasin DAX-i funktsiooni USERELATIONSHIP().
- Lõin kuupõhise pideva ajatelje.

Lisaks sain praktilise kogemuse Power BI uuendatud visualiseeringute ja kujundusseadistustega.
