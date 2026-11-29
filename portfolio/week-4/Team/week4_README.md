# Role D – Turunduskanalite analüüs

**Analüüsiperiood:** 01.01.2023–31.12.2024

## Eesmärk

Analüüsi eesmärk oli hinnata turunduskanalitega seotud müügitulemusi, võrreldes kanalite müügitulu, klientide arvu, müügikirjete arvu ja keskmist müügikirje väärtust. Lisaks uuriti kanalite tulemuste muutumist kuude ja aastate lõikes.

## Metoodika

Analüüsis kasutati kolme andmetabelit: `sales`, `customers` ja `web_logs`. Veebilogide allikavälja `source` väärtused standardiseeriti, kasutades SQL-i `LOWER()`, `TRIM()` ja `CASE WHEN` tingimusi.

Kuna ühe kliendi kohta võis veebilogides olla mitu erinevat turunduskanalit, määrati igale kliendile üks analüütiline kanal:
- ühe tuvastatud kanaliga klient määrati vastava kanali alla;
- mitme erineva kanaliga klient määrati kategooriasse „mitu kanalit“;
- klient, kellele ei leitud veebilogidest sobivat kanalit, määrati kategooriasse „veebilogis puudub“.

Selline lähenemine võimaldas vältida müügitulu mitmekordset arvestamist veebilogide ja müügiandmete ühendamisel.

## Peamised tulemused

### 1. Müügitulemused kanalite lõikes

Analüüsiperioodil oli kokku 9 411 müügikirjet ja 2 466 klienti. Kogu müügitulu oli 2 700 116,92 eurot.

Suurima müügitulu andsid mitme kanaliga kliendid: 2 022 777,45 eurot ehk ligikaudu 74,9% kogumüügitulust. See näitab, et suurem osa klientidest oli kokku puutunud rohkem kui ühe turunduskanaliga.

Üksikutest tuvastatud kanalitest oli suurima müügituluga Google Organic (84 590,13 eurot), millele järgnes Facebook (56 951,81 eurot).

### 2. Müügitulu kliendi kohta

Üksikutest turunduskanalitest oli suurim müügitulu kliendi kohta Google Ads'il – 1 623,87 eurot. Järgnesid TikTok (954,84 eurot) ja Email (944,29 eurot).

Google Ads'i tulemus oli teistest üksikutest kanalitest märgatavalt kõrgem, kuid selle kliendibaas oli väike – 20 klienti. Seetõttu tuleb tulemust tõlgendada ettevaatlikult.

### 3. Müügitulemuste muutus aastatel 2023–2024

2024. aastal kasvas kogu müügitulu võrreldes 2023. aastaga 19,1%, 1,23 miljonilt eurolt 1,47 miljoni euroni. Müügikirjete arv kasvas samal ajal 20,2%.

Kõige suurem müügitulu kasv üksikutest kanalitest toimus Google Ads'is (+150,4%) ja Instagramis (+104,1%). Facebooki müügitulu kasvas 27,0% ning Google Organic'i müügitulu 10,7%.

Emaili müügitulu vähenes 25,5% ja TikToki müügitulu 10,1%.

### 4. Kuupõhine müügitulu dünaamika

Kuupõhine analüüs näitas müügitulu kasvu 2024. aasta suvekuudel ning detsembris. Kõige suurema müügituluga kuu oli detsember 2024, mil müügitulu ulatus 170 623,28 euroni.

Mõlemal analüüsitud aastal oli detsember tugev müügikuu, mis võib viidata hooajalisusele.

## Järeldused

Analüüsi põhjal olid 2024. aasta positiivseima arenguga üksikud turunduskanalid Google Ads ja Instagram. Google Ads'i müügitulu kasvas kõige kiiremini ning Instagramis suurenesid nii klientide arv, müügikirjete arv kui ka keskmine müügikirje väärtus.

Emaili ja TikToki tulemused halvenesid. Google Organic'i puhul kasvas müügitulu vaatamata müügikirjete arvu vähenemisele, sest keskmine müügikirje väärtus suurenes.

Suur mitme kanaliga klientide osakaal näitab, et klientide ostuteekond hõlmab sageli mitut kanalit ning ühe konkreetse kanali mõju müügile ei ole võimalik nende andmete põhjal üheselt määrata.

## Analüüsi piirangud

Veebilogides puudus otsene seos konkreetse müügitehingu ja turunduskanali vahel. Seetõttu põhineb kanalite määramine kliendi veebikäitumisel ja kasutatud analüütilisel reeglil, mitte tõendatud müügitehingu omistamisel.

Samuti puudusid turunduskampaaniate kulude andmed. Seetõttu ei olnud võimalik arvutada turunduskampaaniate tegelikku ROI-d. Analüüsis hinnati müügitulemusi, mitte kampaaniate rahalist tasuvust.