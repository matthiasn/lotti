import unittest
from datetime import date, timedelta

from tool.small_model.language import (
    LANGUAGES,
    MONTHS,
    date_forms,
    find_dates,
    find_minutes,
    find_priorities,
    judge_wording,
    looks_like,
    negated,
    ordinal_words,
    same_word,
    supported,
    unexplained_actions,
    resolve_date,
)

WEDNESDAY = date(2026, 3, 11)


class DatesTest(unittest.TestCase):
    def test_spoken_dates(self):
        for language, text, expected in (
            ("en", "by Friday please", date(2026, 3, 13)),
            ("en", "on Wednesday", date(2026, 3, 18)),  # today is one: the next
            ("en", "by tomorrow", date(2026, 3, 12)),
            ("en", "the day after tomorrow", date(2026, 3, 13)),
            ("en", "in two weeks", date(2026, 3, 25)),
            ("en", "in a week", date(2026, 3, 18)),
            ("en", "in three days", date(2026, 3, 14)),
            ("en", "by the twenty third of March", date(2026, 3, 23)),
            ("en", "March 3rd", date(2027, 3, 3)),  # gone by, so next year's
            ("en", "Friday the 20th of March", date(2026, 3, 20)),
            ("en", "by the 5th", date(2026, 4, 5)),
            ("en", "end of the month", date(2026, 3, 31)),
            ("en", "end of February", date(2027, 2, 28)),
            ("de", "bis Freitag", date(2026, 3, 13)),
            ("de", "bis morgen früh", date(2026, 3, 12)),
            ("de", "bis übermorgen", date(2026, 3, 13)),
            ("de", "in zwei Wochen", date(2026, 3, 25)),
            ("de", "in einer Woche", date(2026, 3, 18)),
            ("de", "bis zum dreiundzwanzigsten März", date(2026, 3, 23)),
            ("de", "bis zum 5. April", date(2026, 4, 5)),
            ("de", "am 5.4. dann", date(2026, 4, 5)),
            ("de", "am fünften vierten", date(2026, 4, 5)),
            ("de", "am Freitag, den 20. März", date(2026, 3, 20)),
            ("de", "bis Ende des Monats", date(2026, 3, 31)),
            ("de", "Ende Oktober", date(2026, 10, 31)),
        ):
            with self.subTest(text=text):
                self.assertEqual(find_dates(text, WEDNESDAY, language), ({expected}, False))

    def test_every_spoken_day_of_a_year(self):
        for language in LANGUAGES:
            for n in range(1, 365):
                day = WEDNESDAY + timedelta(days=n)
                month = MONTHS[language][day.month - 1]
                text = f"the {ordinal_words(day.day, 'en')} of {month}" if language == "en" else f"am {ordinal_words(day.day, 'de')} {month}"
                with self.subTest(text=text):
                    self.assertEqual(find_dates(text, WEDNESDAY, language), ({day}, False))

    def test_a_spoken_date_has_a_short_form_that_code_turns_into_the_day(self):
        for language, text, form, expected in (
            ("en", "by Sunday", "sunday", date(2026, 3, 15)), ("de", "bis Sonnabend", "saturday", date(2026, 3, 14)),
            ("en", "in two weeks", "+2w", date(2026, 3, 25)), ("de", "in fünf Tagen", "+5d", date(2026, 3, 16)),
            ("en", "tonight", "+0d", WEDNESDAY), ("de", "übermorgen", "+2d", date(2026, 3, 13)),
            ("de", "bis zum siebenundzwanzigsten Oktober", "10-27", date(2026, 10, 27)), ("en", "March 3rd 2028", "2028-03-03", date(2028, 3, 3)),
            ("en", "by the 5th", "05", date(2026, 4, 5)), ("de", "Ende des Monats", "month end", date(2026, 3, 31)),
            ("en", "end of February", "02-28", date(2027, 2, 28)), ("de", "Jahresende", "12-31", date(2026, 12, 31)),
        ):
            with self.subTest(text=text):
                self.assertEqual(date_forms(text, WEDNESDAY, language), ({form}, False))
                self.assertEqual(resolve_date(form, WEDNESDAY), expected)

    def test_a_form_that_names_no_day_is_not_resolved(self):
        for form in ("", "02-31", "2026-02-29", "13-01", "in two weeks", "next friday", "+2", "+2m", "-1d", "+99999999w", "32", "00", 5, None, ["sunday"]):
            with self.subTest(form=form):
                self.assertIsNone(resolve_date(form, WEDNESDAY))
        self.assertEqual(resolve_date(" Sunday ", WEDNESDAY), date(2026, 3, 15))

    def test_ambiguous_dates_are_not_guessed(self):
        for language, text in (
            ("en", "next Friday"), ("en", "by the end of the week"), ("en", "on the weekend"), ("en", "in a couple of days, a few days"),
            ("en", "mid March"), ("en", "the thirty first of February"),
            ("de", "nächsten Freitag"), ("de", "Ende der Woche"), ("de", "in ein paar Tagen"), ("de", "nächste Woche"), ("de", "Anfang April"),
        ):
            with self.subTest(text=text):
                self.assertTrue(find_dates(text, WEDNESDAY, language)[1])

    def test_words_that_only_look_like_dates(self):
        for language, text in (
            ("en", "I may march on, second thoughts"), ("en", "like every Friday"), ("en", "the first thing"),
            ("de", "guten Morgen"), ("de", "heute Morgen war es kalt"), ("de", "jeden Freitag"),
        ):
            with self.subTest(text=text):
                self.assertEqual(find_dates(text, WEDNESDAY, language), (set(), False))


