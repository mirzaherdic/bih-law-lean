# Sources: Tuzlanski kanton: spatial planning, construction and the legalisation of buildings

Part of `corpus/sources/canton-tuzlanski.md`, which names the other parts; moved here word for word.

## Tuzlanski kanton: spatial planning and construction (MH-172)

Roadmap phase 5, Tuzlanski kanton, spatial planning and construction. Recipe: `scripts/corpus/tk_spatial.py` (reads the
issues with `tk_education.py`); edit list `scripts/corpus/amendments/canton-tuzlanski-zakon-o-prostornom-uredjenju-i-gradjenju.json`
(319 edits). Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prostornom uređenju i građenju | Službene novine TK 6/11 (item 126, Croatian; Assembly, 28. 4. 2011, Broj: 01-02-249-30/10), 4/13 (item 271, Croatian), 15/13 (item 517, Bosnian), 3/15 (item 225, Croatian), 2/16 (item 205, Croatian), 4/17 (item 169, Croatian), 22/22 (item 1167, Bosnian), 20/23 (item 1127, Bosnian), 7/26 (item 511, Serbian, Cyrillic) | **Ingested**, the eight amending laws applied; 186 articles (čl. 50a inserted by 20/23; čl. 180 deleted by 15/13), 908 norms. One law for both fields: 6/11 čl. 184 repealed the Zakon o prostornom uređenju 3/05 and the Zakon o građenju 3/05 |
| Zakon o prostornom uređenju, Zakon o gradnji | 3/05 (register 2005, items 90, 89) | Not ingested: repealed by 6/11 čl. 184. An earlier Zakon o prostornom uređenju (register 2000, item 581, 16/00) and a law amending it are in the older registers; not read |
| Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina | register 2006 (item 59), amended in 2008 (item 200), 2011 (item 242), 2017 (7/589), 2018 (11/923), 2020 (8/822), 2021 (10/1163), 2022 (16/1699), 2023 (17/2618), 2025 (5/321); prečišćeni tekst in 3/26 (Legislative Commission, 13. 2. 2026) | Not ingested: legalisation of buildings built without a permit, a law of its own; filed as a follow-up (3/26 čl. 26 refers to the spatial law for what it does not regulate) |
| Zakon o nadziđivanju zgrada, izgradnji potkrovnih stanova, … (2000, items 119; 2001, item 232) | registers 2000, 2001 | Not ingested: repealed (register 2005, item 309, Zakon o prestanku važenja) |
| Zakon o promjeni namjene poljoprivrednog zemljišta | vladatk.gov.ba 'zakoni-tk' (file '10_Zakon o promjeni namjene poljoprivrednog zemljista.pdf') | Not ingested: agricultural land, outside spatial planning and construction (as for Unsko-sanski, MH-154, and Posavski, MH-163) |

Files (each the Wayback Machine's capture of `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`, fetched as
`https://web.archive.org/web/<time>id_/<url>`): 2011/Sluzbene_TK_broj_6.pdf (20240808005054), 2013/SluzbeneNovineTK BR.4-2013.pdf
(20240808053103), 2013/Sluzbene novine TK br. 15 - 2013.pdf (20240809054959), 2015/SluzbeneNovineTK BR.3-2015.pdf
(20240808010746), 2016/SluzbeneNovineTK BR.2-2016.pdf (20240808033553), 2017/Sluzbene novine TK br. 4 - 2017.pdf
(20240808060728), 2022/SlubenenovineTKBR222022.pdf (20240809040607), 2023/SlužbenenovineTKBR.20-20223.pdf (20240808015227),
2026/Sluzbene_novine_TK_BR_7-2026.pdf (20260818141733). SHA-256 of the files read: 6/11 `bad3e287e0484a5a3d8c746fb2dd4a753e8381a80d1b9c8c1dac2f58e52e4f59`, 4/13 `30df2c82b6be1df7d0ba7475387ef762b7f5ef23fc956958d766b5ece943690b`, 15/13 `a5abe63a6f94102df1a71294c096b3c5197aa23edaf78cbd40aa1ec749722a1c`, 3/15 `080cf149075db8c1301a2e8b2e7a7eea9d2756bbcb80688add39f76294ef56c8`, 2/16 `e10d31d7a8c4ef3f2aecf0535aa40349cb990008f792b5f4ab8bcd53f65c1d35`, 4/17 `a8b07df95c9e149a8a20332ee6c6960914e02e27bc368117c909e00fcdbd28de`, 22/22 `989da917ba5b3ad0d2079236eacd91ddee1c8bb5d7217f798e8480d26db3ea93`, 20/23 `d4b7e8a2868686fdcc0156ae3656f18bc40a21e009b40bfb4a06a54be6f8edd5`, 7/26 `c2938abe6f0d6599fbb076fa61559346e884102adb339fed1f8aadbdef0840bd`. The Wayback Machine also holds 2026/Sluzbene_novine_TK_BR_1-2026.pdf to 8-2026.pdf,
read for the amendment check; its capture of 2/26 is cut at 5 MiB and does not open.

