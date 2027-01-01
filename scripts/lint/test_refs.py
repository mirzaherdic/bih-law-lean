"""Tests for the cross-reference parser (MH-258). Run: python3 -m unittest discover -s scripts/lint"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from refs import Parser, act_nouns  # noqa: E402

IDS = [f"čl. {n}" for n in range(1, 300)]


def parse(text, ids=IDS, title="Zakon o upravnom postupku"):
    return [(c.anchor, [{k: g.items for k, g in s.items()} for s in c.subs], text[c.start:c.end])
            for c in Parser(ids, act_nouns(title)).chains(text)]


class ParserTest(unittest.TestCase):
    def test_article_and_paragraph_with_act_anchor(self):
        self.assertEqual(parse("u skladu sa članom 12. stav 2. ovog zakona."),
                         [("act", [{"art": ["12"], "par": ["2"]}], "članom 12. stav 2. ovog zakona")])

    def test_general_conditions(self):
        # FBiH Opšti uslovi za isporuku i snabdijevanje električnom energijom (59/24), MH-1456: Prilog čl. 1 st. (2)
        title = "Opšti uslovi za isporuku i snabdijevanje električnom energijom"
        text = "iz člana 62. stav (4) ovih Opštih uslova"
        self.assertEqual(parse(text, title=title), [("act", [{"art": ["62"], "par": ["4"]}], text[3:])])
        self.assertNotEqual(parse(text)[0][0], "act")   # another act's text

    def test_croatian_forms(self):
        # FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra … (5/20), Croatian text (MH-495): "članka", "točka",
        # "ovog(a) članka"
        title = "Pravilnik o bližim uvjetima prostora, opreme i kadra"
        self.assertEqual(parse("iz stavka (1) točka d) ovoga članka", title=title)[0][:2],
                         ("article", [{"par": ["1"], "pt": ["d"]}]))
        self.assertEqual(parse("propisanih u čl. 2.- 17. ovog pravilnika", title=title)[0][:2],
                         ("act", [{"art": ["2", "17"]}]))
        self.assertEqual(parse("sukladno članku 12. stavak (2) ovog pravilnika", title=title)[0][1],
                         [{"art": ["12"], "par": ["2"]}])

    def test_croatian_forms_of_the_zp_health_law(self):
        # Županija Posavska, Zakon o zdravstvenoj zaštiti (6/03 … 7/26), MH-521: "ovog Zakona" with a capital letter,
        # "stavak"/"stavka" after "članka", and "članak" (once read as "člana" followed by "k 38.")
        title = "Zakon o zdravstvenoj zaštiti"
        z = lambda text: parse(text, title=title)
        # čl. 20 st. 4
        self.assertEqual(z("Doktor stomatologije sa svojim suradnicima provodi poslove iz članka 19. stavak 2. točka 9. "
                           "ovog Zakona, a magistri farmacije sa svojim suradnicima provode poslove iz članka 19. stavka 2. "
                           "točka 10. ovog Zakona.")[:2],
                         [("act", [{"art": ["19"], "par": ["2"], "pt": ["9"]}], "članka 19. stavak 2. točka 9. ovog Zakona"),
                          ("act", [{"art": ["19"], "par": ["2"], "pt": ["10"]}], "članka 19. stavka 2. točka 10. ovog Zakona")])
        # čl. 37 st. 1
        self.assertEqual(z("koji su najpovoljniji ponuđači iz članka 36. stavak 2. ovoga Zakona.")[0][:2],
                         ("act", [{"art": ["36"], "par": ["2"]}]))
        # čl. 38 st. 2: "2.,3." without a space
        self.assertEqual([c[:2] for c in z("Rješenje iz stavka 1. ovog članka za zdravstvene ustanove u smislu članka 33. "
                                           "stavak 2.,3., 4. i 5. ovoga Zakona donosi ministar.")],
                         [("article", [{"par": ["1"]}]), ("act", [{"art": ["33"], "par": ["2", "3", "4", "5"]}])])
        # čl. 60 st. 5 and st. 6
        self.assertEqual(z("koja osim uvjeta iz članka 59. stavak 2. ovoga Zakona, ima posteljne")[0][:2],
                         ("act", [{"art": ["59"], "par": ["2"]}]))
        self.assertEqual(z("osim djelatnosti iz članka 59. i članka 60. stavka 2. ovoga Zakona, ima")[0][:2],
                         ("act", [{"art": ["59"]}, {"art": ["60"], "par": ["2"]}]))
        # čl. 121 st. 1 t. 5 and čl. 124 st. 1 t. 1: penal provisions cite "(članak N. stavak P.)"
        self.assertEqual(z("medicinsko-tehničke opreme (članak 38. stavak 2.);")[0][:2], ("paren", [{"art": ["38"], "par": ["2"]}]))
        self.assertEqual(z("provedbenom propisu (članak 108. stavak 1. točka 2.);")[0][:2],
                         ("paren", [{"art": ["108"], "par": ["1"], "pt": ["2"]}]))
        # čl. 121 st. 3
        self.assertEqual(z("za prekršaj iz stavka 1. točka 1, 2, 3, 4, 5, 7, 8, 10, 12, i 13. ovoga članka")[0][:2],
                         ("article", [{"par": ["1"], "pt": ["1", "2", "3", "4", "5", "7", "8", "10", "12", "13"]}]))

    def test_keyword_ends_at_the_end_of_the_word(self):
        # MH-521: a form must not stop inside a longer word ("stavkom" is not "stavka" + "m", "stavlja" holds no "stav")
        title = "Zakon o zdravstvenoj zaštiti"
        self.assertEqual(parse("propisanim stavkom 2. ovog članka", title=title)[0][:2], ("article", [{"par": ["2"]}]))
        self.assertEqual(parse("u člancima 4. i 5. ovog Zakona", title=title)[0][:2], ("act", [{"art": ["4", "5"]}]))
        self.assertEqual(parse("iz stavaka 1. i 2. te točkama 3. i 4. ovoga članka", title=title)[0][1], [{"par": ["1", "2"]}])
        self.assertEqual(parse("podatak stavlja se na raspolaganje", title=title), [])
        self.assertEqual(parse("člana5. ovog zakona")[0][:2], ("act", [{"art": ["5"]}]))

    def test_paragraph_of_this_article(self):
        self.assertEqual(parse("iz st. (1), (2) i (4) ovog člana")[0][:2], ("article", [{"par": ["1", "2", "4"]}]))

    def test_range_and_list(self):
        self.assertEqual(parse("čl. 150., 151. i 154. do 156. ovog zakona")[0][1], [{"art": ["150", "151", "154", "156"]}])

    def test_several_chains_share_the_anchor(self):
        self.assertEqual(parse("člana 289. stava 2., člana 290. stava 2. i člana 291. stava 2. ovog zakona")[0][1],
                         [{"art": ["289"], "par": ["2"]}, {"art": ["290"], "par": ["2"]}, {"art": ["291"], "par": ["2"]}])

    def test_bare_number_after_parenthesised_paragraph_is_not_a_paragraph(self):
        # FBiH Odluka o izračunavanju kapitala banke čl. 39 st. 4 (MH-322): "115." is an article, not st. 115
        chains = parse("ne primjenjuju se član 114. stav (5) i 115. ove odluke.", title="Odluka o izračunavanju kapitala banke")
        self.assertNotIn([{"art": ["114"], "par": ["5", "115"]}], [c[1] for c in chains])
        self.assertEqual(parse("iz st. (1), (2) i (4) ovog člana")[0][1], [{"par": ["1", "2", "4"]}])

    def test_lower_level_repeated_keeps_article(self):
        self.assertEqual(parse("članom 179. stav 1. tačka 2) i stav 2. ovog zakona")[0][1],
                         [{"art": ["179"], "par": ["1"], "pt": ["2"]}, {"art": ["179"], "par": ["2"]}])

    def test_repeated_article_keyword_starts_a_new_chain(self):
        # Izborni zakon BiH čl. 6.4 (MH-273): the paragraph and points belong to čl. 7.3 alone
        ids = ["čl. 7.2a", "čl. 7.3", "čl. 7.4"]
        title = "Izborni zakon Bosne i Hercegovine"
        self.assertEqual(parse("člana 7.2a, člana 7.3 stav (1) tačka 3) i 7), člana 7.3 stav (2) i člana 7.4 stav (1) "
                               "tačka 3) ovog zakona", ids=ids, title=title)[0][1],
                         [{"art": ["7.2a"]}, {"art": ["7.3"], "par": ["1"], "pt": ["3", "7"]}, {"art": ["7.3"], "par": ["2"]},
                          {"art": ["7.4"], "par": ["1"], "pt": ["3"]}])
        self.assertEqual(parse("člana 5. i člana 6. stav 2. ovog zakona")[0][1], [{"art": ["5"]}, {"art": ["6"], "par": ["2"]}])

    def test_repeated_paragraph_keyword(self):
        # a repeated paragraph keeps its article and starts its own points
        self.assertEqual(parse("člana 5. stav 1., stav 2. tačka 3) ovog zakona")[0][1],
                         [{"art": ["5"], "par": ["1"]}, {"art": ["5"], "par": ["2"], "pt": ["3"]}])
        # a chain that begins with paragraphs keeps one list: the article after it is the article of both
        self.assertEqual(parse("stava 1. i stava 2. člana 5. ovog zakona")[0][1], [{"par": ["1", "2"], "art": ["5"]}])

    def test_cyrillic(self):
        self.assertEqual(parse("из става 1. овог члана", title="Правилник о радној књижици")[0][:2],
                         ("article", [{"par": ["1"]}]))
        self.assertEqual(parse("члана 4. ст. 1. и 2. овог правилника", title="Правилник о радној књижици")[0][:2],
                         ("act", [{"art": ["4"], "par": ["1", "2"]}]))

    def test_other_act_is_not_this_act(self):
        self.assertEqual(parse("člana 103. stav 2. Zakona o radu")[0][0], None)
        self.assertEqual(parse("člana 5. ovog pravilnika")[0][0], "other")

    def test_parenthesis_in_penal_provision(self):
        self.assertEqual(parse("ne izda rješenje (član 210. stav 1.);")[0][:2], ("paren", [{"art": ["210"], "par": ["1"]}]))

    def test_parenthesis_followed_by_a_law_is_that_law(self):
        # TK Zakon o policijskim službenicima 7/22 čl. 141 (MH-170): the article of the earlier law 6/06
        self.assertEqual(parse("- pregledu (članak 40. stavak (5)); Zakona o policijskim službenicima (broj: 6/06)")[0][0],
                         "other")

    def test_parenthesis_followed_by_a_constitution_is_that_constitution(self):
        # KS Zakon o ministarstvima i drugim organima uprave 40/22 čl. 5 (MH-2042)
        self.assertEqual(parse("u skladu s Amandmanom XIX (član 11a.) Ustava Kantona Sarajevo, kao i")[0][0], "other")
        self.assertEqual(parse("ne izda rješenje (član 11.). Ustavni sud")[0][0], "paren")

    def test_list_item_after_reference_is_not_a_number(self):
        self.assertEqual(parse("(član 74. stav 3.),\n51. uskrati radniku")[0][1], [{"art": ["74"], "par": ["3"]}])

    def test_quoted_text_is_skipped(self):
        self.assertEqual(parse("u članu 5. riječi „člana 7. ovog zakona“ zamjenjuju se"), [(None, [{"art": ["5"]}], "članu 5.")])

    def test_letter_suffix_and_chapter_numbering(self):
        self.assertEqual(parse("člana 17a ovog zakona")[0][1], [{"art": ["17a"]}])
        self.assertEqual(parse("članu 1.8, stav (6) ovog zakona", ids=["čl. 1.8"], title="Izborni zakon Bosne i Hercegovine")[0][1],
                         [{"art": ["1.8"], "par": ["6"]}])

    def test_brcko_statute_form(self):
        self.assertEqual(parse("članova 46(3) i 47(1) ovog statuta", title="Statut Brčko distrikta")[0][:2],
                         ("act", [{"art": ["46"], "par": ["3"]}, {"art": ["47"], "par": ["1"]}]))

    def test_short_form_paragraph_after_article(self):
        """MH-421, state Zakon o azilu: "člana N. (P) t)" without "stav" or "tačka"."""
        self.assertEqual(parse("iz člana 41. (1) a) ovog zakona")[0][:2], ("act", [{"art": ["41"], "par": ["1"], "pt": ["a"]}]))
        self.assertEqual(parse("člana 42. (1) i (2) ovog zakona")[0][1], [{"art": ["42"], "par": ["1", "2"]}])
        self.assertEqual(parse("čl. 21. (1), 23. i 53. (1) a) ovog zakona")[0][1],
                         [{"art": ["21"], "par": ["1"]}, {"art": ["23"]}, {"art": ["53"], "par": ["1"], "pt": ["a"]}])
        self.assertEqual(parse("čl. 41. (1) d) i 54. (2) ovog zakona")[0][1],
                         [{"art": ["41"], "par": ["1"], "pt": ["d"]}, {"art": ["54"], "par": ["2"]}])
        self.assertEqual(parse("člana 41. (1) b), c) i d) i 41. (6) ovog zakona")[0][1],
                         [{"art": ["41"], "par": ["1"], "pt": ["b", "c", "d"]}, {"art": ["41"], "par": ["6"]}])
        self.assertEqual(parse("člana 41.(1) b) ovog zakona")[0][1], [{"art": ["41"], "par": ["1"], "pt": ["b"]}])
        self.assertEqual(parse("čl. 41., 43. (5) i (6) i 54. (1) ovog zakona")[0][1],
                         [{"art": ["41"]}, {"art": ["43"], "par": ["5", "6"]}, {"art": ["54"], "par": ["1"]}])
        self.assertEqual(parse("članu 21. (1) a) b) i c) ovog zakona")[0][1], [{"art": ["21"], "par": ["1"], "pt": ["a", "b", "c"]}])
        self.assertEqual(parse("člana 52. (1) g), h) i) i j) ovog zakona")[0][1],
                         [{"art": ["52"], "par": ["1"], "pt": ["g", "h", "i", "j"]}])
        self.assertEqual(parse("članom 52. (1) i) ovog zakona")[0][1], [{"art": ["52"], "par": ["1"], "pt": ["i"]}])
        self.assertEqual(parse("člana 7. (1) i člana 8. (2) ovog zakona")[0][1],
                         [{"art": ["7"], "par": ["1"]}, {"art": ["8"], "par": ["2"]}])
        c = Parser(IDS, act_nouns("Zakon o azilu")).chains("iz člana 41. (1) a) do d) ovog zakona")[0]
        self.assertEqual((c.subs[0]["pt"].items, c.subs[0]["pt"].ranges), (["a", "d"], [("a", "d")]))

    def test_short_form_points_after_paragraph_keyword(self):
        self.assertEqual(parse("iz stava (1) a), b) ovog člana")[0][:2], ("article", [{"par": ["1"], "pt": ["a", "b"]}]))
        self.assertEqual(parse("stava (1) a) i stava (2) ovog člana")[0][1], [{"par": ["1"], "pt": ["a"]}, {"par": ["2"]}])

    def test_short_form_is_not_read_into_other_words(self):
        # a year in parentheses is no paragraph; a bare number after the list is an article only before another
        # article or an anchor
        self.assertEqual(parse("člana 5. (2008) ovog zakona")[0][:2], (None, [{"art": ["5"]}]))
        self.assertEqual(parse("iz člana 5. (1), 30 dana od dana")[0][1], [{"art": ["5"], "par": ["1"]}])
        self.assertEqual(parse("iz člana 5. (1) i 6 mjeseci")[0][1], [{"art": ["5"], "par": ["1"]}])


    # MH-270: references the parser used to cut short before their anchor
    def test_t_for_tacka(self):
        self.assertEqual(parse("člana 54. stav 1. t. 1) i 2) ovog zakona")[0][:2],
                         ("act", [{"art": ["54"], "par": ["1"], "pt": ["1", "2"]}]))
        self.assertEqual(parse("člana 170. stav 1. t. 1)-4) ovog zakona")[0][1], [{"art": ["170"], "par": ["1"], "pt": ["1", "4"]}])
        # "t." only before a label closed by ")"
        self.assertEqual(parse("stava 2. t.j. ovog člana")[0][:2], (None, [{"par": ["2"]}]))

    def test_lettered_points_with_a_dot(self):
        self.assertEqual(parse("stava 1. tačka a. ovog člana")[0][:2], ("article", [{"par": ["1"], "pt": ["a"]}]))
        self.assertEqual(parse("st. 1. tač. g., h., i., j., k. i l. ovog člana")[0][1],
                         [{"par": ["1"], "pt": ["g", "h", "i", "j", "k", "l"]}])
        self.assertEqual(parse("člana 96. stav 1. tač.\na. i b. i člana 97. st. 1. i 2. ovog zakona")[0][:2],
                         ("act", [{"art": ["96"], "par": ["1"], "pt": ["a", "b"]}, {"art": ["97"], "par": ["1", "2"]}]))

    def test_stray_punctuation(self):
        self.assertEqual(parse("član 81. stav (1). ovog zakona);")[0][:2], ("act", [{"art": ["81"], "par": ["1"]}]))
        self.assertEqual(parse("u skladu sa članom 73.. ovog zakona,")[0][:2], ("act", [{"art": ["73"]}]))
        self.assertEqual(parse("iz člana 52. stav. 4. ovog zakona")[0][:2], ("act", [{"art": ["52"], "par": ["4"]}]))
        self.assertEqual(parse("stava (5) tačka g). ovog člana")[0][:2], ("article", [{"par": ["5"], "pt": ["g"]}]))
        self.assertEqual(parse("stava (1) tač. c), d), e), f)i g) ovog člana")[0][1], [{"par": ["1"], "pt": ["c", "d", "e", "f", "g"]}])
        self.assertEqual(parse("čl. 60. do. 62. i člana 64. ovog zakona")[0][:2],
                         ("act", [{"art": ["60", "62"]}, {"art": ["64"]}]))  # repeated keyword: own chain (MH-273)

    def test_line_break_after_do(self):
        self.assertEqual(parse("čl. 80. do\n86. ovog zakona.")[0][:2], ("act", [{"art": ["80", "86"]}]))
        # other separators still stop at the end of a line
        self.assertEqual(parse("(član 74. stav 3.) i\n51. uskrati")[0][1], [{"art": ["74"], "par": ["3"]}])

    def test_od_do_ranges(self):
        self.assertEqual(parse("članu 234. tačke od 6. do 11. ovog zakona")[0][:2],
                         ("act", [{"art": ["234"], "pt": ["6", "11"]}]))
        self.assertEqual(parse("stava 2. tač. od g) do k) ovog člana")[0][1], [{"par": ["2"], "pt": ["g", "k"]}])
        self.assertEqual(parse("člana 81. do člana 85. ovog zakona")[0][:2], ("act", [{"art": ["81", "85"]}]))
        # "od" without a range is not read
        self.assertEqual(parse("stava 2. od 10 dana")[0][1], [{"par": ["2"]}])

    def test_odnosno_after_a_comma(self):
        self.assertEqual(parse("stava 2., odnosno stava 4. ovog člana")[0][:2], ("article", [{"par": ["2", "4"]}]))

    def test_point_number_in_quotation_marks(self):
        self.assertEqual(parse("u članu 230, tačkama 1, 6, 7, 8 i “10” ovog zakona")[0][:2],
                         ("act", [{"art": ["230"], "pt": ["1", "6", "7", "8", "10"]}]))

    def test_paragraph_printed_with_a_closing_parenthesis(self):
        # FBiH Zakon o inspekcijama Federacije BiH (73/14), MH-540: paragraphs printed "1)" and cited so
        z = lambda text: parse(text, title="Zakon o inspekcijama Federacije Bosne i Hercegovine")
        self.assertEqual(z("iz stava 1) ovog člana postavlja direktor")[0][:2], ("article", [{"par": ["1"]}]))  # čl. 22
        self.assertEqual(z("u stavu 2) ovog člana.")[0][:2], ("article", [{"par": ["2"]}]))  # čl. 30
        self.assertEqual(z("Odredbe st. 1), 2) i 3) ovog člana odnose se")[0][:2],  # čl. 136
                         ("article", [{"par": ["1", "2", "3"]}]))
        self.assertEqual(z("u slučaju iz člana 110. st. 2) i 3) ovog zakona u roku")[0][:2],  # čl. 112
                         ("act", [{"art": ["110"], "par": ["2", "3"]}]))
        self.assertEqual(z("iz stava 1) tačka (2) ovog člana, objekte")[0][:2],  # čl. 62: an item "(2)"
                         ("article", [{"par": ["1"], "pt": ["2"]}]))
        self.assertEqual(z("utvrđene članom 117. stav 1) tačka (2) ovog zakona")[0][:2],  # čl. 123
                         ("act", [{"art": ["117"], "par": ["1"], "pt": ["2"]}]))
        self.assertEqual(z("u smislu člana 62. stav 2) tačka 1) ovog zakona")[0][:2],
                         ("act", [{"art": ["62"], "par": ["2"], "pt": ["1"]}]))
        # a ")" that closes a parenthesis around the chain stays outside it: the parenthesis rule still applies
        self.assertEqual(parse("kaznit će se (član 49. stav 2) za prekršaj")[0][:2], ("paren", [{"art": ["49"], "par": ["2"]}]))
        # nothing that ends a chain follows: the label is not read with its ")" (and the chain has no anchor)
        self.assertEqual(z("rješenje iz stava 1) javno se objavljuje")[0][:2], (None, [{"par": ["1"]}]))  # čl. 120

    def test_point_list_stops_where_the_label_style_changes(self):
        # FBiH Pravilnik o primjeni Zakona o porezu na dohodak čl. 74: "(8)" after "tačka 1) i" is a paragraph, not a
        # point (MH-540); likewise "(4)" after "tač. od a) do d) i" (state procurement Uputstvo čl. 9)
        self.assertEqual(parse("iz člana 20. st. (1) tačka 1) i (8) tačka 2) Zakona")[0][1],
                         [{"art": ["20"], "par": ["1"], "pt": ["1"]}])
        self.assertEqual(parse("člana 47. st. (1) tač. od a) do d) i (4) Zakona")[0][1],
                         [{"art": ["47"], "par": ["1"], "pt": ["a", "d"]}])
        self.assertEqual(parse("tačke (1) i (2) ovog člana")[0][:2], ("article", [{"pt": ["1", "2"]}]))

def fake_act(articles, title="Zakon o upravnom postupku", rel="test/zakon", rank="law", sections=None, repealed=None,
             by_position=False):
    """An Act built in memory: {"čl. 1": ["(1) …", "(2) …"], …}; `sections` maps articles to their subsection,
    `repealed` is meta.json 'repealed' (MH-271), `by_position` meta.json 'paragraphs_by_position' (MH-521)."""
    import run
    act = object.__new__(run.Act)
    act.rel, act.dir, act.touched = rel, None, None
    act.meta = {"title": title, "jurisdiction": "test", "gazette": "", "rank": rank, "source_urls": ["https://x"]}
    if repealed:
        act.meta["repealed"] = repealed
    act.entries = [{"article": a, "paragraphs": ps} for a, ps in articles.items()]
    if by_position:
        act.meta["paragraphs_by_position"] = True
    act.articles = {e["article"]: run.article_facts(e, by_position) for e in act.entries}
    run.apply_repealed(act)
    act.sections = dict(sections or {})
    return act


def lint(articles, others=(), **kw):
    import run
    act = fake_act(articles, **kw)
    linter = run.Linter([act, *others])
    hits = [h for h in linter.lint_act(act) if h["category"].endswith("_ref")]
    return [(h["article"], h["target"], h.get("target_item"), h["certainty"]) for h in hits], linter


def kl(items):
    return items.kind, items.labels


class ItemsTest(unittest.TestCase):
    """Points (tačka) and indents (alineja), MH-262."""

    def test_items_of(self):
        import run
        self.assertEqual(kl(run.items_of("(1) Uvod:\n1) a,\n2) b,\n3) c.")), ("number", ["1", "2", "3"]))
        self.assertEqual(kl(run.items_of("(2) Uvod:\na) x;\nb) y.")), ("letter", ["a", "b"]))
        # an item an unofficial consolidation quotes as amended (Brčko Zakon o porezu na dohodak čl. 3, MH-73)
        self.assertEqual(kl(run.items_of("(1) Uvod:\na) x;\nb) y;\n„c) z.“")), ("letter", ["a", "b", "c"]))
        self.assertEqual(kl(run.items_of("Увод:\nа) x;\nб) y;\nв) z.")), ("letter", ["a", "b", "v"]))
        self.assertEqual(kl(run.items_of("Uvod:\n- x,\n- y.")), ("indent", ["1", "2"]))
        self.assertEqual(run.items_of("(1) Jedna rečenica.").why, "no items")
        # a paragraph printed "3)" in an article numbered so lists "1)" … under it, "3)" included (MH-540, FBiH Zakon o
        # inspekcijama čl. 90 st. 3); without `closing` such a first line is read as an item
        self.assertEqual(kl(run.items_of("3) Nalog sadrži:\n1) naziv;\n2) ime;\n3) naziv subjekta.", True, True)),
                         ("number", ["1", "2", "3"]))
        self.assertEqual(run.items_of("3) Nalog sadrži:\n1) naziv;\n2) ime.").why, "the paragraph itself is an item")
        self.assertEqual(sorted(run.label_kinds("2) Pored ovlasti iz stava 1) ovog člana.", True, True)), [])
        nested = run.items_of("Uvod:\n1) x:\na) y\nb) w\n2) z")  # MH-269: the top level of a nested list
        self.assertEqual((kl(nested), nested.nested, sorted(nested.kinds)), (("number", ["1", "2"]), True, ["letter", "number"]))
        self.assertEqual(kl(run.items_of("Uvod:\na) x:\n- y\n- w\nb) z")), ("letter", ["a", "b"]))
        self.assertEqual(run.items_of("Uvod:\na) x\nb) y\nd) z").why, "irregular numbering")  # a gap
        self.assertEqual(run.items_of("Uvod:\nk) x\n1) y\nm) z").why, "irregular numbering")  # "l)" printed "1)"
        self.assertEqual(kl(run.items_of("Uvod:\na) x\nb) y\nr) z\ns) w".replace("b) y", "b) y\nc) c\nd) d\ne) e\nf) f\n"
                         "g) g\nh) h\ni) i\nj) j\nk) k\nl) l\nm) m\nn) n\no) o\np) p")))[1][-4:], ["o", "p", "r", "s"])
        self.assertEqual(run.items_of("Uvod:\n1) x\n3) z").why, "irregular numbering")
        self.assertEqual(run.items_of("Rok iz člana\n86. ovog zakona").why, "irregular numbering")
        self.assertEqual(run.items_of("(4) Uvod:\nа) x;\nb) y;\nс) z").why, "item letters in another script than the text")
        self.assertEqual(run.items_of("a) Prva tačka\nb) druga").why, "the paragraph itself is an item")
        # MH-270: FBiH Zakon o radu čl. 24 prints "k.otkaznom roku"
        self.assertEqual(kl(run.items_of("(1) Uvod:\na. x;\nb.dužini;\nc.druge podatke.")), ("letter", ["a", "b", "c"]))

    def test_doubled_letters(self):
        """MH-377: a list that reaches the alphabet's last letter goes on with doubled letters in the same order."""
        import run
        bih = "abcdefghijklmnoprstuvz"
        lines = lambda labs: "(1) Pojmovi:\n" + "\n".join(f"{x}) t" for x in labs)
        self.assertEqual(kl(run.items_of(lines(list(bih) + ["aa", "bb"]))), ("letter", list(bih) + ["aa", "bb"]))
        latin = "abcdefghijklmnopqrstuvwxyz"   # with q, w, x, y (FBiH Odluka o izračunavanju kapitala banke čl. 2)
        self.assertEqual(kl(run.items_of(lines(list(latin) + ["aa", "bb", "cc"])))[1][-4:], ["z", "aa", "bb", "cc"])
        paren = "(1) Pojmovi:\n" + "\n".join(f"({x}) t" for x in list(bih) + ["aa"])  # "(aa)"
        self.assertEqual(kl(run.items_of(paren))[1][-2:], ["z", "aa"])
        # a gap in the single letters ("u)" then "z)", no "v)"), among the doubled letters, or doubles before the end
        self.assertEqual(run.items_of(lines([x for x in bih if x != "v"] + ["aa"])).why, "irregular numbering")
        self.assertEqual(run.items_of(lines(list(bih) + ["aa", "cc"])).why, "irregular numbering")
        self.assertEqual(run.items_of(lines(list(bih) + ["bb"])).why, "irregular numbering")
        self.assertEqual(run.items_of(lines(["a", "b", "c", "aa"])).why, "irregular numbering")
        self.assertEqual(run.items_of(lines(list(bih) + ["aa", "b"])).why, "irregular numbering")
        # the doubles follow the alphabet the singles ran in: after "…, x, y, z" (Latin) "pp, qq" is regular, after
        # "…, v, z" (BiH, no q) it is not
        self.assertEqual(run.items_of(lines(list(bih) + [c + c for c in "abcdefghijklmnopq"])).why, "irregular numbering")
        self.assertEqual(run.items_of(lines(list(latin) + [c + c for c in "abcdefghijklmnopr"])).why, "irregular numbering")
        # the list goes on inside the last item's line (state procurement Uputstvo čl. 20 st. 1: "z) …, aa) …, bb) …";
        # MH-385: the labels printed there are read as items)
        inline = "(1) Pojmovi:\n" + "\n".join(f"{x}) t," for x in bih) + " aa) u, bb) w."
        self.assertEqual(kl(run.items_of(inline))[1][-3:], ["z", "aa", "bb"])
        self.assertEqual(kl(run.items_of(lines(list(bih) + ["aa"]) + ", bb) w."))[1][-3:], ["z", "aa", "bb"])
        # a citation of the next point inside the last item is no continuation
        self.assertEqual(kl(run.items_of(lines(list(bih)) + " iz tačke aa) člana 4. ovog zakona."))[1][-1], "z")
        # a word of two letters is no label: "od) …" is not read as an item
        self.assertIsNone(run.item_style("ab) x"))

    def test_list_goes_on_inside_a_line(self):
        """MH-385: the last item(s) printed inside the line of the item before are items of the list."""
        import run
        # KS Zakon o prostornom uređenju čl. 95: "c) izvedbeni projekat i d) projekat izvedenog stanja."
        self.assertEqual(kl(run.items_of("Uvod:\na) x;\nb) y;\nc) izvedbeni projekat i d) projekat izvedenog stanja.")),
                         ("letter", ["a", "b", "c", "d"]))
        # several labels in one line, in parentheses (state Pravilnik o primjeni Zakona o PDV čl. 77 st. 5)
        self.assertEqual(kl(run.items_of("(5) Podaci o:\n(a) vrsti, (b) količinama, (c) cijenama, (d) dobavljačima."))[1],
                         ["a", "b", "c", "d"])
        # a paragraph's own number "(1)" cited in the last item is no item (FBiH Pravilnik o porezu na dobit čl. 87)
        self.assertEqual(kl(run.items_of("(2) Uz zahtjev:\na) dokaze iz stava (1) ovoga člana b) potvrda."))[1], ["a", "b"])
        # a following line after the last item (Brčko Statut čl. 1): only the labels that continue the run
        self.assertEqual(kl(run.items_of("(6) Primjenjuju se:\n(a) odluke; i (b) nalozi.\nOvi akti imaju veću snagu."))[1],
                         ["a", "b"])
        # in Cyrillic: "в) … и г) …"
        self.assertEqual(kl(run.items_of("Увод:\nа) x;\nб) y;\nв) z и г) w."))[1], ["a", "b", "v", "g"])
        # a label that does not continue the run is passed over: sub-items inside the last item, a citation, a gap
        self.assertEqual(kl(run.items_of("Uvod:\na) x;\nb) y: a) u, b) w i c) z."))[1], ["a", "b", "c"])
        self.assertEqual(kl(run.items_of("Uvod:\na) x;\nb) iz tačke c) člana 4. ovog zakona."))[1], ["a", "b"])
        self.assertEqual(kl(run.items_of("Uvod:\na) x;\nb) y i d) z."))[1], ["a", "b"])
        self.assertEqual(kl(run.items_of("Uvod:\na) x;\nb) y i c) z, d) w."))[1], ["a", "b", "c", "d"])
        # a sub-item line of the last item in another style is no continuation, a label inside it is
        self.assertEqual(kl(run.items_of("Uvod:\na) x;\nb) y:\n(a) u,\n(c) w.")), ("letter", ["a", "b"]))
        self.assertEqual(kl(run.items_of("Uvod:\na) x;\nb) y:\n- u,\n- w; i c) z.")), ("letter", ["a", "b", "c"]))
        # a numbered list is not extended
        self.assertEqual(kl(run.items_of("Uvod:\n1) x;\n2) y i 3) z.")), ("number", ["1", "2"]))

    def test_point_of_item_printed_inside_a_line(self):
        """MH-385: a reference to the item printed inside a line is no missing point; one past it is."""
        par = "(1) Dokumentacija:\na) idejni projekat;\nb) glavni projekat;\nc) izvedbeni projekat i d) projekat izvedenog stanja."
        hits, _ = lint({"čl. 2": [par], "čl. 3": ["(1) Iz člana 2. stav (1) tačka d) i tačka e) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 1 tač. e", {"kind": "letter", "label": "e"}, "certain")])

    def test_point_with_doubled_letter(self):
        bih = "abcdefghijklmnoprstuvz"
        defs = "(1) Pojmovi:\n" + "\n".join(f"{x}) t;" for x in list(bih) + ["aa", "bb"])
        hits, _ = lint({"čl. 2": [defs], "čl. 3": ["(1) Iz člana 2. stav (1) tačka cc) i tačka bb) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 1 tač. cc", {"kind": "letter", "label": "cc"}, "certain")])

    def test_point_of_this_article(self):
        hits, _ = lint({"čl. 1": ["(1) Organ:\na) x;\nb) y.", "(2) Iz stava 1. tačka c) ovog člana i tačke b) stava 1. ovog člana."]})
        self.assertEqual(hits, [("čl. 1", "čl. 1 st. 1 tač. c", {"kind": "letter", "label": "c"}, "certain")])

    def test_point_of_another_article_without_paragraph(self):
        hits, _ = lint({"čl. 2": ["Pojmovi:\n1) x,\n2) y."], "čl. 3": ["Iz člana 2. tačka 5) ovog zakona i člana 2. tačka 2) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 1 tač. 5", {"kind": "number", "label": "5"}, "certain")])

    def test_only_paragraph_with_a_list(self):
        hits, _ = lint({"čl. 2": ["(1) Uvod.", "(2) Pojmovi:\n1) x,\n2) y."], "čl. 3": ["(1) Iz člana 2. tačka 3) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 2 tač. 3", {"kind": "number", "label": "3"}, "certain")])

    def test_indent(self):
        hits, _ = lint({"čl. 4": ["Organi su:\n- vlada,\n- ministarstvo."], "čl. 5": ["Iz člana 4. alineja 3. ovog zakona."]})
        self.assertEqual(hits, [("čl. 5", "čl. 4 st. 1 al. 3", {"kind": "indent", "label": "3"}, "certain")])

    def test_short_form_reaches_the_checks(self):
        """MH-421: "člana 41. (6)" where čl. 41 has two paragraphs; "člana 2. (1) n)" of an article with one
        unnumbered paragraph reads that paragraph and reports nothing."""
        arts = {"čl. 2": ["Pojmovi:\na) x,\nb) y."], "čl. 41": ["(1) Ne:\na) x;\nb) y.", "(2) Dva."],
                "čl. 55": ["(1) Iz člana 41. (1) b) i 41. (6) ovog zakona, člana 41. (1) c) ovog zakona i člana 2. (1) b) "
                           "ovog zakona."]}
        hits, _ = lint(arts)
        self.assertEqual(hits, [("čl. 55", "čl. 41 st. 6", None, "certain"),
                                ("čl. 55", "čl. 41 st. 1 tač. c", {"kind": "letter", "label": "c"}, "certain")])

    def test_unresolved_cases_are_not_reported(self):
        cases = {
            "no items": {"čl. 1": ["(1) Organ odlučuje: a) o x, b) o y.", "(2) Iz stava 1. tačka c) ovog člana."]},
            "letter cited, paragraph lists number items (the other kind only in sub-items)":
                {"čl. 1": ["(1) Uvod:\n1) x:\na) y\n2) z", "(2) Iz stava 1. tačka c) ovog člana."]},
            "number cited, no paragraph cited, article has several paragraphs (tačka may name a paragraph)":
                {"čl. 1": ["(1) Jedna.", "(2) Uvod\n– nastavak.", "(3) Treća."], "čl. 2": ["Iz člana 1. tačka 3 ovog zakona."]},
            "number cited, no paragraph cited, within the paragraph count (tačka may name a paragraph)":
                {"čl. 1": ["Jedna rečenica."], "čl. 2": ["Iz člana 1. tačka 1 ovog zakona."]},
            "irregular numbering": {"čl. 1": ["(1) Uvod:\na) x\nb) y\nd) z", "(2) Iz stava 1. tačka c) ovog člana."]},
            "indent of a point": {"čl. 1": ["(1) Uvod:\n- x\n- z", "(2) Iz stava 1. tačka 2. alineja 3. ovog člana."]},
            "points of several paragraphs": {"čl. 1": ["(1) U:\n1) x", "(2) U:\n1) x", "(3) Iz st. 1. i 2. tačka 4) ovog člana."]},
            "no paragraph cited, article has several lists": {"čl. 1": ["(1) U:\n1) x", "(2) U:\n1) x"], "čl. 2": ["Iz člana 1. tačka 4) ovog zakona."]},
            "letter cited in another script than the list": {"čl. 1": ["(1) U:\na) x\nb) y", "(2) Iz stava (1) tačka с) ovog člana."]},
        }
        for why, arts in cases.items():
            hits, linter = lint(arts)
            self.assertEqual(hits, [], why)
            self.assertEqual(linter.stats["unresolved: points: " + why], 1, why)

    def test_nested_list_is_read_by_its_top_level(self):
        hits, _ = lint({"čl. 1": ["(1) Uvod:\n1) x:\na) y\nb) w\n2) z", "(2) Iz stava 1. tačka 3) i tačka 2) ovog člana."]})
        self.assertEqual(hits, [("čl. 1", "čl. 1 st. 1 tač. 3", {"kind": "number", "label": "3"}, "certain")])

    def test_point_of_a_paragraph_without_items(self):
        """MH-269: no items at all, or items of the other kind only; probable."""
        hits, _ = lint({"čl. 1": ["(1) Jedna rečenica.", "(2) Iz stava 1. tačke d) i e) ovog člana."]})
        self.assertEqual(hits, [("čl. 1", "čl. 1 st. 1 tač. d", {"kind": "letter", "label": "d"}, "probable"),
                                ("čl. 1", "čl. 1 st. 1 tač. e", {"kind": "letter", "label": "e"}, "probable")])
        hits, _ = lint({"čl. 2": ["Prestaje:\n1) x,\n2) y."], "čl. 3": ["Iz člana 2. tačka b) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 1 tač. b", {"kind": "letter", "label": "b"}, "probable")])
        hits, _ = lint({"čl. 2": ["Program donosi organ."], "čl. 3": ["Iz člana 2. stav 1. tačka 5) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 1 tač. 5", {"kind": "number", "label": "5"}, "probable")])
        # a citation inside the cited paragraph is not one of its items
        hits, _ = lint({"čl. 1": ["(1) Iz tačke a) člana 9. ovog zakona.", "(2) Iz stava 1. tačka a) ovog člana."],
                        "čl. 9": ["Uvod:\na) x"]})
        self.assertEqual([h[1] for h in hits], ["čl. 1 st. 1 tač. a"])

    def test_paragraph_out_of_range_reports_the_paragraph_only(self):
        hits, _ = lint({"čl. 1": ["(1) U:\n1) x", "(2) Iz stava 3. tačka 9) ovog člana."]})
        self.assertEqual(hits, [("čl. 1", "čl. 1 st. 3", None, "certain")])


    def test_paragraphs_by_position(self):
        # meta.json 'paragraphs_by_position' (MH-521, Županija Posavska Zakon o zdravstvenoj zaštiti): entries are the
        # paragraphs, and lines "1.", "2.", … inside an entry are its points, not further paragraphs
        arts = {"čl. 19": ["Primarna zaštita obuhvaća:\n1. a;\n2. b;\n3. c.", "Primarna zaštita naročito provodi:\n1. d;\n2. e."],
                "čl. 20": ["Poslove iz članka 19. stavak 2. točka 3. ovog Zakona i članka 19. stavka 3. ovog Zakona.",
                           "Iz članka 19. stavak 2. točka 2. ovog Zakona."]}
        title = "Zakon o zdravstvenoj zaštiti"
        hits, linter = lint(arts, title=title)
        # without the record the lines could be paragraphs: st. 3 is within the count, the points are not checked
        self.assertEqual(hits, [])
        self.assertEqual(linter.stats["unresolved: points: paragraphs not all numbered, entries and count differ"], 2)
        hits, linter = lint(arts, title=title, by_position=True)
        self.assertEqual(hits, [("čl. 20", "čl. 19 st. 2 tač. 3", {"kind": "number", "label": "3"}, "probable"),
                                ("čl. 20", "čl. 19 st. 3", None, "probable")])
        self.assertEqual(linter.stats["points checked"], 2)

