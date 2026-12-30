import unittest

from tool.small_model.language import ACTIONS, LANGUAGES, action_group, details
from tool.small_model.situations import DOMAINS, PEOPLE


class SituationsTest(unittest.TestCase):
    def test_the_wording_judge_understands_every_action(self):
        for domain, parts in DOMAINS.items():
            for action in (*parts[0], *parts[1]):
                for language in LANGUAGES:
                    text = action[language].replace("{person}", "Nadia")
                    with self.subTest(domain=domain, text=text):
                        self.assertIn(action_group(text, language)[0], [g[0] for g in ACTIONS[language]])
                        self.assertTrue(details(text, language))
                self.assertEqual("{person}" in action["en"], "{person}" in action["de"])

    def test_no_action_or_person_appears_twice(self):
        for language in LANGUAGES:
            jobs = [job[language] for parts in DOMAINS.values() for job in parts[0]]
            self.assertEqual(len(set(jobs)), len(jobs))
            self.assertEqual(len(set(PEOPLE[language])), 24)


if __name__ == "__main__":
    unittest.main()