class MinutesTest(unittest.TestCase):
    def test_spoken_durations(self):
        for language, text, expected in (
            ("en", "an hour and a half", 90), ("en", "one and a half hours", 90), ("en", "forty five minutes", 45), ("en", "1.5 hours", 90),
            ("en", "half an hour", 30), ("en", "a quarter of an hour", 15), ("en", "two hours and twenty minutes", 140), ("en", "an hour", 60),
            ("de", "anderthalb Stunden", 90), ("de", "zweieinhalb Stunden", 150), ("de", "eine Dreiviertelstunde", 45), ("de", "1,5 Stunden", 90),
            ("de", "eine halbe Stunde", 30), ("de", "eine Viertelstunde", 15), ("de", "eine Stunde und zwanzig Minuten", 80), ("de", "fünfundvierzig Minuten", 45),
        ):
            with self.subTest(text=text):
                self.assertEqual(find_minutes(text, language), ({expected}, False))

    def test_ambiguous_and_absent(self):
        for language, text in (("en", "two to three hours"), ("en", "a few hours"), ("de", "zwei bis drei Stunden"), ("de", "ein paar Stunden")):
            with self.subTest(text=text):
                self.assertEqual(find_minutes(text, language), (set(), True))
        self.assertEqual(find_minutes("write the minutes of the meeting", "en"), (set(), False))


class PrioritiesTest(unittest.TestCase):
    def test_cues(self):
        for language, text, expected in (
            ("en", "it's urgent", {"P0"}), ("en", "not that urgent", {"P3"}), ("en", "high priority", {"P1"}), ("en", "no rush", {"P3"}),
            ("en", "medium priority", {"P2"}), ("en", "nothing about it", set()),
            ("de", "das ist echt dringend", {"P0"}), ("de", "nicht so dringend", {"P3"}), ("de", "das eilt nicht", {"P3"}), ("de", "das eilt", {"P0"}),
            ("de", "ziemlich wichtig", {"P1"}), ("de", "normale Priorität", {"P2"}), ("de", "keine Eile", {"P3"}),
        ):
            with self.subTest(text=text):
                self.assertEqual(find_priorities(text, language), expected)


