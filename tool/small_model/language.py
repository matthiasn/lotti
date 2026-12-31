"""Reads what a transcript says, in English and German, without a model.

The checker and the scorer both decide through these functions: which dates,
durations and priorities were said, and whether two short wordings mean the
same action. Anything ambiguous ("next Friday", "a few hours") is reported as
vague instead of guessed.
"""

import calendar
import re
from datetime import date, timedelta

LANGUAGES = ("en", "de")

MONTHS = {
    "en": "january february march april may june july august september october november december".split(),
    "de": "januar februar märz april mai juni juli august september oktober november dezember".split(),
}
WEEKDAYS = {
    "en": "monday tuesday wednesday thursday friday saturday sunday".split(),
    "de": "montag dienstag mittwoch donnerstag freitag samstag sonntag".split(),
}

_EN_ONES = "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen".split()
_EN_TENS = {20: "twenty", 30: "thirty", 40: "forty", 50: "fifty", 60: "sixty", 70: "seventy", 80: "eighty", 90: "ninety"}
_EN_ORDINALS = "first second third fourth fifth sixth seventh eighth ninth tenth eleventh twelfth thirteenth fourteenth fifteenth sixteenth seventeenth eighteenth nineteenth".split()
_DE_ONES = "null eins zwei drei vier fünf sechs sieben acht neun zehn elf zwölf dreizehn vierzehn fünfzehn sechzehn siebzehn achtzehn neunzehn".split()
_DE_TENS = {20: "zwanzig", 30: "dreissig", 40: "vierzig", 50: "fünfzig", 60: "sechzig", 70: "siebzig", 80: "achtzig", 90: "neunzig"}
_DE_ORDINALS = {1: "erste", 3: "dritte", 7: "siebte", 8: "achte"}


def ordinal_words(day, language):
    """The spoken day of a month: 23 -> "twenty third" / "dreiundzwanzigsten"."""
    if language == "en":
        if day < 20:
            return _EN_ORDINALS[day - 1]
        tens, one = day // 10 * 10, day % 10
        return f"{_EN_TENS[tens]} {_EN_ORDINALS[one - 1]}" if one else _EN_TENS[tens][:-1] + "ieth"
    if day < 20:
        return _DE_ORDINALS.get(day, _DE_ONES[day] + "te") + "n"
    return _german_cardinal(day) + "sten"


def _german_cardinal(number):
    if number < 20:
        return _DE_ONES[number]
    tens, one = number // 10 * 10, number % 10
    prefix = {0: "", 1: "einund"}.get(one, _DE_ONES[one] + "und")
    return prefix + _DE_TENS[tens]


# "one" and "eins" stay words: "this one" is not a quantity.
_NUMBERS = {
    "en": {word: str(n) for n, word in enumerate(_EN_ONES) if n > 1}
    | {word: str(n) for n, word in _EN_TENS.items()},
    "de": {_german_cardinal(n): str(n) for n in range(2, 100)},
}
_ORDINALS = {
    "en": {word: n for n, word in enumerate(_EN_ORDINALS, 1)} | {"twentieth": 20, "thirtieth": 30},
    "de": {
        ordinal_words(n, "de")[:-1] + ending: n
        for n in range(1, 32)
        for ending in ("", "n", "r", "s")
    },
}


def words(text, language):
    """Lower-case words with spoken numbers as digits and ordinals as "23o"."""
    text = text.casefold().replace("’", "'").replace("e-mail", "email")
    raw = re.findall(r"\d+(?:st|nd|rd|th)\b|\d+[.,]\d+|[^\W_]+(?:'[^\W_]+)?", text)
    result = []
    for word in raw:
        ordinal = re.fullmatch(r"(\d+)(?:st|nd|rd|th)", word)
        value = _ORDINALS[language].get(word)
        if ordinal:
            word = f"{int(ordinal[1])}o"
        elif value:
            # "twenty third" arrives as two words; the parts add up.
            if language == "en" and value < 10 and result and result[-1] in ("20", "30"):
                value += int(result.pop())
            word = f"{value}o"
        elif language == "en" and word in _EN_ONES[1:10] and result and re.fullmatch(r"[2-9]0", result[-1]):
            word = str(int(result.pop()) + _EN_ONES.index(word))
        elif word in _NUMBERS[language]:
            word = _NUMBERS[language][word]
        result.append(word)
    return result


