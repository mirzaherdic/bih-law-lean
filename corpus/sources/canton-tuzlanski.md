# Sources: Tuzlanski kanton

Records of the sources of particular acts of Tuzlanski kanton (`canton-tuzlanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-tuzlanski--health.md`: health care, health institutions and insurance.
`corpus/sources/canton-tuzlanski--education.md`: education and research.
`corpus/sources/canton-tuzlanski--constitution.md`: the Constitution of the canton.

## Tuzlanski kanton: internal affairs laws (MH-170)

Roadmap phase 5, Tuzlanski kanton, internal affairs. Recipe: `scripts/corpus/tk_internal_affairs.py` (the layout functions of
`tk_education.py`); edit lists `scripts/corpus/amendments/canton-tuzlanski-<slug>.json`. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o unutarnjim poslovima Tuzlanskog kantona (Assembly, 30. 3. 2010) | Službene novine TK 4/10 (item 62, Croatian edition), 5/11 (106, Croatian), 14/11 (492, Bosnian), 2/12 (65, Croatian), 8/13 (302, Serbian), 10/14 (405, Serbian), 9/15 (487, Serbian), 13/16 (904, Bosnian), 14/17 (551, Bosnian), 11/18 (526, Serbian), 14/18 (671, Bosnian) | **Ingested**, the ten amending laws applied (94 edits); 411 norms |
| Zakon o policijskim službenicima Tuzlanskog kantona – prečišćeni tekst (Legislative Commission, 28. 3. 2022; of 6/06, 11/07, 16/11, 14/16, 14/18, 22/21) | 7/22 (item 344, Croatian), 17/23 (Bosnian), 10/26 (item 694, Serbian) | **Ingested**, the two amending laws applied (76 edits); 918 norms |
| Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona | 16/22 (item 854), 7/24 (item 446, Autentično tumačenje čl. 6 and 7; noted here first as '7/24, 11/24', corrected in MH-737), 8/26 (item 533) | Not ingested here: filed as MH-737, which ingested it (section below) |
| Zakon o unutarnjim poslovima Tuzlanskog kantona of 1997 (6/97, 1/98, 2/98, 5/02, 9/02, 16/02, 5/03, 12/03) | various | Not ingested: repealed by 4/10 čl. 87 |
| Zakon o oružju i municiji (3/25, 10/26), Zakon o javnom redu i miru (9/01 … 5/21), Zakon o javnom okupljanju (1/12), Zakon o sprečavanju nasilja i nedoličnog ponašanja na sportskim priredbama (13/16), Zakon o zaštiti od požara i vatrogastvu (1/12, 3/16) | various | Not ingested: weapons, public order, assembly, sports events and fire protection, outside 'internal affairs and police officials' (as for Unsko-sanski, MH-152, and Posavski, MH-161) |
| The Government's and the minister's bylaws under both laws (Uredba o Odboru za žalbe građana 10/11, 6/12, 9/17; rulebooks of 2026 on weapons; the collective agreement for police officers 3/26 with its annex 13/26) | various | Not ingested (bylaws and agreements) |

Files: the cantonal Ministry of Interior's site, `https://muptk.ba/media/dokumenti-Zakoni/zakon-o-unutrasnjim-poslovima-tk/<N> <YY>
Zakon o unutrasnjim poslovima TK.pdf` (11/18: '…psolovima…'), linked from `/zakoni-i-propisi-mup`, and
`…/Zakoni-i-propisi-Uprava-policije/Zakon-policijski-sluzbenici-TK/` ('Zakon o policijskim službenicima TK prečišćeni tekst 7
22.pdf', '… TK 17 23.pdf', 'Službene novine Tuzlanskog kantona 10 26.pdf'), linked from `/zakoni-i-propisi-up`. Each file is a cut
of the issue: the pages that print the act, with the acts before and after it on those pages (4/10 eleven pages, 7/22 twenty-three,
the others one to three; the whole issue 9/15 of the Assembly's site, read in MH-697, has the same text of the amending law). The Assembly's site
(skupstinatk.gov.ba) served the chronological registers 1994–2025 at the start of the session and then refused every TLS connection
(possibly a rate limit: another session was reading the same site), so its whole issues were not read or compared.

How the current versions were found: the registers 2002–2025 searched for 'unutarnj', 'unutrašnj', 'policijsk' with 'službenik'
and their Cyrillic forms (the registers' text layers garble some Cyrillic titles: 8/13 and 11/18 are not found in them, but the
Ministry posts them and every later amending law cites them); the text of the issues 1/26–14/26 (downloaded in MH-697) searched
for the laws' titles: 2026 acts cite the interior law as '4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18 i
14/18' and the police officials law as '7/22 i 17/23' until 10/26 amended it; the Government's work programme for 2026 (2/26)
plans amending laws to both (the police law's is 10/26; the interior law's was not published by 14/26).

Quirks:
- 9/15 and 13/16 draw their text in Type0 fonts without a ToUnicode map (read by glyph id, `tk_education.GLYPHS`); 13/16 uses the
  Latin letters with diacritics and the 'fi' ligature, glyph ids 191, 226–229, 252–255, added by the recipe. 4/10 and 7/22 give
  the ligature 'ﬁ' followed by a space ('ﬁ nancija'), written 'fi'.
- 7/22 draws one glyph mapped to U+FFFD after the 'Č' of the title of čl. 75 ('(Činovi policijskih službenika)'), dropped.
- The layout breaks citations at line ends ('u članku' / '114. ovog zakona', 'iz točke' / 'b) ovog članka'); the recipe joins them
  (whitespace only, `reshape`). 7/22 čl. 141 has a deleted item of the 6/06 law left in its list with a note
  ('(članak 40. stavak (5)); Zakona o policijskim službenicima … (6/06), a brisano Zakonom … (14/18)'); the linter's
  parenthesis rule now leaves such a chain unresolved (MH-170).
- 4/10 čl. 44 prints its second paragraph '2) Ministar predlaže …' without the opening parenthesis; kept as printed, as a
  paragraph of its own. 4/10 čl. 84 st. (1) prints item 'b' without ')' inside item a)'s line; kept as printed.
- The Ministry's pages keep running headers in the text layer where an amending law crosses a page (11/18, 14/17, 17/23,
  10/26): removed from the amending texts before the inserted words are checked (`AMENDING_FIXES`).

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

## Tuzlanski kanton: Zakon o plaćama i naknadama policijskih službenika (MH-737)

Follow-up of MH-170. Recipe: `scripts/corpus/tk_internal_affairs.py` (ACTS entry, `WAYBACK_TIMES`; `--only
zakon-o-placama-i-naknadama-policijskih-sluzbenika-tuzlanskog-kantona`); edit list
`scripts/corpus/amendments/canton-tuzlanski-zakon-o-placama-i-naknadama-policijskih-sluzbenika-tuzlanskog-kantona.json` (3
edits). Searched on 2026-12-21.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (Assembly, 30. 8. 2022, Broj: 01-02-360-9/22) | Službene novine TK 16/22 (item 854, p. 1693, Bosnian edition), 8/26 (item 533, p. 986, Zakon o izmjeni i dopuni …, Serbian edition, Cyrillic; adopted 20. 5. 2026) | **Ingested**, the amending law applied; 38 articles, 123 norms |
| Autentično tumačenje članova 6. i 7. Zakona o plaćama i naknadama policijskih službenika Tuzlanskog kantona (Assembly, 29. 4. 2024, Broj: 01-02-230-4/24) | 7/24 (item 446, p. 978, Serbian edition) | Read; listed in `gazette` and in the notes, a condition of the norms of čl. 6 and 7 (as tk_education.py records 22/21); not an edit. MH-170 had written '11/24': the register 2024 prints the entry above it ('… 11/1429') on the same line |
| Uredba o plaćama i naknadama plaća policijskih službenika Tuzlanskog kantona | 14/06, 4/07, 6/07, 2/08, 4/08, 11/09, 4/12, 5/18, 5/19, 8/19 | Not ingested: ended by the law's čl. 36 tač. b) |
| Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona | 2/25 (item 166, Croatian edition) | Read for the status only: it governs elected officials, executive office holders, advisers, appointed persons, civil servants and employees (čl. 1) and repeals the two laws its čl. 45 names, not this one; not ingested (another domain: civil service pay) |
| Pravilnik o plaćama i naknadama policijskih službenika (čl. 30), the Government's regulation on internal transfer (čl. 19), the collective agreement for police officers (3/26) and the yearly agreements on the base (1/26 and earlier) | various | Not ingested (bylaws and agreements) |

Files (each the Wayback Machine's capture of `https://skupstinatk.gov.ba/Dokumenti/sl_novine/<year>/<file>`, fetched as
`https://web.archive.org/web/<time>id_/<url>`): 2022/SluzenenovineTKbr162022.pdf (20240809102026), 2024/SluzbenenovineTKBR.7-2024.pdf
(20240809015917), 2026/Sluzbene_novine_TK_BR_8-2026.pdf (20260818144015; the same file MH-697 downloaded from the site); read for
the status: 2025/Sluzbene_novine_TK_BR_2-2025.pdf (20251029144327). SHA-256 of the files read: 16/22
`15669ce57896106b124e776c2a77d021bbeee8dc0a2c084627d33495f1fdd345`, 7/24 `98fbfe6d02a939eaf83ab6dc3564c014877f6df2b80658a870d97212e5cbf101`, 8/26 `b91415bc277586e496355f581786de51ccee3a284b44198667b2015d9f3d3641`.