# A miniature of the FBiH Constitution's numbering (chapter, section letter, article; numbered subsections).
FBIH = {"čl. II.B.1": ["(1) Postoje tri ombudsmena."], "čl. IV.A.17a": ["Vitalni interesi su:\n- x;\n- y."],
        "čl. IV.C.10": ["(1) a", "(2) b", "(3) c"], "čl. V.7": ["(1) a", "(2) b"], "čl. V.11": ["1. a\n2. b\n3. c"],
        "čl. IX.11a": ["Zastupljenost."]}
FBIH_SECTIONS = {"čl. IV.A.17a": "5. Definicija vitalnog interesa", "čl. V.7": "2. Zakonodavna tijela kantona",
                 "čl. V.11": "4. Kantonalno sudstvo", "čl. IX.11a": "1. Proporcionalna zastupljenost"}


def fbih(text):
    return lint({**FBIH, "čl. IX.3": [text]}, title="Ustav Federacije Bosne i Hercegovine", rank="constitution",
                sections=FBIH_SECTIONS)


class RepealedTest(unittest.TestCase):
    """Articles printed without text whose repeal only a footnote states, recorded in meta.json 'repealed' (MH-271)."""

    ARTS = {"čl. IV.B.5": ["(1) a"], "čl. IV.B.6": [], "čl. IV.B.8": [],
            "čl. IV.B.7": ["u skladu sa članovima IV. B. 5, IV. B.\n8 i IV. C. 6;\npostupka utvrđenog u članu IV. B. 6. (1)."],
            "čl. IV.C.6": ["(1) a"]}
    REP = {"čl. IV.B.6": {"by": "Amendment XLVI", "footnote": "37) Odredbe ovog člana prestale su da važe na osnovu Amandmana XLVI."},
           "čl. IV.B.8": {"by": "Amendment XCI", "footnote": "41) Član IV.B.3.8. se briše Amandmanom XCI."}}

    def run_lint(self, repealed):
        import run
        act = fake_act(self.ARTS, title="Ustav Federacije Bosne i Hercegovine", rank="constitution", repealed=repealed)
        linter = run.Linter([act])
        return [h for h in linter.lint_act(act) if h["category"] in ("ref_to_deleted", "broken_internal_ref")], linter

    def test_reference_to_a_repealed_article_is_reported(self):
        hits, linter = self.run_lint(self.REP)
        self.assertEqual([(h["category"], h["target"], h["target_paragraph"]) for h in hits],
                         [("ref_to_deleted", "čl. IV.B.8", None), ("ref_to_deleted", "čl. IV.B.6", None)])
        self.assertIn("'37) Odredbe ovog člana prestale su da važe na osnovu Amandmana XLVI.' (repealed by Amendment XLVI",
                      hits[1]["evidence"])
        self.assertEqual(linter.stats["unresolved: paragraph of an article without text"], 0)

    def test_article_another_act_repealed(self):
        # MH-392: Brčko 2/12 čl. 90 repeals čl. 161–224 of the Zakon o registru zemljišta; "kind": "act".
        rep = {"čl. IV.B.6": {"by": "Zakon X 2/12, čl. 90", "footnote": "Stavljaju se van snage članovi …", "kind": "act"}}
        hits, _ = self.run_lint(rep)
        self.assertEqual([h["target"] for h in hits if h["category"] == "ref_to_deleted"], ["čl. IV.B.6"])
        evidence = [h for h in hits if h["target"] == "čl. IV.B.6"][0]["evidence"]
        self.assertIn("was repealed by Zakon X 2/12, čl. 90, which reads 'Stavljaju se van snage članovi …'", evidence)
        self.assertNotIn("footnote", evidence)

    def test_the_repealing_clause_itself_is_not_reported(self):
        # MH-668: 71/12 čl. 18 repeals čl. 29–33 and 75–84 of the Pravilnik o medicinskim sredstvima 4/10 and is in
        # corpus/ too; its own citation of them is not an error, another provision's citation still is.
        import run
        clause = ("Ovaj Pravilnik stupa na snagu osmog dana i istim se stavljaju van snage odredbe člana 29. "
                  "Pravilnika o medicinskim sredstvima.")
        target = fake_act({"čl. 28": ["a"], "čl. 29": []}, title="Pravilnik o medicinskim sredstvima", rel="test/a",
                          rank="bylaw", repealed={"čl. 29": {"by": "71/12 čl. 18", "footnote": clause, "kind": "act"}})
        later = fake_act({"čl. 17": ["U skladu sa članom 29. Pravilnika o medicinskim sredstvima."], "čl. 18": [clause]},
                         title="Pravilnik B", rel="test/b", rank="bylaw")
        linter = run.Linter([target, later])
        hits = [(h["article"], h["category"], h["target"]) for h in linter.lint_act(later)]
        self.assertEqual(hits, [("čl. 17", "ref_to_deleted", "čl. 29")])
        self.assertEqual(linter.stats["references by the clause that repeals them"], 1)

    def test_without_the_record_a_paragraph_stays_unresolved(self):
        hits, linter = self.run_lint(None)
        self.assertEqual(hits, [])
        self.assertEqual(linter.stats["unresolved: paragraph of an article without text"], 1)

    def test_record_of_an_article_with_text_is_an_error(self):
        with self.assertRaises(ValueError):
            fake_act({"čl. 1": ["(1) a"]}, repealed={"čl. 1": {"by": "x", "footnote": "1) x"}})
        with self.assertRaises(ValueError):
            fake_act({"čl. 1": ["(1) a"]}, repealed={"čl. 2": {"by": "x", "footnote": "1) x"}})