class WordingTest(unittest.TestCase):
    def test_same_word(self):
        for expected, said, language in (
            ("screw", "screws", "en"), ("battery", "batteries", "en"), ("plan", "planning", "en"), ("replace", "replacing", "en"),
            ("zaun", "zäune", "de"), ("rechnung", "stromrechnung", "de"), ("schraube", "schrauben", "de"),
        ):
            self.assertTrue(same_word(expected, said, language), (expected, said))
        for expected, said, language in (("car", "care", "en"), ("car", "card", "en"), ("tor", "motor", "de"), ("stromrechnung", "rechnung", "de")):
            self.assertFalse(same_word(expected, said, language), (expected, said))

    NOTE = {
        "en": "I need to buy 12 screws, call Nadia about the invoice, confirm the booking, and one day buy a new shed",
        "de": "ich muss 12 Schrauben kaufen, Frau Demirel wegen der Rechnung anrufen und den Termin absagen",
    }

    def judge(self, accepted, said, language, **more):
        return judge_wording([accepted], said, self.NOTE[language], language, **more)

    def test_fair_variants_are_right(self):
        for accepted, said, language in (
            ("Buy 12 screws", "Get twelve screws", "en"), ("Buy 12 screws", "buy the 12 screws", "en"), ("Call Nadia about the invoice", "Phone Nadia about invoice", "en"),
            ("12 Schrauben kaufen", "Zwölf Schrauben besorgen", "de"), ("12 Schrauben kaufen", "Kaufe 12 Schrauben", "de"),
            ("Frau Demirel nach Rechnung anrufen", "Frau Demirel wegen der Rechnung anrufen", "de"),
        ):
            with self.subTest(said=said):
                self.assertEqual(self.judge(accepted, said, language), "right")

    def test_wrong_wordings_are_wrong(self):
        for accepted, said, language in (
            ("Buy 12 screws", "Buy 10 screws", "en"), ("Buy 12 screws", "Buy screws", "en"), ("Buy 12 screws", "Do not buy 12 screws", "en"),
            ("Buy 12 screws", "Return 12 screws", "en"), ("Confirm the booking", "Cancel the booking", "en"), ("Call Nadia about the invoice", "Buy screws", "en"),
            ("Buy 12 screws", "Buy", "en"), ("Buy 12 screws", "Buy 12 screws by Friday", "en"), ("12 Schrauben kaufen", "12 Schrauben verkaufen", "de"), ("Termin absagen", "Termin bestätigen", "de"),
            ("12 Schrauben kaufen", "Keine 12 Schrauben kaufen", "de"),
        ):
            with self.subTest(said=said):
                self.assertEqual(self.judge(accepted, said, language), "wrong")

    def test_doubtful_wordings_are_left_to_a_person(self):
        for accepted, said, language in (
            ("Buy 12 screws", "Buy 12 steel screws", "en"), ("Call Nadia about the invoice", "Call Nadia", "en"), ("Confirm the booking", "Booking", "en"),
            ("Termin absagen", "Verabredung absagen", "de"),
        ):
            with self.subTest(said=said):
                self.assertEqual(self.judge(accepted, said, language), "doubtful")

    def test_when_in_doubt_a_note_counts_as_negated(self):
        phone, pads = "Cancel the old phone contract", "Bremsbeläge kaufen"
        for wording, note, language, no in (
            (pads, "das eilt nicht und Bremsbeläge kaufen muss ich", "de", False),
            (pads, "das eilt wirklich nicht Bremsbeläge kaufen muss ich", "de", False),
            (pads, "das eilt nicht und Bremsbeläge muss ich nicht kaufen", "de", True),
            (pads, "es eilt, aber keine Bremsbeläge kaufen", "de", True),
            (phone, "I wanted to cancel the old phone contract, but do not cancel it", "en", True),
            (phone, "it does not work and I need to cancel the old phone contract", "en", False),
            ("Email Nadia", "I must not call and email Nadia", "en", True),
            ("Email Nadia", "I must email Nadia", "en", False),
            ("Buy important documents", "I must not buy important documents, there is no rush", "en", True),
            # Sound, but refused: a rejected note costs next to nothing.
            (phone, "I need to cancel the old phone contract, but do not cancel the gym membership", "en", True),
        ):
            with self.subTest(note=note):
                self.assertEqual(negated(wording, note, language), no)

    def test_the_day_of_a_step_has_to_match(self):
        note, wanted = "borrow the tent by the twenty third of June and pay by the fifth of June", "Borrow the tent by the twenty third of June"
        for said, verdict in (
            ("Borrow the tent by the 23rd of June", "right"), ("Borrow the tent by the twenty fourth of June", "wrong"),
            ("Borrow the tent by the fifth of June", "doubtful"), ("Borrow the tent by June 23", "doubtful"), ("Borrow the tent", "doubtful"),
        ):
            with self.subTest(said=said):
                self.assertEqual(judge_wording([wanted], said, note, "en"), verdict)

    def test_a_single_minute(self):
        for language, text, minutes in (
            ("en", "it takes one minute", {1}), ("en", "it will take about a minute", {1}), ("en", "hang on a minute, it takes two hours", {120}),
            ("de", "das dauert eine Minute", {1}), ("de", "das dauert ungefähr eine Minute", {1}), ("de", "Moment, eine Minute, das dauert zwei Stunden", {120}),
        ):
            with self.subTest(text=text):
                self.assertEqual(find_minutes(text, language), (minutes, False))

    def test_a_quantity_belongs_to_its_object(self):
        note = "order forty sausages and twenty drinks"
        for said, verdict in (
            ("Order 40 sausages and 20 drinks", "right"), ("Order twenty drinks and forty sausages", "right"),
            ("Order twenty sausages and forty drinks", "doubtful"),
        ):
            with self.subTest(said=said):
                self.assertEqual(judge_wording(["Order forty sausages and twenty drinks"], said, note, "en"), verdict)
        chairs = "buy 2 red chairs and 3 red tables"
        for said, verdict in (
            ("Buy 2 red chairs and 3 red tables", "right"), ("Buy 3 red tables and 2 red chairs", "right"),
            ("Buy 3 red chairs and 2 red tables", "doubtful"), ("Buy 2 chairs and 3 red tables", "doubtful"),
        ):
            with self.subTest(said=said):
                self.assertEqual(judge_wording(["Buy 2 red chairs and 3 red tables"], said, chairs, "en"), verdict)
        screws = "ich muss 2 Schrauben und 3 Nägel kaufen"
        for said, verdict in (("3 Nägel und 2 Schrauben kaufen", "right"), ("3 Schrauben und 2 Nägel kaufen", "doubtful")):
            with self.subTest(said=said):
                self.assertEqual(judge_wording(["2 Schrauben und 3 Nägel kaufen"], said, screws, "de"), verdict)
        copies = "please copy 2 scans and 3 copies"
        for said, verdict in (("Copy 3 copies and 2 scans", "right"), ("Copy 3 scans and 2 copies", "doubtful")):
            with self.subTest(said=said):
                self.assertEqual(judge_wording(["Copy 2 scans and 3 copies"], said, copies, "en"), verdict)
        self.assertEqual(judge_wording(["Order forty sausages"], "Order forty drinks and sausages", note, "en"), "doubtful")

    def test_words_from_elsewhere_in_the_note(self):
        self.assertEqual(self.judge("Buy 12 screws", "Buy 12 screws and a shed", "en", shelved=["shed"]), "wrong")
        self.assertEqual(self.judge("Buy 12 screws", "Buy 12 screws with Nadia", "en", elsewhere=["nadia"]), "doubtful")

    def test_supported_and_unexplained(self):
        self.assertTrue(supported("Buy 12 screws", self.NOTE["en"], "en"))
        self.assertFalse(supported("Buy 13 screws", self.NOTE["en"], "en"))
        self.assertFalse(supported("Buy 12 nails", self.NOTE["en"], "en"))
        self.assertEqual(unexplained_actions("buy screws and invite Bo", ["Buy screws"], "en"), ["invite"])
        self.assertEqual(unexplained_actions("das mache ich gern", ["Schrauben kaufen"], "de"), [])

    def test_language(self):
        self.assertTrue(looks_like(self.NOTE["de"], "de"))
        self.assertFalse(looks_like(self.NOTE["de"], "en"))


if __name__ == "__main__":
    unittest.main()
