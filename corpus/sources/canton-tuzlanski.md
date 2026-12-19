# Sources: Tuzlanski kanton

Records of the sources of particular acts of Tuzlanski kanton (`canton-tuzlanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## Tuzlanski kanton: education laws (MH-166)

Roadmap phase 5, Tuzlanski kanton, education. Recipe: `scripts/corpus/tk_education.py`; edit lists
`scripts/corpus/amendments/canton-tuzlanski-<slug>.json`. Searched on 2026-12-19.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnom odgoju i obrazovanju | Službene novine TK 10/20 – prečišćeni tekst (item 660, Serbian edition), 8/21, 11/21, 22/21, 5/22, 6/22 – presuda US FBiH U-31/21, 10/22, 11/22, 9/23 – presuda US FBiH U-25/22, 12/23, 5/25 | **Ingested**, the eight amending laws applied; čl. 104a and 114a (10/22 čl. 7, 11) emptied after U-25/22 |
| Zakon o srednjem obrazovanju i odgoju | 10/20 – prečišćeni tekst (item 661, Serbian edition), 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25 | **Ingested**, the eleven amending laws applied; U-30/21 (6/22) concerns 8/21 čl. 16, a transitional article not part of the text |
| Zakon o visokom obrazovanju | 21/21 – prečišćeni tekst (item 1103, Bosnian edition), 22/21 – autentično tumačenje (item 1140), 5/22, 11/22, 16/22, 5/25, 14/25 | **Ingested**, the five amending laws applied |
| Zakon o Univerzitetu u Tuzli, Zakon o predškolskom odgoju i obrazovanju, Zakon o obrazovanju odraslih, Zakon o naučnoistraživačkom radu | various | Not ingested: the issue asks for the laws on primary, secondary and higher education (filed as a follow-up) |

Files (all `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`, whole issues with a text layer and ToUnicode
maps): 2020/SluzbenenoviniTKr10juni2020.pdf (10/20), 2020/SluzbenenovinetKBR11020.pdf (11/20), 2021/Sluzbene novine TK BR.
8-2021.pdf, 2021/Sluzbene novine TK BR. 11-2021.pdf, 2021/SluzbenenovineTKBR21-2021.pdf, 2021/SluzbenenovineTKbroj22-2021.pdf,
2022/SluzbennovineTKBR5-2022.pdf, 2022/Sluzbene novine TK BR. 6-2022.pdf, 2022/Službene novineTK BR. 10-2022.pdf,
2022/Sluzbenenovine11-22јuni2022WEB.pdf (a Cyrillic 'ј' in the file name), 2022/SluzenenovineTKbr162022.pdf,
2023/SluzbenenovineTKBR9-2023.pdf, 2023/SlužbenenovineTKBR12-20223.pdf, 2025/Sluzbene_novine_TK_BR_{5,14,18}-2025.pdf. The
file names follow no pattern before 2024; take them from the page's links. The issues are large (18/25: 8 MB, 700 000
lines of text layer with tables), so the recipe caches the amending texts it reads in `raw/amending_texts.json`.

How the current versions were found: the Assembly's chronological registers ('Hronološki registar', one PDF a year,
linked on the same page; 2014 has none on the page, 2021 is 'Hronoloskiegistar2021.pdf') for 2020–2025, searched for
the three laws, and the text of every 2026 issue on the site (1/26–14/26; 15/26 and later return 404 on 2026-12-19). The
2026 bylaws cite the laws with the same gazette numbers (meta.json notes). The registers list each act in the language
of its issue ('Zakon o dopunama Zakona o visokoj naobrazbi' for 5/22), so a search must use the Croatian and Serbian
titles too ('naobrazb', 'образовањ').

Quirks: each issue is printed in one language ('Izdanje na bosanskom / hrvatskom / srpskom jeziku'): 10/20, 11/20,
8/21, 11/21, 10/22, 11/22, 9/23 and 12/23 in Serbian (Cyrillic), 21/21, 22/21, 16/22, 14/25, 18/25 in Bosnian, 5/22, 6/22
and 5/25 in Croatian. Judgments of the Constitutional Court of FBiH are printed in all three languages in one issue.
The Cyrillic text layer holds a few Latin look-alike letters ('поштoвања'), kept as published. Every line ending in a
hyphen in 10/20 and 21/21 ends in the first part of a compound ('одгојно-' / 'образовни'), so hyphens at line ends are
kept (`pdf_text.py` on its own drops them: 'едукацијскорехабилитацијским'). Two items in a masthead read in an old YU
font ('IZDAWE NA SRPSKOM', 11/21), not in the acts. The Ministry of Education and Science (montk.gov.ba, 'Obrazovanje i
nauka → … → propisi') posts each law as a PDF of the gazette pages of the consolidated text and its amending laws
(several editions in one file, e.g. `wp-content/uploads/2025/03/Zakon-o-osnovnom-odgoju-i-obrazovanju-25.pdf`), not as a
text of its own; it also lists the canton's education bylaws (pedagogical standards, rulebooks), not ingested.
