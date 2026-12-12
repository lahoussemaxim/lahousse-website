# Lahousse — website

Een eenvoudige statische website (HTML + CSS) met drie pagina's en een admin panel om werken toe te voegen.

| Pagina | Bestand |
|---|---|
| home | `index.html` |
| output on canvas | `output-on-canvas.html` |
| design output | `design-output.html` |
| admin panel | `admin/` → `jouwsite/admin` |

Lokaal bekijken: dubbelklik op `index.html`.

---

## Hoe het werkt

- Alle inhoud (werken, bio, expo's) staat in `content/*.json`.
- Alle foto's staan in `images/`.
- `build.rb` maakt daar de drie HTML-pagina's van.
- Als je in het admin panel op **Publish** klikt, slaat het admin panel je wijziging op in GitHub. Netlify draait dan automatisch `build.rb` en zet de nieuwe versie online. Na ongeveer een minuut zie je het resultaat.

Je hoeft dus nooit zelf HTML aan te passen.

---

## Eenmalig: de site online zetten (± 30 minuten)

Alles is gratis, behalve straks je domeinnaam.

### 1. GitHub: hier wordt de site bewaard

1. Maak een account op <https://github.com>.
2. Klik rechtsboven op **+ → New repository**.
   - Naam: `lahousse-website`
   - Kies **Private** (of Public, allebei werkt).
   - Klik op **Create repository**.
3. Klik op de link **uploading an existing file**.
4. Open de map `website` op je computer, selecteer **alles wat erin zit** (niet de map zelf) en sleep het naar het venster. Klik op **Commit changes**.
5. Je GitHub-gebruikersnaam (`lahoussemaxim`) staat al in `admin/config.yml`. Maak je ooit een ander account aan, pas dan de regel `repo:` in dat bestand aan.

### 2. Netlify: dit is de hosting

1. Maak een account op <https://app.netlify.com> via **Sign up with GitHub**.
2. Klik op **Add new site → Import an existing project → GitHub** en kies `lahousse-website`.
3. De instellingen worden automatisch ingevuld (uit `netlify.toml`). Klik op **Deploy**.
4. Ga naar **Site configuration → Change site name** en kies bv. `lahousse`. Je site staat nu op `https://lahousse.netlify.app`.
   - Kies je een andere naam? Pas dan in `admin/config.yml` de twee regels `site_url` en `display_url` aan.

### 3. Inloggen op het admin panel mogelijk maken

1. Ga op GitHub naar **Settings → Developer settings → OAuth Apps → New OAuth App**.
   - Application name: `Lahousse admin`
   - Homepage URL: `https://lahousse.netlify.app`
   - Authorization callback URL: `https://api.netlify.com/auth/done`
   - Klik op **Register application**.
2. Kopieer de **Client ID**, klik daarna op **Generate a new client secret** en kopieer ook dat secret.
3. Ga in Netlify naar je site, dan **Site configuration → Access & security → OAuth → Install provider**, kies **GitHub** en plak de Client ID en het secret.
4. Surf naar `https://lahousse.netlify.app/admin` en klik op **Login with GitHub**. Klaar!

### 4. Later: je eigen domeinnaam koppelen

1. Koop een domein (bv. `lahousse.be`) bij Combell, one.com, Namecheap of rechtstreeks in Netlify.
2. Ga in Netlify naar **Domain management → Add a domain** en volg de stappen. Netlify toont welke DNS-instellingen je bij je domeinregistrar invult. Het HTTPS-certificaat komt automatisch.
3. Pas in `admin/config.yml` `site_url` en `display_url` aan naar je nieuwe domein. Pas ook de **Homepage URL** van je GitHub OAuth App aan. De callback URL blijft hetzelfde.

---

## Het admin panel gebruiken

Ga naar `jouwsite/admin` en log in met GitHub.

**Een schilderij toevoegen.** Ga naar **Website → output on canvas (art)** en klik op **Add works**. Vul titel en afmetingen in (bv. `40 x 50`; "cm" komt er automatisch bij) en kies een foto. Klik daarna bovenaan op **Publish → Publish now**.

**Verkocht.** Zet bij een schilderij het schuifje **Sold** aan of uit. Dan verschijnt of verdwijnt "– sold" naast de titel.

**Een tweeluik (dubbelwerk).** Vul ook het veld **Second photo** in. Die foto komt rechts te staan, naast de eerste.

**Een designwerk toevoegen.** Ga naar **design output** en klik op **Add works**. Vul titel, materialen en afmetingen in, met de hoofdfoto links en de detailfoto rechts.

**Volgorde veranderen.** Sleep een werk in de lijst naar boven of beneden. Nieuwe werken komen altijd bovenaan.

**Bio, Instagram of expo's aanpassen.** Ga naar **home (biography & exhibitions)**.

**Een werk verwijderen.** Open het werk in de lijst en klik op het kruisje.

### Tips voor foto's

- Snijd schilderijen strak bij tot op de rand van het doek. Een witte achtergrond is geen probleem, die valt weg tegen de achtergrond van de site.
- Gebruik `.webp` of `.jpg` van maximaal ongeveer 1600 pixels breed en liefst kleiner dan 1 MB. Zo laadt de site snel.
- De bestandsnaam maakt niet uit: titel en afmetingen vul je in het admin panel in.

---

## Problemen?

- **Login werkt niet:** kijk na of de gebruikersnaam in `admin/config.yml` klopt, en of de OAuth-provider in Netlify is ingesteld (stap 3).
- **Wijziging staat niet online:** kijk in Netlify bij **Deploys** of de laatste build gelukt is. Een build duurt meestal minder dan een minuut.
- **Lokaal opnieuw bouwen** (alleen nodig als je zelf een JSON-bestand aanpast): open Terminal in deze map en typ `ruby build.rb`.
