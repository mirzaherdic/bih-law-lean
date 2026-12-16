import unittest

import fbih_health_insurance as f


class JoinBaseTest(unittest.TestCase):
    def test_titles_paragraphs_and_items(self):
        lines = [
            (0.0, "II - OBAVEZNO ZDRAVSTVENO OSIGURANJE"),
            (0.0, "1. Osigurana lica"),
            (14.2, "a) Osiguranici"),
            (100.3, "Član 19."),
            (14.2, "Prema ovom zakonu osiguranici su:"),
            (15.8, "1. lica koja su u radnom odnosu u preduze-"),
            (25.7, "ćima, ustanovama,"),
            (15.8, "12. nezaposlena lica ako su:"),
            (17.0, "- se prijavila u roku od 30 dana,"),
            (22.8, "nakon prestanka radnog odnosa,"),
            (14.2, "Drugi stav koji se nastavlja"),
            (0.0, "na ivici."),
            (14.2, "b) Naknade putnih troškova u vezi s korišćenjem zdravstvene"),
            (0.0, "zaštite"),
            (100.3, "Član 20."),
            (14.2, "Osigurana lica imaju pravo:"),
            (15.8, "1. Osiguranicima:"),
            (15.8, "a) zdravstvena zaštita,"),
            (14.2, "2. Članovima porodice osiguranika:"),
        ]
        units, dropped, at_indent = f.join_base(lines)
        self.assertEqual(units, [
            ["T", "II - OBAVEZNO ZDRAVSTVENO OSIGURANJE"],
            ["T", "1. Osigurana lica"],
            ["T", "a) Osiguranici"],
            ["H", "Član 19."],
            ["P", "Prema ovom zakonu osiguranici su:\n1. lica koja su u radnom odnosu u preduzećima, ustanovama,\n"
                  "12. nezaposlena lica ako su:\n- se prijavila u roku od 30 dana, nakon prestanka radnog odnosa,"],
            ["P", "Drugi stav koji se nastavlja na ivici."],
            ["T", "b) Naknade putnih troškova u vezi s korišćenjem zdravstvene zaštite"],
            ["H", "Član 20."],
            ["P", "Osigurana lica imaju pravo:\n1. Osiguranicima:\na) zdravstvena zaštita,\n"
                  "2. Članovima porodice osiguranika:"],
        ])
        self.assertEqual(dropped, ["preduze-ćima"])
        self.assertEqual(at_indent, ["2. Članovima porodice osiguranika:"])

    def test_edge_line_reading_as_title_without_heading_continues(self):
        units, _, _ = f.join_base([(14.2, "Prvi red stava"), (0.0, "1. Nastavak koji nije naslov")])
        self.assertEqual(units, [["P", "Prvi red stava 1. Nastavak koji nije naslov"]])


if __name__ == "__main__":
    unittest.main()