def _take(pattern, text, found):
    """Move every match out of the text, so a later pattern cannot reread it."""

    def consume(match):
        found.append(match)
        return " | "

    return re.sub(pattern, consume, text)


def _safe_date(year, month, day):
    try:
        return date(year, month, day)
    except ValueError:
        return None


def _month_end(year, month):
    return date(year, month, calendar.monthrange(year, month)[1])


def _upcoming(today, month, day, year=None):
    if year:
        return _safe_date(int(year), month, day)
    # Eight years reach the next 29 February from anywhere.
    options = (_safe_date(today.year + n, month, day) for n in range(9))
    return next((d for d in options if d and d >= today), None)


def next_weekday(today, index):
    """A weekday means its next occurrence after today."""
    return today + timedelta(days=(index - today.weekday() - 1) % 7 + 1)


_DATES = {
    "en": {
        "ignore": r"\btoday(?:'s| has) been\b|\btoday was\b|\b(?:last|every|each) (?:{wd})\b|\bnot today\b",
        "vague": r"\bnext (?:{wd}|week|month)\b|\b(?:{wd}) week\b|\bweek on (?:{wd})\b|\bthis week\b"
        r"|\bend of (?:the |this |next )?week\b|\bweekend\b|\b(?:mid|early|late|middle of|beginning of|start of) (?:{mo})\b"
        r"|\b(?:few|couple of|couple) (?:days|weeks|months)\b|\bend of next month\b",
        "day_month": r"\b(?:(?:{wd}) )?(?:the )?(\d{{1,2}})o? (?:of )?({mo})\b(?: (\d{{4}})\b)?",
        "month_day": r"\b(?:(?:{wd}) )?({mo}) (?:the )?(\d{{1,2}})o?\b(?: (\d{{4}})\b)?",
        "day_only": r"\b(?:by|on|before|until|till) (?:(?:{wd}) )?the (\d{{1,2}})o\b",
        "month_end": r"\bend of (?:the |this )?month\b",
        "named_month_end": r"\bend of ({mo})\b",
        "year_end": r"\bend of (?:the |this )?year\b",
        "in": r"\bin (\d+|a|an|one) (day|week)s?\b|\b(\d+|a|one) (day|week)s? from (?:now|today)\b",
        "after_tomorrow": r"\b(?:the )?day after tomorrow\b",
        "tomorrow": r"\btomorrow\b",
        "today": r"\b(?:today|tonight)\b",
    },
    "de": {
        "ignore": r"\b(?:letzte[nr]?|jede[nr]?) (?:{wd})\b|\bnicht heute\b|\btag heute\b|\bheute (?:war|lief|läuft)\b|\b(?:war|lief|läuft) heute\b"
        r"|\b(?:guten|am|heute|gestern|jeden|diesen|{wd}) morgen\b(?! (?:abend|mittag|nachmittag))",
        "vague": r"\bnächste[nrs]? (?:{wd}|woche|monats?)\b|\b(?:diese|dieser) woche\b|\b(?:{wd}) in (?:einer|\d+) wochen?\b"
        r"|\b(?:ende der|ende dieser) woche\b|\bwochenende\b|\b(?:mitte|anfang) (?:{mo})\b"
        r"|\b(?:paar|einigen|wenigen) (?:tagen?|wochen|monaten?)\b|\bende nächsten monats\b",
        "day_month": r"\b(?:(?:{wd}) )?(?:den |dem )?(\d{{1,2}})o? ({mo})\b(?: (\d{{4}})\b)?",
        "month_day": None,
        "day_only": r"\b(?:zum|am|bis|vorm|den) (?:(?:{wd}) (?:den |dem )?)?(\d{{1,2}})o\b(?! \d{{1,2}}o)",
        "month_end": r"\b(?:ende (?:des|dieses) monats|monatsende|ende monat)\b",
        "named_month_end": r"\bende ({mo})\b",
        "year_end": r"\b(?:ende (?:des|dieses) jahres|jahresende)\b",
        "in": r"\bin (\d+|eine[rm]) (tag|woche)(?:en|n)?\b|(?!)()()",
        "after_tomorrow": r"\bübermorgen\b",
        "tomorrow": r"\bmorgen\b",
        "today": r"\bheute\b",
    },
}


