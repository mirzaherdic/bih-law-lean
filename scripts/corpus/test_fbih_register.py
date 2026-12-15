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


if __name__ == "__main__":
    unittest.main()
