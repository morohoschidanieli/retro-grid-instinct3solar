# Retro Grid pentru Garmin Instinct 3 Solar

Watch face retro digital, cu 22 de setări. Merge pe modelele Solar de 45 și 50 mm.

*[English version](README.md)*

![Retro Grid în patru configurații](docs/preview.png)

*Imagini generate, cu valori de exemplu.*

## Instalare

1. Instalează [VS Code](https://code.visualstudio.com) și, din Extensions, extensia **Monkey C** (de la Garmin).
2. Instalează **Connect IQ SDK Manager** de pe developer.garmin.com/connect-iq/sdk. Din el descarcă ultimul SDK și dispozitivul **Instinct 3 Solar**.
3. În VS Code deschide folderul `RetroGrid`.
4. Apasă `Ctrl+Shift+P` (`Cmd+Shift+P` pe Mac) și alege **Monkey C: Generate a Developer Key**. Faci asta o singură dată. Păstrează cheia și nu o trimite nimănui.
5. Testare: apasă `F5`. Pornește simulatorul.
6. Pentru ceas: `Ctrl+Shift+P` > **Monkey C: Build for Device** > `instinct3solar45mm`. Rezultă un fișier `.prg`.
7. Conectează ceasul prin USB și copiază fișierul `.prg` în `GARMIN/APPS`. Pe Mac s-ar putea să ai nevoie de o aplicație MTP, de exemplu OpenMTP.
8. Deconectează ceasul și alege fața „Retro Grid” din lista de watch faces.

## Personalizare

Direct pe ceas: în lista de watch faces, selectează Retro Grid și deschide opțiunea de personalizare.

Setările din aplicația Connect IQ de pe telefon sunt și ele pregătite, dar apar de obicei doar dacă fața e instalată prin magazinul Connect IQ (se poate și ca beta privată).

| Setare | Opțiuni |
|---|---|
| Sus, rândurile 1-3 | oricare din cele 62 de opțiuni |
| Cerc | oricare din cele 62 de opțiuni |
| Aranjare jos | 3 coloane, 2 coloane, 3 rânduri, 2 rânduri, 1 rând mare |
| Jos, câmpurile 1-3 | oricare din cele 62 de opțiuni (la 2 sau 1 se folosesc doar primele) |
| Inel cerc | fără, baterie, pași, Body Battery, minute intense, etaje, stres, intensitate solară, șansa de ploaie, scor somn, lumina rămasă |
| Secunde | mereu, la ridicarea mâinii, niciodată |
| Economie baterie | nu, baterie sub 20%, mereu |
| Fus pentru Ora 2 | UTC-12 ... UTC+14 (fără trecere automată la ora de vară) |
| Format oră | ca pe ceas, 24 ore, 12 ore |
| Zero la oră | da, nu |
| Temă | deschisă, închisă |
| Culoare cerc | inversă, ca ecranul |
| Grosime cifre | subțiri, normale, groase |
| Segmente stinse | da, nu |
| Linii despărțitoare | da, nu |
| Detalii sub valori | da, nu |
| Etichete | text, iconițe |
| Limba pe ecran | română, engleză |

Opțiuni, cu numele din meniu: Nimic, Ziua, Data, Ziua + data, Saptamana, Puls, Pasi, Pasi % din tinta, Distanta, Calorii, Etaje, Minute intense, Baterie %, Baterie zile, Intensitate solara, Notificari, Alarme, Altitudine, Temperatura, Rasarit / apus, Body Battery, Stres, Faza lunii, Telefon conectat, Vreme + min/max, Minima / maxima, Temperatura resimtita, Sansa de ploaie, Umiditate, Vant, Indice UV, Nori %, Punct de roua, Vremea maine, Vremea peste 3 ore, Rasarit, Apus, Lumina ramasa, Presiune, Oxigen SpO2, Respiratie, Puls in repaus, VO2max alergare, VO2max bicicleta, Timp recuperare, Status antrenament, Alergare / saptamana, Bicicleta / saptamana, Predictie 5K, Predictie 10K, Predictie semimaraton, Predictie maraton, Scor somn, Eveniment calendar, Pasi ramasi, Metri urcati, Etaje coborate, Minute intense azi, Bara de miscare, Ora 2 (alt fus), Ziua din an, Temperatura ceas.

## Bine de știut

- „--” înseamnă că ceasul nu are încă date pentru câmpul respectiv. Vremea, temperatura și răsăritul au nevoie de date meteo de la telefon.
- Predicțiile de cursă, statusul de antrenament, scorul de somn și VO2max apar doar dacă ceasul le-a calculat deja.
- Dacă secundele permanente consumă prea mult, ceasul le oprește singur în repaus.
- Valorile implicite se schimbă în `resources/settings/settings.xml`, în secțiunea `properties`.
- Cel mai economic: Secunde pe „La ridicarea mainii” și Segmente stinse pe „Nu”.