class UnanchoredTest(unittest.TestCase):
    """Anchor rules for references that name no act by "ovog zakona" (MH-263)."""

    def test_homoglyphs_read_by_shape_in_latin_text(self):
        from refs import read
        self.assertEqual(read("člana 1.8а, 1.8b ili 1.8с"), "člana 1.8a, 1.8b ili 1.8c")
        self.assertEqual(read("члана 5. овог закона"), "člana 5. ovog zakona")  # Cyrillic text: by sound
        ids = ["čl. 1.8a", "čl. 1.8b", "čl. 1.8c"]
        self.assertEqual(parse("članova 1.8а, 1.8b ili 1.8с Izbornog", ids=ids, title="Izborni zakon Bosne i Hercegovine")[0][1],
                         [{"art": ["1.8a", "1.8b", "1.8c"]}])

    def test_letter_after_a_dot(self):
        self.assertEqual(parse("člana 1.7.a ovog zakona", ids=["čl. 1.7a"], title="Izborni zakon Bosne i Hercegovine")[0][:2],
                         ("act", [{"art": ["1.7a"]}]))
        ids = list(FBIH)
        self.assertEqual(parse("članom IX. 11.a. ovog ustava", ids=ids, title="Ustav Federacije")[0][1], [{"art": ["IX.11a"]}])
        # a letter followed by ")" is a point, not the article's letter: the chain is not read
        self.assertEqual(parse("članu IV.A.18.a) tač. 5. ovog Ustava", ids=ids, title="Ustav Federacije")[0][1], [{"pt": ["5"]}])

    def test_letter_after_a_dot_in_a_plainly_numbered_act(self):
        # Zakon o radu u institucijama BiH čl. 86f (MH-274): the act has čl. 86c, 86d, 86e
        ids = IDS + ["čl. 86c", "čl. 86d", "čl. 86e"]
        self.assertEqual(parse("čl. 6, 86.c, 86.d i 86.e ovog zakona", ids=ids, title="Zakon o radu")[0][:2],
                         ("act", [{"art": ["6", "86c", "86d", "86e"]}]))
        # a letter followed by ")" stays a point, and one followed by a number is not an article's letter
        self.assertEqual(parse("člana 5.a) ovog zakona")[0][1], [{"art": ["5"]}])
        self.assertEqual(parse("člana 5.i 6. ovog zakona")[0][1], [{"art": ["5"]}])

    def test_odnosno_iz_between_chains(self):
        # state ZUP čl. 139a (MH-274): both chains take the anchor
        self.assertEqual(parse("rješenja iz člana 208. stav (1), odnosno iz člana 235. stav (1) ovog zakona")[0][:2],
                         ("act", [{"art": ["208"], "par": ["1"]}, {"art": ["235"], "par": ["1"]}]))
        # another noun between the chains: the first chain is not read with the anchor
        self.assertEqual(parse("člana 194 stava 1 i člana 198 i uvjerenja iz člana 105 stava 1 ovog zakona")[0][0], None)
        # ", odnosno iz" before a paragraph keyword is not read either
        self.assertEqual(parse("člana 5. stav 1., odnosno iz stava 2. ovog člana")[0][0], None)

    def test_roman_numeral_is_read_whole(self):
        self.assertEqual(parse("članu IV.5.17.a. ovog ustava", ids=list(FBIH), title="Ustav Federacije")[0][:2],
                         ("act", [{"art": ["IV.5.17a"]}]))

    def test_fbih_constitution_cites_itself_without_anchor(self):
        hits, linter = fbih("u skladu sa članom IV. C. 10. (3) i članom IV. C. 10. (4).")
        self.assertEqual(hits, [("čl. IX.3", "čl. IV.C.10 st. 4", None, "probable")])
        self.assertEqual(linter.stats["resolved by rule: roman_self"], 1)  # one chain of two sub-chains
        # another act named after the chain, or a one-part id: not read
        for text in ("u skladu sa članom IV. C. 10. (4) Ustava Bosne i Hercegovine.", "u skladu sa članom III (4)."):
            hits, linter = fbih(text)
            self.assertEqual((hits, linter.stats["resolved by rule: roman_self"]), ([], 0), text)

    def test_subsection_qualified_ids(self):
        hits, linter = fbih("lista iz člana IV.5.17.a. ovog ustava, članom V.2.7. stav 3. ovog ustava i stav 2. člana V.4.11. "
                            "ovog Ustava, te člana IV.7.17.a. ovog ustava.")
        self.assertEqual(hits, [("čl. IX.3", "čl. V.7 st. 3", None, "probable"), ("čl. IX.3", "čl. IV.7.17a", None, "probable")])
        self.assertEqual(linter.stats["subsection-qualified ids"], 4)

    def test_penal_provision(self):
        arts = {"čl. 58": ["(1) a", "(2) b"],
                "čl. 281": ["(1) Novčanom kaznom od 5.000 do 25.000 KM kazniće se za prekršaj institucija:\n"
                            "1) ako izvrši pozivanje noću suprotno odredbi člana 58 stava 3;\n"
                            "2) ako postupi suprotno članu 58 stavu 2, u vezi s članom 58 stavom 4)."]}
        hits, linter = lint(arts)
        self.assertEqual(hits, [("čl. 281", "čl. 58 st. 3", None, "probable"), ("čl. 281", "čl. 58 st. 4", None, "probable")])
        self.assertEqual(linter.stats["resolved by rule: penal"], 3)
        # no fine in the article, the clause goes on, or an act is named on the line: not read
        for text in ("Rok iz člana 58 stava 3;", "Novčanom kaznom kaznit će se ko prema članu 58 stavu 3 postupi.",
                     "Novčanom kaznom kaznit će se ko postupi suprotno Zakonu o radu, članu 58 stavu 3;"):
            hits, linter = lint({"čl. 58": ["(1) a", "(2) b"], "čl. 281": [text]})
            self.assertEqual((hits, linter.stats["resolved by rule: penal"]), ([], 0), text)

    def test_penal_provision_closed_by_an_abbreviated_act(self):
        fine = "Novčanom kaznom od 500 KM kaznit će se ko unese robu (čl. 48. i 202, u vezi s članom 3.{})."
        hits, linter = lint({"čl. 6": [fine.format(" ZCPBiH")]})
        self.assertEqual((hits, linter.stats["resolved by rule: penal"]), ([], 0))
        hits, linter = lint({"čl. 6": [fine.format("")]})   # no act named: still this act
        self.assertEqual({h[1] for h in hits}, {"čl. 48", "čl. 202", "čl. 3"})

    def test_own_title(self):
        title = "Izborni zakon Bosne i Hercegovine"
        arts = {"čl. 1.8": ["(1) a"], "čl. 1.10": ["u skladu s članom 1.8 stav (2) Izbornog zakona BiH i članom 1.8 stav (3) "
                                                  "Izbornog zakona Bosne i Hercegovine."]}
        hits, linter = lint(arts, title=title)
        self.assertEqual(hits, [("čl. 1.10", "čl. 1.8 st. 2", None, "probable"), ("čl. 1.10", "čl. 1.8 st. 3", None, "probable")])
        self.assertEqual(linter.stats["resolved by rule: title"], 2)
        # the same title with a gazette is an earlier act of that title
        hits, linter = lint({"čl. 1": ["(1) a"], "čl. 2": ["po članu 1. stav 4. Zakona o radu („Službene novine“, broj 43/99)"]},
                            title="Zakon o radu")
        self.assertEqual((hits, linter.stats["unresolved: own title followed by a gazette"]), ([], 1))

    def test_title_with_the_gazette_of_another_act(self):
        # FBiH Zakon o krvi i krvnim sastojcima čl. 63 st. 3 (MH-3092): the health care law of 1997, not that of 2010
        law = fake_act({"čl. 85": ["a"]}, title="Zakon o zdravstvenoj zaštiti")
        law.rel, law.meta["gazette"] = "fbih/z", "Službene novine Federacije BiH 46/10, 75/13"
        text = 'odredbe člana 85. stav 2. Zakona o zdravstvenoj zaštiti ("Službene novine Federacije BiH", {}).'
        for issue, found in (("broj 29/97", 0), ("br. 46/10 i 75/13", 1), ("br. 46/10, 75/13 i 1/20", 1)):
            hits, linter = lint({"čl. 1": [text.format(issue)]}, [law], title="Zakon o krvi")
            self.assertEqual((len(hits), linter.stats["unresolved: title followed by the gazette of another act"]), (found, 1 - found))

    def test_title_of_an_act_later_than_an_ended_one(self):
        # FBiH measures on interest rates 79/22 … 98/25 čl. 3 st. 2 (MH-3131): the credit risk decision of 2019, not that of 2025
        import run
        target = fake_act({"čl. 19": ["a"]}, title="Odluka o upravljanju kreditnim rizikom")
        target.rel, target.meta["published"] = "fbih/z", {"date": "2025-12-31"}
        ended = {"date": "2026-07-01"}
        for ends, last, skipped in ((ended, "2025-12-24", True), ({"unrepealed": "x"}, "2025-12-24", False),
                                    (ended, "2026-01-02", False)):
            act = fake_act({"čl. 3": ["u skladu sa članom 19. stav (4) Odluke o upravljanju kreditnim rizikom."]})
            act.meta.update(published={"date": "2022-10-05"},
                            validity={"ends": ends, "provisions": [{"published": {"date": last}}]})
            self.assertEqual(run.outlived(act, target), skipped)

    def test_bare_ustava_in_a_constitution(self):
        arts = {"čl. 85": ["(1) a", "Odredbe čl. 85. do 89. Ustava o predsjedniku odnose se i na potpredsjednika."],
                "čl. 86": ["a"], "čl. 87": ["a"], "čl. 88": ["a"]}
        hits, linter = lint(arts, title="Ustav Republike Srpske", rank="constitution")
        self.assertEqual(hits, [("čl. 85", "čl. 89", None, "probable")])
        self.assertEqual(linter.stats["resolved by rule: ustava"], 1)
        hits, linter = lint({**arts, "čl. 85": ["prema članu 89. Ustava Bosne i Hercegovine"]}, title="Ustav Republike Srpske",
                            rank="constitution")
        self.assertEqual((hits, linter.stats["resolved by rule: ustava"]), ([], 0))
        # USK Constitution čl. V.A.14 (MH-2311) misprints the qualifier
        hits, linter = lint({**arts, "čl. 85": ["sadržanoj u članu 89. Ustava Fedracije"]}, title="Ustav Republike Srpske",
                            rank="constitution")
        self.assertEqual((hits, linter.stats["resolved by rule: ustava"]), ([], 0))
        hits, linter = lint(arts, title="Zakon o radu")  # in a law, "Ustava" is not this act
        self.assertEqual((hits, linter.stats["resolved by rule: ustava"]), ([], 0))


