"""Offline tests for fbih_register.py: the Government of FBiH's old register pages (excerpts as served) (MH-291)."""
import unittest

import fbih_register

PAGE = """<html><head><meta http-equiv="Content-Type" content="text/html; charset=windows-1250"></head><body>
<p align="center">Član 43.</p>
<p>Postupci prinudne naplate se mogu primjenjivati samo na onu poreznu obavezu
za koju je uručen nalog za plaćanje od Porezne uprave u skladu sa članom<BR>41. ovog zakona.</p>
<p>Imovina koja se izuzima je:<BR>- lična pokretna imovina u vrijednosti do<BR>2.500,00 KM,<BR>- plaće u iznosu
do 250,00 KM mjesečno.</p>
<p>3. ako nadležni sud utvrdi da je upis bio nedopustiv,<br>4. u drugim slučajevima.</p>
</body></html>""".encode("windows-1250")


class FbihRegisterTest(unittest.TestCase):
    def test_text_lines_decode_and_source_newlines(self):
        lines = fbih_register.text_lines(PAGE)
        self.assertEqual(lines[0], "Član 43.")
        self.assertIn("poreznu obavezu za koju je uručen", lines[1])   # a newline in the source is a space
        self.assertEqual(lines[2], "41. ovog zakona.")

    def test_unwrap(self):
        lines, joins = fbih_register.unwrap(fbih_register.text_lines(PAGE))
        self.assertEqual(lines[1], "Postupci prinudne naplate se mogu primjenjivati samo na onu poreznu obavezu za koju "
                                   "je uručen nalog za plaćanje od Porezne uprave u skladu sa članom 41. ovog zakona.")
        self.assertIn("- lična pokretna imovina u vrijednosti do 2.500,00 KM,", lines)
        self.assertIn("- plaće u iznosu do 250,00 KM mjesečno.", lines)
        # a numbered item after a line that ends with a comma stays an item
        self.assertEqual(lines[-2:], ["3. ako nadležni sud utvrdi da je upis bio nedopustiv,", "4. u drugim slučajevima."])
        self.assertEqual(len(joins), 2)

    def test_unwrap_without_numbers(self):
        # Zakon o koncesijama 40/02 čl. 3: an item ending "… i" is followed by the next numbered item (MH-305)
        lines = ["18. hoteli i ostali turitički objekti i", "19. prostori i objekti prirodnog i graditeljskog naslijeđa.",
                 "Ministarstvo podnosi zahtjev Komisiji za dobivanje ovlaštenja za pregovore sa",
                 "ponuđačem, ukoliko ocijeni da postoji javni interes za koncesiju."]
        out, joins = fbih_register.unwrap(lines, numbers=False)
        self.assertEqual(out[:2], lines[:2])
        self.assertEqual(out[2], lines[2] + " " + lines[3])
        self.assertEqual(len(joins), 1)
        self.assertEqual(len(fbih_register.unwrap(lines)[0]), 2)   # the default joins the number too

    def test_decode_utf8_page_without_early_charset(self):
        # the new register (/bs/…) serves UTF-8 and declares it only after the first 2000 bytes (MH-117)
        raw = ("<html><head>" + " " * 2100 + '<meta charset="utf-8"></head><body><p>Član 1. U podtački 3) tačka</p>'
               "</body></html>").encode("utf-8")
        self.assertEqual(fbih_register.text_lines(raw), ["Član 1. U podtački 3) tačka"])
        self.assertEqual(fbih_register.decode("čl".encode("windows-1250")), "čl")   # old pages: windows-1250

    def test_unwrap_keeps_multi_letter_items(self):
        # Zakon o bankama 27/17 čl. 2 labels points a) … z), aa) … vv) (MH-117)
        lines = ["3) lice koje je stavljeno pod starateljstvo tog lica.", "aa) Nosioci ključnih funkcija su lica …",
                 "bbb) Postupak procjene adekvatnosti …"]
        self.assertEqual(fbih_register.unwrap(lines)[0], lines)


if __name__ == "__main__":
    unittest.main()