Why not the Assembly's site: on 2026-12-20 (after MH-168 read it the same day) skupstinatk.gov.ba answers every page with
'Security Check Required', an ALTCHA proof-of-work challenge (`/altcha.php`), and resets requests for the gazette files
(TLS 'unexpected eof'); mpuzotk.gov.ba (the cantonal Ministry of Spatial Planning and Environmental Protection) answers
with the same page. The check was not bypassed. vladatk.gov.ba ('Zakoni i uredbe', `/zakoni-tk`) answers, but its list
holds laws of 2009–2011 only and its link to the law ('/media/dokumenti/zakoni/6_Zakon o prostornom uredjenju i
gradjenju.pdf') returns 404.

How the current version was found: the Assembly's chronological registers 1994–2025 (copies MH-168 downloaded from the
site on 2026-12-20, read in `$TMPDIR`) searched for law titles with 'prostorn', 'građen', 'gradnj', 'građevin', 'urbanis',
'legalizac', 'izgrađen' and their Cyrillic forms (the 2006–2008 registers set č, ž, đ … in a Latin YU font: 'ure|enju',
'izgra|enih'); 'prečišćen' in the registers of 2023–2025 (no consolidated text of the law); the text of the issues 1/26 to
8/26 searched for 'prostornom uređenju i građenju' / 'просторном уређењу и грађењу': 7/26 amends the law, and 3/26 (čl. 26
of the legalisation law's consolidated text) and 7/26 cite it as '6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22 i 20/23'.
Not read: 2/26 as a whole (cut capture; 3/26 and 7/26 cite no amending law of 2026 before 7/26) and the issues after
8/26 (9/26–14/26 were on the Assembly's site for MH-168 but are not captured).

Quirks: 2/16 draws its text by glyph id without a usable ToUnicode map, as 9/15 does: glyph id + 29 is the ASCII
character and the amending law's Croatian letters and quotation marks are read from their words (`GLYPHS_216`); its other
fonts (the issue's long strategy document) are not read. 15/13 prints the new čl. 109 with each indent's dash drawn after
the indent's first line and the '2' of 'm2' raised on the dash's line (`amending_fixes`, read from the dashes' positions on
the page). 4/17 holds its text layer twice (each line read in two breaks), which does not change the words checked. 6/11
justifies one line of čl. 54 st. (3) by letter spacing (`respaced`), divides no word at a line end (every line-end hyphen
is a compound's: 'urbanističko-' / 'tehnički'), and prints the division labels '1. dio' … '7. dio' on lines of their own
above the part titles (`PARTS`). 3/15 and 2/16 print 'Broj:' inside the signature line, so the amending text is cut after
the Assembly president's signature.

## Tuzlanski kanton: legalisation law (MH-740)

Follow-up of MH-172. Recipe: `scripts/corpus/tk_legalization.py` (reads the issue with `tk_education.py`'s layout
functions); no edit list (an official consolidated text with no later amending law). Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (prečišćeni tekst; Legislative Commission, 13. 2. 2026, Broj: 02-02-95-2/26) | Službene novine TK 3/26 (item 260, pp. 261–265, Croatian text, 26. 2. 2026); it covers 3/06, 1/07, 5/08, 10/11, 7/17, 11/18, 8/20, 10/21, 16/22, 17/23 and 5/25 (its čl. 28) | **Ingested** as published (official consolidated text); 29 articles, 87 norms |

File: `https://skupstinatk.gov.ba/Dokumenti/sl_novine/2026/Sluzbene_novine_TK_BR_3-2026.pdf`, downloaded from the
Assembly's site on 2026-12-21 (SHA-256 `ec0710c7feca1885190fe201ef4ba1ea626a7e4eed04966b23d117b6002df7cf`); the
Wayback Machine's capture of the same URL (`https://web.archive.org/web/20260520042410id_/…`), which the issue named,
is the same file byte for byte. The site, which answered with its ALTCHA 'Security Check Required' page on 2026-12-20
(MH-172, MH-731, MH-737), answered normally on 2026-12-21 (its page 'Službene novine TK' lists 1/26 to 14/26 for 2026).

How the version was found: MH-172's search of the chronological registers 2006–2025 (the law and ten amending laws;
1/07, which čl. 28 lists, was not among the register entries MH-172 noted) and the consolidated text's own list
(čl. 28). The issues 1/26–14/26, all downloaded from the Assembly's site on 2026-12-21, were read in full text and
searched for 'legalizac', 'легализац', 'bespravno izgr' and 'бесправно изгр': only 3/26 holds the law; 4/26 (programmes
of housing aid naming the 'komisija za legalizaciju'), 5/26 (a 'rješenje o legalizaciji' of weapons) and 6/26 (a
school's 'provođenje postupka legalizacije' in a budget table) mention the word otherwise. The laws the issues' tables of
contents list (2/26 items 134–136, 3/26 items 257–260, 7/26 item 511, 8/26 items 532, 533, 537, 10/26 items 693, 694)
include no other law on legalisation. 2/26, which MH-172 could not open (cut capture), opened from the site. Not read:
the amending laws themselves (the consolidated text is official), the issues after 14/26 (not posted on 2026-12-21).

Quirks:
- The first page of 3/26 prints no masthead in its text layer (no image either); the date is the running head of the
  act's pages ('SLUŽBENE NOVINE TUZLANSKOG KANTONA Četvrtak, 26.02.2026. god.'), and the edition is not stated in the
  text layer (the issue's acts are in Croatian).
- The layout step joins the title's lines and the first division title 'I. Opće odredbe' into one line: the recipe
  checks the printed lines and gives čl. 1 and 2 that `part`. It breaks čl. 7 st. (2) before '8. i 9. ovog zakona',
  which would read as a list item '8.' (`rejoin`); four other breaks (čl. 6 st. (3), 9 st. (2), 21 st. (2), 26) are
  rejoined by tk_education's rules. The text of articles.jsonl equals the issue's text word for word from 'I. Opće
  odredbe' to the end of čl. 29.
- čl. 2 prints its four definitions as unnumbered lines after the lead-in, kept as one paragraph.

## Tuzlanski kanton: legalisation law: the amending laws (MH-902)

Follow-up of MH-740, for BIH-0945. The eleven laws the consolidated text 3/26 covers were read on 2026-12-23 in the issues on
the Assembly's site (its page `https://skupstinatk.gov.ba/sluzbene-novine-tk` links every issue; file names follow no
pattern), through their text layer (`scripts/corpus/pdf_text.py`; 3/06, 1/07 and 5/08 use old font encodings, e.g.
'gra|evina'). They were not ingested: the consolidated text is official. What they changed: the act's `meta.json`, last note.

| Issue | File under `https://skupstinatk.gov.ba/Dokumenti/sl_novine/` | SHA-256 |
|---|---|---|
| 3/06 | `2006/kanton3-06.pdf` | `367ff2e6793507adf60b66f237bd0066dc623e959ece10d22303a33e26a8bf31` |
| 1/07 | `2007/kanton1-07.pdf` | `c9f0a0e1e2286a0152e2e69c6750b01e685352873ab601fd9c4897104df60772` |
| 5/08 | `2008/kanton5-08.pdf` | `4fab579a056b9eccd08258b9c017098ba52277bfa10f10e368f15a56c8f5456e` |
| 10/11 | `2011/Sluzbene_TK_broj_10.pdf` | `1e3550b0071ad89f9cac6d7e9aaa76c359179bf36ec37d14cc49a520212d74a9` |
| 7/17 | `2017/Sluzbene%20novine%20TK%20br.%207%20-%202017.pdf` | `f64f01df6ae8dd2d429aa60d1984d869cda3f9449d06e35a2eb6a30e3cfcf546` |
| 11/18 | `2018/Sluzbene%20novine%20TK%20br.%2011%20-%202018.pdf` | `0bbdfc0886c9a3ca12ff4971c5aa0a1e5a2c3a424b982d212472e1a93fa3f81b` |
| 8/20 | `2020/SluzbenenovinTKbr8ma%202020.pdf` | `03523409eaa218f5eb56d62ca77f837c2f54fea3b90538ba80ee4c22f3b4e6d5` |
| 10/21 | `2021/Sluzbene%20novine%20TK%20BR%2010-2021.pdf` | `138557a87a278f9ecba47898cb7a0c849976bd05f082398e1f58a4bb39d3f3f9` |
| 16/22 | `2022/SluzenenovineTKbr162022.pdf` | `15669ce57896106b124e776c2a77d021bbeee8dc0a2c084627d33495f1fdd345` |
| 17/23 | `2023/Slu%C5%BEbenenovineTK%20BR.17-20223.pdf` | `3829b2da58699bf88e1b6c7e9a157cb4c5a159658735024d17960c8ddae54f5b` |
| 5/25 | `2025/Sluzbene_novine_TK_BR_5-2025.pdf` | `0c516e108a0d70fb8684e347002ef1ef4eb1d09160bb656866536518017aebaf` |
