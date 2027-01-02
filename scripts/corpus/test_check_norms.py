"""Tests for check_norms.py, and the check itself over every norms.jsonl in corpus/."""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

import check_norms

ARTICLES = [
    {"article": "čl. 1", "paragraphs": ["(1) Žalba se izjavljuje u roku od 15 dana od dana dostave rješenja.",
                                        "(2) Rješenje se izvršava:\n1) istekom roka za žalbu;\n2) dostavom stranci."]},
    {"article": "čl. 2", "paragraphs": ["(brisano)"]},
    {"article": "čl. 2a", "paragraphs": ["Ovaj zakon stupa na snagu osmog dana."]},
]


def norm(article: str, nid: str, quote: str, **extra) -> dict:
    line = {"id": f"state/probni-zakon#{nid}", "article": article, "modality": "obligation", "addressee": "party",
            "action": "appeal", "conditions": [], "values": {}, "refs": [], "quote": quote}
    line.update(extra)
    return line


class Repealed(unittest.TestCase):
    def test_deleted_article_forms(self):   # MH-79: Brčko Zakon o preduzećima prints "Član brisan odredbama …"
        for text in ["(brisano)", "(брисано)", "brisan.", "Briše se.", "(ne primjenjuje se)", "Član brisan odredbama člana 23 Zakona o izmjenama Zakona o preduzećima.",
                     "Članak 72 brisan Zakonom o izmjenama i dopunama Zakon o zdravstvenom osiguranju (MH-125)",
                     "(brisan Amandmanom C)", "(brisan na osnovu tačke 7. Amandmana LVII)"]:   # RS Constitution, MH-2328
            self.assertTrue(check_norms.REPEALED.match(text), text)
        self.assertFalse(check_norms.REPEALED.match("Član 5. se briše iz registra."))
        self.assertFalse(check_norms.REPEALED.match("(brisan Amandmanom C) Vlada ima predsjednika."))
        self.assertFalse(check_norms.REPEALED.match("Član 5 brisanjem iz registra prestaje članstvo."))


class ArticleIds(unittest.TestCase):
    def test_doubled_letter_suffix(self):   # MH-206: HNK Zakon o unutrašnjim poslovima čl. 19ee, 19gg
        m = check_norms.ARTICLE.fullmatch("čl. 19gg st. 3")
        self.assertEqual((m.group("art"), m.group("st")), ("19gg", "3"))
        self.assertIsNone(check_norms.ARTICLE.fullmatch("čl. 19ab"))
        self.assertEqual(check_norms.ARTICLE.fullmatch("čl. 30lj").group("art"), "30lj")


