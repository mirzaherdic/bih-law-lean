# Sources: Bosnia and Herzegovina (state): education, preschool and adult education, scientific research

Part of `corpus/sources/state.md`, which names the other parts; moved here word for word.

## Education bylaws (MH-143)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o vođenju Državnog registra akreditiranih visokoškolskih ustanova u Bosni i Hercegovini (HEA director; Okvirni zakon o visokom obrazovanju čl. 49 al. 8) | 87/24 (it repealed 91/11), amended 36/26 | sluzbenilist.ba act pages (also HEA's PDF of 87/24) | **Ingested** (15), 36/26 applied (1 edit); annexes and forms not ingested |
| state | Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i Hercegovini (96/16); Odluka o kriterijima za akreditaciju studijskih programa prvog i drugog ciklusa studija (47/17) | 96/16, 47/17 | sluzbenilist.ba act pages: three articles and an annex of criteria, which the page prints **out of order** (the points of one criterion under the heading of another, the criteria in reverse); HEA posts PDFs | Not ingested; the annex needs the HEA PDF or a gazette page |
| state | Odluka o normama kojima se određuju minimalni standardi u području visokog obrazovanja u Bosni i Hercegovini (100/11, with an amending decision) | 100/11 | sluzbenilist.ba: points I–III and the 'Pravila' annex in prose (recommendations, 'treba') | Not ingested (no articles; an annex of guidance) |
| state | The Agency's other acts (criteria and procedure for selecting experts, instructions, recommendations) and APOSO's | — | HEA's page | Not ingested: internal procedure and recommendations |

## Preschool and adult education laws (MH-418)

**The state has no law on adult education**: the act lists of Službeni glasnik BiH 2007–2026 (`--match ODRASLIH`) list
none, and APOSO, which posts the state framework laws, lists none. The hits are two decisions of the Council of Ministers,
not laws: Odluka o usvajanju Principa i standarda u oblasti obrazovanja odraslih u BiH (39/14) and Odluka o usvajanju
Strateške platforme razvoja obrazovanja odraslih u kontekstu cjeloživotnog učenja u BiH (96/14); not ingested. For preschool
the act lists show only the framework law and the Zakon o Agenciji za predškolsko, osnovno i srednje obrazovanje (both 88/07),
no amending act (issues listing no act: 2007/017, 025 and a few a year from 2013 unchecked, as `gazette_toc.py` prints).

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (88/07) | APOSO, `/sadrzaj/uploads/Okvirni-zakon-o-predškolskom-odgoju-i-obrazovanju-u-Bosni-i-Hercegovini.pdf`: a page of Službeni glasnik BiH 88/07 (20. 11. 2007), text layer with two YU-font letters in titles | **Ingested** (MH-418); no amending law in the act lists |

## Education bylaws, part 2 (MH-420)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i Hercegovini | 96/16 | sluzbenilist.ba act page; HEA's PDF compared | **Ingested** (3 + Kriteriji) |
| state | Odluka o kriterijima za akreditaciju studijskih programa prvog i drugog ciklusa studija u Bosni i Hercegovini | 47/17 | sluzbenilist.ba act page; HEA's PDF compared | **Ingested** (3 + Kriteriji) |