Why not another source: the Assembly's site still answers with its 'Security Check Required' page (not bypassed, as in MH-172
and MH-731); the Ministry of Interior's page 'Zakoni i propisi UP' (muptk.ba), from which MH-170 took the other police laws,
does not list this law (MH-170, 2026-12-20).

How the version was found: the Assembly's chronological registers 2022–2025 (the copies MH-168 and MH-172 downloaded on
2026-12-20) searched for 'plaćam', 'платам', 'polic', 'полиц' and 'tumačenj': 2022 lists the law (item 854, 16/1693), 2024 the
authentic interpretation (item 446, 7/978), 2023 and 2025 nothing on it; the text of the issues 1/26–14/26 (MH-697) searched for
the title in Latin and Cyrillic: the agreement on the base for 2026 (1/26) cites čl. 6 as '16/22', the Government's work
programme for 2026 (2/26) plans an amending law, and 8/26 amends the law, citing it as '16/22 и 7/24'. Not read: issues after
14/26.

Quirks:
- 16/22 prints the table of čl. 10 (pay grades I–X, ranks, coefficients) with a header on three lines; the text layer gives the
  rows as one run of cells. The recipe joins the header and puts each grade on a line of its own (`reshape`, whitespace only).
- 16/22's text layer breaks three lines inside a sentence ('broj:' / '7/22, …' in čl. 2 tač. a; '(u daljem tekstu:' /
  'Sindikat)' in čl. 6; 'odnosno do' / '26. godine' in čl. 22), rejoined by tk_education's layout step; it divides no word at a
  line end.