class CheckNorms(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(dir=check_norms.CORPUS))
        self.act = self.tmp / "probni-zakon"
        self.act.mkdir()
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES))
        self.addCleanup(shutil.rmtree, self.tmp)

    def run_check(self, lines: list[dict]) -> list[str]:
        path = self.act / "norms.jsonl"
        path.write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in lines))
        problems = check_norms.check(self.act, path)
        return [p.replace(f"{self.tmp.name}/", "") for p in problems]

    def good(self) -> list[dict]:
        return [norm("čl. 1 st. 1", "cl-1-1", "Žalba se izjavljuje u roku od 15 dana", values={"deadline_days": 15}),
                norm("čl. 1 st. 2 tač. 2", "cl-1-2-t2", "dostavom stranci"),
                norm("čl. 1 st. 2", "cl-1-2", "Rješenje se … dostavom stranci"),
                norm("čl. 2a", "cl-2a", "Ovaj zakon  stupa\nna snagu", modality="definition")]

    def test_good_file_passes(self):
        lines = self.good()
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", f"{self.tmp.name}/probni-zakon")
        self.assertEqual(self.run_check(lines), [])

    def test_problems_are_reported(self):
        lines = self.good()
        lines[0]["quote"] = "Žalba se izjavljuje u roku od 8 dana"
        lines[1]["article"] = "čl. 1 st. 2 tač. 3"
        lines[2]["article"] = "čl. 1 st. 2 tač. 1"   # the lead-in is not part of item 1
        lines[2]["modality"] = "must"
        lines[3]["values"] = {"Rok": True}
        problems = "\n".join(self.run_check(lines))
        for text in ("quote is not verbatim", "has no list item 3)", "modality must be", "snake_case",
                     "must be a number or a string", "not verbatim in čl. 1 st. 2 tač. 1", "id 'state/probni-zakon#cl-1-1'"):
            self.assertIn(text, problems)
        self.assertNotIn("no norm for čl. 2\n", problems + "\n")   # repealed article needs no norm

    def test_coverage_and_order(self):
        lines = self.good()
        problems = "\n".join(self.run_check([lines[3], lines[0]]))
        self.assertIn("čl. 1 is out of article order", problems)
        problems = "\n".join(self.run_check(lines[:1]))
        self.assertIn("no norm for čl. 2a", problems)

    def test_article_annulled_in_meta_needs_no_norm(self):
        """An article meta.json lists under `repealed` (annulled, empty text) needs no norm (MH-131)."""
        lines = self.good()
        problems = "\n".join(self.run_check(lines[:1]))
        self.assertIn("no norm for čl. 2a", problems)
        (self.act / "meta.json").write_text(json.dumps({"repealed": {"čl. 2a": {"by": "U-1/26"}}}))
        problems = "\n".join(self.run_check(lines[:1]))
        self.assertNotIn("no norm for čl. 2a", problems)

    def test_entries_without_article_number_need_no_norm(self):
        """A preamble or a ratification decision ("preambula", "odluka") has no norm id form (MH-244)."""
        entries = [{"article": "odluka", "paragraphs": ["Ratifikuje se Protokol."]},
                   {"article": "preambula", "paragraphs": ["Države članice ovog protokola,"]}] + ARTICLES
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in entries))
        lines = self.good()
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", f"{self.tmp.name}/probni-zakon")
        self.assertEqual(self.run_check(lines), [])

    def test_article_number_printed_twice(self):
        """An amending act may number a new article like an existing one (two "čl. 173a", MH-249): a norm citing the
        number may quote either entry, ids go on with '.2', and each entry needs its own norm."""
        articles = [{"article": "čl. 173", "paragraphs": ["Ministar donosi pravilnike."]},
                    {"article": "čl. 173a", "paragraphs": ["U roku do 30 dana ministar će uskladiti akte."]},
                    {"article": "čl. 173a", "paragraphs": ["Ministar će u roku od šest mjeseci donijeti pravilnik."]}]
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = [norm("čl. 173", "cl-173", "Ministar donosi pravilnike."),
                 norm("čl. 173a", "cl-173a", "ministar će uskladiti akte"),
                 norm("čl. 173a", "cl-173a.2", "u roku od šest mjeseci donijeti pravilnik")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        problems = "\n".join(self.run_check(lines[:2]))
        self.assertIn("no norm for čl. 173a", problems)
        problems = "\n".join(self.run_check([lines[0], lines[2], lines[1]]))
        self.assertIn("čl. 173a is out of article order", problems)

    def test_unnumbered_paragraphs_by_position(self):
        """RS acts number neither paragraphs nor some points: st. P is the P-th paragraph, tač. T may be "(T)"."""
        articles = [{"article": "čl. 5", "paragraphs": ["Organ rešava na osnovu zakona.",
                                                        "Postupak će se ponoviti:\n(1) ako se sazna za nove činjenice;\n(2) ako je isprava lažna."]}]
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = [norm("čl. 5 st. 1", "cl-5-1", "Organ rešava na osnovu zakona."),
                 norm("čl. 5 st. 2", "cl-5-2", "Postupak će se ponoviti"),
                 norm("čl. 5 st. 2 tač. 2", "cl-5-2-t2", "ako je isprava lažna")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        lines[0]["quote"] = "Postupak će se ponoviti"
        lines[2]["article"] = "čl. 5 st. 3"
        problems = "\n".join(self.run_check(lines))
        self.assertIn("not verbatim in čl. 5 st. 1", problems)
        self.assertIn("čl. 5 has no paragraph (3)", problems)

    def test_list_items_past_z_and_with_a_full_stop(self):
        """MH-371: "mm)" runs to the next lettered item, not to the end; items "g." and "2." on their own lines."""
        text = "Pojmovi:\nll) prvi pojam,\nmm) drugi pojam,\nnn) treći pojam."
        self.assertEqual(check_norms.list_item(text, "mm"), "\nmm) drugi pojam,")
        self.assertEqual(check_norms.list_item(text, "ll"), "\nll) prvi pojam,")
        text = "Zadaci su:\na. da prima depozite;\nb. da izdaje propise."
        self.assertEqual(check_norms.list_item(text, "a"), "\na. da prima depozite;")
        self.assertEqual(check_norms.list_item("1. Prvi stav.\n2. Drugi stav.", "1"), None)  # not the first line
        self.assertEqual(check_norms.list_item("1. Prvi stav.\n2. Drugi stav.", "2"), "\n2. Drugi stav.")

    def test_item_labelled_like_its_paragraph(self):
        """MH-540: in a paragraph printed "3)" (FBiH Zakon o inspekcijama čl. 90 st. 3) item "3)" is the line below,
        not the paragraph's own label; so is item "(1)" under a paragraph printed "1)" (čl. 62 st. 1). Where no later
        line has the label, the first line is the item (RS acts whose entries are items)."""
        text = "3) Nalog sadrži:\n1) naziv;\n2) ime;\n3) naziv subjekta;\n4) predmet."
        self.assertEqual(check_norms.list_item(text, "3"), "\n3) naziv subjekta;")
        self.assertEqual(check_norms.list_item(text, "1"), "\n1) naziv;")
        text = "1) Inspektor je ovlašten:\n(1) utvrditi identitet;\n(2) ući u objekte."
        self.assertEqual(check_norms.list_item(text, "1"), "\n(1) utvrditi identitet;")
        self.assertEqual(check_norms.list_item("1) prvo,\n2) drugo.", "1"), "1) prvo,")

    def test_constitution_ids_and_partial_coverage(self):
        """Roman article ids, paragraphs printed "7. Title", lettered items; norms_partial skips coverage (MH-63)."""
        articles = [{"article": "čl. I", "paragraphs": ["Uvod bez broja.", "7. Državljanstvo\nPostoji državljanstvo, pod uslovom da:\n"
                                                        "a) Svi su državljani.\nb) Niko ne može biti lišen."]},
                    {"article": "čl. IV.B.7", "paragraphs": ["(1) Predsjednik imenuje Vladu."]},
                    {"article": "čl. 9", "paragraphs": ["Ostalo."]}]
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = [norm("čl. I st. 7", "cl-I-7", "Postoji državljanstvo"),
                 norm("čl. I st. 7 tač. b", "cl-I-7-tb", "Niko ne može biti lišen."),
                 norm("čl. IV.B.7 st. 1", "cl-IV.B.7-1", "Predsjednik imenuje Vladu.")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        problems = self.run_check(lines)
        self.assertEqual(problems, [f"probni-zakon/norms.jsonl: no norm for čl. 9"])
        (self.act / "meta.json").write_text(json.dumps({"norms_partial": "only compared provisions"}))
        self.assertEqual(self.run_check(lines), [])
        lines[1]["quote"] = "Svi su državljani."
        self.assertIn("not verbatim in čl. I st. 7 tač. b", "\n".join(self.run_check(lines)))

    def test_chapter_numbered_ids(self):
        """Articles numbered per chapter, as in the Izborni zakon BiH: "čl. 1.5", "čl. 1.1a tač. 9" (MH-243)."""
        articles = [{"article": "čl. 1.1a", "paragraphs": ["Izrazi znače:\n9) \"Prebivalište\" je općina."]},
                    {"article": "čl. 1.5", "paragraphs": ["(1) Državljani glasaju.", "(6) Dvojni državljani glasaju."]}]
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = [norm("čl. 1.1a tač. 9", "cl-1.1a-t9", "\"Prebivalište\" je općina."),
                 norm("čl. 1.5 st. 6", "cl-1.5-6", "Dvojni državljani glasaju.")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        lines[1]["id"] = lines[1]["id"].replace("cl-1.5-6", "cl-1-5-6")
        self.assertIn("must be", "\n".join(self.run_check(lines)))

    def test_rs_suffix_letters(self):
        """Inserted articles lettered in the RS alphabet, digraphs included: "čl. 30ž", "čl. 30lj", "čl. 30nj" (MH-112)."""
        articles = [{"article": f"čl. 30{s}", "paragraphs": [f"Koncesionar plaća naknadu {s}."]} for s in ["ž", "lj", "nj"]]
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = [norm(f"čl. 30{s} st. 1", f"cl-30{s}-1", f"plaća naknadu {s}.") for s in ["ž", "lj", "nj"]]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])

    def test_table_annex(self):   # MH-462: rows and notes of a table annex (RS Pravilnik o … medicinskih sredstava, Prilog 1)
        annex = {"article": "Prilog 1", "heading": "ЛИСТА", "paragraphs": [
            "Редни бр. | Шифра | Назив", "1. ОРТОПЕДСКА СРЕДСТВА", "1.1. Протезе",
            "1. | 6010656 | Протеза стопала", "2. | 6010657 | Протеза по Пирогову", "Напомена за протезе.",
            "1. | 6020207 | Болеснички кревет", "1.3.2.1.1.Ортозе за врат", "1. | 6020001 | Оковратник"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        self.assertEqual([k for k, _ in check_norms.annex_units(annex["paragraphs"])],
                         ["tač. 1.1.1", "tač. 1.1.2", "napomena 1.1", "tač. 1.1.1@2", "tač. 1.3.2.1.1.1"])
        rel = f"{self.tmp.name}/probni-zakon"
        rows = [norm("Prilog 1 tač. 1.1.1", "prilog-1-t1.1.1", "6010656 | Протеза стопала"),
                norm("Prilog 1 tač. 1.1.2", "prilog-1-t1.1.2", "Протеза по Пирогову"),
                norm("Prilog 1 napomena 1.1", "prilog-1-n1.1", "Напомена за протезе."),
                norm("Prilog 1 tač. 1.1.1@2", "prilog-1-t1.1.1@2", "Болеснички кревет"),
                norm("Prilog 1 tač. 1.3.2.1.1.1", "prilog-1-t1.3.2.1.1.1", "Оковратник")]
        lines = self.good() + rows
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        problems = self.run_check(lines[:5] + [lines[6], lines[5]] + lines[8:])
        self.assertIn("norms.jsonl:7: Prilog 1 tač. 1.1.2 is out of article order", "\n".join(problems))
        self.assertIn("no norm for Prilog 1 tač. 1.1.1@2", "\n".join(problems))
        bad = [dict(lines[4], article="Prilog 1 tač. 1.1.9"), dict(lines[4], article="Prilog 2"),
               dict(lines[4], id=f"{rel}#prilog-1-t1.1"), dict(lines[4], quote="Протеза шаке")]
        problems = "\n".join(self.run_check([dict(l, id=l["id"].replace("state/probni-zakon", rel)) for l in self.good()] + bad))
        for text in ["Prilog 1 has no tač. 1.1.9", "Prilog 2 is not an entry", "must be 'probni-zakon#prilog-1-t1.1.1'",
                     "quote is not verbatim in Prilog 1 tač. 1.1.1"]:
            self.assertIn(text, problems)
        # an annex that is no table is cited by its name alone
        annex["paragraphs"] = ["Прилог без табеле."]
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        problems = "\n".join(self.run_check([dict(rows[0], id=rows[0]["id"].replace("state/probni-zakon", rel))]))
        self.assertIn("Prilog 1 is no table", problems)

    def test_annex_called_a_list_without_a_letter(self):   # MH-80: "Lista" of the FBiH decree on companies with state capital
        self.assertTrue(check_norms.ANNEX.fullmatch("Lista"))
        self.assertTrue(check_norms.ANNEX.fullmatch("Lista A"))
        self.assertIsNone(check_norms.ANNEX.fullmatch("Lista AB"))

    def test_annex_called_a_table(self):   # MH-3087: "Tabela I.1" (table I, list 1) of the state List of narcotic drugs
        row = check_norms.ANNEX.fullmatch("Tabela II.1 tač. 65")
        self.assertEqual((row["name"], row["key"], check_norms.annex_id(row)), ("Tabela II.1", "65", "tabela-II-1-t65"))
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Tabela IV")), "tabela-IV")
        self.assertIsNone(check_norms.ANNEX.fullmatch("Tabela 1"))

    def test_chapter_of_a_part_of_an_annex(self):   # MH-3179: "Prilog I.4" of the school standards of Kanton Sarajevo
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Prilog I.4")), "prilog-I-4")
        row = check_norms.ANNEX.fullmatch("Prilog II.12 tač. 3")
        self.assertEqual((row["name"], row["key"], check_norms.annex_id(row)), ("Prilog II.12", "3", "prilog-II-12-t3"))
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Prilog 1.4")), "prilog-1-4")   # MH-3411
        for article in ("Prilog 1.", "Prilog I.", "Prilog I.4.2", "Prilog 1.4.2"):
            self.assertIsNone(check_norms.ANNEX.fullmatch(article))

    def test_annex_called_a_list(self):   # MH-1024: "Lista A" of the state Pravilnik o izdavanju diplomatskih pasoša
        annex = {"article": "Lista A", "heading": "", "paragraphs": ["1. Predsjedavajući Predsjedništva BiH", "2. Članovi"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Lista A", "lista-A", "Predsjedavajući Predsjedništva")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        problems = "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], id=f"{rel}#prilog-A")]))
        self.assertIn("#lista-A", problems)
        self.assertIn("Lista B is not an entry", "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], article="Lista B")])))

    def test_printed_form(self):   # MH-1739: "Obrazac broj 3" of the office work rulebooks; its column rows are no numbered rows
        form = {"article": "Obrazac broj 3", "heading": "", "paragraphs": ["Format A-3", "Redni broj | Predmet", "1 | 2", "1. U kolonu broj 2"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [form]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Obrazac broj 3", "obrazac-broj-3", "Format A-3"),
                               norm("Obrazac broj 3", "obrazac-broj-3.2", "Redni broj | Predmet")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("#obrazac-broj-3", "\n".join(self.run_check(lines[:-2] + [dict(lines[-2], id=f"{rel}#obrazac-3")])))
        self.assertIn("Obrazac broj 4 is not an entry", "\n".join(self.run_check(lines[:-2] + [dict(lines[-2], article="Obrazac broj 4")])))

    def test_printed_form_without_broj(self):   # MH-1791: "Obrazac 1" of the state rulebook on data on discrimination
        form = {"article": "Obrazac 1", "heading": "", "paragraphs": ["Obrazac 1.", "Status: | o Riješen", "1. Broj predmeta:"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [form]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Obrazac 1", "obrazac-1", "Status: | o Riješen"), norm("Obrazac 1", "obrazac-1.2", "Broj predmeta")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("#obrazac-1", "\n".join(self.run_check(lines[:-2] + [dict(lines[-2], id=f"{rel}#obrazac-broj-1")])))

    def test_printed_form_with_a_letter(self):   # MH-2945: "Obrazac 5a" of the Zenica-Doboj rulebook on legal aid records
        form = {"article": "Obrazac 5a", "heading": "", "paragraphs": ["Obrazac 5a", "Broj predmeta | Napomena"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [form]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Obrazac 5a", "obrazac-5a", "Broj predmeta | Napomena")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("Obrazac 5b is not an entry", "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], article="Obrazac 5b")])))

    def test_only_printed_form(self):   # MH-2923: "Obrazac", the form of a Tuzla law, printed without a number
        form = {"article": "Obrazac", "heading": "OBRAZAC PRIJAVE", "paragraphs": ["Ime", "Naknada | DA | NE"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [form]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Obrazac", "obrazac", "Ime"), norm("Obrazac", "obrazac.2", "Naknada | DA | NE")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])

    def test_printed_form_named_by_letters(self):   # MH-2884: "Obrazac ZOPP-I" of the state rulebook on forms for free legal aid
        form = {"article": "Obrazac ZOPP-I", "heading": "Izjava", "paragraphs": ["IZJAVU", "- da su svi podaci istiniti;"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [form]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Obrazac ZOPP-I", "obrazac-ZOPP-I", "da su svi podaci istiniti")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("Obrazac N is not an entry", "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], article="Obrazac N")])))

    def test_printed_form_named_with_a_slash(self):   # MH-3178: "Obrazac N/E 1" of the Kanton Sarajevo rulebook on recognition
        form = {"article": "Obrazac N/E 1", "heading": "ZAHTJEV", "paragraphs": ["Ime i prezime | ___"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [form]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Obrazac N/E 1", "obrazac-N-E-1", "Ime i prezime")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])

    def test_printed_form_named_by_letters_and_a_number(self):   # MH-3508: "Obrazac UVUR-1" of the HNK register of higher education institutions
        forms = [{"article": n, "heading": "", "paragraphs": ["Naziv | ___"]} for n in ("Obrazac", "Obrazac R-SO", "Obrazac UVUR-1", "Obrazac UPPVUR-2")]   # R-SO: MH-3482
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + forms))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm(f["article"], f["article"].replace("Obrazac", "obrazac").replace(" ", "-"), "Naziv") for f in forms]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("must read", "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], article="Obrazac UPPVUR-")])))

    def test_printed_forms_of_adult_education(self):   # MH-3491: OO-1 and OO1 are different forms; seven forms carry no mark
        ids = {"Obrazac IO-1": "obrazac-IO-1", "Obrazac OOI1": "obrazac-OOI1", "Obrazac OO-1": "obrazac-OO-1", "Obrazac OO1": "obrazac-OO1", "Obrazac OO11": "obrazac-OO11",
               "Registar polaznika osnovnog obrazovanja odraslih": "registar-polaznika-osnovnog-obrazovanja-odraslih",
               "Registar polaznika obrazovanja odraslih": "registar-polaznika-obrazovanja-odraslih", "Dnevnik rada obrazovanja odraslih": "dnevnik-rada-obrazovanja-odraslih",
               "Prijava za upis u program obrazovanja odraslih": "prijava-za-upis-u-program-obrazovanja-odraslih", "Prijava i zapisnik o polaganju ispita": "prijava-i-zapisnik-o-polaganju-ispita",
               "Prijava i zapisnik o polaganju završnog ispita": "prijava-i-zapisnik-o-polaganju-zavrsnog-ispita",
               "Prijava i zapisnik o polaganju maturskog ispita": "prijava-i-zapisnik-o-polaganju-maturskog-ispita"}
        for name, ident in ids.items():
            self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch(name)), ident)
        for name in ("Obrazac OO-", "Obrazac OO1-", "Registar", "Prijava i zapisnik o polaganju"):
            self.assertIsNone(check_norms.ANNEX.fullmatch(name))

    def test_annex_without_a_number(self):   # MH-1093: "Program" of the FBiH rulebooks on the safety examination
        annex = {"article": "Program", "heading": "", "paragraphs": ["1. Ustav Federacije", "2. Zakon o radu"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Program", "program", "Ustav Federacije"), norm("Program", "program.2", "Zakon o radu")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("#program", "\n".join(self.run_check(lines[:-2] + [dict(lines[-2], id=f"{rel}#prilog-1")])))

    def test_annex_naputak(self):   # MH-3520: "Naputak" of the Srednjobosanski kanton rulebook on the register of secondary schools
        annex = {"article": "Naputak", "heading": "", "paragraphs": ["Na četiri stranice knjige", "Podaci se upisuju tintom"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Naputak", "naputak", "Na četiri stranice"), norm("Naputak", "naputak.2", "upisuju tintom")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("#naputak", "\n".join(self.run_check(lines[:-2] + [dict(lines[-2], id=f"{rel}#prilog-1")])))

    def test_annex_of_criteria(self):   # MH-1825: "Kriteriji" of the BPK police collective agreement; its rows are lettered
        annex = {"article": "Kriteriji", "heading": "", "paragraphs": ["I-STRUČNA SPREMA\na) visoka | 30 bodova", "II-OCJENE\na) uspješan | 10 bodova"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Kriteriji", "kriteriji", "visoka | 30 bodova"), norm("Kriteriji", "kriteriji.2", "uspješan | 10 bodova")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("#kriteriji", "\n".join(self.run_check(lines[:-2] + [dict(lines[-2], id=f"{rel}#prilog")])))
        # MH-2228: the forms of the state decision on de minimis aid are "Aneks I" to "Aneks III"
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Aneks I")), "aneks-I")
        # MH-2225: the SBK police collective agreement prints the annex as "Kriterijumi"
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Kriterijumi")), "kriterijumi")
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Metodologija")), "metodologija")
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Uputa")), "uputa")

    def test_paragraphs_numbered_without_a_stop(self):   # MH-1970: the European Social Charter prints "1 predvide …", "2 smatra …" under a lead-in
        charter = ["Zemlje potpisnice preuzimaju obavezu da:", "1 predvide dopust;", "2 smatra nezakonitim otkaz;"]
        self.assertEqual(check_norms.paragraph_index(charter, "2"), 2)
        self.assertIsNone(check_norms.paragraph_index(charter, "3"))
        # a paragraph that begins with a bare "1" and no "2 …" beside it is no numbering (a table row, FBiH Zakon o veterinarstvu čl. 8)
        self.assertEqual(check_norms.paragraph_index(["1 Zarazne bolesti", "Mjere", "Nadzor"], "2"), 1)
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Dodatak")), "dodatak")
        # MH-3522: the Croatian name of an annex
        self.assertEqual(check_norms.annex_id(check_norms.ANNEX.fullmatch("Privitak 1")), "privitak-1")

    def test_notes_of_a_table_annex_without_numbered_titles(self):   # MH-1571: the FBiH Lista invaliditeta
        annex = {"article": "Prilog", "heading": "", "paragraphs": ["R.B. | OPIS | %", " | GLAVA I", "1. | Ruka | 90%",
                                                                    "DODATAK Prvi.", "2. | Šaka | 70%", "Napomena: Drugi."]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Prilog tač. 1", "prilog-t1", "Ruka | 90%"), norm("Prilog napomena", "prilog-n", "DODATAK Prvi."),
                               norm("Prilog tač. 2", "prilog-t2", "Šaka | 70%"), norm("Prilog napomena@2", "prilog-n@2", "Drugi.")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("no norm for Prilog napomena@2", "\n".join(self.run_check(lines[:-1])))
        for article in ("Prilog tač.", "Prilog napomena@", "Prilog@2"):
            self.assertIsNone(check_norms.ANNEX.fullmatch(article))

    def test_annex_with_tables_inside_its_paragraphs(self):   # MH-1091: "Prilog 2" of the FBiH rulebook on issuing guarantees
        annex = {"article": "Prilog 2", "heading": "", "paragraphs": ["I. Predmet", "(1) Limiti:\nIndikator | Limit\n1. | Ukupni dug | < 40%"]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Prilog 2", "prilog-2", "1. | Ukupni dug | < 40%")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])   # no row is a paragraph, so the title needs no norm

    def test_points_of_a_text_annex(self):   # MH-1211: the annex of the Kanton Sarajevo accessibility decree 5/00
        annex = {"article": "Prilog", "heading": "", "paragraphs": ["1. Elementi", "1.1. Rampa je široka:\n- 130 cm;", "1.1.1. Lift."]}
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + [annex]))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("Prilog tač. 1.1", "prilog-t1-1", "130 cm"), norm("Prilog tač. 1.1", "prilog-t1-1.2", "Rampa"),
                               norm("Prilog tač. 1.1.1", "prilog-t1-1-1", "Lift.")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("no norm for Prilog tač. 1.1.1", "\n".join(self.run_check(lines[:-1])))
        self.assertIn("Prilog has no tač. 1.2", "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], article="Prilog tač. 1.2")])))
        self.assertIn("quote is not verbatim", "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], quote="Rampa")])))

    def test_amendment_and_operative_text(self):   # MH-2327: "Amandman CX" and "odluka" of the High Representative's decisions
        entries = [{"article": "odluka", "heading": "", "paragraphs": ["Donosi se amandman."]},
                   {"article": "Amandman CX", "heading": "", "paragraphs": ["Federacija i kantoni postupaju lojalno."]}]
        (self.act / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES + entries))
        rel = f"{self.tmp.name}/probni-zakon"
        lines = self.good() + [norm("odluka", "odluka", "Donosi se amandman."), norm("Amandman CX", "amandman-CX", "postupaju lojalno")]
        for line in lines:
            line["id"] = line["id"].replace("state/probni-zakon", rel)
        self.assertEqual(self.run_check(lines), [])
        self.assertIn("#amandman-CX", "\n".join(self.run_check(lines[:-1] + [dict(lines[-1], id=f"{rel}#amandman-CXI")])))

    def test_corpus(self):
        """Every norms.jsonl in corpus/ passes (the same check CI relies on)."""
        problems = []
        for path in sorted(check_norms.CORPUS.glob("*/*/norms.jsonl")):
            problems += check_norms.check(path.parent, path)
        self.assertEqual(problems, [])


if __name__ == "__main__":
    unittest.main()