MH-143 noted that sluzbenilist.ba prints the annexes of 96/16 and 47/17 out of order. On 2026-12-16 both pages print the
criteria in order, in their HTML and in their text, and agree word for word with the HEA's PDFs except for punctuation,
the signature block and two spellings (listed in each act's notes); the page text is the one ingested.

## State framework law on scientific research (MH-730)

Recipe: `scripts/corpus/state_research.py` (`--offline` re-splits `raw/`). The title and gazette number come from the act
list of Službeni glasnik BiH 43/09 (2. 6. 2009, item 'OKVIRNI ZAKON O OSNOVAMA NAUČNOISTRAŽIVAČKE DJELATNOSTI I
KOORDINACIJI UNUTRAŠNJE I MEĐUNARODNE NAUČNOISTRAŽIVAČKE SARADNJE BOSNE I HERCEGOVINE'). The Parliamentary Assembly's
page of the law (`parlament.ba/law/LawDetails?lawId=890`, found with `/law/SearchLaws?SearchTerm=Okvirni&MandateId=6`)
gives the proposer (Vijeće ministara BiH), adoption by the House of Representatives (29. 4. 2009) and the House of Peoples
(20. 5. 2009) and '43/09', and links no document. The issue page of 43/09 on sluzbenilist.ba lists titles only (no act
page, as for every issue before about 2009/2010), and the whole-issue PDF answers 'Nemate prava na pdf fajl'. The
Ministry of Civil Affairs (mcp.gov.ba) does not answer from the runner (connection fails, 2026-12-21), and the Wayback
Machine was offline that day.

Amendments: `gazette_toc.py --gazette bih --from 2008 --to 2026 --match 'NAU.NOISTRA' --match 'ISTRA.IVA.K' --match
'NAUCN'`, then on the same cache `--match 'ZA NAUKU' --match 'ZA ZNANOST' --match 'OKVIRN.*NAU' --match 'STRATEGIJ.*NAU'`
(1,902 issues read on 2026-12-21; the unchecked issues are those MH-636 listed: no act listed and the free PDF not
conclusive). These searches find no act amending 43/09; Constitutional Court decisions are listed by case number, not by the act's title, so these searches cannot rule one out. The acts under the law:
- the Ministry of Civil Affairs' instructions under čl. 12 st. 1: 47/12 (two, on the classification of scientific fields
  and on the minimum conditions for election to scientific titles) and 17/15 (on the minimum conditions for research
  activity);
- its instruction under čl. 13 st. 3 (the information system): 10/18;
- the Strategy: 16/10 (Strategija razvoja nauke 2010–2015) and 22/18;
- the Council for Science of BiH appointed under čl. 10 and čl. 23: 43/10, later 2/16, 12/21 and 53/25, amended 79/10,
  34/16, 8/17, 69/18 and 74/23;
- the members' fee under čl. 10 st. 5: 94/10 (the High Representative), 95/11, 34/16, 63/21 and 28/26.

The four instructions are ingested (MH-886, the section below). The other acts are not read. Whether an FBiH framework law on research binds the cantons: none exists (`corpus/sources/fbih.md`, the section of the same title).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne znanstvenoistraživačke suradnje Bosne i Hercegovine (Croatian edition; Bosnian: Okvirni zakon o osnovama naučnoistraživačke djelatnosti i koordinaciji unutrašnje i međunarodne naučnoistraživačke saradnje Bosne i Hercegovine) | 43/09 | gazette pages 31–34 of 43/09, posted by the University of Sarajevo: `https://www.unsa.ba/sites/default/files/dodatak/2022-02/Okvirni%20zakon%20NIR%20BiH.pdf`, linked from `/index.php/o-univerzitetu/propisi/okvirni-zakon-o-osnovama-naucno-istrazivacke-djelatnosti-i-koordinaciji` (SHA-256 3c662344…0fd9). The copy runs from the end of item 216 through the Croatian edition of item 217 (Latin YU font CC-TimesRoman) to the start of its Serbian edition (Cyrillic YU font Times-C, čl. 1 to čl. 3 st. 2 tač. f). The Bosnian edition is on later pages, not in the copy | **Ingested** (24 articles, 100 norms), Croatian edition |
| state | the same law, retyped Bosnian text | 43/09 | Ministry of Education of the Bosansko-podrinjski kanton Goražde, `http://www.mo.bpkg.gov.ba/media/uploads_mo/2013/02/Okvirni-zakon-o-osnovama-naučno-istraživačke-djelatnosti-i-koordinaciji.pdf` (page `mo.bpkg.gov.ba/nauka/1482/nauka-page`) | Read, not used: same 24 articles and signature, but its wording differs from the gazette editions (čl. 3 st. 1), and it hyphenates 'naučno-istraživačke' |

Sites (2026-12-21): the University of Sarajevo's 'O Univerzitetu → Propisi' (`unsa.ba/index.php/o-univerzitetu/propisi`) links one page per act with its file under `/sites/default/files/dodatak/<YYYY-MM>/`; some files are gazette pages, as this one is (Službeni glasnik BiH 43/09, pages 31–34, old YU fonts with a text layer). The HEA site (hea.gov.ba, its law list `/Content/Read/zakoni`) now redirects to `/bs/s/zakoni`, an empty JavaScript shell. The Ministry of Civil Affairs (mcp.gov.ba) does not answer from the runner.

### Instructions under the state framework law on scientific research (MH-886)

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Uputstvo … o klasifikaciji naučnih oblasti, polja i grana | 47/12 | `https://www.sluzbenilist.ba/page/akt/zLkRrro8820=` | **Ingested** (5 articles and the annex, 8 norms) |
| state | Uputstvo … o minimalnim uvjetima za izbor u naučna zvanja | 47/12 | `https://www.sluzbenilist.ba/page/akt/jibHK9Cf85c=` | **Ingested** (12 articles, 97 norms) |
| state | Uputstvo … o minimalnim uvjetima za obavljanje naučnoistraživačke djelatnosti i bavljenje naučnoistraživačkim radom | 17/15 | `https://www.sluzbenilist.ba/page/akt/LGyWRo3X1tw=` | **Ingested** (7 articles, 18 norms) |
| state | Uputstvo … naučnoistraživačkog informacionog sistema u Bosni i Hercegovini | 10/18 | `https://www.sluzbenilist.ba/page/akt/PaDxdHATDBI=` | **Ingested** (8 articles, 40 norms) |

Recipe: `scripts/corpus/state_research_instructions.py` (`--offline` re-splits `raw/`). The act pages are free and carry the
Bosnian edition although they say it is not entered. The whole-issue PDFs of the three issues are free too, unlike 43/09:
`/page/PdfDownload?BrojIzdanja=<no>&NivoIzdavanja_FK=1&GodinaIzdanja=<year>`. The texts were compared with them; `meta.json` of
each act lists every correction. The tables of the instruction on titles (čl. 7, 9) and 'ANEX 2' of the classification are images
on the page; `scripts/corpus/transcribed/state-research-*-47-12.txt` hold the hand transcriptions, reread against the rendered
print pages 23–26. Amendments: the act lists MH-730 read (2008–2026) name the four instructions and no act amending them;
a second scan of 2012–2026 on 2026-12-22 (MH-730's patterns and `--match ZNANSTVEN`) gives the same; 64 of the
1,389 issues could not be checked (no act listed, PDF not conclusive).

## Treaties on the recognition of qualifications (MH-3007)

Six treaties, all ratified by the Presidency and printed in Službeni glasnik BiH – Međunarodni ugovori. The free PDF of each whole issue
(`https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja=<no>&NivoIzdavanja_FK=7&GodinaIzdanja=<year>`) has them in full. Recipe:
`scripts/corpus/recognition_treaties.py` (`--offline` uses `raw/`), with the notes, word fixes and tables in `recognition_treaties_data.py`. None is
unavailable.

| Treaty | Gazette | In force for BiH | Source of the status (read 2026-12-29) | Status |
|---|---|---|---|---|
| Lisbon Recognition Convention (ETS 165), 11 April 1997 | 16/03, item 115 | Yes, since 1 March 2004 (the day by an unofficial source) | UNESCO's page of the convention (signed 17 July 2003); the list of parties of the Council of Europe in a copy of TU München; table of studyineurope.eu (1 March 2004) | **Ingested** (44 articles) |
| Global Convention, 25 November 2019 | 2/25, item 8 | Yes, since 18 June 2025 | Dutch treaty database, treaty 013577 (deposit 18 March 2025); NIAD-QE (Japan) has the same | **Ingested** (25) |
| Western Balkans agreement on higher education qualifications, 3 November 2022 | 1/24, item 14 | In force generally and ratified by BiH; the day for BiH not found | Declaration of the EU-Western Balkans summit, 13 December 2023 (eeas.europa.eu); Regional Cooperation Council (all six ratified) | **Ingested** (17) |
| CEFTA: doctors, dentists, architects, 3 November 2022 | 1/24, item 15 | In force generally and ratified by BiH; the day for BiH not found | the same two | **Ingested** (25 and Aneks I-III) |
| CEFTA: nurses, veterinarians, pharmacists, midwives, 16 October 2023 | 6/24 | Not established | Cooperation and Development Institute, Tirana, 10 December 2024 (BiH ratified, being implemented); no day of deposit or entry into force found | **Ingested** (25 and Aneks I-IV) |
| Western Balkans agreement on access to higher education, 14 October 2024 (not in the inventory of MH-2791; its čl. 7 recognises secondary qualifications) | 6/25 | Not established | Cooperation and Development Institute, 23 July 2025 (ratified by Albania, BiH, Montenegro, North Macedonia; three are needed) | **Ingested** (11) |

The last four enter into force for a party on the 30th day after its own deposit, or after the third deposit if that is later; North Macedonia is
the depositary. No list of deposits by it was found. For the CEFTA agreement of 2023 and the agreement on access, look again before a finding rests on either.

Searched without result, so that nobody repeats it: the Council of Europe's treaty office, NATLEX and pjp-eu.coe.int refuse automated requests; a paper of the
Federal Ministry of Education and Science (2011), which a search result quotes for a deposit of the Lisbon Convention on 9 January 2004, could not be opened
(its server's certificate names another host).

The act list of 16/03 on sluzbenilist.ba leaves the Lisbon Convention out: a search of the act lists by title does not find it, the issue's PDF does. Amendments and
denunciations: none in the act lists of Međunarodni ugovori 2001-2026; not checked: 2002: 9; 2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.
The other language editions of the issues were not compared.

Norms: MH-3169 (Lisbon, Global Convention), MH-3170 (the Western Balkans agreements), MH-3171 (the CEFTA agreements); each files its search.
