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

Meniul urmează limba ceasului: română sau engleză. Pentru alte limbi apare în engleză.

| Setare | Opțiuni |
|---|---|
| Rândul de sus 1 / 2 / 3 | orice câmp |
| Cerc | orice câmp |
| Inel de progres | Fără, Baterie, Pași, Body Battery, Minute intense (săptămână), Etaje urcate, Stres, Intensitate solară, Șansă de ploaie, Scor somn, Lumină rămasă |
| Aranjare jos | 3 coloane, 2 coloane, 3 rânduri, 2 rânduri, 1 valoare mare |
| Câmpul de jos 1 / 2 / 3 | orice câmp |
| Secunde | mereu, la ridicarea mâinii, niciodată |
| Economie baterie | nu, baterie sub 20%, mereu |
| Format oră | ca pe ceas, 24 de ore, 12 ore |
| Al doilea fus orar | UTC-12 ... UTC+14 (fără trecere automată la ora de vară) |
| Zero la oră (09:30) | da, nu |
| Temă | deschisă, închisă |
| Culoare cerc | inversă, ca ecranul |
| Grosime cifre | subțiri, normale, groase |
| Segmente stinse | da, nu |
| Linii despărțitoare | da, nu |
| Unități și bare | da, nu |
| Etichete | Text, Iconițe |
| Limba feței de ceas | Ca pe ceas, English, Română |

Câmpuri: Nimic; Ziua; Data; Ziua + data; Săptămâna; Puls; Pași; Pași, % din țintă; Distanță; Calorii; Etaje urcate; Minute intense (săptămână); Baterie %; Baterie, zile; Intensitate solară; Notificări; Alarme; Altitudine; Temperatură; Următorul răsărit / apus; Body Battery; Stres; Faza lunii; Conexiune telefon; Vreme + min/max; Minima / maxima azi; Temperatură resimțită; Șansă de ploaie; Umiditate; Vânt; Indice UV; Nori; Punct de rouă; Vremea mâine; Vremea peste 3 ore; Răsărit; Apus; Lumină rămasă; Presiune; Oxigen (SpO2); Respirație; Puls în repaus; VO2 max alergare; VO2 max bicicletă; Timp de recuperare; Status antrenament; Alergare pe săptămână; Bicicletă pe săptămână; Predicție 5K; Predicție 10K; Predicție semimaraton; Predicție maraton; Scor somn; Următorul eveniment; Pași rămași; Urcare azi; Etaje coborâte; Minute intense (azi); Bara de mișcare; Al doilea fus orar; Ziua din an; Temperatura ceasului.

## Bine de știut

- „--” înseamnă că ceasul nu are încă date pentru câmpul respectiv. Vremea, temperatura și răsăritul au nevoie de date meteo de la telefon.
- Predicțiile de cursă, statusul de antrenament, scorul de somn și VO2max apar doar dacă ceasul le-a calculat deja.
- Dacă secundele permanente consumă prea mult, ceasul le oprește singur în repaus.
- Valorile implicite se schimbă în `resources/settings/settings.xml`, în secțiunea `properties`.
- Cel mai economic: Secunde pe „La ridicarea mâinii” și Segmente stinse pe „Nu”.
