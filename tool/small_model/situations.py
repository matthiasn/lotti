"""Invented people and everyday jobs the note generator combines.

One line is one action, English | German. English opens with its verb and
German closes with it, because the wording judge reads the verb from there.
Every step fits every job of its domain. {person} is filled in later.
"""

_DOMAINS = """
# garden
Repair the garden gate | Gartentor reparieren
Paint the shed | Schuppen streichen
Build a raised bed | Hochbeet bauen
Replace the fence posts | Zaunpfosten austauschen
Clean the patio | Terrasse putzen
Plant the hedge | Hecke pflanzen
Install the rain barrel | Regentonne montieren
Repair the lawn mower | Rasenmäher reparieren
-
Buy gravel | Kies kaufen
Borrow a ladder from {person} | Leiter von {person} ausleihen
Measure the width | Breite messen
Order seeds | Samen bestellen
Ask {person} for gloves | {person} nach Handschuhen fragen
Check the weather forecast | Wetterbericht prüfen
Buy weatherproof varnish | Wetterfesten Lack kaufen
Rent a trailer | Anhänger mieten
Remove the weeds | Unkraut entfernen
# kitchen
Paint the kitchen | Küche streichen
Install the dishwasher | Spülmaschine montieren
Replace the tap | Wasserhahn austauschen
Clean the oven | Backofen putzen
Install the shelf | Regal montieren
Repair the fridge | Kühlschrank reparieren
Replace the worktop | Arbeitsplatte austauschen
Tidy the pantry | Vorratskammer aufräumen
-
Buy masking tape | Kreppband kaufen
Find the manual | Anleitung suchen
Call {person} about the water connection | {person} wegen des Wasseranschlusses anrufen
Measure the height | Höhe messen
Order a new filter | Neuen Filter bestellen
Compare prices | Preise vergleichen
Pack the glasses into boxes | Gläser in Kisten packen
Borrow a drill from {person} | Bohrmaschine von {person} ausleihen
Buy sponges | Schwämme kaufen
# car
Sell the old car | Altes Auto verkaufen
Replace the winter tyres | Winterreifen austauschen
Clean the camper van | Wohnmobil putzen
Repair the bicycle | Fahrrad reparieren
Register the trailer | Anhänger anmelden
Book the car inspection | Hauptuntersuchung buchen
Repair the scooter | Roller reparieren
Replace the car battery | Autobatterie austauschen
-
Photograph the scratches | Kratzer fotografieren
Find the service booklet | Serviceheft suchen
Call the garage | Werkstatt anrufen
Ask {person} for a quote | {person} nach einem Kostenvoranschlag fragen
Buy brake pads | Bremsbeläge kaufen
Check the oil level | Ölstand prüfen
Renew the insurance | Versicherung verlängern
Order a spare key | Ersatzschlüssel bestellen
Compare offers | Angebote vergleichen
# trip
Plan the hiking holiday | Wanderurlaub planen
Book the holiday flat | Ferienwohnung buchen
Plan the cycling tour | Radtour planen
Book the night train | Nachtzug buchen
Plan the city trip | Städtereise planen
Plan the camping trip | Campingurlaub planen
Book the ferry | Fähre buchen
Plan the ski holiday | Skiurlaub planen
-
Renew the passport | Reisepass verlängern
Ask {person} for the tent | {person} nach dem Zelt fragen
Print the tickets | Fahrkarten drucken
Reserve a table for {person} | Tisch für {person} reservieren
Buy sun cream | Sonnencreme kaufen
Compare routes | Routen vergleichen
Charge the camera | Kamera laden
Pack the first aid kit | Verbandskasten packen
Call the hostel | Herberge anrufen
# party
Plan the birthday party | Geburtstagsfeier planen
Plan the farewell party | Abschiedsfeier planen
Bake the wedding cake | Hochzeitstorte backen
Plan the summer party | Sommerfest planen
Plan the school reunion | Klassentreffen planen
Plan the barbecue | Grillabend planen
Plan the housewarming | Einweihungsfeier planen
Plan the games night | Spieleabend planen
-
Invite {person} | {person} einladen
Order drinks | Getränke bestellen
Book a band | Band buchen
Buy candles | Kerzen kaufen
Write the guest list | Gästeliste schreiben
Rent benches | Bierbänke mieten
Ask {person} for speakers | {person} nach Lautsprechern fragen
Print the invitations | Einladungen drucken
Choose the music | Musik aussuchen
# paperwork
Submit the tax return | Steuererklärung einreichen
Apply for parental allowance | Elterngeld beantragen
Cancel the gym membership | Fitnessvertrag kündigen
Renew the library card | Bibliotheksausweis verlängern
Submit the travel expenses | Reisekosten einreichen
Register the new address | Neue Adresse anmelden
Apply for the parking permit | Parkausweis beantragen
Submit the insurance claim | Schadensmeldung einreichen
-
Scan the receipts | Belege scannen
Call {person} about the deadline | {person} wegen der Frist anrufen
Find the contract number | Vertragsnummer suchen
Print the form | Formular drucken
Sign the letter | Brief unterschreiben
Copy the identity card | Personalausweis kopieren
Email {person} the bank statement | {person} den Kontoauszug mailen
Pay the fee | Gebühr bezahlen
Sort the invoices | Rechnungen aufräumen
# office
Prepare the quarterly report | Quartalsbericht vorbereiten
Plan the team workshop | Teamworkshop planen
Prepare the client presentation | Kundenpräsentation vorbereiten
Update the price list | Preisliste aktualisieren
Prepare the trade fair stand | Messestand vorbereiten
Write the job advert | Stellenanzeige schreiben
Plan the office move | Büroumzug planen
Update the staff handbook | Mitarbeiterhandbuch aktualisieren
-
Ask {person} for the sales figures | {person} nach den Verkaufszahlen fragen
Book a meeting room | Besprechungsraum buchen
Send {person} the draft | {person} den Entwurf schicken
Order business cards | Visitenkarten bestellen
Review the budget | Budget prüfen
Print the handouts | Handzettel drucken
Call the supplier | Lieferanten anrufen
Translate the summary | Zusammenfassung übersetzen
Choose the photos | Fotos aussuchen
# software
Repair the login page | Anmeldeseite reparieren
Update the website | Website aktualisieren
Publish the newsletter | Newsletter veröffentlichen
Test the booking app | Buchungsapp testen
Plan the server migration | Serverumzug planen
Repair the search function | Suchfunktion reparieren
Publish the podcast episode | Podcastfolge veröffentlichen
Update the online shop | Onlineshop aktualisieren
-
Back up the database | Datenbank sichern
Ask {person} for test accounts | {person} nach Testzugängen fragen
Write the release notes | Versionshinweise schreiben
Record a screen video | Bildschirmvideo aufnehmen
Email {person} the error log | {person} das Fehlerprotokoll mailen
Remove the old banner | Altes Banner entfernen
Check the loading time | Ladezeit prüfen
Upload the logo | Logo hochladen
Compare hosting plans | Hostingtarife vergleichen
# club
Plan the football tournament | Fussballturnier planen
Plan the choir concert | Chorkonzert planen
Clean the clubhouse | Vereinsheim putzen
Plan the flea market | Flohmarkt planen
Plan the annual meeting | Jahresversammlung planen
Prepare the theatre evening | Theaterabend vorbereiten
Plan the charity run | Spendenlauf planen
Prepare the chess evening | Schachabend vorbereiten
-
Call the town hall | Rathaus anrufen
Ask {person} for the hall key | {person} nach dem Hallenschlüssel fragen
Print the posters | Plakate drucken
Order medals | Medaillen bestellen
Invite the press | Presse einladen
Collect the donation box from {person} | Spendenbox bei {person} abholen
Write the programme | Programm schreiben
Count the chairs | Stühle zählen
Buy batteries for the microphone | Batterien für das Mikrofon kaufen
# health
Plan the marathon training | Marathontraining planen
Book the eye test | Sehtest buchen
Apply for the health course | Gesundheitskurs beantragen
Book the dental check | Zahnkontrolle buchen
Plan the meal prep | Essensplan planen
Book the vaccination | Impfung buchen
Plan the knee exercises | Knieübungen planen
Book the hearing test | Hörtest buchen
-
Find the vaccination card | Impfpass suchen
Call the health insurer | Krankenkasse anrufen
Ask {person} for a recommendation | {person} nach einer Empfehlung fragen
Collect the prescription | Rezept abholen
Buy running shoes | Laufschuhe kaufen
Write a symptom diary | Symptomtagebuch schreiben
Order vitamins | Vitamine bestellen
Cancel the massage | Massage absagen
Pay the invoice from {person} | Rechnung von {person} bezahlen
# pets
Build the rabbit hutch | Kaninchenstall bauen
Clean the aquarium | Aquarium putzen
Register the dog | Hund anmelden
Repair the bird house | Vogelhaus reparieren
Book the dog school | Hundeschule buchen
Install the cat flap | Katzenklappe montieren
Clean the horse stable | Pferdestall putzen
Repair the chicken coop | Hühnerstall reparieren
-
Buy straw | Stroh kaufen
Call the vet | Tierarzt anrufen
Order food bowls | Futternäpfe bestellen
Ask {person} for a transport box | {person} nach einer Transportbox fragen
Buy wire mesh | Maschendraht kaufen
Check the water temperature | Wassertemperatur prüfen
Send {person} the feeding times | {person} die Fütterungszeiten schicken
Buy a brush | Bürste kaufen
Find the chip number | Chipnummer suchen
# learning
Prepare the piano exam | Klavierprüfung vorbereiten
Submit the thesis | Abschlussarbeit einreichen
Prepare the language course | Sprachkurs vorbereiten
Write the seminar paper | Hausarbeit schreiben
Prepare the biology lecture | Biologievortrag vorbereiten
Prepare the driving test | Fahrprüfung vorbereiten
Prepare the maths lesson | Mathestunde vorbereiten
Write the application letter | Bewerbungsschreiben schreiben
-
Borrow a textbook from {person} | Lehrbuch von {person} ausleihen
Print the exercise sheets | Übungsblätter drucken
Ask {person} for feedback | {person} nach Rückmeldung fragen
Buy index cards | Karteikarten kaufen
Collect sources | Quellen suchen
Record the introduction | Einleitung aufnehmen
Reserve a study room | Lernraum reservieren
Download the slides | Folien herunterladen
Check the bibliography | Literaturverzeichnis prüfen
# moving
Plan the move | Umzug planen
Rent a storage unit | Lagerraum mieten
Clear the basement | Keller aufräumen
Paint the nursery | Kinderzimmer streichen
Assemble the wardrobe | Kleiderschrank bauen
Clear the attic | Dachboden aufräumen
Sell the sofa | Sofa verkaufen
Install the curtain rails | Gardinenstangen montieren
-
Order moving boxes | Umzugskartons bestellen
Ask {person} for the van | {person} nach dem Transporter fragen
Label the boxes | Kisten beschriften
Call the landlord | Vermieter anrufen
Buy wall plugs | Dübel kaufen
Cancel the electricity contract | Stromvertrag kündigen
Photograph the meter readings | Zählerstände fotografieren
Give {person} the spare keys | {person} die Ersatzschlüssel geben
Buy bubble wrap | Luftpolsterfolie kaufen
# craft
Build the bookshelf | Bücherregal bauen
Repair the rocking chair | Schaukelstuhl reparieren
Build the kite | Drachen bauen
Repair the wall clock | Wanduhr reparieren
Build the model railway | Modelleisenbahn bauen
Repair the sewing machine | Nähmaschine reparieren
Paint the picture frames | Bilderrahmen streichen
Build the bedside table | Nachttisch bauen
-
Buy sandpaper | Schleifpapier kaufen
Cut the boards | Bretter schneiden
Order wood glue | Holzleim bestellen
Ask {person} for the saw | {person} nach der Säge fragen
Draw a sketch | Skizze zeichnen
Buy small screws | Kleine Schrauben kaufen
Measure the depth | Tiefe messen
Send {person} the photos | {person} die Fotos schicken
Find the instructions | Bauplan suchen
"""