class ClosingParagraphLabels(unittest.TestCase):
    """Articles whose paragraphs are printed "1)", "2)", … (FBiH Zakon o inspekcijama Federacije BiH, MH-540)."""

    def test_numbering(self):
        import run
        art = run.numbering({"article": "čl. 90", "paragraphs": [
            "1) Nadzor se vrši na osnovu naloga.", "2) Nalog izdaje glavni inspektor.",
            "3) Nalog sadrži:\n1) naziv;\n2) ime;\n3) naziv subjekta;\n4) predmet."]})
        self.assertEqual((art.count, art.numbered, art.closing), (3, True, True))   # not 4, the longest run of "N)"
        art = run.numbering({"article": "čl. 44", "paragraphs": ["2) Protiv rješenja iz stava 1) ovog člana …"]})
        self.assertEqual((art.count, art.closing), (1, False))   # one paragraph left after U-1/15: not numbered so

    def test_points_and_paragraphs_checked(self):
        arts = {"čl. 1": ["1) Nalog sadrži:\n1) naziv;\n2) ime;\n3) naziv subjekta.",
                          "2) Podaci iz stava 1) tačka 3) ovog člana i stava 1) tačka 4) ovog člana.",
                          "3) Odredbe st. 1), 2) i 4) ovog člana."]}
        hits, linter = lint(arts)
        self.assertEqual(hits, [("čl. 1", "čl. 1 st. 1 tač. 4", {"kind": "number", "label": "4"}, "certain"),
                                ("čl. 1", "čl. 1 st. 4", None, "certain")])
        self.assertEqual(linter.stats["unresolved"], 0)