def resolve_date(form, today):
    """The day a short form means, or None. This arithmetic is left to code: small models get it wrong."""
    form = form.strip().lower() if isinstance(form, str) else ""
    if form in WEEKDAYS["en"]:
        return next_weekday(today, WEEKDAYS["en"].index(form))
    if form == "month end":
        return _month_end(today.year, today.month)
    if m := re.fullmatch(r"\+(\d{1,3})([dw])", form):
        return today + timedelta(days=int(m[1]) * (7 if m[2] == "w" else 1))
    if m := re.fullmatch(r"(?:(\d{4})-)?(\d\d)-(\d\d)", form):
        return _upcoming(today, int(m[2]), int(m[3]), m[1])
    if re.fullmatch(r"\d\d", form):
        options = (_safe_date(today.year + (today.month - 1 + n) // 12, (today.month - 1 + n) % 12 + 1, int(form)) for n in range(3))
        return next((d for d in options if d and d >= today), None)
    return None


def date_forms(text, today, language):
    """The short form of every date the text names, for `resolve_date`, and whether any is vague."""
    names = {"wd": "|".join(WEEKDAYS[language]), "mo": "|".join(MONTHS[language])}
    if language == "de":
        # "sonnabend" is Saturday; "der 12.3." is a date, not a decimal.
        text = re.sub(r"\bsonnabend\b", "samstag", text, flags=re.I)
        text = re.sub(
            r"\b(\d{1,2})\.\s?(1[0-2]|0?[1-9])\.(?:(\d{4}))?",
            lambda m: f"{m[1]} {MONTHS['de'][int(m[2]) - 1]} {m[3] or ''} ",
            text,
        )
    spoken = " ".join(words(text, language))
    if language == "de":  # "am fünfzehnten dritten"
        spoken = re.sub(
            r"\b(\d{1,2})o (1[0-2]|[1-9])o\b",
            lambda m: f"{m[1]} {MONTHS['de'][int(m[2]) - 1]}",
            spoken,
        )
    month = MONTHS[language].index
    day_form = lambda year, number, day: (f"{year}-" if year else "") + f"{number:02}-{int(day):02}"
    forms = []

    def take(name):
        nonlocal spoken
        pattern, found = _DATES[language][name], []
        if pattern:
            spoken = _take(pattern.format(**names), spoken, found)
        return found

    take("ignore")
    vague = bool(take("vague")) or bool(re.search(r"\d/\d", text))
    for m in take("day_month"):
        forms.append(day_form(m[3], month(m[2]) + 1, m[1]))
    for m in take("month_day"):
        forms.append(day_form(m[3], month(m[1]) + 1, m[2]))
    forms += [f"{int(m[1]):02}" for m in take("day_only")]
    for m in take("named_month_end"):
        number = month(m[1]) + 1
        forms.append(f"{_month_end(today.year + (number < today.month), number):%m-%d}")
    forms += ["month end" for _ in take("month_end")]
    forms += ["12-31" for _ in take("year_end")]
    for m in take("in"):
        count, unit = (m[1], m[2]) if m[1] else (m[3], m[4])
        forms.append(f"+{count if count.isdigit() else 1}{'w' if unit in ('week', 'woche') else 'd'}")
    for name, form in (("after_tomorrow", "+2d"), ("tomorrow", "+1d"), ("today", "+0d")):
        forms += [form for _ in take(name)]
    for m in re.finditer(rf"\b({names['wd']})\b", spoken):
        forms.append(WEEKDAYS["en"][WEEKDAYS[language].index(m[1])])
    return set(forms), vague


def find_dates(text, today, language):
    """Every date the text names, resolved from `today`, and whether any is vague."""
    forms, vague = date_forms(text, today, language)
    dates = {resolve_date(form, today) for form in forms}
    # A date that does not exist, such as 31 February, is as unusable as a vague one.
    return dates - {None}, vague or None in dates


# Ordered: a longer expression is consumed before the shorter one inside it.
_DURATIONS = {
    "en": (
        (r"\b(\d+|an|one) hours? and (?:a|1) half\b|\b(\d+|one) and a half hours\b", lambda n: n * 60 + 30),
        (r"\b(\d+|an|one) hours? (?:and )?(\d+) minutes?\b", None),
        (r"\b(?:3 quarters of an hour)\b", lambda n: 45),
        (r"\b(?:a )?quarter of an hour\b", lambda n: 15),
        (r"\bhalf an hour\b|\bhalf hour\b", lambda n: 30),
        (r"\b(\d+(?:[.,]\d+)?|an|one) hours?\b", lambda n: n * 60),
        (r"\b(\d+) (?:minutes?|mins?)\b", lambda n: n),
        # Only as a length: "hang on a minute" is none.
        (r"\b(?:takes?|taking|needs?) (?:me )?(?:just |only |about )?(?:one|a|1) minute\b", lambda _: 1),
    ),
    "de": (
        (r"\b(?:anderthalb|eineinhalb) stunden\b", lambda n: 90),
        (r"\b(zwei|drei|vier|fünf|sechs)einhalb stunden\b", lambda n: n * 60 + 30),
        (r"\b(\d+|eine|1) stunden? (?:und )?(\d+) minuten?\b", None),
        (r"\b(?:3viertel|dreiviertel) ?stunde\b", lambda n: 45),
        (r"\bviertel ?stunde\b", lambda n: 15),
        (r"\bhalbe stunde\b|\bhalben stunde\b", lambda n: 30),
        (r"\b(\d+(?:[.,]\d+)?|eine|einer|1) stunden?\b", lambda n: n * 60),
        (r"\b(\d+) minuten?\b", lambda n: n),
        (r"\b(?:dauert|dauern|brauche|braucht) (?:\w+ ){0,2}eine minute\b", lambda _: 1),
    ),
}
_VAGUE_DURATIONS = {
    "en": r"\b(?:few|couple of|couple|several) (?:hours|minutes)\b|\b\d+ (?:to|or) \d+ (?:hours|minutes)\b|\bone (?:to|or) \d+ hours\b",
    "de": r"\b(?:paar|einige|mehrere) (?:stunden|minuten)\b|\b(?:\d+|eine|eins|ein) (?:bis|oder) \d+ (?:stunden|minuten)\b|\bstündchen\b",
}


def find_minutes(text, language):
    """Every length of time the text names, in minutes, and whether any is vague."""

    def number(value):
        if value is None:
            return None
        spoken = _NUMBERS[language].get(value, value)
        return float(spoken.replace(",", ".")) if spoken[0].isdigit() else 1

    spoken, vague, minutes = " ".join(words(text, language)), [], set()
    spoken = _take(_VAGUE_DURATIONS[language], spoken, vague)
    for pattern, convert in _DURATIONS[language]:
        found = []
        spoken = _take(pattern, spoken, found)
        for match in found:
            groups = [number(g) for g in match.groups() if g is not None]
            value = groups[0] * 60 + groups[1] if convert is None else convert(*(groups or [None]))
            minutes.add(int(value) if value == int(value) else value)
    return minutes, bool(vague)


# Ordered: "not urgent" is read before "urgent".
_PRIORITIES = {
    "en": (
        ("P3", r"\b(?:not|isn't|nothing) (?:\w+ ){0,2}(?:urgent|important|priority)\b|\bno (?:rush|hurry)\b|\b(?:low|lowest) priority\b|\bpriority (?:is )?low\b"),
        ("P2", r"\b(?:medium|normal|average) priority\b|\bpriority (?:is )?(?:medium|normal)\b"),
        ("P0", r"\burgent(?:ly)?\b|\basap\b|\bas soon as possible\b|\bemergency\b|\b(?:top|highest) priority\b"),
        ("P1", r"\bhigh priority\b|\bpriority (?:is )?high\b|\bimportant\b"),
    ),
    "de": (
        ("P3", r"\bnicht (?:\w+ ){0,2}(?:dringend|eilig|wichtig)\b|\beilt (?:\w+ )?nicht\b|\b(?:keine|ohne) eile\b|\bhat (?:\w+ )?zeit\b|\b(?:niedrige|geringe|niedriger) priorität\b|\bpriorität (?:ist )?niedrig\b"),
        ("P2", r"\b(?:mittlere|normale|mittlerer|normaler) priorität\b|\bpriorität (?:ist )?(?:mittel|normal)\b"),
        ("P0", r"\bdringend\b|\beilig\b|\beilt\b|\bso schnell wie möglich\b|\bnotfall\b|\b(?:höchste|oberste) priorität\b"),
        ("P1", r"\b(?:hohe|hoher) priorität\b|\bpriorität (?:ist )?hoch\b|\bwichtig\b"),
    ),
}


def find_priorities(text, language):
    spoken, result = " ".join(words(text, language)), set()
    for priority, pattern in _PRIORITIES[language]:
        found = []
        spoken = _take(pattern, spoken, found)
        if found:
            result.add(priority)
    return result


_STOPWORDS = {
    "en": """a an the and or but so then also to of for from with at in on by before after until till about into onto up out off
        over under is are was were be been being am do does did done have has had will would shall should can could may might must
        need needs needed want wants gotta going go get gets getting got i i'm i've i'll i'd me my mine his her him hers we we're us our you your
        he she it it's its they them their this that that's these those there here what when where which who how if because
        as than just really like well okay ok um uh er hmm yeah yes oh right anyway maybe actually wait sorry let let's
        please some any all both each new again still already one ones thing things stuff mr mrs ms dr task note reminder
        remind remember make sure don't not no without never first next last finally later now soon today""",
    "de": """der die das den dem des ein eine einen einem einer eines und oder aber dann also auch zu zum zur von vom für mit
        bei beim im in ins am an ans auf aus um über unter vor nach bis ab durch gegen ist sind war waren sein bin bist wird
        werden wurde habe hab haben hat hatte muss müssen müsste soll sollte sollen will wollen kann können könnte darf
        möchte mag ich mir mich mein meine meinen meiner meinem wir uns unser unsere unseren du dir dich dein er sie es ihm
        ihn ihr ihre ihren sich man dies diese dieser diesen dieses da dort hier was wann wo wie wer welche wenn weil dass
        als nur noch mal schon ja nein ach äh ähm öh hm genau okay ok so halt eben eigentlich vielleicht doch bitte ganz
        einfach alle beide jede neu neue neuen neuer neues wieder bereits eins sache sachen ding dinge herr herrn frau dr
        aufgabe notiz nicht kein keine keinen ohne nie zuerst erst erstmal danach später jetzt bald heute denn wegen dafür damit""",
}
STOPWORDS = {language: frozenset(text.split()) for language, text in _STOPWORDS.items()}
_NEGATIONS = {
    "en": frozenset("not don't dont no without never cannot can't".split()),
    "de": frozenset("nicht kein keine keinen keiner ohne nie".split()),
}

# Words for the same action, the usual one first. English actions open with
# their verb and German ones close with it, so no wording needs annotating.
_ACTIONS = {
    "en": """buy get purchase bought grab pick|order|call phone ring|email mail write|send sent email mail
        repair fix mend|replace swap change|clean wash wipe scrub|tidy clear sort organize organise clean|paint repaint
        book reserve schedule arrange|ask|check inspect test verify look|measure|return bring take|compare
        collect fetch pick get|cancel|confirm|renew extend|remove take|install fit mount put set hang|write draft prepare
        prepare make write|print|plan organize organise arrange|pack|find search look|choose pick select decide|pay settle
        submit file send hand|update revise refresh|review read check|invite|build make assemble|borrow|sell
        photograph photo picture take|register enroll enrol sign|apply|move|reply respond answer|copy scan|scan copy
        book|translate|charge|backup back|download|upload|sign|cut trim|water|plant|empty clear|reserve book|clear tidy empty|sort organize organise tidy|assemble build|draw sketch|give hand pass|back backup save|bake make|cook make
        test try check|record|publish post|close|open|rent hire|deliver bring drop take|label mark|count|store put|share send""",
    "de": """kaufen kauf gekauf besorg hol einkauf|bestellen bestell|anrufen anruf ruf angeruf telefonier
        schicken schick send geschick|mailen mail schreib|reparieren reparier reparatur richt flick
        austauschen austausch tausch ersetz wechsel ausgetausch|putzen putz geputz reinig saubermach sauber wisch wasch
        aufräumen aufräum räum aufgeräum sortier|streichen streich gestrich anstreich
        buchen buch gebuch reservier|reservieren reservier buch|vereinbaren vereinbar ausmach mach|fragen frag gefrag nachfrag
        prüfen prüf geprüf überprüf kontrollier check test|messen mess gemess ausmess miss|zurückgeben zurückgeb gib zurückgegeb zurückbring bring
        vergleichen vergleich verglich|abholen abhol hol abgeholt|absagen absag sag stornier abgesag|bestätigen bestätig
        verlängern verlänger|entfernen entfern|montieren montier aufhäng häng anbring einbau bau|einbauen einbau bau montier
        schreiben schreib geschrieb verfass|vorbereiten vorbereit bereit|drucken druck ausdruck gedruck|planen plan geplan organisier
        packen pack gepack einpack|suchen such gesuch find raussuch|aussuchen aussuch such auswähl wähl|bezahlen bezahl zahl überweis
        einreichen einreich reich abgeb eingereich|aktualisieren aktualisier|durchlesen durchles les lies|einladen einlad lad
        bauen bau gebau|ausleihen ausleih leih|verkaufen verkauf|fotografieren fotografier foto|anmelden anmeld meld angemeldet
        beantragen beantrag|umstellen umstell stell|beantworten beantwort antwort|kopieren kopier|scannen scann|übersetzen übersetz
        laden lad auflad|sichern sicher|herunterladen herunterlad lad runterlad|hochladen hochlad lad|unterschreiben unterschreib
        schneiden schneid geschnitt|giessen giess gegoss|pflanzen pflanz gepflanz|leeren leer ausleer|backen back geback|kochen koch gekoch
        testen test geteste ausprobier prüf|aufnehmen aufnehm nimm nehm aufgenomm|veröffentlichen veröffentlich|einholen einhol hol eingehol
        mieten miet gemiet|liefern liefer|beschriften beschrift|zählen zähl gezähl|teilen teil geteil|schleifen schleif abschleif
        festlegen festleg leg|erneuern erneuer|abgeben abgeb gib abgegeb bring|kündigen kündig gekündig|auffüllen auffüll füll|geben geb gib gegeb|zeichnen zeichn gezeichn""",
}
ACTIONS = {
    language: [group.split() for group in re.split(r"[|\n]", text) if group.strip()]
    for language, text in _ACTIONS.items()
}
# Verbs that say something else about as often: "a good book", "I'll look into it".
_LOOSE = frozenset(
    "check find choose book plan count open close water sign share record label copy plant move test store sort return"
    " prüfen planen suchen laden sichern leeren zählen teilen testen giessen bauen geben cut back update review apply".split()
)
_ENDINGS = {
    "en": ("s", "es", "ed", "ing", "'s"),
    "de": ("e", "n", "en", "er", "es", "s", "em", "ern", "t", "st", "te", "ten", "et"),
}


def _bases(word, language):
    if language == "de":
        word = word.translate(str.maketrans("äöü", "aou"))
    result = {word}
    for ending in _ENDINGS[language]:
        if word.endswith(ending) and len(word) - len(ending) >= 3:
            stem = word[: -len(ending)]
            result.add(stem)
            if ending in ("ed", "ing"):
                result.add(stem + "e")
                if stem[-1] == stem[-2]:  # "planning", "fitted"
                    result.add(stem[:-1])
    if language == "en" and word.endswith("ies") and len(word) > 4:
        result.add(word[:-3] + "y")
    return result


def same_verb(expected, said, language):
    """Equal up to inflection only: "verkaufen" is no kind of "kaufen"."""
    return bool(_bases(expected, language) & _bases(said, language))


def same_word(expected, said, language):
    """Equal up to inflection; a German compound also counts for its last part."""
    if same_verb(expected, said, language):
        return True
    left, right = _bases(expected, language), _bases(said, language)
    return language == "de" and any(
        len(base) >= 4 and other.endswith(base) for base in left for other in right
    )


def _contains(expected, said_words, language):
    return any(same_word(expected, word, language) for word in said_words)


def action_group(wording, language):
    """Every word that names the same action as this short wording does."""
    spoken = words(wording, language)
    verb = spoken[0 if language == "en" else -1] if spoken else ""
    return [verb] + [w for group in ACTIONS[language] if group[0] == verb for w in group]


def _numbers(spoken):
    return {w for w in spoken if w[0].isdigit() and not w.endswith("o")}


def _ordinals(spoken):
    return {w for w in spoken if w[0].isdigit() and w.endswith("o")}


def _content(spoken, language):
    return [w for w in spoken if w not in STOPWORDS[language] and not w[0].isdigit()]


def details(wording, language):
    """The words of an action that carry its meaning besides the verb."""
    spoken = words(wording, language)
    rest = spoken[1:] if language == "en" else spoken[:-1]
    return _content(rest, language)


def supported(wording, transcript, language):
    """Whether the transcript names this action, its details and its numbers."""
    said = words(transcript, language)
    return (
        any(same_verb(verb, word, language) for verb in action_group(wording, language) for word in said)
        and all(_contains(word, said, language) for word in details(wording, language))
        and _numbers(words(wording, language)) <= _numbers(said)
    )


def unexplained_actions(transcript, known, language):
    """Verbs of the transcript that belong to none of the `known` wordings.

    shortcut: only finds verbs listed above; have a person read a sample of every batch.
    """
    expected = [w for one in known for w in (*action_group(one, language), *details(one, language))]
    verbs = [group[0] for group in ACTIONS[language] if group[0] not in _LOOSE]
    return sorted(
        {
            word for word in _content(words(transcript, language), language)
            if any(same_verb(verb, word, language) for verb in verbs) and not any(same_word(e, word, language) for e in expected)
        }
    )


_NOT = {"en": re.compile(r"not|never|without|\w+n't|cannot|dont"), "de": re.compile(r"nicht|nie|ohne|kein\w*")}
# "Don't forget to call", "not now", "nicht so dringend": the negation is about something else.
_NOT_ABOUT_IT = {
    "en": frozenset("forget now yet today only just urgent important that so sure a".split()),
    "de": frozenset("vergessen jetzt heute nur so dringend eilig wichtig eile ahnung sofort".split()),
}


def negated(wording, transcript, language):
    """Whether the transcript may say not to do this; in doubt it does.

    A sound note refused here costs next to nothing, a contradiction let through
    spoils the measurement, so this does not try to tell what a "not" is about.

    shortcut: looks up to three words back from the verb, so it misses "ich
    kündige den Vertrag nicht"; have a person read a sample of every batch.
    """
    said, group = words(transcript, language), action_group(wording, language)
    return any(
        _NOT[language].fullmatch(said[before]) and said[before + 1] not in _NOT_ABOUT_IT[language]
        and not (said[before] == "nicht" and "eilt" in said[max(0, before - 2) : before])  # that is the priority
        for n, word in enumerate(said) if any(same_verb(verb, word, language) for verb in group)
        for before in range(max(0, n - 3), n)
    )


def _quantities(spoken, group, language):
    """Each number with the words up to the next one: what it counts comes first."""
    if language == "de" and any(same_verb(verb, spoken[-1], language) for verb in group):
        spoken = spoken[:-1]  # the verb at the end belongs to every number
    at = [n for n, word in enumerate(spoken) if word[0].isdigit() and not word.endswith("o")]
    return [(spoken[n], _content(spoken[n + 1 : end], language)) for n, end in zip(at, [*at[1:], None])]


def _quantity_moved(wanted, given, group, language):
    """Whether a number of the expected wording counts something else in the given one."""
    expected, counted = _quantities(wanted, group, language), _quantities(given, group, language)

    def kept(number, things):
        foreign = [w for _, others in expected for w in others if not _contains(w, things, language)]
        return any(
            number == other and (not things or bool(what) and same_word(things[0], what[0], language))
            and not any(_contains(w, what, language) for w in foreign)
            for other, what in counted
        )

    return not all(kept(number, things) for number, things in expected)


def _judge_one(expected, said, transcript, language, shelved, elsewhere):
    wanted, given, heard = (words(t, language) for t in (expected, said, transcript))
    negated = _NEGATIONS[language]
    if bool(negated & set(wanted)) != bool(negated & set(given)):
        return "wrong"
    days = {w[:-1] for w in _ordinals(wanted)}  # "June 23" for "the 23rd of June"
    if not _numbers(wanted) <= _numbers(given) <= _numbers(wanted) | _numbers(heard) | days:
        return "wrong"
    if not _ordinals(given) <= _ordinals(wanted) | _ordinals(heard) | {"1o"}:
        return "wrong"
    other_day = (_ordinals(wanted) ^ _ordinals(given)) - {"1o"}  # "first" often just opens a step
    group = action_group(expected, language)
    needed = details(expected, language)
    missing = [w for w in needed if not _contains(w, given, language)]
    same_action = any(same_verb(verb, word, language) for verb in group for word in given)
    others = [
        w for w in _content(given, language)
        if not any(same_verb(verb, w, language) for verb in group) and not any(same_word(known, w, language) for known in needed)
    ]
    invented = [w for w in others if not _contains(w, heard, language)]
    dated = [w for w in others if w in WEEKDAYS[language] or w in MONTHS[language]]
    if any(_contains(w, others, language) for w in shelved) or set(dated) & set(invented):
        return "wrong"
    if missing:
        # Another word from the note is a wrong pick. A word of the model's own
        # may be a fair synonym, and a shorter wording may be fair too.
        if len(invented) < len(others) or not (invented or len(missing) < len(needed)):
            return "wrong"
        return "doubtful"
    if not same_action:
        known_actions = {verb for other in ACTIONS[language] for verb in other}
        if any(same_verb(verb, word, language) for verb in known_actions for word in others):
            return "wrong"
        return "doubtful"
    # A date or a word the note uses for something else may be fair or not.
    borrowed = any(_contains(w, others, language) for w in elsewhere)
    moved = _quantity_moved(wanted, given, group, language)
    return "doubtful" if invented or dated or borrowed or moved or other_day else "right"


def judge_wording(accepted, said, transcript, language, shelved=(), elsewhere=()):
    """"right", "doubtful" or "wrong": the best result over all accepted wordings.

    `shelved` holds the words of ideas the speaker put off, which no answer may
    use; `elsewhere` those of the other steps, which make an answer doubtful.
    """
    order = ("right", "doubtful", "wrong")
    return min(
        (_judge_one(e, said, transcript, language, shelved, elsewhere) for e in accepted),
        key=order.index,
    )


_COMMON = {
    "en": frozenset("the a and to i is it need of for that my on have this with".split()),
    "de": frozenset("der die das und ich ist es muss für mir noch den mit auf ein nicht".split()),
}


def looks_like(text, language):
    """Whether the everyday words speak for no other language; a very short note may have none."""
    spoken = words(text, language)
    counts = {code: sum(w in _COMMON[code] for w in spoken) for code in LANGUAGES}
    return counts[language] >= max(n for code, n in counts.items() if code != language)