def _parse(text):
    domains = {}
    for block in text.strip().split("# ")[1:]:
        name, body = block.split("\n", 1)
        jobs, steps = body.split("\n-\n")
        domains[name] = tuple(
            [dict(zip(("en", "de"), line.split(" | "), strict=True)) for line in part.strip().splitlines()]
            for part in (jobs, steps)
        )
    return domains


DOMAINS = _parse(_DOMAINS)

# German forms work after "von", "nach" and as an object alike.
PEOPLE = {
    "en": "Nadia,Oliver,Mrs Okafor,Priyanka,Mr Halloran,Tessa,Dr Lindqvist,Marcus,Mrs Delacroix,Yuki,Mr Petrov,Imogen,"
    "Caleb,Mrs Adeyemi,Rowan,Mr Castellano,Freya,Dr Moreau,Hassan,Mrs Whitfield,Leonie,Mr Nakamura,Beatrix,Tobias".split(","),
    "de": "Annika,Bastian,Frau Demirel,Cornelius,Herrn Vogelsang,Dörte,Dr. Hallström,Emil,Frau Nowicki,Friederike,Herrn Achterberg,Gesine,"
    "Henrik,Frau Lindhorst,Ilka,Herrn Papadakis,Jannis,Dr. Sorokin,Kerstin,Frau Oyelaran,Lennart,Herrn Tiedemann,Marlene,Nuri".split(","),
}