- 16/22's masthead prints 'IZDANJE NA BOSANSKOM ЈЕZIKU' with a Cyrillic 'Ј' and 'Е' (kept in `published`).
- 8/26's čl. 2 also changes čl. 13 st. (1) ('30%' → '50%'), which MH-170's note did not mention.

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

## Tuzlanski kanton: amendment check, 9/26 to 14/26 (MH-741)

Follow-up of MH-172, whose issues after 8/26 were unreadable while the Assembly's site answered with its ALTCHA
'Security Check Required' page. Searched on 2026-12-21. No act found that amends, corrects, consolidates or annuls a
Tuzlanski kanton act in `corpus/canton-tuzlanski/`, so no text or norm changed; every act's amendment-check note now
says it was checked to 14/26 (recipes `tk_education.py` `recheck`, `tk_health.py`, `tk_internal_affairs.py`,
`tk_spatial.py` `CHECK`, `tk_legalization.py`, rerun to write `meta.json`).

Access on 2026-12-21: `https://skupstinatk.gov.ba/sluzbene-novine-tk` answered with the fetcher's user agent
(`fetch_act.USER_AGENT`) and no proof-of-work page; it lists 1/26 to 14/26 for 2026. All fourteen files
(`/Dokumenti/sl_novine/2026/Sluzbene_novine_TK_BR_<n>-2026.pdf`) downloaded; 15/26 to 18/26 return 404. The Wayback
Machine's CDX index (`url=skupstinatk.gov.ba/Dokumenti/sl_novine/2026/*`) holds 1/26 to 8/26 only. The Government's page
(`vladatk.gov.ba/sluzbene-novine-tk`) links the Assembly's page and its own copies of older issues (to 2016), none of 2026.

