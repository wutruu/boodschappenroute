# Boodschappenroute

Een boodschappenlijst die zichzelf sorteert in de looproute van de supermarkt (nu: een gemiddelde Jumbo).
Werkt als installeerbare app op je telefoon, ook zonder internet.

Geen officiële app van Jumbo.

## Hoe het in elkaar zit

- `boodschappenroute.html` is de bron van de app.
- `maak-app.ps1` bouwt daaruit de map `docs`, die GitHub Pages online zet.
- `sw-bron.js` zorgt dat de app offline werkt en zichzelf bijwerkt.

## Bijwerken

```powershell
.\maak-app.ps1
git add -A
git commit -m "Beschrijving van de wijziging"
git push
```

Telefoons halen de nieuwe versie op zodra de app de volgende keer met internet opent.
