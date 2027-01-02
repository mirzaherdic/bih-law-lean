# Sources: Tuzlanski kanton

Records of the sources of particular acts of Tuzlanski kanton (`canton-tuzlanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; `corpus/sources/README.md` lists every heading and the files that hold it.

Parts of this file, split off by subject (`scripts/split_doc.py`); read the one your work needs:
`corpus/sources/canton-tuzlanski--health.md`: health care, health institutions and insurance.
`corpus/sources/canton-tuzlanski--education.md`: education and research.
`corpus/sources/canton-tuzlanski--constitution.md`: the Constitution of the canton.
`corpus/sources/canton-tuzlanski--spatial-planning.md`: spatial planning, construction and the legalisation of buildings.
`corpus/sources/canton-tuzlanski--social-protection.md`: social protection and veterans.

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

## Tuzlanski kanton: officials' property and the protection of schools (MH-2923)

Follow-up of MH-2856 (`several--personal-data.md`). Recipe: `scripts/corpus/tk_officials_property.py`; no edit list. Searched on 2026-12-29.

| Act | Gazette | Status |
|---|---|---|
| Zakon o prijavljivanju, porijeklu i kontroli imovine izabranih dužnosnika, nosilaca izvršnih funkcija i savjetnika u Tuzlanskom kantonu (Assembly, 22. 12. 2021) | 22/21 (28. 12. 2021, item 1131, pp. 2765–2773, Bosnian) | **Ingested** as published: 30 articles and the form (`Obrazac`) |
| Uredba o sadržaju i načinu vođenja registra podataka o nositeljima javnih funkcija i imovini (Government, 29. 3. 2022) | 7/22 (21. 4. 2022, item 346, p. 626, Croatian) | **Ingested** as published: 25 articles |
| Uredba o osiguranju i provođenju odgovarajuće tehničke i fizičke zaštite u osnovnim i srednjim školama (Government, 22. 8. 2023) | 15/23 (22. 9. 2023, item 843, p. 2137, Bosnian) | **Ingested** as published: 11 articles. The contents page prints another title ('o obezbjeđenju … tehničke zaštite') |

Files on the Assembly's site, which answered without its proof-of-work page: the addresses of MH-2856, SHA-256 as begun there and in full in each `meta.json`.

Amendment check: the registers 2021 to 2025 and the text of all issues from 22/21 to 14/26, searched for the three titles in both wordings and
scripts. Only the acts themselves, and the work programmes and reports that name the law: 5/24, 5/25, 2/26. The programmes of 2025 and 2026
plan a law amending it; none was published. 15/26 to 20/26 return 404. `pdf_text.py` stops with an error on 1/23 (its footnote step finds
no mark): read with `--raw`.

Quirks:
- 7/22 gives item number 346 no line of its own: the act is found by its enacting clause. Its text layer has '(l)' with a letter for '(1)' in seven
  articles, kept.
- 15/23: the masthead drawn on the first page falls between čl. 5 and 6 in the text layer; dropped.
- 22/21: the form's boxes are drawn; its fields are listed in the recipe and compared with the text layer.

## Tuzlanski kanton: general inspection law (MH-3211)

`scripts/corpus/cantonal_inspections.py --only tk` (`zakon-o-inspekcijama-tuzlanskog-kantona`), from skupstinatk.gov.ba, `Dokumenti/sl_novine/`:

| Issue | File | What it holds |
|---|---|---|
| 12/20, 7. 8. 2020 | `2020/Sluzbene%20noviniTKbr12avgust2020.pdf`, PDF pp. 1–25 | the law, item 735, Serbian edition; the first page's own masthead says 7/20, the running headers 12/20 |
| 1/22, 18. 2. 2022 | `2022/SluzbenenovineTKbr.1-22.pdf`, pp. 1–6 | amendments, item 1, Croatian edition |
| 5/22, 31. 3. 2022 | `2022/SluzbennovineTKBR5-2022.pdf`, pp. 12–13 | correction of the preamble of 1/22 (the session's date); no text changes |
| 11/22, 16. 6. 2022 | `2022/Sluzbenenovine11-22%D1%98uni2022WEB.pdf`, pp. 6–7 | amendment of čl. 34, item 483, Serbian edition |

Each issue is posted in one language only, so the consolidated reading mixes the editions. Checked on 2027-01-02: the yearly registers for 2022 to 2025
and the issues 1/26 to 14/26 (the latest posted) hold no other act on the law.