| Issue | Date, edition | SHA-256 |
|---|---|---|
| 2/26 | Croatian edition; opened in full (MH-172's capture is cut at 5 MiB) | `dcfa771166d60aebe7e3b5746c672535eea2b8b4255402bb44499531f69f9656` |
| 7/26 | the capture MH-172 read, byte for byte | `c2938abe6f0d6599fbb076fa61559346e884102adb339fed1f8aadbdef0840bd` |
| 8/26 | the capture MH-737 read, byte for byte | `b91415bc277586e496355f581786de51ccee3a284b44198667b2015d9f3d3641` |
| 9/26 | 15. 6. 2026, Serbian (Cyrillic) | `0296c06b0440a0458ff97052621d23ae1f579efd750489a385d8c39ec6813cee` |
| 10/26 | 10. 7. 2026, Serbian (Cyrillic) | `d7cb1bc0286f582750164fd977c5b6ac9ea76c838899a8eba2e43e94a53a4ceb` |
| 11/26 | 4. 8. 2026, Serbian (Cyrillic) | `b249e7de9c457a54a61f82e1a1e31df951ccbf8942ef3f0598bfb53acd7e02fd` |
| 12/26 | 27. 8. 2026, Serbian (Cyrillic) | `3af7a0a12161aa72a5b9a10d9d18a0eba3ac332666bca54d4b9bf7e889512ebf` |
| 13/26 | 24. 9. 2026, Bosnian | `50d4e501fcb9b77a9c1eb312807eedfcb5e6b44fbdf9697f1a89ad84eae39f6f` |
| 14/26 | 14. 10. 2026, Bosnian | `a11da2e9c7d267f3098008cb1fc19f6be59a5d243d99ce1965eeab982a30c98d` |

How it was searched: each issue's text (`pdf_text.py`) was searched for the titles of the sixteen acts in Latin and
Cyrillic, with their case forms ('prostorn… uređenj… i građenj…', 'здравственој заштити', 'основном одгој…', 'средњем
образовањ…', 'високом образовањ…', 'предшколск… одгој', 'образовању одраслих' / 'naobrazbi odraslih',
'научноистраживачк… рад', 'Универзитету у Тузли', 'унутрашњим пословима Тузланск…' / 'unutarnjim poslovima', 'полицијским
службеницима', 'платама и накнадама полицијск…', 'Заводу здравственог осигурањ…', 'Клинички центар' / 'права оснивача',
'Смолућ…', 'легализациј…' / 'бесправно изгр…'), 9/26 to 14/26 for all of them, 2/26 for the spatial law (the issue MH-172
could not open), and 1/26 to 8/26 for the three acts of MH-731, whose earlier check read the registers only (the UKC,
Smoluća and Zavod laws). Each issue's table of contents ('САДРЖАЈ' / 'SADRŽAJ') was read for every law, correction,
consolidated text, authentic interpretation and judgment.

What was found:
- 9/26 to 14/26 publish two laws, both in 10/26: item 693, Zakon o izmjenama i dopunama Zakona o oružju i municiji (not in
  `corpus/`, outside internal affairs and police officials as MH-170 decided), and item 694, the Zakon o izmjenama i
  dopunama Zakona o policijskim službenicima Tuzlanskog kantona, which MH-170 applied from the Ministry of Interior's
  pages. Its words in Cyrillic that the edit list inserts (31 runs) were all found in the Assembly's 10/26, two of them
  without the punctuation the base text carries after them ('и задржавање', 'изузев прекида из члана 124. став (3) овог
  закона'); the law has 23 articles, čl. 1–21 amending (each an edit) and čl. 22–23 transitional and final.
- No correction ('Ispravka'), consolidated text of a law or authentic interpretation in 9/26 to 14/26; 10/26 item 696 is
  the consolidated text of a decision (the Odluka o proširenom obimu prava iz oblasti zdravstvene zaštite branilaca).
- Judgments and opinions of the Constitutional Court of the Federation printed for all cantons: U-35/25 (opinion, 10/26
  item 738: fines from radars on the Corridor 5c motorway belong to the cantons' budgets), U-27/26 (judgment, 13/26 item
  974: vital interest, acts of the Assembly of Unsko-sanski kanton), and in 5/26 U-21/24 (Zakon o poljoprivrednom zemljištu
  u Posavskom kantonu 14/23: čl. 49 st. 3 and words of čl. 98 st. 1 and the term 'županija' not in conformity with the
  FBiH Constitution). None concerns a Tuzlanski kanton act.
- The citations agree with the gazettes applied: primary education '10/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 12/23'
  and longer lists (9/26 to 14/26), secondary '… 9/23, 12/23, 5/25' (with 18/25 in 9/26), higher '21/21, 22/21, 5/22,
  11/22, 16/22, 5/25 i 14/25' (9/26, 12/26, 14/26), research '14/17, 8/21, 16/22, 9/23, 3/24, 2/25 i 18/25' (14/26),
  preschool '10/20, 5/22, 5/25' (11/26, 12/26), interior '4/10, … 11/18 i 14/18' (10/26, 13/26), police '7/22 i 17/23'
  (10/26, before its amendment); the Zavod law '14/99, 15/13, 7/15 i 14/16' (6/26) and '14/99, 15/13, 17/15 и 14/16'
  (7/26, '17/15' for 7/15). The spatial law is cited in none of 9/26 to 14/26; 2/26 names it only in the Government's work
  programme for 2026 (the amending law published in 7/26).

The recipe of the spatial law, rerun, found the Wayback Machine's capture of 2/16 now cut at 5 MiB (5 242 880 bytes) and
the archive answering 429 to repeated requests; the Assembly's own files of the nine issues it reads (6/11 … 7/26, the URLs
in its `ISSUES`) are byte for byte the captures MH-172 read (SHA-256 above), so `tk_spatial.fetch` now checks each file
against those hashes and falls back to the Assembly's URL when the capture fails or differs. The rerun gives the same
`articles.jsonl`; so do the reruns of the other recipes, whose `meta.json` changed only in the amendment-check note (and,
for the two MH-170 laws, the hyphen note the MH-737 recipe change had left stale).

Not read: issues after 14/26 (not posted on 2026-12-21; 14/26 is dated 14. 10. 2026, so later issues of 2026 may exist and
are to be checked when the site posts them).

## Tuzlanski kanton: civil service law (MH-932)

Lead of MH-863. Recipe: `scripts/corpus/tk_civil_service.py` (reads the issue with `tk_education.py`'s layout functions); no edit
list (an official consolidated text with no later amending law). Searched on 2026-12-22.

| Act | Gazette | Status |
|---|---|---|
| Zakon o državnoj službi u Tuzlanskom kantonu (prečišćeni tekst; Legislative Commission, 26. 7. 2024, Broj: 02-02-375-2/24) | Službene novine TK 11/24 (item 637, p. 1429, Serbian edition, Cyrillic, 8. 8. 2024); it covers 7/17, 10/17, 10/18, 14/18, 8/21, 10/22, 14/22, 17/23 and 7/24 (its čl. 110) | **Ingested** as published (official consolidated text); 111 articles, 581 norms |
| The law and its eight amending laws | 7/17 (item 250, p. 559), 10/17 (397, p. 891), 10/18 (472, p. 817), 14/18 (673, p. 1378, Bosnian), 8/21 (437, p. 992), 10/22 (438, p. 1137), 14/22 (675, p. 1533), 17/23 (980, p. 2618, Bosnian), 7/24 (444, p. 976); the others in Serbian, Cyrillic | Read for the notes: who wrote which provision, and the days of entry into force. The issue of MH-932 named only the amending laws to 8/21; 10/22, 14/22, 17/23 and 7/24 come from the registers |
| Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona | 2/25 (item 166) | Not ingested here: filed as an issue of its own; it applies čl. 65–67 of this law to pay during suspension |
| Zakon o preuzimanju Zakona o državnoj službi u FBiH | 12/10, 1/12 | Not ingested: ended by čl. 109 st. (1) |
| The Government's decrees and rulebooks under the law (posts 9/17 and later, disciplinary procedure, exams), the collective agreement (7/17 … 16/23) | various | Not ingested (bylaws and agreements) |

File: `https://skupstinatk.gov.ba/Dokumenti/sl_novine/2024/SluzbenenovineTKBR.11-2024.pdf`, downloaded from the Assembly's site on
2026-12-22 (SHA-256 `499fd7e52431483ea6af27d437fc43a08469619b6f577faa400c288b8e8658dc`). The site answered without its
proof-of-work page; its page 'Službene novine TK' links every issue and yearly register. vladatk.gov.ba/zakoni-tk links only
the law of 2017 (`/Vlada/Dokumenti/Zakoni/2017/Zakon_o_drzavnoj_sluzbi_TKa_2017.pdf`, not read).

How the version was found: the chronological registers 2017–2025 searched for 'državnoj službi' and 'državnim služb' (Latin and
Cyrillic): the ten entries above, none in 2025; the issues 1/26–14/26 searched for the title in both scripts: no act amends it;
8/26 and 13/26 cite it as '11/24'. Not read: issues after 14/26 (15/26 to 19/26 return 404).

Quirks:
- The masthead of 11/24 is drawn in white on a coloured bar: read with `skip_white` off.
- The layout step breaks four sentences before '(2) и (3)', 'к)' or '(4) и (6)' (čl. 30 st. (7), 31 st. (9), 33 st. (3), 53 st.
  (7)), which would read as list items: rejoined (`REJOIN`). It joins the title with the first chapter's title, which the recipe
  puts back as `part` of čl. 1–9.
- The enacting clause of the next act (item 638) follows čl. 111 with no item number of its own in the lines read: the act is cut
  at 'На основу члана 61. Колективног уговора'.

## Zakon o ustanovama: whether the canton has a law of its own (MH-1190)

None found; **not settled**. Searched on 2026-12-23.

- The canton's laws say 'Zakon o ustanovama' with no gazette, so they do not show which law they mean.
- The Government's list of cantonal laws (`https://vladatk.gov.ba/zakoni-tk`) names none on institutions. It is not a complete register: the Assembly's yearly registers of 1995 to 2010 would settle it and were not read for this.

## Tuzlanski kanton: pay law of the authorities (MH-980)

Lead of MH-737 and MH-932. Recipe: `scripts/corpus/tk_pay.py` (reads the issue with `tk_education.py`'s layout functions); no edit list (one
gazette issue, no amendment). Searched on 2026-12-23.

| Act | Gazette | Status |
|---|---|---|
| Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona (Assembly, 28. 1. 2025, Broj: 01-02-54-5/25) | Službene novine TK 2/25 (item 166, p. 141, Croatian edition, 29. 1. 2025) | **Ingested** as published; 46 articles, 184 norms |
| Zakon o plaćama i naknadama izabranih dužnosnika, nositelja izvršnih funkcija i savjetnika … (11/15, 4/17, 22/21, 7/24, 8/24); Zakon o plaćama i naknadama državnih službenika, namještenika i drugih osoba … (11/22, 19/22) | as named in čl. 45 | Not read: ended by čl. 45 |
| Uredba o utvrđivanju najvišeg iznosa neto plaće (Government, under čl. 43) | 6/25 (item 355), 1/26 (item 4), 6/26 (item 400) | Not ingested (bylaw; opening articles read) |
| The collective agreement for civil servants and employees, the laws on the execution of the cantonal budget (base and point) | various | Not ingested |

File: `https://skupstinatk.gov.ba/Dokumenti/sl_novine/2025/Sluzbene_novine_TK_BR_2-2025.pdf`, downloaded from the Assembly's site on
2026-12-23 (SHA-256 `3c466d57bd1e784ab9e9a0f9c3abaf6c2e17ee47e6d635ea1d60603a90b57213`). The site answered without its proof-of-work page.

How the version was found: the chronological register 2025 (`2025/Hronoloskiregistar2025.pdf`) lists the law and nothing that amends,
corrects or interprets it; the text of 1/25 to 18/25 and 1/26 to 14/26 was searched for the title in Latin and Cyrillic: only the three acts
of the Government above cite it, as '2/25'. 3/25 (p. 240) corrects the issue number in the page headers of 2/25 ('Broj 1' for 'Broj 2'),
not the law. Not read: issues after 14/26 (15/26 to 17/26 return 404).

Quirks:
- The masthead of 2/25 is drawn in white on a coloured bar: read with `skip_white` off (`tk_civil_service.masthead_printed`).
- The text layer gives each table (čl. 9, 22, 23) as cells on lines of their own: the recipe puts one pay grade per line (`table_rows`,
  whitespace only, the number of grades checked).
- Five lines broken inside a sentence before '(1)', '(2)', '(3)', 'čiji' and 'Zakon' are rejoined by the layout step.

## Tuzlanski kanton: local self-government law (MH-1360)

The canton has **no law on local self-government in force** (checked 2026-12-24). The law 6/98 (Službene novine Tuzlansko-podrinjskog kantona), amended by 13/99 and
7/02, was ended by the Zakon o prestanku važenja Zakona o lokalnoj samoupravi, Službene novine TK 13/07 (item 398, p. 1151). The gazette's registers to 2022 list no new law; the association of municipalities says that the canton applies the FBiH law
49/06 directly. Nothing to ingest. All ten cantons: `several.md`, "FBiH cantons: laws on local self-government (MH-1360)".

## Tuzlanski kanton: weapons and public order laws (MH-1625)

Recipe: `scripts/corpus/cantonal_weapons_order.py`. Files: the Ministry of Interior (muptk.ba, `media/dokumenti-Zakoni/`), one PDF per issue; 11/01 from the Wayback Machine (the Assembly's site answers with a proof-of-work page).

| Act | Gazette | Status |
|---|---|---|
| Zakon o oružju i municiji | 3/25 (17. 2. 2025, item 169), 10/26 (10. 7. 2026, item 693) | **Ingested**, 10/26 applied; ended 17/15 to 19/22 |
| Zakon o javnom redu i miru | 9/01 (6. 8. 2001, item 282), 11/01 (ispravka), 11/07 (item 352), 14/11 (item 491), 5/21 (item 298) | **Ingested**, all applied |

This section replaces what the 'Not ingested' row of the internal affairs record above says of weapons and public order.

Amendment check: the registers of 2001 to 2025 and the issues to 14/26 (MH-741). The other cantons: `several.md`, "FBiH cantons: laws on weapons and on public order (MH-1625)". Leads: `documentation/leads/mh-1625-weapons-public-order.md`. Norms of the weapons law: MH-1645; of the public order law: MH-1646.

## Tuzlanski kanton: law on public gatherings (MH-1977)

Recipe: `scripts/corpus/cantonal_gatherings.py` (the readers of `cantonal_weapons_order.py`). Files: the Ministry of Interior (muptk.ba, `media/dokumenti-Zakoni/Zakon-o-javnom-okupljanju-TK/`), one PDF per issue.

| Act | Gazette | Status |
|---|---|---|
| Zakon o javnom okupljanju | 1/12 (17. 2. 2012, item 1), 11/15 (7. 10. 2015, item 593) | **Ingested**, 11/15 applied (9 edits); ended 4/04 (čl. 44) |

It covers peaceful assembly, public events and other gatherings in one law. This section replaces what the 'Not ingested' row of the internal affairs record above says of assembly. Amendment check (2026-12-25): the registers of 2011 to 2025 and the text of 1/26 to 14/26, searched for 'okupljanj': only 1/12 and 11/15. The other cantons and the Federation: `several.md`, "FBiH cantons: laws on public gatherings (MH-1977)". Norms: 195 norms, MH-1998; conventions: `corpus/conventions/misdemeanours.md`.

## Tuzlanski kanton: law on archival activity (MH-2112)

Recipe: `scripts/corpus/archival_acts_2.py` (the readers of `tk_education.py`). Files: whole issues on the Assembly's site, reachable again on 26. 12. 2026.

| Act | Gazette | Status |
|---|---|---|
| Zakon o arhivskoj djelatnosti | 15/00 (17. 11. 2000, item 529), 2/02 (18. 2. 2002, item 19), 13/11 (12. 10. 2011, item 401), 11/21 (29. 6. 2021, item 638; the register says 639) | **Ingested**, all applied (80 edits) |
| Its bylaws: rulebooks of 2001 (item 312), 2009, 2013, 2014, 2018; instruction on transfer, 2002 (item 149) | named in the registers | Not ingested |

Not used: `fmks.gov.ba` `tk/2.pdf` (a retyped 15/00). The Archive's own file (arhivtk.ba, 2024/08) was not found: the site answers 406 to scripts; the text was not compared with it.
Norms: MH-2134. Amendment check: registers 2000 to 2025 and 1/26 to 14/26, only these four. The work programme in 2/26 plans a **new law** (proposal September 2026); on 2026-12-26 the list still ends at 14/26 (MH-2134).