class PrepositionAfterPoints(unittest.TestCase):
    """'u' between "tačkama" and "članu" is no point label (FBiH state aid decree 27/18 čl. 47, MH-2206)."""

    def test_preposition(self):
        arts = {"čl. 1": ["(1) Oblici su:\na) prvi;\nb) drugi."],
                "čl. 2": ["U oblicima navedenim u tačkama u članu 1. stav (1) ove uredbe.", "Iz tačke c) člana 1. stav (1) ove uredbe."]}
        hits, _ = lint(arts, title="Uredba o oblicima")
        self.assertNotIn(("čl. 2", "čl. 1 st. 1 tač. u", {"kind": "letter", "label": "u"}, "certain"), hits)
        self.assertIn("čl. 1 st. 1 tač. c", [h[1] for h in hits])


class DeletedArticles(unittest.TestCase):
    """The forms of a deleted article's text that run.DELETED accepts (MH-79: Brčko Zakon o preduzećima čl. 291)."""

    def test_forms(self):
        from run import DELETED
        for text in ["(brisano)", "(brisan Amandmanom C)", "Брисан.",
                     "Član brisan odredbama člana 23 Zakona o izmjenama Zakona o preduzećima Brčko distrikta BiH "
                     "(Službeni glasnik Brčko distrikta Bosne i Hercegovine, broj 34/07).",
                     "Član 41a brisan Zakonom o izmjenama i dopunama Krivičnog zkona Brčko distrikta Bosne i "
                     "Hercegovine ( Službeni glasnik Brčko distrikta BiH broj 50/18)."]:   # MH-2315
            self.assertTrue(DELETED.match(text), text)
        for text in ["Član 5. ovog zakona primjenjuje se.", "Brisanje iz registra vrši sud."]:
            self.assertFalse(DELETED.match(text), text)


if __name__ == "__main__":
    unittest.main()
