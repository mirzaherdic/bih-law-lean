# Sources

Where each legal order's official texts can be read for free, and how to fetch them.
Probed from the runner on 2026-12-13 (MH-52) with plain HTTP requests (no login, no JavaScript).
"Runner access" means: reachable from the runner, and the text downloads without an account.

Fetcher: `scripts/corpus/fetch_act.py` (HTML, DOCX, legacy Word .doc through `scripts/corpus/doc_text.py`, and PDF
with a text layer through `scripts/corpus/pdf_text.py`; scanned PDFs need OCR, see "Gaps"). `python3 scripts/corpus/pdf_text.py FILE.pdf [--raw]` prints a PDF's text.

## Licence position (all legal orders)

As `corpus/README.md` says, official texts of laws are not protected by copyright in BiH, but
editorial additions (commercial consolidations, notes, indexes) can be. The copyright act itself is
not yet in `corpus/`; ingest it before relying on this point in any finding. Rules:

- Take text from gazettes, parliaments, governments and courts only.
- Never use paid or account-only databases: paragraf.ba, the e-RP and online edition of
  Službeni glasnik RS, the subscriber part of sluzbenilist.ba, or anything behind a login.
- Unofficial consolidated texts published by a parliament ("neslužbeni prečišćeni tekst") may be
  used to read; findings cite the gazette numbers it lists, and `meta.json` says `"consolidated": true`.

## State (Bosnia and Herzegovina)

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| Službeni glasnik BiH, publisher JP NIO Službeni list BiH | https://www.sluzbenilist.ba/Docs/index/bih | HTML per act; PDF per issue | Latin (bs/hr), Cyrillic (sr) editions | No | **Yes, HTML per act from about 2009/2010** | Issue list: `GET /Docs/Izdanja?godina=YYYY&nivoIzdavanja_FK=1` returns buttons linking `/page/i/<id>` (one issue); each issue page links its acts as `/page/akt/<id>`, full text with no login. Issues before ~2009 list titles only (no act links). `scripts/corpus/gazette_toc.py --gazette bih` searches the act lists of a range of years (MH-141, amendment checks in `MAINTENANCE.md`). Whole-issue PDF `/page/PdfDownload?BrojIzdanja=N&NivoIzdavanja_FK=1&GodinaIzdanja=YYYY` is free for some issues and returns "Nemate prava na pdf fajl" (login) for others. Site search requires login. Language: the HTML is the Bosnian edition; `/Shared/ChangeUserLanguage/BA-HR` or `BA-SR` switches. To check for amendments, scan the act titles of every issue page of the years in question (about 90 issues a year; MH-53 scanned 2016–2026 in a few minutes, a handful of pages needed a retry). |
| Parliamentary Assembly of BiH | https://www.parlament.ba/law/Read?categoryId=3 | PDF (text layer) | Latin | **Yes**: "Neslužbeni prečišćeni tekst" (unofficial consolidated text), about 50 dated entries, several laws in more than one version (criminal code and procedure, VAT, public procurement, civil service, election law, …) | Yes | List paginated with `&page=N`; each `/law/LawDetails?lawId=N` links `/law/DownloadDocument?lawDocumentId=<guid>&langTag=bs` (also `hr`, `sr`). Adopted laws by status: `/law/Read?categoryId=2`, current-term bills `/olaw/GetCurrentLaws`. PDF extraction works (MH-54). After the base law's last article the consolidated texts quote the final articles of each amending law ("Član 2.", "Član 4.", …). When they are introduced by "***" and a gazette line ("“Službeni glasnik BiH“, broj 12/04"), as in Zakon o upravnom postupku (August 2016), the splitter cuts them (MH-53); otherwise it reports an irregular sequence: cut or check by hand (seen in Zakon o plaćama i naknadama u institucijama BiH, version juli 2025: 62 articles, then the amending laws' provisions). The note on the consolidation can be printed in the body size with a plain-digit mark ("tekst1"); pdf_text.py drops it as a footnote. Footnotes give the amending act per article. The Zakon o radu u institucijama BiH (juni 2025, lawId=1229) introduces the amending laws' final articles with a single '*' and a gazette line '“Službeni glasnik BiH“ broj 7/05' (no comma), cut since MH-67; it numbers paragraphs '1.' like its section titles ('1. Zaključivanje ugovora o radu'), so `scripts/corpus/labour.py` takes the section titles out before splitting, and draws one heading ('Član 71.') below two lines of its own text. |
| Central Election Commission of BiH (CIK BiH) | https://www.izbori.ba (`Default.aspx?Lang=3&CategoryID=40`, "Zakoni o provođenju izbora") | PDF | Latin | Election Law: the same "tehnički prečišćeni tekst" (May 2024) as the Parliamentary Assembly, with a scanned CEC conclusion establishing it | Yes | Tag=351: the consolidated text (`Documents/documents/ZAKONI/Tehnicki_precisceni_tekst/Tehnicki_precisceni_tekst_IZ_BiH_05_2024-bos.pdf`); Tag=52: the Election Law 23/01 and copies of all its amending acts to 24/24 (`Documents/documents/ZAKONI/Sl_gl_BiH_<NN>_<YY>/…`; 31/16, 41/20, 38/22, 51/22 are scans without text, the 2004–2010 ones gazette pages in the old YU font, decoded by `yu_font.py`; item 17 of the list and 67/22 are missing, 67/22 is on sluzbenilist.ba); CategoryID=425: the Constitutional Court decisions on the election laws. Used in MH-243 to check the voter provisions against the gazette texts, and in MH-247 for 33/08, 37/08, 18/13 and 7/14 (32/07 only adopts 4/04). The consolidated texts of both the CEC and the Parliamentary Assembly deviate from the Bosnian gazette edition in many lines (words, not only punctuation): read the Election Law from them, but quote a provision only after checking it against the amending act that last changed it (MH-246). |
| Constitutional Court of BiH | https://www.ustavnisud.ba/bs/ustav-bosne-i-hercegovine | PDF | Latin (bs/hr/sr/en) | Base text with Amendment I printed after the annexes (not applied in the text) | Yes | Constitution of BiH (Annex 4, Dayton), Bosnian translation by the OHR: `/uploads/documents/ustav-bih-bs_1611076095.pdf` (ingested MH-55; a table of contents comes first, the entities' declarations follow Annex II). Court decisions on the same site. |
| Agency for Preschool, Primary and Secondary Education (APOSO) | https://aposo.gov.ba/bs/informacije/zakoni-i-propisi/ | PDF (text layer) | Latin | No (original texts) | Yes | State agency; posts the state framework laws on preschool, primary and secondary, and vocational education under `/sadrzaj/uploads/` (WordPress; `/bs/wp-json/wp/v2/media?search=zakon` lists the files). Retyped texts, except the preschool law, which is a page of Službeni glasnik BiH 88/07. The primary/secondary law's PDF prints some capital 'Š' as 'š' and two letters in a YU font (fixed with `--line-start`, `--replace`, `--translate`, MH-142). Used because Službeni glasnik BiH before 2009 has no free act texts. |
| Agency for Medicinal Products and Medical Devices of BiH (ALMBIH) | https://almbih.gov.ba | PDF | Latin (bs/hr), Cyrillic (sr) | No | Yes | State agency set up by the Zakon o lijekovima i medicinskim sredstvima. WordPress: the home page is a splash screen, files are found through the media API (`/wp-json/wp/v2/media?search=zakon&per_page=100`; `wp-sitemap.xml` fails). Posts the Zakon o lijekovima i medicinskim sredstvima 58/08 as the gazette pages of Službeni glasnik BiH 58/08 in each edition (`wp-content/uploads/2023/09/zakon_o_lijekovima_bih_bo.pdf`, `_hrv`, `…/2023/10/zakon_o_lijekovimabih-srpski.pdf`; Latin YU font, letter-spaced words; `state_medicines.py`, MH-636) and the Agency's rulebooks (the 21/22 amendment of the Pravilnik o medicinskim sredstvima: a text layer that drops č, ć, ž, š, đ; read from sluzbenilist.ba instead). Not the base Pravilnik o medicinskim sredstvima 4/10, whose act page and whole-issue PDF on sluzbenilist.ba are free (MH-636). |
| Agency for Development of Higher Education and Quality Assurance (HEA) | https://www.hea.gov.ba/Content/Read/zakoni | PDF (text layer) | Latin | No | Yes | State agency; links `/Content/Open/<id>` PDFs: the state framework law on higher education (file named "59/07 i 59/09", text of 59/07 only), its 2009 amendment, and the higher education laws of RS, Brčko and the cantons. Its RS copy ("Sl. glasnik RS, br. 67/2020 i 107/2024", nj written "nJ") looks like a commercial consolidation: use it to find amendments, not as text. |
| Službeni glasnik BiH – Međunarodni ugovori (international treaties), same publisher | https://www.sluzbenilist.ba/Docs/index/mu | Issue pages list titles; PDF per issue | Latin (bs/hr), Serbian edition in Cyrillic or the old YU font | No | **Yes: act lists from 2001; whole-issue PDFs of 2003 free** (8/03, 10/03 read, MH-244) | Level 7 (`/Docs/Izdanja?godina=YYYY&nivoIzdavanja_FK=7`, `gazette_toc.py --gazette mu`; 1996–2000 list no issue). The ratification decisions of the Presidency (with the treaty's text in their čl. 2, in Bosnian, Croatian and Serbian one after another) and the Parliamentary Assembly's consent decisions. `/page/PdfDownload?BrojIzdanja=N&NivoIzdavanja_FK=7&GodinaIzdanja=YYYY`: 2003 issues have a text layer in the old YU font (single letters; nj, lj in two letters in the Latin editions) and need word gaps from 0.08 em (`scripts/corpus/death_penalty_protocols.py`). Treaties ratified before the treaty series began (2001) were published in the main gazette (Službeni glasnik BiH 6/99: the European Convention with Protocols 1, 4, 6, 7; 31/00: ratification of the ICCPR Second Optional Protocol); those issues' PDFs need a subscription. **Act pages** (`/page/akt/<id>`, linked from the issue page) are free for at least 16/03 and 13/10 (MH-438), in the three editions (`/Shared/ChangeUserLanguage/BA-HR`, `BA-SR`); the 2010 issue PDFs are not free. The act page of the 2003 BiH–SR Yugoslavia social security agreement (16/03) is not a faithful copy: it prints the article titles and one paragraph in Cyrillic with Latin 'nj' transliterated letter by letter ('Сабиранје') and drops dashes, where the gazette page prints Latin; use the PDF and compare. In the 2003 PDFs, glyphs in 'Times-C' (the Cyrillic face) can appear inside a Latin act (part of čl. 38 st. 1 of that agreement): decode by font, `scripts/corpus/bih_srj_social_security.py`. |
| European Court of Human Rights (Council of Europe) | https://www.echr.coe.int/documents/d/echr/Convention_BOS (also `_HRV`, `_SRP`) | PDF (text layer) | Latin | Convention as amended by Protocols 11, 14, 15, with Protocols 1, 4, 6, 7, 12, 13, 16 | Yes | Marked "Neslužbeni prijevod" (only the English and French texts are authentic). Its Protocol 13 is word for word the Bosnian text of Međunarodni ugovori 8/03; used for Protocol 6, whose gazette text (6/99) is not free (MH-244). The Council of Europe treaty office (`coe.int/en/web/conventions`, signatures and reservations) answers automated requests with a Cloudflare challenge. |
| Ministry of Human Rights and Refugees of BiH | https://www.mhrr.gov.ba | PDF | Latin | No | **No**: connection times out (2026-12-14); its files are in the Wayback Machine (`/cdx/search/cdx?url=*.mhrr.gov.ba&filter=statuscode:200`) | Posts Bosnian texts of the UN human rights treaties and BiH's reports (`/ljudska_prava/Gradanska_i_politicka_prava/…`: the ICCPR Optional Protocols, used for the Second Optional Protocol, MH-244). The texts do not name the gazette they come from. |
| United Nations Treaty Collection | https://treaties.un.org/Pages/ViewDetails.aspx?src=TREATY&mtdsg_no=IV-12&chapter=4&clang=_en | HTML | English | — | Yes | The depositary's status of UN treaties (signature, ratification dates, reservations per state). Not BiH law; used to check whether BiH made a reservation (MH-244). |
| Ministry of Justice of BiH, Council of Ministers | https://www.mpr.gov.ba, https://www.vijeceministara.gov.ba | PDF (text layer) | Latin | No | **No**: connection times out from the runner; **the Wayback Machine has the Ministry of Justice's law library** | Not needed while sluzbenilist.ba works. For acts of 2003–2009, whose texts sluzbenilist.ba does not give free, the Ministry of Justice's library `mpr.gov.ba/biblioteka/zakoni/bs/<file>.pdf` is in the Wayback Machine (list: `web.archive.org/cdx/search/cdx?url=*.mpr.gov.ba&filter=statuscode:200&fl=original`; fetch `web.archive.org/web/2020id_/<url>`): retyped copies of laws and their amending laws, some in a Latin YU font (`yu_fonts.py`, `yu_font.decode`), the language edition not stated (its '… BJ 103_09.pdf' is the Serbian edition: 'Savjet ministara'). Used in MH-479 for the Zakon o ministarstvima i drugim organima uprave BiH (5/03 and the amending laws 42/03 … 103/09) to check the Parliamentary Assembly's consolidated text. The Council of Ministers' `/bosanski/zakon_o_ministarstvima_b.pdf` (archived 2005–2008) is an old version. |
| Office of the High Representative | https://www.ohr.int | HTML | Latin, English | No | Yes | High Representative's decisions imposing or amending laws; cite the gazette where the decision was published. The Legal Department's English texts (`/ohr-dept/legal/laws-of-bih/pdf/…`) include consolidated translations of the entity constitutions marked "for internal use" with the gazette list (used in MH-55 to find RS 27/08 and 48/11) and the HR's 2022 FBiH constitutional amendments (`2022/2022_HR_79-22.pdf`, Službene novine FBiH 79/22; its correction `2022_HR_80-22.pdf`). Use them to find what changed; quote only the Bosnian/Serbian/Croatian official text. **Bosnian, Croatian and Serbian texts** of each decision are on the site's language pages, linked from the English page as `<link rel="alternate" hreflang="bs">` (the FBiH decisions: `/cat/odluke-visokog-predstavnika/odluke-visokog-predstavnika-za-podrucje-federacije-mostara-i-hercegovinsko-neretvanskog-kantona/`, 9 pages; English list with dates: `/cat/hrs-decisions/decisions-relating-to-the-federation-mostar-and-h-n-canton/`). The FBiH constitutional decisions 44/07, 06/22 and 09/23 were ingested from them (MH-59, `fbih_constitution_amendments.py`). The server answers 406 to a bare `Mozilla/5.0` user agent; `fetch_act.USER_AGENT` works. |

## Federation of BiH

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| Government of FBiH, laws register | https://fbihvlada.gov.ba/bs/zakoni | HTML per law | Latin (bs/hr), Cyrillic (sr) | No | **Yes** | Yearly pages "Hronološki registar zakona objavljenih u Službenim novinama FBiH u YYYY. godini" (2019–2026) list the laws with their gazette numbers and link to pages with the full text as published (e.g. `/bs/1-zakon-o-advokaturi-federacije-bosne-i-hercegovine`). Older laws (2002–2018): the old register, `/bosanski/zakoni/YYYY/zakoni%20registar%20YYYY.htm` ("Hronološki registar zakona"), still answers: it lists each issue's laws under the issue number and links pages with the Bosnian and the Croatian text as published (windows-1250 HTML, lines broken by `<br>` inside sentences); `scripts/corpus/fbih_register.py` lists a year and reads a page (MH-291: the FBiH tax laws 2002–2013, all in it; its 33/02 page agrees word for word with the Tax Administration's PDF). Also `/bs/propisi` (uredbe, odluke). Labour (MH-67): the 2022 and 2024 registers link the Zakon o izmjenama Zakona o radu (44/22, `/bs/25-zakon-o-izmjenama-zakona-o-radu`) and the Zakon o dopunama Zakona o radu (39/24, `/bs/zakon-o-dopunama-zakona-o-radu`). Some 2021 entries link the Government's old law server `http://80.65.161.138/bosanski/zakoni/2021/Zakoni/<n>BOS.htm`, which does not answer from the runner (2026-12-14); take those laws from the Parliament's 'Usvojeni materijali' folders instead, or from the same path on the Government's own domain, which serves those pages (`https://fbihvlada.gov.ba/bosanski/zakoni/2021/Zakoni/8-8.htm`, the Zakon o računovodstvu i reviziji u FBiH 15/21, windows-1250 Word HTML, one `<p>` per paragraph; MH-611, `fbih_accounting.py`). The Tax Administration's list (below) also carries the accounting law 15/21 under 'OP - Ostali propisi', with no amending act. |
| Službene novine FBiH, publisher JP NIO Službeni list BiH | https://www.sluzbenilist.ba/Docs/index/fbih | Issue pages list titles only; PDF per issue | Latin | No | **Partly**: issue lists free (`nivoIzdavanja_FK=2`), act texts and PDFs need a subscription | Use to find the gazette number of an act; take the text from fbihvlada.gov.ba or the Parliament. `scripts/corpus/gazette_toc.py --gazette fbih` searches the act lists of all issues of a range of years (MH-141); whole-issue PDFs are not free, so issues listing no act stay unchecked. |
| Parliament of FBiH, House of Representatives | https://predstavnickidom-pfbih.gov.ba | HTML/PDF | Latin | Constitution only (unofficial, to 88/08) | Yes | Akti → Ustav FBiH (`/ustav-fbih`) links `/files/Ustav FBiH/Ustav FBIH sa amandmanima Visokog predstavnika u BIH - B.pdf`: "neslužbeni prečišćeni tekst" with Amendments I–CIX (up to Službene novine FBiH 88/08), PDF with a text layer, ingested in MH-55. It does **not** include the HR's correction 32/07 (čl. VI.C st. 7), Amendments CX–CXXX (79/22) or CXXXI (31/23); these are ingested separately from ohr.int (MH-59). `parlamentfbih.gov.ba` answers with a stub page; `www.parlamentfbih.gov.ba` does not resolve. |
| Constitutional Court of FBiH | https://www.ustavnisudfbih.ba | HTML | Latin | — | Reachable (small stub page) | No constitution text here; fbihvlada.gov.ba has none either (`/bs/ustav…` returns 404). The FBiH Constitution is on the House of Representatives site. |
| Parliament of FBiH (v2 site) | https://parlamentfbih.gov.ba/v2/ | PDF | Latin | No | Yes | Adopted laws as PDF under `/v2/userfiles/file/Usvojeni materijali_YYYY/` (e.g. the 2022 amendment to Zakon o upravnom postupku); drafts under `Materijali u proceduri_YYYY/`. Labour (MH-67): `Usvojeni materijali_2018/Zakon o izmjenama i dopunama Zakona o radu_bos.pdf` (89/18), `Usvojeni materijali_2021/Zakon o mirnom rjesavanju radnih sporova bos.pdf` (49/21), `Usvojeni materijali_2024/B - Zakon_rad -objava.pdf` (39/24). Laws adopted in the 2014–2018 term are on the older House of Peoples pages, `/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/` (e.g. `Zakon o radu_bos.pdf`, 26/16, base of the FBiH labour law). These are the texts as adopted, not gazette pages; pdf_text.py drops the hyphen of a compound split at a line end ('Ekonomsko-socijalnim'), so check such words. The Federal Ministry of Labour (fmrsp.gov.ba) does not answer from the runner; the Federal Administration for Inspection Affairs (fuzip.gov.ba; MH-280 corrected an earlier label of it as the pension institute) posts the Zakon o reprezentativnosti sindikata i udruženja poslodavaca (103/21). |
| (no FBiH education laws) | — | — | — | — | — | Education is a cantonal competence (FBiH Constitution čl. III.4 b: "utvrđivanje obrazovne politike, uključujući donošenje propisa o obrazovanju"); the education laws are cantonal (roadmap phase 5). Checked for MH-142 in the act lists of Službene novine FBiH 2008–2026 (see INDEX.md note). |
| Federal Employment Institute (Federalni zavod za zapošljavanje) | https://fzzz.ba | PDF | Latin | No | Yes | 'O nama → Pravna regulativa' (`/ID:S-26`) links the Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba as the 41/01 gazette page only (`/ckFinderFiles/files/Regulativa/zakon-o-posredovanju-u-zapoljavanju-i-socijalnoj-sigurnosti-nezaposlenih-osoba.pdf`; the `/portal/ckFinderFiles/…` link on the page returns an empty file), used in MH-280 to check the consolidation below. The amending laws 22/05 and 9/08 were not found on any free official site (2026-12-14). |
| Tax Administration of FBiH (Porezna uprava Federacije BiH) | https://pufbih.ba | PDF via a JSON API | Latin | Its own consolidations (unofficial) | Yes | JavaScript app; `https://pufbih.ba/api/regulations/public/all` lists the tax laws it applies with the consolidated text, the original and each amending act (MH-288; see 'Tax laws' below). Used for the Zakon o porezu na dohodak, Zakon o porezu na dobit and Zakon o Poreznoj upravi FBiH; also lists the contributions, fiscal systems, games of chance and cantonal tax laws. |
| Federal Administration for Inspection Affairs (Federalna uprava za inspekcijske poslove) | https://fuzip.gov.ba | PDF | Latin | Its own consolidations (unofficial) | Yes | Posts consolidated texts of the laws its inspectors apply under `/wp-content/uploads/2022/10/…`: the Uredba o postupku prijema u radni odnos u javnom sektoru (MH-68) and the Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba 41/01, 22/05, 9/08 (MH-280, `fbih_employment.py`; it prints 22/05's own transitional articles after čl. 64). |
| Federal Civil Protection Administration (Federalna uprava civilne zaštite) | https://fucz.gov.ba | PDF | Latin (gazette pages, old YU font) | No | Yes | `/zakoni/` links (`/download/<id>/`) the gazette pages of the Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća with its amendments in one PDF ('SNFBIH-2003_39-2006_22-2010_43.pdf', `/download/36281/`; MH-280, `fbih_disaster.py`), the Zakon o zaštiti od požara i vatrogastvu 64/09, 77/25 (`/download/42100/`) and a draft Zakon o sistemu zaštite i spašavanja i civilnoj zaštiti (`/download/43697/`). The page body comes from the WordPress API (`/wp-json/wp/v2/pages?slug=zakoni`); the HTML page shows no links. |
| Federal Ministry of Health (Federalno ministarstvo zdravstva) | https://fmoh.gov.ba | PDF | Latin | No | Yes | 'Zakoni i strategije' lists the health laws it administers, one page each (`/zakoni/<n>/<slug>`), linking PDFs under `/uploads/files/`: the Zakon o zaštiti stanovništva od zaraznih bolesti 29/05 (`/zakoni/9/…`, `Zakon_o_zastiti_stanovnistva_od_zaraznih_bolesti__29-05.pdf`, a text layer whose fonts map č, ž, đ to 'ĉ', 'ţ', 'Ċ'; MH-283, `fbih_infectious.py`) with its bylaws (immunisation rulebooks and yearly orders). Not gazette pages; the page lists no amendment and the act lists 2001–2026 show none. No WordPress API (`/wp-json/` returns 404). |
| Federal Ministry of Physical Planning (Federalno ministarstvo prostornog uređenja) | https://fmpu.gov.ba | PDF, DOCX | Latin | Its own consolidations (unofficial, `wp-content/uploads/precisceni/`) | Yes | 'Legislativa → Zakoni / Pravilnici / Uredbe' and 'Stručni ispiti' link the laws and rulebooks it administers under `wp-content/uploads/YYYY/MM/`, mostly gazette pages with a text layer (the Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, … 41/18 with 77/19 and 1/22 in one PDF, 76/22 in another). The REST API answers with an HTML page, not JSON. Its former site's files (`/download/pravilnici/…`, `/download/stucniispiti/…`) are in the Wayback Machine (`web.archive.org/cdx/search/cdx?url=fmpu.gov.ba/download/*`): the repealed rulebook on professional exams 9/06 (the Ministry's Word-made copy, fonts mapping č, ž, đ to 'ĉ', 'ţ', 'Ċ') and its amendments 6/08 (retyped), 4/10, 42/11, 65/11, 14/17 (gazette pages, the first three in the Latin YU font); `fbih_professional_exams.py`, MH-636. |
| Municipal and cantonal administrations | e.g. https://www.centar.ba (Općina Centar Sarajevo), https://mz.ks.gov.ba (Kanton Sarajevo ministries) | PDF | Latin | Sometimes | Yes | Older FBiH laws (before 2019) are often only here: Općina Centar publishes consolidated texts (used for Zakon o upravnom postupku 2/98, 48/99, 61/22, MH-53); cantonal ministries post gazette pages of FBiH laws. Official bodies, but not the legislator: check every amendment against its own gazette text and say so in `meta.json`. The copies on `propisi.ks.gov.ba` that search engines list return 404. |

## Republika Srpska

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| National Assembly of RS | https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni | DOCX inside ZIP per adopted law | Latin (`/la/`) and Cyrillic (`/ci/`) site; the sampled DOCX is in Latin | No (adopted text, not the gazette print) | **Yes** | 67 pages of adopted laws (`?page=N`); each law page links `/sites/default/files/upload/dokumenti/akti/…/<name>.zip`. Constitution of RS: `/la/akti/ustav` → `/sites/default/files/upload/dokumeti/kodeks/ustav_republike_srpske_lat.pdf` (PDF, text layer). It is consolidated up to Amendment CXXI (117/05; its čl. 79 also has the wording of CXXII, 48/11), ingested MH-55; per-article footnotes give the amendment history, and two body lines are the editor's notes ("prim. aut."). The adopted text can differ from the gazette by technical edits: cite the gazette number shown on the law page. The list starts in December 2003: earlier laws (e.g. Zakon o opštem upravnom postupku 13/02) are not there. Older attachments are legacy Word `.doc` inside the ZIP, read by `doc_text.py` (MH-53); some `.doc` files number articles with Word list numbering, which is not part of the text ("Član" without a number). The adopted text can also differ from the gazette in wording, not only in punctuation (50/10: "provođenjem" where the gazette prints "sprovođenjem"): when an amending law is applied by hand, check its inserted text against the gazette page where one is available (MH-57). Labour (MH-67): the filter `combine=o radu` finds the Zakon o radu 1/16 and its amending laws 66/18, 119/21, 112/23, 39/24 and 59/26; 'Zakon o radu - Prečišćen tekst' (55/07) is the earlier law, which 1/16 replaced. No consolidated text of 1/16: consolidated by hand (MH-256, `scripts/corpus/labour.py --only rs`). The 1/16 adopted text differs from the gazette in about 100 words (typing slips, ekavian forms) and misprints two headings 'Člana 177.', 'Člana 267.'; its section sub-titles '1) Prava radnika', '2.1 Razlozi …' need `split_articles(numbered_subtitles=True)`. |
| National Assembly of RS: education laws | https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=… | DOCX in ZIP | Latin | No | Yes | The list's full-text filter (`combine=visokom obrazovanju`) finds a law and its amending laws with their gazette numbers on each law page (MH-142): Zakon o visokom obrazovanju 67/20, amended 107/24; Zakon o osnovnom vaspitanju i obrazovanju 81/22, amended 59/26 (81/22 čl. 206 repealed the earlier law 44/17, 31/18, 84/19, 35/20, 63/20; the list names 81/22 'Zakon o osnovnom obrazovanju i vaspitanju', so only the filter 'vaspitanju' finds both word orders; MH-241); Zakon o srednjem obrazovanju i vaspitanju 41/18, amended 92/20, 55/23 and 59/26 (59/26 čl. 1 cites '41/18, 35/20, 92/20 i 55/23'; the list shows 59/26 since MH-242, 2026-12-14). 35/20 is not a law but a decree with force of law of the President of the Republic (10 April 2020, state of emergency); the Assembly's list of decisions (`/la/akti/odluke`) has only the decision confirming it (53/20), and its text is on no official site except a school's copy of the gazette pages (MH-249, see 'Public schools of RS'). The 2026 amending laws (59/26) are stored under `/akti/javna_rasprava/` but are the adopted texts. Amendments made by other laws or Constitutional Court decisions do not show up this way: check the gazette numbers a ministry or HEA copy lists. Some adopted texts (Zakon o visokom obrazovanju 67/20; not its amending law 107/24) number paragraphs '(1)' and items '1)' with Word list numbering, which `fetch_act.py --word-numbering` writes into the text, and put article titles above 'Član N.' (`--title-above`); MH-240. Others (Zakon o osnovnom vaspitanju i obrazovanju 81/22) are legacy `.doc`, whose Word list numbers ('1)', some '(1)') are not in the text: `rs_education.restore_labels` takes them from the gazette page (MH-241). |
| Službeni glasnik Republike Srpske | https://www.slglasnik.org, https://online.slglasnik.org/sr/pregled | PDF per issue; e-RP database | Cyrillic and Latin | e-RP (paid) | **No**: issue PDFs redirect to `/login`; e-RP is a subscription | Free: the table of contents of **every issue** since 1992 (MH-116): `/api/documents/category/<year>` lists the year's issues (JSON: number, slug `NNN-YYYY`, date; the year's register 'Регистар' too), and `/sr/propisi/<slug>` shows the issue's act list in Serbian, Croatian and Bosnian tabs (Cyrillic in the Serbian tab), one line per act under the issuing body in capitals. `gazette_toc.py --gazette rs` reads them. Use only to find gazette numbers. |
| Government of RS | https://www.vladars.rs (also vladars.net) | PDF | Cyrillic and Latin | No | **No**: connection times out from the runner (again 2026-12-13) | Ministries' sites are under the same domain. The Wayback Machine (web.archive.org) holds many of their PDFs, including gazette pages of laws (e.g. `/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/`): list them with the CDX API (`/cdx/search/cdx?url=vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/&matchType=prefix&filter=mimetype:application/pdf`) and fetch the raw file with `/web/<timestamp>id_/<url>`. The Ministry of Labour and Veterans' and Disabled Persons' Protection (`/Ministarstva/mpb/PAO/Documents/`) posted the gazette pages of the Zakon o radu 1/16 and its amending laws 66/18, 119/21 and 112/23 (not 39/24 or 59/26; MH-256); the Tax Administration (poreskaupravars.org/dokumenti/zakoni/, also in the Wayback Machine) posted 1/16 and 66/18. Cite the original vladars.net URL and the snapshot. Gazette pages from around 2002 encode Latin letters in an old YU font (`~` č, `` ` `` ž, `{` š, `}` ć, `\|` đ, `w` nj, `q` lj, `x` dž); `scripts/corpus/yu_font.py` decodes them and paragraphs them by first-line indent (MH-57, Zakon o opštem upravnom postupku 13/02). 2010 Cyrillic pages extract with spaces inside words: compare them with a text after removing whitespace and hyphens (`rs_zoup.squeeze`). File names are not reliable: `IzmeneZakonOpštiUpravniPostupak6618.pdf` holds pages 34-35 of 66/18 with another act. |
| Public universities of RS: gazette pages | e.g. https://unibl.org/uploads/files/strane/zakoni_i_interni_propisi/, https://www.pravni.ues.rs.ba/Download/ | PDF (text layer) | Cyrillic | No | Yes | The University of Banja Luka and the University of East Sarajevo post the gazette pages of the higher education laws (e.g. Službeni glasnik Republike Srpske 67/20 and 107/24, MH-240): copies of the issue's pages, used to check the Assembly's adopted text word by word (`scripts/corpus/rs_education.py`), not as the text itself. The gazette prints some Latin abbreviations with Cyrillic look-alike letters ('ЕСТS' for ECTS); the Assembly's Latin texts transliterate them ('ESTS'). pdf_text.py can drop a line at the foot of a column as if it were a footer (107/24: 'У члану 62. послије става 2. …'), so the check compares inserted text, not every line. Schools post gazette pages too: Zakon o osnovnom vaspitanju i obrazovanju 81/22 from JU OŠ 'Branko Radičević' Banja Luka (brankoradicevic.com, file now gone, read from the Wayback Machine; MH-241). pdf_text.py also drops some 'Члан N.' lines at the top of a column as if they were running headers; pass `fetch_act.ARTICLE` as `protect` to keep them. |
| Public schools of RS: gazette pages | https://gimnazijaprnjavor.com/propisi (JU Gimnazija Prnjavor) | PDF (some with a text layer, some drawn as vector outlines) | Cyrillic | No | Yes | Secondary schools post the gazette pages of the education laws they apply. JU Gimnazija Prnjavor's 'Propisi' list (files `/uploads/documents/<date>-<n>.pdf`) has the Zakon o srednjem obrazovanju i vaspitanju 41/18 (whole issue; its text layer lacks most Cyrillic letters), the decree with force of law 35/20 (issue pp. 4-5; found nowhere else), 92/20 (text layer) and 55/23 (MH-249). PDFs printed with 'Microsoft: Print To PDF' carry vector outlines only: render them (`render_outlines.py`) and read them; short amending acts were transcribed that way. The same glyph does not always get the same outline (coordinates snap to a grid), so they cannot be decoded by matching shapes. |
| Constitutional Court of RS | https://www.ustavnisud.org | HTML/PDF | Cyrillic/Latin | — | Reachable | Decisions annulling provisions. Decision pages (`/Odluke.aspx?cat=13&subcat=39&lang=bos&odluka=N&odldet=M`) open after a first visit to the home page (session cookie); the search form (keyword, category 'Visoko obrazovanje' = 243) is an ASP.NET postback that answered automated requests only with the 'Održavanje sajta' page (MH-240, 2026-12-13): search for decisions on an act by citing gazette lists instead (a decision shows up as 'odluka US' in later citations). MH-256: the search answered a scripted POST that carries the hidden form fields of a first GET; decisions also have a PDF at `/database/pdf/U-66_20.pdf`. Zakon o radu: U-66/20 (91/21) and U-53/25 (28/26). |

## Brčko District

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| Assembly of Brčko District, laws register | https://skupstinabd.ba/index.php/ba/zakon.html | PDF per gazette publication (text layer, no ToUnicode maps in the sample) | Latin (`/ba/`, `/hr/`), Cyrillic (`/sr/`) | Not checked (folders sampled hold the original and amendments) | **Yes** | About 200 laws; each `zakon.html?lang=ba&id=/<Law title>` lists PDFs `https://skupstinabd.ba/3-zakon/ba/<Law title>/<NNN><gazette no.> <title>.pdf` — the original and every amendment, named by gazette number (e.g. `001B19-02` = Službeni glasnik BD 19/02). Resolutions and decisions: `ing-registar.html?id=/Odluke`. The Statute is not in this register: it is under Važni dokumenti (`/index.php/ba/vazni-dokumenti.html` → `/images/dokumenti/ba/statut-brcko-distrikta.pdf`), the Assembly's consolidated text of 14 January 2010 (17/08 + 39/09), whose fonts map ž, č, đ to ţ, ĉ, Ď (fixed with `--translate`, MH-55); the same page has the Arbitral Award and its Annex. Some folders also hold the Assembly's "Neslužbena prečišćena verzija" (unofficial consolidated version, e.g. Zakon o upravnom postupku up to 23/19, MH-53): it marks amended text with „…“ and footnotes per amending act, and its wording can follow a different language edition than the Bosnian amending law. The server answers 406 to a bare "Mozilla/5.0" user agent; the fetcher's user agent works. PDFs of the early laws (2000–2001, e.g. Zakon o upravnim sporovima 4/00, 1/01) were printed with **Win2PDF**: standard fonts in WinAnsi encoding, with č, ć, đ, š, ž, their capitals and typographic quotation marks drawn as outlines between the glyphs (the text layer reads "Br ko", "lan 1"); `scripts/corpus/win2pdf.py` reads them (MH-254); so was the Zakon o sprečavanju pranja novca 14/03 (2003; bold letters added, MH-320). The Cyrillic lettering of the Assembly's stamp is not read. Labour (MH-67): the folder 'Zakon o radu Brc--ko Distrikta BiH' holds the law 34/19, its amendments 2/21, 6/21, 15/22 and the official consolidated text established by the Assembly's Legislative Commission and published as Službeni glasnik Brčko distrikta BiH 12/25 (`03B12-25 … - prec--is--c-eni tekst.pdf`, text layer with proper Unicode); ingested by `scripts/corpus/labour.py`. |
| Government of Brčko District | https://www.bdcentral.net | — | — | — | **No**: connection times out from the runner | Službeni glasnik Brčko distrikta is also published here; not needed while the Assembly register works. |

## Cantons (FBiH)

All ten publish their gazette as PDF per issue; none was found with HTML act texts or
consolidated texts. Every gazette below needs PDF extraction; scanned issues need OCR.

| Canton (`canton-<name>`) | Gazette | Where (official) | Format | Runner access | Notes |
|---|---|---|---|---|---|
| Unsko-sanski (`canton-unsko-sanski`) | Službeni glasnik USK | https://www.sluzbeniglasnikusk.com (gazette archive kept by the Government's Ured za zajedničke poslove; vladausk.ba and skupstinausk.ba still show only 'Web stranica je u izradi', 2026-12-16) | PDF per issue, text layer (Times New Roman, ToUnicode), 1995–2026 | **Yes** (issues; the lists need a login since December 2026, MH-150) | Year pages `/kategorija/N` (2023: 34, 2024: 35, 2025: 37, 2026: 38) listed the issues until December 2026 (now behind a subscriber's login: issue ids 1–780 mapped by requesting `do.php` in MH-150, 'Unsko-sanski kanton: health care laws' below); `do.php?form=download&id=N` redirects to `files/<hash>_NN.pdf`. The text layer pads indents with full stops drawn in **white** ('.....samouprave', '(1).Na'): read with `pdf_text.page_lines(skip_white=True)`. The gazette divides no word at a line end, so a hyphen at a line end belongs to a compound and is kept. Laws of a sector are also posted by the competent ministry: the Ministry of Education's register `monksusk.ba/propisi` (`propisi.php?sviPropisi&stranica=N`; files `preuzmi.php?putanja=propisi/…`, some scans) and the Pedagoški zavod (`pzusk.ba`, 'Zakoni i pravilnici'). Internal affairs laws ingested by `scripts/corpus/usk_internal_affairs.py` (MH-152, section below). Education laws ingested by `scripts/corpus/usk_education.py` (MH-148, MH-422, MH-428), and the Government's primary-education standards 20/24 (MH-444). Pages with tables: the content stream may draw a table after the text that follows it (2/23 pages 9, 13, 21: `usk_education.column_order` for the pages listed under `reorder`), a table's bare counts near a page's top or bottom are not page numbers (the issue prints its page numbers in the running header: `keep_numbers`), and numbered list items before an article heading are not section titles (`numbered_items`). The secondary standards' amending act 28/24 is read by bands across the page (`banded_order`, `bands`: a table's caption drawn after the table, a right column drawn before the left one), and 2/23 gives 'Đ' as 'Ð' (U+00D0) in its chapter titles (MH-452). The Government's preschool standards (27/18, one column across the page, chapters instead of articles) by `scripts/corpus/usk_preschool_standards.py` (MH-435). Issues before 2023 (e.g. 15/21, 25/17, 4/21) draw č, Č, ž, đ in some fonts as 'ĉ', 'Ĉ', 'ţ', 'Ď'/'Ċ', and 4/21 also Ž as 'Ţ' (corrected by the recipe); 4/21 prints its masthead line with a hyphen ('Godina XXV - Broj 4'); 2015 lists only issues 1–15. |
| Posavski (`canton-posavski`) | Narodne novine Županije Posavske | https://www.zupanijaposavska.ba (the Government's site; link 'Narodne Novine' to a Proton Drive share, `https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx`) | The whole gazette archive, one file per issue: Word 97 files (.doc) for 1996–2009, PDFs with a text layer from 2010 (1/96 to 14/26 on 2026-12-17), in folders '1996-1999/<year>', '2000-2009/<year>', '2010-2019/<year>', then one per year; 'Kronološki registar' files for most years | **Yes** (MH-159), with `scripts/corpus/proton_drive.py` | The share page is a JavaScript app, but its API answers plain HTTPS: `proton_drive.py` logs in with SRP from the password after '#', decrypts the share's keys, names and files (OpenPGP: Curve25519, AES; RFC 9580 v6 key packets and SEIPD v2 / AES-GCM for file contents) and lists or downloads files (`--list --depth N`, `--get 'PATH'`). It needs the system packages python3-cryptography and python3-bcrypt (present on the runner, not vendored). Signatures are not verified. File names repeat across years ('Narodne novine ŽP broj 5_.pdf' in 2016 and 2017): download one year per output folder. 1/13 and 13/19 draw ž, Ž, č, Č, đ in some fonts as 'ţ', 'Ţ', 'ĉ', 'Ĉ', 'Ď'/'Ċ'. The .doc files carry list labels as Word numbering, not text (`doc_text.py --lists`); the 2008 files name their OLE root 'Y:\Dokument' and embed Word objects with streams of the same names (read since MH-159). 'Službene objave ŽP' (the municipalities' gazette) is in the same folders. A second Google Drive link on the site holds documents of Government sessions (not read). |
| Tuzlanski (`canton-tuzlanski`) | Službene novine TK | https://skupstinatk.gov.ba/sluzbene-novine-tk (also linked from vladatk.gov.ba/sluzbene-novine-tk) | PDF per issue, text layer with ToUnicode (sample 1/2026) | **Yes** | Direct URLs `/Dokumenti/sl_novine/YYYY/Sluzbene_novine_TK_BR_N-YYYY.pdf`. Laws also on vladatk.gov.ba/zakoni-tk. |
| Zeničko-dobojski (`canton-zenicko-dobojski`) | Službene novine ZDK | https://zdk.ba/preuzimanja/sluzbene-novine | PDF per issue | **Yes** (listing; files via `/component/advlisting/?view=download&format=raw&fileId=N`) | Selected laws: `/preuzimanja/propisi/category/2-zakoni-i-drugi-propisi`. |
| Bosansko-podrinjski Goražde (`canton-bosansko-podrinjski`) | Službene novine BPK Goražde | https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/ | PDF per issue (mixed text and images, sample 5/16) | **Yes** | Assembly laws: `https://bpkg.gov.ba/skupstina/3145/zakoni/`. |
| Srednjobosanski (`canton-srednjobosanski`) | Službene novine SBK/KSB | https://www.sbk-ksb.gov.ba/index.php/dokumenti | PDF per issue (text without ToUnicode plus many images, sample 10/2026) | **Yes** | Extraction quality uncertain; check Croatian/Bosnian characters. |
| Hercegovačko-neretvanski (`canton-hercegovacko-neretvanski`) | Službene novine HNK (earlier Narodne novine HNŽ) | https://vlada.hnzk.ba/hr/zakoni-i-strategije, `/hr/ustav` | JavaScript (Next.js) site | **Unclear**: content rendered client-side; skupstina.hnzk.ba returned HTTP 526; skupstina-hnk.ba reachable but no gazette found | No free official gazette archive found. |
| Zapadnohercegovački (`canton-zapadnohercegovacki`) | Narodne novine ŽZH | https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx (vladazzh.com redirects to vladazzh.gov.ba) | ASP.NET application | **Unclear**: page loads, no document links without JavaScript | Explore the app's requests before ingesting. |
| Kanton Sarajevo (`canton-sarajevo`) | Službene novine Kantona Sarajevo | https://skupstina.ks.gov.ba/propisi; the ministries' and cantonal bodies' `https://<body>.ks.gov.ba/propisi` (or `/preuzimanja/propisi`) lists | PDF per law and amendment, named by gazette number | **Yes** | The Assembly's register lists only the Assembly's own acts (Constitution, rules of procedure, seal, coat of arms, MPs' pay: 3 pages, 2026-12-14). Laws of a sector are posted by the competent ministry or body, as gazette pages: Zakon o prostornom uređenju KS 24/17 by the Ministry for communal economy, infrastructure, spatial planning, construction and environmental protection (`mkipgo.ks.gov.ba/preuzimanja/propisi`), 24/17 (whole issue) and 1/18 by the inspection authority (`kuip.ks.gov.ba/propisi`); other lists: mpu (justice and administration: many KS laws with all amendments), zik (Construction Institute), mup, mf, mon, mrsri, mbp, zis (2026-12-14; mz, ms, zpr, vlada answer 404 on `/propisi`). Gazette pages of 2017 use an old YU font in the text layer (single letters only: `~` č, `{` š, `|` đ …; 'w', 'q', 'x' are letters) and tightly justified columns (word gaps from 0.15 em, `pdf_text.page_lines(raw, space_gap)`); some PDFs (1/18 on kuip) are drawn as **vector outlines** with no text layer and no image: `render_outlines.py` renders them to read and transcribe (MH-226). `propisi.ks.gov.ba` is an empty Drupal install; its old file URLs that search engines list return 404 (some are in the Wayback Machine). Act lists of every issue are free on sluzbenilist.ba (level 5, `gazette_toc.py --gazette ks`); the texts need a subscription. |
| Kanton 10 / Hercegbosanska (`canton-10`) | Narodne novine HBŽ | https://www.vladahbz.com/narodne-novine/ | PDF per issue, **scanned** (no text layer, sample 1/2025) | **Yes** (download); text needs OCR | Direct URLs under `/sadrzaj/slike/objave/YYYY/MM/`. |

## Administrative procedure bylaws (MH-58)

The bylaws the four administrative procedure laws in `corpus/` call for, found by reading every "propisuje", "propisat će /
propisaće", "donijet će" and "bliže se reguliše" clause; searched on 2026-12-14 in the act lists of Službeni glasnik BiH 2002–2026 (act texts free from 2009)
and Službene novine FBiH 2008–2026 (`gazette_toc.py`, issues listing no act unchecked as it reports), on the issuing bodies' sites
and with web searches. Recipe for what is ingested: `scripts/corpus/admin_bylaws.py`.

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| state ZUP čl. 285 st. 3 (and čl. 286) | Uputstvo o načinu iskazivanja podataka u godišnjim izvještajima u organima uprave BiH o rješavanju upravnih stvari u upravnom postupku (Minister of Justice) | Službeni glasnik BiH 96/13 (replaced 34/05), amended 71/18 | **Ingested** from the free act pages of sluzbenilist.ba; its forms 1–5 are not on the act pages (čl. 2 st. 7: on the Ministry's site, mpr.gov.ba, unreachable) |
| state ZUP čl. 286 | Uputstvo o obrascima u upravnom postupku (Ministry of Justice, "within 60 days" of the 2002 law) | None in the act lists 2002–2026 (searched 'OBRAZAC', 'OBRASC', 'UPRAVN… POSTUP'; 2007 issues 17 and 25 unchecked); the only Ministry of Justice acts on administrative procedure are the reporting instructions 34/05 and 96/13 (both cite čl. 286 with čl. 285) | Not adopted as a separate act, as far as the act lists show |
| state ZUP čl. 88 st. 8 | Decision of the Council of Ministers on the form and manner of electronic delivery | None in the act lists 2009–2026 (searched 'ELEKTRONSK', 'DOSTAV') | Not adopted, as far as the act lists show |
| FBiH ZUP čl. 17a st. 4 (61/22) | Pravilnik o jedinstvenom upravnom mjestu (Federal Ministry of Justice) | Službene novine FBiH 23/24 (27. 3. 2024) | **Not freely available**: act texts and issue PDFs of Službene novine FBiH need a subscription; not on fmp.gov.ba (WordPress media and search, 2026-12-14), the old fmp.gov.ba in the Wayback Machine, or fbihvlada.gov.ba (Government acts only) |
| FBiH ZUP čl. 295 st. 1 | Reporting instruction for federal bodies (federal minister of justice); for cantonal and municipal bodies, the head of each cantonal general-administration body | 6/10: 'Uputstvo o načinu iskazivanja podataka u godišnjim izvještajima o rješavanju upravnih stvari u upravnom postupku kantonalnih općinskih organa uprave', listed under 'Potpredsjednik Federacije BiH'; no federal one found 2008–2026 | **Not freely available** (subscription); the cantonal instructions belong to the cantonal sweeps |
| FBiH ZUP čl. 295 st. 2–3 | Forms (obrasci) for federal bodies (federal minister) and cantonal bodies (cantonal heads), "po potrebi" | None from the Federal Ministry of Justice in the act lists 2008–2026 | Not found; may predate 2008 |
| RS ZOUP čl. 37a (66/18) | Single administrative point (Vlada Republike Srpske) | Not found | **Not available**: Službeni glasnik RS needs a subscription (no free act lists), vladars.rs is unreachable and its archived Ministry of Administration and Local Self-Government files (Wayback CDX, `/Ministarstva/muls/`) hold none; web searches find only Serbia's 2023 decree of a similar name |
| RS ZOUP čl. 276v (66/18) | Manner of reporting administrative cases (ministry for administration) | Not found | **Not available**, as above |
| Brčko ZUP čl. 210a st. 5 | Poslovnik o radu Apelacione komisije (Mayor, on the Commission president's proposal) | Not found | **Not available**: the Assembly register (skupstinabd.ba) holds laws and Assembly decisions only, the Government's site (bdcentral.net, which publishes Službeni glasnik Brčko distrikta) is unreachable, and its archived pages (Wayback, 2011–2012 'Apelaciona komisija' page) link no Poslovnik |
| Brčko ZUP čl. 278 st. 1–2 | Reporting decision (Mayor) and forms (head of the Department for professional and administrative affairs) | Not found | **Not available**, as above |

Office operations (kancelarijsko / uredsko poslovanje), named in the issue: at state level the Odluka o uredskom poslovanju u institucijama BiH
(Council of Ministers, Službeni glasnik BiH 74/14) rests on the Zakon o Vijeću ministara čl. 17 and the Zakon o upravi čl. 107, and the
Uputstvo o načinu vršenja uredskog poslovanja (Minister of Justice, 30/15, amended 7/16 and 52/16) on that Odluka: they do not implement the
administrative procedure law and are left out (a public administration sweep can take them; both are free on sluzbenilist.ba). FBiH has a
Pravilnik o kancelarijskom poslovanju u FBiH (Federal Ministry of Justice, Službene novine FBiH 73/19, listed again in 96/19, amended 91/23);
its legal basis could not be read (subscription). No state, FBiH, RS or Brčko bylaw on electronic delivery under these laws was found.

## Labour bylaws (MH-68, MH-257)

The bylaws the four labour laws in `corpus/` call for, found by reading every "propisuje ministar", "pravilnikom će propisati",
"donijeti propis" and "podzakonski akt" clause (employer `pravilnik o radu` left out). Searched on 2026-12-14 in the act lists of
Službeni glasnik BiH 2004–2026 and Službene novine FBiH 2016–2026 (`gazette_toc.py`), on fmrsp.gov.ba (Federal Ministry of Labour,
"Zakon o radu / Podzakonski akti"), on the RS Ministry of Labour's archived page of labour regulations (vladars.rs, Wayback
Machine snapshot of 25 April 2024), on fbihvlada.gov.ba and skupstinabd.ba. MH-257 re-read Službeni glasnik BiH 2010–2026 for the
maternity and trainees titles and Službene novine FBiH 2016–2026 for the remaining FBiH titles. Where a row says the act lists
show no such act, that is the lists that could be read. Issues with no act list and a PDF that was not conclusive are not covered:
Službeni glasnik BiH 2013/016, 2014/091, 2015/015, 2015/047, 2015/049, 2015/064, 2015/066, 2016/027, 2016/050, 2016/073, 2017/031,
2017/061, 2017/063, 2017/065, 2018/073, 2019/018, 2019/031, 2019/047, 2019/049, 2019/051, 2019/057, 2019/058, 2019/067, 2019/071,
2020/003, 2020/005, 2020/009, 2020/011, 2020/019, 2020/037, 2020/042, 2020/050, 2021/037, 2021/055, 2021/072, 2022/002, 2022/007,
2022/009, 2022/020, 2022/032, 2022/034, 2022/036, 2022/048, 2022/052, 2022/058, 2022/061, 2022/063, 2022/088, 2023/033, 2023/067,
2023/069, 2023/073, 2023/089, 2024/001, 2024/030, 2024/045, 2024/076, 2025/019, 2025/027, 2025/055, 2025/061, 2025/080, 2026/001,
2026/005; Službene novine FBiH 2018/090, 2019/059, 2019/061, 2022/004, 2022/005. Recipe for what is ingested:
`scripts/corpus/labour_bylaws.py`.

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| state Zakon o radu u institucijama BiH čl. 9 st. 2 | Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama BiH (Council of Ministers) | Službeni glasnik BiH 19/12 | **Ingested** from the free act page of sluzbenilist.ba |
| state Zakon o radu u institucijama BiH čl. 54 st. 1 | Odluka o uslovima i načinu prijema pripravnika VII stepena stručne spreme u radni odnos u institucije BiH (Council of Ministers) | Službeni glasnik BiH 52/05, 102/09, 9/15 | **Not freely available as a full text** (MH-257). 9/15 is free HTML (sluzbenilist.ba `akt/aP2mJe2XriE=`) and only amends 52/05 and 102/09. The 102/09 issue page lists the title and has no act link. 52/05 predates the free act pages. No other amendment of this title in the act lists that could be read, 2010–2026 (9/15 only). The amendment was not ingested on its own |
| state Zakon o radu u institucijama BiH čl. 104 st. 2 | Odluka o načinu i postupku ostvarivanja prava na naknadu za porodiljsko odsustvo u institucijama BiH (Council of Ministers) | Službeni glasnik BiH 95/10, 10/13, 44/15, 61/18 (an earlier decision of the same title is 58/09) | **Ingested** from the free act pages (not an official consolidation): 95/10 with 10/13, 44/15 and 61/18 applied by `labour_bylaws.py` (8 edits). 95/10 is the decision that cites čl. 104 st. 2; the later amendments name it. 58/09 (17 June 2009) cites the salary law and čl. 50 st. 1 and not čl. 104; its issue page has no act link. The text was read from the Ministry of Finance and Treasury's copy (mft.gov.ba attachment, Wayback snapshot of 24 July 2022, old YU font) and is not the text taken. 95/10 does not say it repeals 58/09. No later amendment in the act lists that could be read, 2010–2026 (61/18 is the last) |
| FBiH Zakon o radu čl. 20a st. 3 | Uredba o postupku prijema u radni odnos u javnom sektoru u FBiH (Government of FBiH) | Službene novine FBiH 13/19, 9/21, 53/21 | **Ingested** from the Federal Administration for Inspection Affairs' consolidation (fuzip.gov.ba PDF, text layer). Gazette pages need a subscription; the Ministry of Labour's copies (fmrsp.gov.ba) are scanned PDFs with no text layer (OCR out of scope) |
| FBiH Zakon o radu čl. 42 st. 5 | Pravilnik on which activities count as industry for night work of minors (Federal Minister of Labour) | Not on the Ministry's list of labour bylaws, and no act of that title in the act lists of Službene novine FBiH that could be read, 2016–2026 (MH-257; no title about night work) | **Not found**. It may never have been adopted |
| FBiH Zakon o radu čl. 43 st. 5 | Pravilnik o sadržaju i načinu vođenja evidencije o radnicima i drugim licima angažovanim na radu (Federal Minister of Labour) | Službene novine FBiH 92/16 (18. 11. 2016); Ministry file `f032b7de-3ff0-47db-8a60-8059265a0727` | **Not ingestible**: re-downloaded 2026-12-14 from `api.fmrsp.gov.ba/files/…`; the PDF has no text layer (OCR out of scope). Gazette pages need a subscription. No amending act of this title in the act lists that could be read, 2016–2026 |
| FBiH Zakon o radu čl. 78 st. 3 | Uredba o metodologiji izračuna i usklađivanja najniže plaće (Government of FBiH, on a proposal of the Federal Ministry of Finance) | Službene novine FBiH 106/21 (31. 12. 2021), in the act list of that issue. The Government's 2021 register of uredbe lists the title in both languages and attaches no document and no gazette number; the 106/21 line on that page is a different uredba (prekogranični uticaj na okoliš). The Government's yearly amount decisions cite this uredba as 106/21 | **Not freely available**. No text with a text layer on fbihvlada.gov.ba or fmrsp.gov.ba; gazette pages need a subscription. Commercial copies were not used. No amending uredba of this title in the act lists that could be read, 2016–2026. The yearly amount decisions (3/22, 2/23, 101/23, 104/24, 100/25) are left out (recurring administrative acts) |
| FBiH Zakon o radu čl. 145 st. 2 | Pravilnik o postupku dostavljanja i vođenju evidencije kolektivnih ugovora (Federal Minister of Labour) | Službene novine FBiH 76/16 (28. 9. 2016); Ministry file `1496f596-b1d4-49a6-9121-ec9676692399` | **Not ingestible**: re-downloaded 2026-12-14; scanned PDF, no text layer. Gazette pages need a subscription. No amending act of this title in the act lists that could be read, 2016–2026 |
| RS Zakon o radu čl. 35 st. 8 | Правилник о обрасцима уговора о раду (Minister of Labour) | Službeni glasnik Republike Srpske 9/22 (repeals 77/18). The Ministry's list links `Pravilnik-Ugovor-o-radu-2022.pdf`; a letterhead PDF is also indexed at the Ministry's `Documents/` path (Cyrillic filename) | **Not ingested** (MH-257). vladars.net and vladars.rs do not answer from the runner, and the Wayback Machine has no capture of either PDF (CDX, 2026-12-14). The act is four articles plus three contract forms; the forms would not be ingested. A commercial consolidation was not used |
| RS Zakon o radu čl. 47 st. 2 | Правилник о регистрацији уговора о раду ван просторија послодавца и уговора о раду кућног помоћног особља | Službeni glasnik Republike Srpske 18/16 | **Ingested** from the Ministry's gazette page (Wayback Machine) |
| RS Zakon o radu čl. 67 st. 8 | Правилник о вођењу евиденција о присуству радника на раду | Službeni glasnik Republike Srpske 40/16 | **Ingested** (Wayback); attendance form not on the posted pages |
| RS Zakon o radu čl. 103 st. 2 | Правилник о пословима на које не може бити распоређен млађи радник | Službeni glasnik Republike Srpske 86/16 | **Ingested** (Wayback); annex of hazards not on the posted page |
| RS Zakon o radu čl. 119 st. 6 | Pravilnik on the medical certificate of temporary inability to work (Minister of Health) | Health ministry, not the labour ministry's list | Left to a health-insurance sweep |
| RS Zakon o radu čl. 126 st. 5 | Правилник о садржају писменог обрачуна плате | Službeni glasnik Republike Srpske 18/22, amended 65/22 | **Ingested** (Wayback); 65/22 applied (1 edit); form not ingested |
| RS Zakon o radu čl. 212 st. 2 | Правилник о упису синдикалних организација и удружења послодаваца у Регистар | Službeni glasnik Republike Srpske 31/16 | **Ingested** (Wayback); forms not ingested |
| RS Zakon o radu čl. 255 st. 2 | Правилник о регистрацији колективних уговора | Službeni glasnik Republike Srpske 40/16 | **Ingested** (Wayback); forms not ingested |
| RS Zakon o radu čl. 260 st. 1 | Правилник о радној књижици | Službeni glasnik Republike Srpske 31/16 | **Ingested** (Wayback); forms not ingested |
| Brčko Zakon o radu čl. 81 st. 4 (and čl. 83 st. 6) | Podzakonski akt on half-time work with a child who needs extra care (Government of Brčko District, on a proposal of the Department of Health) | Not found | **Not available** (MH-257): the Assembly register (skupstinabd.ba) holds laws and Assembly session decisions, not this government bylaw; bdcentral.net, which publishes Službeni glasnik Brčko distrikta, does not answer from the runner. No official text found |
| Brčko Zakon o radu čl. 165 st. 3 | Propis o radnoj knjižici (head of the Department for the public register) | A non-official index cites Službeni glasnik Brčko distrikta 7/11 (13 May 2011) and 38/13 for a Pravilnik o radnoj knjižici adopted by the Mayor under an earlier labour law. euprava.bdcentral.net names that pravilnik as the basis for issuing work booklets and does not publish it | **Not available**: the index was not used as a text. The gazette site does not answer, and the Assembly's decision register does not hold this departmental pravilnik |

The RS Ministry's list also posts occupational-safety rulebooks and shortened-hours orders; those rest on the Zakon o zaštiti na radu, not on the Zakon o radu, and are left to a workplace-safety sweep. Cantonal hiring decrees under FBiH čl. 20a st. 4 belong to the cantonal sweeps.

## Tax laws (MH-73)

Roadmap phase 4, tax sweep, stage 1. Recipes: `scripts/corpus/tax.py` (state, Brčko, FBiH) and `scripts/corpus/rs_tax.py` (RS, MH-289). Searched on 2026-12-14. FBiH (MH-288): the act lists of Službene novine FBiH 2002–2026 (`gazette_toc.py --match "POREZU NA DOHODAK" --match "POREZU NA DOBIT" --match "POREZNOJ UPRAVI"`) list 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22 (Tax Administration), 10/08, 9/10, 44/11, 7/13, 65/13 (income tax), 97/07, 14/08, 39/09 (the earlier profit tax law, repealed) and 15/16, 15/20 (profit tax), and nothing later; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004–005 list no act (unchecked).

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o porezu na dodatu vrijednost (9/05 … 20/25) | parlament.ba unofficial consolidated text, april 2025 (`lawId=1228`; earlier versions 1213, 1162) | **Ingested**; compared with 46/23, 80/23, 20/25 and corrected in čl. 5, 57, 67 (`meta.json` notes) |
| state | Zakon o akcizama u Bosni i Hercegovini (49/09 … 50/22) | parlament.ba, august 2022 (`lawId=1186`; earlier 1163) | **Ingested** |
| state | Zakon o postupku prinudne naplate indirektnih poreza (89/05, 62/11) | parlament.ba, oktobar 2016 (`lawId=1120`) | **Ingested** |
| state | Zakon o postupku indirektnog oporezivanja (89/05, 100/13) | Indirect Taxation Authority (UIO) | **Ingested**, 100/13 applied |
| state | Zakon o sistemu indirektnog oporezivanja u Bosni i Hercegovini (44/03, 52/04, 34/07, 4/08, 49/09, 32/13, 91/17) | UIO folder `1_UIO/1_Zakon_o_sistemu_indirektnog_oporezivanja_u_BiH`, Bosnian edition; 32/13 and 91/17 also on their sluzbenilist.ba act pages. No parlament.ba consolidation | **Ingested** (MH-290): 44/03 with the six amending acts applied by `amend.py` (12 edits). 91/17 taken from the act page (the UIO PDF text layer is corrupt). Act lists 2009–2026: no later amending law (issues with no act list not opened). The Upravni odbor poslovnik (14/09, 65/10, 24/12, 52/16) is a bylaw, left to MH-74 |
| FBiH | Zakon o porezu na dohodak (10/08, 9/10, 44/11, 7/13, 65/13) | Tax Administration of FBiH (pufbih.ba) unofficial consolidated text, from its API (below); Bosnian texts of all five acts on the Government's old register (fbihvlada.gov.ba/bosanski/zakoni/YYYY/) | **Ingested** (MH-288); compared with all five acts and corrected (MH-291); čl. 51b deleted by 44/11 čl. 3 |
| FBiH | Zakon o porezu na dobit (15/16, 15/20) | pufbih.ba consolidated text (PDF on its media store ik.imagekit.io) | **Ingested** (MH-288); compared with the Bosnian texts of 15/16 and 15/20 on the Government's registers (old register 2016, `2h.html` is the Bosnian page; 2020 register, `/bosanski/zakoni/2020/Zakoni/2.htm`) and corrected in 13 places (MH-293); the Parliament's adopted text of 15/20 (`Usvojeni materijali_2020`) and Croatian adopted text of 15/16 (`usvojeni_p_14_18`) used to settle slips of the register page |
| FBiH | Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (33/02 … 44/22) | Government's old register (33/02, 28/04, 57/09, 40/10, 27/12, 7/13, Bosnian); Tax Administration's copies of 71/14, 91/15, 44/22 | **Ingested** (MH-288 from the pufbih.ba consolidation; rebuilt in MH-291 from 33/02 with the eight amending acts applied, as the consolidation rewords 33/02 and 40/10) |
| RS | Zakon o poreskom postupku Republike Srpske (78/20, 37/22) | National Assembly adopted texts (DOCX), checked against the gazette pages the Ministry for European Integration posted (vladars.net `mper/PAO/Documents`, Wayback Machine) | **Ingested** (MH-289, `scripts/corpus/rs_tax.py`); no later amending law found |
| RS | Zakon o porezu na dobit (94/15, 1/17, 58/19, 48/24, 114/25) | National Assembly adopted texts; gazette pages of 94/15, 1/17, 58/19 posted by the Ministry of Finance (vladars.net `mf/Documents`, `mf/PAO/PublishingImages`, Wayback) | **Ingested** (MH-289); 48/24 and 114/25 checked against the adopted texts only (gazette copies are scans) |
| RS | Zakon o porezu na dohodak (60/15, ispravka 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25) | National Assembly adopted texts (ten acts listed; 114/25 twice, the same .doc); Ministry of Finance gazette pages with a text layer for 60/15 (up to čl. 73), 5/16, 66/18, 105/19, 123/20, 49/21 (Wayback, `mf/Documents` and `mf/PAO/PublishingImages`); the only snapshot of the 119/21 PDF is cut off at 1 MB with no text, and the Tax Administration's copies of the later acts are scans | **Ingested** (MH-292, `scripts/corpus/rs_tax.py`); 60/15 corrected to its gazette page in 77 places; 119/21 … 114/25 checked against the adopted texts only |
| Brčko | Zakon o Poreznoj upravi (11/20) | Assembly register | **Ingested** |
| Brčko | Zakon o porezu na dobit (17/22 prečišćeni tekst, 38/22) | Assembly register | **Ingested**, 38/22 applied |
| Brčko | Zakon o porezu na dohodak (60/10 … 5/25) | Assembly register: unofficial consolidated version to 24/20, amending acts 21/22, 45/22, 5/25 | **Ingested**, three acts applied |

The **Indirect Taxation Authority of BiH** (UIO, https://www.uino.gov.ba/portal/bs/propisi/porezi/ and the other pages under
`/portal/bs/propisi/`) posts its laws and bylaws as PDFs under `/portal/wp-content/uploads/PROPISI/`, one folder per law
(`1_UIO/…` for the laws on the system and procedure of indirect taxation, `2_Porezi/1_PDV`, `2_Porezi/2_Akciza`,
`5_Prinudna_naplata`, …) and edition (`B` Bosnian, `H` Croatian, `S` Serbian). Some are Službeni glasnik BiH pages (the
VAT amending acts 46/23, 80/23, 20/25, with all three language editions), some typeset copies (89/05), some in the old
YU font (49/09, `~` č, `` ` `` ž, `{` š, `}` ć, `|` đ) and some scans with no text layer (49/14, 60/14). The pages under
`/portal/bs/propisi/` do not list the laws in `1_UIO`; the WordPress media search (`/portal/wp-json/wp/v2/media?search=…`)
finds them. Other tax laws other acts cite and not ingested: Zakon o uplatama na jedinstveni račun i raspodjeli prihoda
(55/04 … 91/17, on the UIO page 'Uplata indirektnih poreza'), Zakon o carinskoj politici.

The **RS tax laws** (MH-289) have no consolidated text on an official site. The National Assembly's list of adopted laws (`https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=porezu na dobit`, `…combine=poreskom postupku`, `…combine=porez`) gives each law and amending act with its gazette number and a ZIP holding the adopted DOCX (Latin; the 1/17 profit tax file holds the Cyrillic and the Latin text). The **Tax Administration of RS** (poreskaupravars.org) answers 403 on `/dokumenti/zakoni/`; its WordPress media API (`/wp-json/wp/v2/media?search=zakon&per_page=100`, also `search=dobit`, `dohodak`, `postupk`) lists gazette copies of 78/20, 37/22, the income tax correction 5/16 and several amending acts, but all are scans without a text layer (JBIG2), which the runner cannot read (no OCR, no rasterizer); its file 'broj 1-26 Zakon o izmjenama i dopunama' holds pages of 1/26 with the amending laws on business registration and on inspections, not a tax procedure amendment. Text-layer gazette pages were found in the Wayback Machine: the **Ministry for European Integration** (`vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/`: 78/20, 37/22 and the earlier tax procedure law 102/11 … 44/16) and the **Ministry of Finance** (`…/mf/Documents/`: profit tax 94/15, 1/17, income tax 60/15 (its PDF stops after čl. 73), 66/18; `…/mf/PAO/PublishingImages/Pages/default/`: profit tax 58/19, income tax 5/16, 105/19, 123/20, 49/21, 119/21 (only snapshot truncated at 1 MB, no text layer)); list them with the CDX API (`/cdx/search/cdx?url=vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/&matchType=prefix`; file names are percent-encoded Cyrillic) and fetch with `/web/<timestamp>id_/<url>`. The CDX API is slow for whole-domain queries (504) and was briefly offline on 2026-12-14; query one ministry folder at a time. In February 2026 the Ministry of Finance put a pre-draft of a new Zakon o poreskom postupku to public consultation.

The **Tax Administration of FBiH** (Porezna uprava FBiH, https://pufbih.ba; MH-288) runs a JavaScript app whose HTML has no
links; its script calls a JSON API on the same host. `https://pufbih.ba/api/regulations/public/all` lists the regulations
it applies, one entry per law ("Z1 - Zakon o Poreznoj upravi Federacije BiH", "Z2 - Porez na dobit", "Z3 - Porez na
dohodak", "Z4 - Doprinosi", "Z5 - Jedinstveni sistem registracije, kontrole i naplate doprinosa", "Z6 - Fiskalni sistemi",
"Z7 - Igre na sreću", cantonal tax laws, …), each with `zakoni[].main` (its unofficial consolidated text, 'prečišćena
neslužbena verzija'), `zakoni[].prociscena` (despite the name, the original law) and `zakoni[].dopune` (the amending acts),
each with `name`, `sn` (gazette numbers) and `bosnianDocument` (a PDF under `https://www.pufbih.ba/v1/public/upload/zakoni/`
or on its media store `https://ik.imagekit.io/9qcwbg8wl/`). The PDFs have text layers except some older amending acts
(44/11 income tax: a scan); some are the Croatian (7/13 income tax) or Serbian (40/10 Tax Administration) edition. The
consolidations are not reliable word for word: the income tax text misapplies a dozen words of the amending acts and of
10/08, the profit tax text one word of 15/20, and the Tax Administration law's consolidation rewords 33/02, 40/10, 27/12 and
71/14 in over a hundred places (MH-291: the income tax law corrected, the Tax Administration law rebuilt from 33/02; the
Bosnian texts of all the FBiH acts are on the Government's old register, see 'Government of FBiH, laws register'). The
endpoint `/api/regulations/{id}` and others (`/api/obrasci`, `/api/public/vodici-uputstva`) are in the same script.

## Tax bylaws (MH-74)

Roadmap phase 4, tax sweep, stage 1b: the main rulebooks of the tax laws in `corpus/` (section above) that an official site
offers as text. Recipe: `scripts/corpus/tax_bylaws.py` (it reuses `labour_bylaws.py`'s cutting, joining and amendment
steps). Searched on 2026-12-15: the Indirect Taxation Authority's WordPress media API (`search=pravilnik`, `uputstvo`,
`precisceni`), the Tax Administration of FBiH's API (`pravilnici`, `uredbe`, `odluke` of entries Z1–Z3), the Wayback CDX
of the RS Ministry of Finance's folders (`vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/`, PDFs), the Tax Administration
of RS's media API (`search=pravilnik`, `amortizac`, `transfern`, `odbitku`, `stranih`), and the Wayback CDX of
bdcentral.net. Eleven acts ingested; the rest is filed as a follow-up (see the queue line in `docs/progress.md`). MH-300 ingested the last five RS rulebooks of the profit and income tax laws posted by the Ministry of Finance.

| Legal order | Bylaw (law it implements) | Source | Status |
|---|---|---|---|
| state | Pravilnik o provođenju postupka prinudne naplate indirektnih poreza, 35/20 (Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3) | sluzbenilist.ba act page `akt/9BsmhtZT82Y=` | **Ingested**. The UIO PDF (`PROPISI/5_Prinudna_naplata/2_Pravilnik/B/…`) is an OCR'd scan ('Članl.', 'dužnrka') and is not used |
| state | Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza, 68/16 (Zakon o sistemu indirektnog oporezivanja čl. 14; Zakon o postupku indirektnog oporezivanja čl. 88–91) | sluzbenilist.ba act page `akt/05gg8I2EKnc=` | **Ingested** (UIO PDF OCR'd, not used) |
| state | Pravilnik o primjeni Zakona o porezu na dodatu vrijednost, 93/05 and thirteen amending rulebooks: 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26 (Zakon o PDV čl. 70) | 93/05 and 2006–2010: UIO folder `2_Porezi/1_PDV/2_Pravilnici/B/` (Bosnian edition, text layer; 100/07 only in `H/` and `S/`). From 2017: the free PDF of the whole gazette issue, `sluzbenilist.ba/page/PdfDownload?BrojIzdanja=<n>&NivoIzdavanja_FK=1&GodinaIzdanja=<yyyy>` (Bosnian text cut out by `gazette_issue()`; 2010 issues print in the YU font, issues before 2009 are not free) | **Ingested** (MH-294): hand consolidation, 176 `amend.py` edits. The UIO's file names are shifted (its '6006' file repeats 21/06, '0607' is 60/06, '10007' is 6/07); the Normativ, the Uputstvo za popunjavanje PDV prijave, Aneks 1 (leasing) and the forms are not ingested |
| state | Pravilnik o primjeni Zakona o akcizama u BiH, 50/09 and eight amending rulebooks: 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22 (Zakon o akcizama čl. 43) | 50/09: UIO folder `2_Porezi/2_Akciza/2_Pravilnici/B/` (Bosnian edition, text layer). Amending acts: act pages on sluzbenilist.ba (free HTML from 2011; issue pages link them as `/page/akt/…`), 48/12 from the free issue PDF | **Ingested** (MH-296): hand consolidation, 72 `amend.py` edits. The UIO's copy of 74/14 is a scan without text; its 62/21 file is the trilingual gazette page. The 2012 and 2014 issue PDFs have a clean text layer and agree with the act pages |
| state | Pravilnik o akciznim markicama za duhanske prerađevine, alkoholna pića, voćnu prirodnu rakiju, kahvu i vino, 50/09, 74/14, 85/22 (Zakon o akcizama čl. 25 st. 3) | 50/09: UIO folder `2_Porezi/2_Akciza/2_Pravilnici/B/`; 74/14 and 85/22: act pages on sluzbenilist.ba | **Ingested** (MH-296), 11 edits |
| state | Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza, 51/12, 68/16 | act pages on sluzbenilist.ba (51/12, 68/16); the 2016 issue PDF read where the act page has a slip ('iješenje') | **Ingested** (MH-296), 77 edits; the act lists 2012–2026 show no other amending act (54/10 amended the earlier rulebook of 28/07) |
| FBiH | Pravilnik o primjeni Zakona o porezu na dohodak, 48/21 … 62/26 (18 acts) | Tax Administration's copies of 48/21 and of each amending rulebook (pufbih.ba API, field `prociscena` = the original, `dopune` = amending acts; all with a text layer). The Federal Ministry of Finance (fmf.gov.ba, `Content/Read/propisi`, `…/zakoni`) posts no tax rulebook; the Government's register holds only laws | **Ingested**, rebuilt from 48/21 with the 17 amending rulebooks (MH-295); the Tax Administration's consolidation (4 Dec 2026) was wrong in many places |
| FBiH | Pravilnik o primjeni Zakona o porezu na dobit, 88/16 … 39/26 (12 acts) | Tax Administration's consolidation (3 Jun 2026) and its copies of 88/16 and the amending rulebooks (API `prociscena`, `dopune`). Its 88/16 is the **Croatian edition** under both the 'Bosnian' and 'Croatian' links (no Bosnian copy found); 11/17 is a scan without a text layer (read as page images); the API links 96/17 to the file of 11/17, but the Tax Administration still serves its own 96/17 as `71c74-izmjena-dobit-96-17.pdf` (also `7c6c8-…`, `b395f-…`; found through the Wayback CDX of `pufbih.ba/v1/public/upload/zakoni/`) | **Ingested**; compared provision by provision (MH-297), the consolidation corrected in eight places |
| FBiH | Pravilnik o transfernim cijenama, 67/16, 92/24 | Tax Administration's consolidation, checked against its copies of 67/16 and 92/24 | **Ingested**; two chapter sub-titles corrected from the 67/16 copy; compared provision by provision (MH-295), three words corrected to 67/16; formulas not compared |
| FBiH | Pravilnik o poreznoj rezidentnosti, 33/22, 89/22, 21/24 | Tax Administration's copies of 33/22, 89/22 and 21/24 | **Ingested**, rebuilt from 33/22 with 89/22 and 21/24 (MH-295; the consolidation was wrong in čl. 1, 20, 22); the heading 'Član 7.', missing from every copy, inserted |
| FBiH | Pravilnik o poreznim prijavama, 36/24 | Tax Administration's copy of 36/24 | **Ingested**; a page-break duplicate of čl. 22 dropped |
| FBiH | Pravilnik o dodjeljivanju identifikacionih brojeva, registraciji i identifikaciji i evidencijama poreznih obveznika (69/17 … 35/26; the Tax Administration lists the last act as 36/26); Government: Uredba o naknadama koje nemaju karakter plaće (29/25, 48/25) | Tax Administration's API: its consolidation of the ID rulebook (15 May 2026); its copies of the Uredba 29/25 and 48/25. The Government's 2025 register of uredbe (fbihvlada.gov.ba) lists the Uredba's title with no text | **Ingested** (MH-296): the ID rulebook as consolidated (not compared with the amending rulebooks); the Uredba rebuilt from 29/25 with 48/25 |
| FBiH | Pravilnik o procedurama prinudne naplate poreznih obaveza (50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25) | Tax Administration's consolidation (`5c793-…-preciscen-27.pdf`) and its copies of 50/02 and the seven amending rulebooks (API entry Z1, `prociscena`, `dopune`; all with a text layer). Its 50/02 and 54/03 are the **Croatian edition** | **Ingested** (MH-298): the consolidation, not a rebuild (Croatian base); čl. 3–4 moved back after čl. 2, the last sentence of čl. 89 moved to čl. 90 (as 50/02 prints it), broken paragraphs joined, 7 edits checked against the original and amending acts |
| FBiH | Pravilnik o mišljenjima Porezne uprave (32/24, 67/24); Pravilnik o postupku povrata preplaćenih javnih prihoda i obračunu zatezne kamate u postupcima povrata (68/26); Pravilnik o izdavanju uvjerenja o činjenicama iz službenih evidencija Porezne uprave FBiH (68/26, 79/26); Government: Uredba o naknadama troškova za službena putovanja (44/16, 50/16, 31/23, 100/25) | Tax Administration's API (entry Z1 `pravilnici`; Z3 `uredbe`): copies of each original and amending act, text layers. The Uredba's 'Bosnian' and 'Croatian' links open one file, worded partly in Croatian | **Ingested** (MH-298): 32/24 (67/24 only replaces a form); 68/26; 68/26 + 79/26 and 44/16 + three amending decrees by `amend.py` (the Uredba's consolidation changes words no amending act changed) |
| RS | Правилник о амортизацији сталних средстава у пореске сврхе, 96/17 (Zakon o porezu na dobit čl. 12a st. 8) | Ministry of Finance gazette page, Wayback (`mf/PAO/PublishingImages/Pages/default/`) | **Ingested** |
| RS | Правилник о трансферним цијенама и методама за њихово утврђивање, 47/16 (Zakon o porezu na dobit čl. 35) | same | **Ingested**; a form drawn inside čl. 11 dropped |
| RS | Правилник о условима и начину опорезивања порезом по одбитку, 115/17 (Zakon o porezu na dobit čl. 52 st. 4) | Ministry of Finance gazette page, Wayback (`mf/Documents/`) | **Ingested** |
| RS | Правилник о условима, начину и поступку остваривања права на опорезивање дохотка из страних извора, 98/15 (Zakon o porezu na dohodak čl. 46 st. 7) | Ministry of Finance gazette page, Wayback | **Ingested** |
| RS | Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске основице пореза на доходак (68/18, 6/20, 17/22; the Ministry's file of 68/18 is named 'о остваравању права на ослобађање од пореске основице'); Правилник о форми и садржају образаца и пореских пријава пореза на добит (11/17, 77/19); Правилник о садржају и начину вођења књига и евиденција … самосталне дјелатности (98/15) | Ministry of Finance gazette pages, Wayback (`mf/PAO/PublishingImages/Pages/default/`; CDX read 2026-12-15, after the CDX was 'temporarily offline' twice) | **Ingested** (MH-298); 6/20 and 17/22 applied by `amend.py`; 77/19 replaces a form only |
| RS | Правилник о примјени норматива расхода за утврђивање кала, растура, квара и лома (45/16; Zakon o porezu na dobit čl. 11 st. 6); Правилник о начину утврђивања тржишне вриједности трансакција између повезаних лица (98/15; Zakon o porezu na dohodak čl. 57 st. 3); Правилник о врсти и висини трошкова неопходних за остваривање прихода по основу ауторских права … (98/15, 17/22; čl. 30 st. 3; the Ministry's files are named 'остваривање прихода по основу ауторских права' and 'о трошковима за приходе по основу ауторских права и индустријске својине, измјене'); Правилник о облику и садржају пореских пријава и пореске картице (26/16, 77/18, 43/20; čl. 63; repealed by 17/24, re-ingested in MH-317, row below); Правилник о систему пореског књиговодства у Републици Српској (109/16; Zakon o budžetskom sistemu čl. 59 st. 2 and the 2011 Zakon o poreskom postupku) | Ministry of Finance gazette pages, Wayback (`mf/PAO/PublishingImages/Pages/default/`; 109/16 in `mf/Documents/`; CDX read 2026-12-15) | **Ingested** (MH-300). 17/22 cites 98/15 and deletes čl. 2 st. 2 (`amend.py`); 77/18 and 43/20 cite 26/16 and replace forms only (they amend it, not replace it); the table of norms of 45/16 and all forms are not ingested. Nothing else in the folder belongs to the profit or income tax laws: its other rulebooks (by title) belong to other laws: games of chance, contributions, property tax and the fiscal real-estate register, tax advisers, the budget and budget reporting, forests, water infrastructure, and the 2011 tax procedure law (filing of returns 81/16, 21/19), which 78/20 repealed |
| RS | Rulebooks of the Zakon o poreskom postupku (78/20): enforced collection, indirect methods of assessment, filing of returns and registration | Tax Administration of RS media API (2020–2021 uploads) | **Not ingestible**: scans without a text layer (14 files checked) |
| RS | Правилник о облику и садржају пореских пријава и пореске картице, 17/24 (new rulebook; repeals 26/16 with 77/18, 43/20, 92/21, 18/22, 19/22, 23/23), 45/24, 3/25 (Zakon o porezu na dohodak čl. 63) | Tax Administration of RS: its notice of 23 February 2024 (`/pravilnik-o-obliku-i-sadrzaju-poreskih-prijava-i-poreske-kartice/`) links the scan of 17/24 (`wp-content/uploads/2024/02/Scan23022024.pdf`, gazette pp. 8–29), and its pages 'Прописи о порезу на доходак – подзаконски акти' link that scan and 3/25 (`2025/01/Scan22012025-1.pdf`, pp. 9–10); both are JBIG2 scans without a text layer, rendered with pdf.js in headless Chromium and transcribed. 45/24: not found on the Tax Administration's site (media API by title, '45-24' and uploads of May–July 2024; its pages of bylaws and forms, whose table of forms in force cites only 17/24 and 3/25) nor in the Ministry of Finance's archived folders (Wayback CDX of `vladars.net` and `vladars.rs` `…/mf/`, captures to November 2025, which hold only the Ministry's draft of 3/25, December 2024) | **Ingested** (MH-317): 17/24, 4 articles; 3/25 replaces form 1011 only; **45/24 not read** |
| Brčko | Pravilnik o primjeni Zakona o porezu na dobit and its amendments; an amendment of the income tax rulebook (Department of Finance, 2014) | bdcentral.net (does not answer); Wayback captures of 2015 (`direkcija-za-finansije-pravilnici/doc_download/558-…`, `1280-…`, `4725-…`, `3899-…`) | **Not yet**: the captures predate the 2020–2025 amendments of both laws, so whether they are still in force is not known; the Assembly register holds laws only (follow-up); MH-298, 2026-12-15: bdcentral.net still does not answer (no DNS answer from the runner), a web search found no official copy (only paid databases, which hold the laws), so nothing was ingested |

## Company laws (MH-79)

Roadmap phase 4, company sweep, stage 1: the laws on business companies and on the registration of business entities.
Recipe: `scripts/corpus/company.py`. Searched on 2026-12-15: the act lists of Službene novine FBiH 2005–2026 and Službeni
glasnik BiH 2004–2026 (`gazette_toc.py --match "ZAKONA? O PRIVREDNIM DRU[SŠ]TVIMA" --match "REGISTRACIJI POSLOVNIH"`: FBiH
company law since 2015 81/15, 75/21; FBiH registration 27/05, 68/05, 43/09, 63/14, 85/21; state 42/04 only; the issues that list
no act and whose PDF is not conclusive stay unchecked, as the tool prints), the Government
of FBiH's registers of laws (old register 2005–2018, `fbih_register.py list`; new register 2019–2026), the National Assembly of
RS's list of adopted laws (`combine=privrednim društvima`, `combine=registraciji poslovnih`), the Brčko Assembly's register.

| Legal order | Act | Source | Status |
|---|---|---|---|
| brcko | Zakon o preduzećima Brčko distrikta BiH (49/11 consolidated, 11/20) | Assembly register, folder 'Zakon o preduzec-ima Brc--ko Distrikta BiH': the official consolidated text 49/11 and every amending act since 11/01 | **Ingested**, 11/20 applied |
| brcko | Zakon o registraciji poslovnih subjekata u Brčko distriktu BiH (11/20) | Assembly register, folder 'Zakon o registraciji poslovnih subjekata' | **Ingested** |
| fbih | Zakon o registraciji poslovnih subjekata u FBiH (27/05, 68/05, 43/09, 63/14, 85/21) | Government of FBiH, old register: 27/05 as PDF (`2005/zakoni/16bos.pdf`), 68/05, 43/09, 63/14 as HTML (`2005/zakoni/37bos.htm`, `2009/zakoni/29bos.htm`, `2014/zakoni/26.htm`). 85/21 is not on the Government's 2021 register; the FBiH Parliament has it as adopted (`/v2/userfiles/file/Usvojeni materijali_2021/Zak_o izmj_ i dop_ Zak_ o reg_ poslovnih_sub_ bos.pdf`, also `.doc`) | **Ingested**, amending acts applied |
| fbih | Zakon o privrednim društvima (81/15, 75/21) | Text: Government of FBiH, old register `2015/zakoni/12.html` (Bosnian; its HTML lists (`<ol>`) carry no paragraph or point numbers, and some points are not nested under their paragraph, čl. 5 st. 2). Labels: the FBiH Securities Commission (komvp.gov.ba, Legislativa › Zakoni › Zakon o privrednim društvima) posts a Bosnian copy of 81/15 with them (`/dokument/132`, retyped PDF with a text layer), the 75/21 gazette page (`/dokument/131`, three columns, text layer not readable in order) and an unofficial consolidated text (`/dokument/130`, used only as a check). Every article's lines correspond one to one with the register's (`company.py restore_labels`). Also tried (MH-301, 2026-12-15): Bosnian or Serbian variants of the Croatian file name in the House of Peoples folder `/dom_naroda/bos/parlament/propisi/usvojeni_p_14_18/` (404; the folder lists only `Zakon_o_gospodarskim_drustvima_hr.pdf`, used to check the labels); registry courts not needed. 75/21 (five articles): Parliament `/v2/userfiles/file/Usvojeni materijali_2021/Zakon o izmj i dop Zakona o privrednim drustvima-bos.pdf`; the register links it on the old server 80.65.161.138, which does not answer | **Ingested** (MH-301), 75/21 applied |
| rs | Zakon o privrednim društvima (127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25) | National Assembly adopted texts (ZIP per law); 100/11 is not found by the list's filter; no consolidated text on an official site | **Not ingested**: needs hand consolidation of seven amending acts; filed as MH-303 |
| rs | Zakon o registraciji poslovnih subjekata u Republici Srpskoj (67/13, 15/16, 84/19, 1/26) | National Assembly adopted texts (ZIP per law): 67/13 is a legacy `.doc` whose Word list numbering ('(1)', '(2)', 'a)') is lost; 15/16 and 84/19 DOCX, 1/26 `.doc`. Gazette pages of 67/13 and 15/16: APIF (apif.net, which runs the registration one-stop shop) posted both under `/files/RPS/` (`Zakon_O_RPS.pdf`, `Zakon i izmjenama i dopunama zakona o RPS.pdf`), read from the Wayback Machine; the 67/13 PDF's text layer puts the Cyrillic letters on shifted code points, decoded by `scripts/corpus/shifted_cyrillic.py`. No gazette page of 84/19 or 1/26 found (APIF's later files hold forms and price lists only). The earlier law (42/05, with 118/09, 102/12) was replaced by 67/13 (čl. 90) | **Ingested** (MH-302): 67/13 checked word by word against its gazette page (paragraph and point numbers taken from it), the three amending laws applied |
| state | Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini (42/04) | Službeni glasnik BiH 42/04 has no free act text (before 2009). The Foreign Investment Promotion Agency of BiH (FIPA, fipa.gov.ba, read from the Wayback Machine: `/publikacije_materijali/zakoni/04.08.2016.Okvirni Zakon o registraciji privrednih subjekata BiH.pdf`) posts a retyped copy whose text layer prints 'ć' as 'd' ('OPDE', 'domadih') and mixes 'Član' and 'Članak'; the Ministry of Justice (mpr.gov.ba) and the Ministry of Foreign Trade (mvteo.gov.ba) archives hold no copy | **Not ingested**: filed as MH-304 |

## Public procurement laws (MH-110)

Roadmap phase 4, public procurement sweep, stage 1: the laws (the bylaws are MH-111). Recipe: `scripts/corpus/procurement.py`.
BiH has one public procurement law for every level, the state Zakon o javnim nabavkama (čl. 4, 5; čl. 125 st. 2 has it
published in the entity and Brčko gazettes too); the entities and Brčko District have no procurement law of their own, but
each legal order has a concession law, which the sweep covers. Searched on 2026-12-15: the act lists of Službeni glasnik BiH
2014–2026 (`gazette_toc.py --match "JAVNIM NABAVKAMA" --match "KONCESIJ"`), the Parliamentary Assembly's list of unofficial
consolidated texts, the Government of FBiH's old register (2002, 2006), the Brčko Assembly's register. MH-305 read the act lists of Službeni glasnik BiH and of Službene novine FBiH 2002–2026 (`--match KONCESIJ`).

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o javnim nabavkama (39/14, 59/22, 50/24) | sluzbenilist.ba act pages of 39/14 (`/page/akt/J6bozIhqbMs=`), 59/22 (`WSYn8ifsOUI=`) and 50/24 (`AdO1PKmvmUk=`). The Parliamentary Assembly's 'Neslužbeni prečišćeni tekst (juli 2024.)' (lawId=1216; an older one of novembar 2022., lawId=1189) marks each amending act by its type face; its PDF text layer still holds text 59/22 deleted (presumably struck through), so it serves only as a cross-check | **Ingested**, rebuilt by amend.py (168 edits); annexes (tables) not ingested |
| state | Zakon o koncesijama Bosne i Hercegovine (32/02, 56/04) | Službeni glasnik BiH 2002/2004 has no free act text, and the issue PDFs of 32/02 and 56/04 are not free (`PdfDownload` returns an HTML page). The **Komisija za koncesije BiH** (koncesijebih.ba; not a gov.ba domain, the state body the law establishes) posts retyped PDFs of 32/02 and 56/04 on its 'Pravni okvir' page (`/pravni-okvir-bs/`, `/wp-content/uploads/2024/12/ZAKON-o-koncesijama-BIH.pdf`, `…/ZAKON-o-izmjeni-zakona-o-koncesijama-BIH.pdf`; the Wayback captures of these PDFs are bot-challenge pages); its 2007 Joomla site (`www.koncesijebih.ba/home/index.php?option=com_content&task=view&id=17` and `id=19`, Wayback 2007-09-04) has the same texts as HTML, 32/02 with the gazette's page header. The Commission's 2024 report and its legal page list only 32/02 and 56/04; parlament.ba lists a 2006 amending bill as rejected (lawId=1060) and its 'zakoni na snazi' search was down (2026-12-15); mvteo.gov.ba (Wayback) holds no copy. Law-firm and FAOLEX copies exist but were not used | **Ingested** (MH-305): the 2007 HTML (word for word as the 2024 PDF but for two typing slips of the PDF) with 56/04 applied (1 edit) |
| fbih | Zakon o koncesijama (40/02, 61/06) | Government of FBiH, old register: `2002/zakoni/37_bos.htm`, `2006/zakoni/41bos.htm` (Bosnian; Croatian `37_hrv.htm`, `41hrv.htm`) | **Ingested** (MH-305): 40/02 with 61/06 applied (6 edits); act lists 2002–2026: no other amending law |
| rs | Zakon o koncesijama (59/13, 16/18, 70/20, 111/21) | National Assembly adopted texts (`/la/akti/usvojeni-zakoni?combine=koncesij`: ZIPs, legacy .doc for 59/13, DOCX for the amending laws). Gazette pages of 59/13 (issue pages 5–10) and 16/18: the RS Ministry of Finance on vladars.rs (`/sr-SP-Cyrl/Vlada/Ministarstva/mf/Documents/Закон о концесијама РС, СГ 59-13.pdf`, `…/mf/PAO/PublishingImages/Pages/default/Закон о концесијама СГ РС 16_18.pdf`); vladars.rs timed out from the runner (2026-12-15), so both were read from the Wayback Machine. Gazette pages of 70/20 (issue 70 of 16.7.2020, pages 3–5, text layer) and 111/21 (issue 111 of 9.12.2021, page 13, a JBIG2 scan without text layer): the RS Ministry of Energy and Mining on vladars.net (`/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/ZakonIzmjeneDopuneZakonKoncesijama7020.pdf`, `…/Izmene Zakon o koncesijama 11121.pdf`), read from the Wayback Machine (captures of 25 January 2022 and 14 March 2023); 111/21 was rendered (pdf.js in a headless browser, as no JBIG2 decoder is installed on the runner) and transcribed by hand (MH-310). The Komisija za koncesije Republike Srpske (koncesije-rs.org, 'Zakoni i pravilnici') posts retyped Cyrillic copies of 59/13 and the three amending laws (and of the repealed law of 2002 and its amendments); not gazette pages, used only to compare 70/20 and 111/21 before their gazette pages were found (its 111/21 PDF uses a font that puts 'п' for 'о') | **Ingested** (MH-306): 59/13 with 16/18, 70/20 and 111/21 applied (61 edits); all three amending laws checked against their gazette pages (MH-310) |
| brcko | Zakon o koncesijama u Brčko distriktu Bosne i Hercegovine (39/25) | Assembly register, folder 'Zakon o koncesijama' (`brcko_page('Zakon o koncesijama')`): it holds only the new law adopted on 29. 10. 2025 (file '01B39-25 …', PDF with a text layer), which repeals the Zakon o koncesijama Brčko distrikta BiH 41/06, 19/07, 02/08 (čl. 66 st. 2); the old law is not in the register (an unofficial integral text exists on a law firm's site, not used) | **Ingested** (MH-306): 39/25 as adopted; no amending act |

Runner note: `gazette_toc.py` caches whole-issue PDFs of issues whose page lists no act (about 0.5 GB for 2014–2026);
/tmp has a per-user quota on the runner, so give `--cache` a directory on the home disk.

## Public procurement bylaws (MH-111)

Roadmap phase 4, public procurement sweep, stage 1b. Recipe: `scripts/corpus/procurement_bylaws.py`. The state Zakon o
javnim nabavkama is the one procurement law for every level, so its bylaws (of the Council of Ministers and of the
Agencija za javne nabavke BiH) are state acts that bind FBiH, RS and Brčko too; the entities and Brčko District have no
procurement bylaws of their own. Listed from the act lists of Službeni glasnik BiH 2014–2026 (`gazette_toc.py --match
NABAV --match AUKCIJ --match DIREKTN --match TENDERSK --match PONUDJAC --match UGOVORN`, read 2026-12-15, cache of
MH-110), and from the cached issue pages by issuing body (Agencija za javne nabavke, Ured za razmatranje žalbi) and by
the words PREFERENCIJAL, GARANCIJ, ZAPISNIK, ANEKS. Texts: the free act pages on sluzbenilist.ba; the Uputstvo za
pripremu modela tenderske dokumentacije i ponuda (90/14) from the free PDF of issue 90/14, as its act page holds no text.
The Agency's own site (javnenabavke.gov.ba, 'Legislativa') is an Angular app whose document list loads from an API
(`api.javnenabavke.gov.ba/Api/Documents/GetList`) that returned 404 to a direct request and nothing to a headless
browser; Wayback captures of its old folders (`/legislativa/podzakonskaakta/pravilnici/`, `…/upustva/`, `…/odluke/`,
2015–2024) hold PDFs of the older bylaws only. Not used.

| Act | Gazette | Status |
|---|---|---|
| Pravilnik o postupku direktnog sporazuma (Agency) | 90/14 | **Ingested** (9 articles); not adapted to 59/22 (čl. 2, 4, 7 against the law's čl. 87 st. 3, 18 st. 3, 90 st. 5; see meta.json) |
| Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora (Agency) | 90/14 | **Ingested** (8); forms not ingested |
| Uputstvo o načinu vođenja zapisnika o otvaranju ponuda (Agency) | 90/14 | **Ingested** (3); form not ingested |
| Uputstvo za pripremu modela tenderske dokumentacije i ponuda (Agency) | 90/14, 20/15 | **Ingested** (22) from the issue PDF; 20/15 changes only annexes; annexes not ingested |
| Uputstvo o uslovima i načinu objavljivanja obavještenja i dostavljanja izvještaja o postupcima javnih nabavki na Portalu javnih nabavki (Agency) | 80/22 | **Ingested** (15); replaced the e-Nabavke instruction 90/14, 53/15 |
| Uputstvo o uslovima i načinu na koji sektorski ugovorni organ dodjeljuje ugovore povezanom preduzeću, … (Council of Ministers) | 97/14 | **Ingested** (9) |
| Pravilnik o uspostavljanju i radu komisije za nabavke (CoM) | 103/14, 49/23 | **Ingested** (10), 49/23 applied |
| Pravilnik o postupku dodjele ugovora o uslugama iz Aneksa II. Zakona o javnim nabavkama (CoM) | 2/23 | **Ingested** (10); replaced 66/16 (which replaced 104/14) |
| Pravilnik o uslovima i načinu korištenja e-aukcije (CoM) | 80/23 | **Ingested** (14); replaced 66/16 |
| Pravilnik o praćenju postupaka javnih nabavki (CoM) | 72/16 | **Ingested** (19) |
| Pravilnik o obuci službenika za javne nabavke (CoM) | 8/18, 31/23 | **Ingested** (14), 31/23 applied; programme and annexes not ingested |
| Pravilnik o provođenju zajedničke nabavke, centralizovane nabavke i uspostavljanju centralnog nabavnog organa (CoM) | 29/24 | **Ingested** (11); replaced 55/15 |
| Pravilnik sa popisom ugovornih organa po kategorijama koji su obavezni primjenjivati Zakon o javnim nabavkama (Agency) | 21/15 | **Ingested** (7; MH-307): act page `/page/akt/tXePZOSOei4=` |
| Odluka o korištenju Jedinstvenog rječnika javnih nabavki (CoM) | 54/15 | **Ingested** (4; MH-307): act page `/page/akt/MwIfqiKVohz4nh78h77A4=`; the vocabulary (CPV table, about 9 500 lines after the signature) not ingested |
| Pravila o postupku registracije korisnika na Portalu javnih nabavki (Agency) | 30/23 | **Ingested** (5; MH-307): `/page/akt/PDBHxMohz4nh78h77ed1Q=` |
| Pravilnik o finansiranju istraživanja, razvoja i unapređenja sistema javnih nabavki u BiH (CoM) | 65/23 | **Ingested** (6; MH-307): `/page/akt/AXXK0ohz4nh78h77CGvdA=` |
| Odluka o obliku izjave o ispunjenosti uslova iz člana 50. stav (1) …; … iz člana 51. stav (1) … (CoM, two decisions) | 3/23 | **Ingested** (8 articles each; MH-307): `/page/akt/XLoJKSFIpqE=`, `/page/akt/ZJkLqohz4nh78h77m53so=`; the forms (images) not ingested |
| Odluka o obaveznoj primjeni preferencijalnog tretmana domaćeg (CoM) | 103/14, 83/16, 54/19, 34/20 | Not ingested: the last decision (34/20) ceased to apply on 1. 6. 2021 (its čl. 2; adopted for the COVID-19 period); no later one in the act lists |
| Uputstvo … u informacionom sistemu 'E-nabavke'; Pravilnik … Aneksa II. Dio B; Pravilnik o uslovima i načinu korištenja e-Aukcije; Pravilnik o provođenju postupka zajedničke nabavke i osnivanje CNO | 90/14, 53/15; 104/14, 66/16; 66/16; 55/15 | Repealed by the acts above; not ingested |
| Pravilnik o uslovima nabavke i načinu korištenja službenih vozila u institucijama BiH (CoM) | 26/14 … 34/23, 84/23 | Not a bylaw of the procurement law (vehicles of state institutions); not ingested |
| Odluke o izuzeću od primjene odredbi Zakona o javnim nabavkama; Strategija javnih nabavki 2024–2028 | 90/17, 91/17, 48/19; 29/24 | Individual decisions and a policy document; not ingested |

No act of the Ured za razmatranje žalbi appears in the act lists 2014–2026. MH-307 re-read the act lists 2014–2026 for
the six bylaws it ingested (`--match "POPISOM UGOVORNIH" --match RJECNIKA --match "REGISTRACIJE KORISNIKA" --match
"FINANSIRANJU ISTRAZIVANJA" --match "OBLIKU IZJAVE"`): none is amended or repealed. Implementing acts of the concession
laws: next section.

## Concession bylaws (MH-307)

Roadmap phase 4, public procurement sweep, stage 1b, part 2. Recipe: `scripts/corpus/procurement_bylaws.py`. The
delegations were read in the four concession laws in `corpus/`: state (32/02, 56/04) čl. 10 (the Commission's internal
organisation and pay rulebooks), čl. 15 (written instructions for a public hearing, case by case), and the register
the Commission keeps (čl. 19); FBiH (40/02, 61/06) čl. 12 (internal organisation and pay); RS (59/13 …) čl. 25 st. 8,
čl. 31, čl. 35 st. 5, čl. 42, čl. 59 st. 1 and čl. 68 (Uputstvo o procjeni javnog interesa, the ministries' rulebooks
on the concession fee and guarantees, the register rulebook, the assignment rulebook; earlier bylaws apply until then,
čl. 68 st. 4); Brčko (39/25) čl. 5 st. 4 and čl. 65 st. 2 (the Government's rulebook on concession areas, fees and the
notice form, within six months), čl. 59 st. 8 and čl. 65 st. 3 (the register rulebook of the Direkcija za finansije,
within three months). Internal organisation, pay and statute acts of the commissions are left out (they govern the
body, not the concessions). Act lists read 2026-12-15: Službeni glasnik BiH 2012–2026 (`gazette_toc.py --match
KONCESIJ`; 2013/016 unchecked) and 2006 (issues 75 and 82); Službene novine FBiH 2002–2026 (same pattern).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o registru ugovora o koncesijama (Komisija za koncesije BiH, with the consent of the Council of Ministers) | Službeni glasnik BiH 55/12 | sluzbenilist.ba act page `/page/akt/ZbiFHETNSgM=` (found from the issue page of 55/12) | **Ingested** (10); forms not ingested; no amending act in the act lists 2012–2026 |
| state | Poslovnik o radu Komisije za koncesije Bosne i Hercegovine | 75/06 | The act list of 75/06 names it, but sluzbenilist.ba has no free act text before 2009 (the issue page links no act) and the issue PDF is not free | Not ingested: no free official text (the Commission's own act; a rule of procedure of the body) |
| state | Dokument o politici dodjele koncesija u Bosni i Hercegovini (Parliamentary Assembly) | 82/06 | As above: listed, no free text | Not ingested: no free official text; a policy document, cited by the 55/12 rulebook |
| state | Odluke o kriterijima za imenovanje članova Komisije za koncesije BiH (CoM) | 53/13, 33/21, 16/24, 8/26 (18/16 amended one) | act lists | Not ingested: appointment criteria for the Commission's members, not concession rules |
| rs | Pravilnik o sadržaju i načinu vođenja registra ugovora o koncesijama (Komisija za koncesije RS, with the Government's consent; čl. 35 st. 5, 59 st. 1 tač. d); dated 8. 7. 2014, repeals Pravilnik o Registru koncesija 108/06) | Službeni glasnik RS: issue not printed on the copy found | koncesije-rs.org ('Zakoni i pravilnici', `/wp-content/uploads/2019/06/Pravilnik-o-sadr.-nac.-vodj-ug-Cir.pdf`): the Commission's retyped PDF, drawn with a font that puts 'п' for both 'о' and 'п' (and 'о' for 'њ'), so the text layer cannot be decoded without guessing; annexes in a separate DOCX | **Ingested in MH-308** (65/14; see "Concession bylaws (MH-308)") |
| rs | Pravilnik o postupku ustupanja ugovora o koncesiji i promjeni vlasničke strukture koncesionara (Komisija za koncesije RS; čl. 42, 59 st. 1 tač. g)) and its Pravilnik o izmjenama i dopunama (dated 20. 6. 2017) | Službeni glasnik RS 65/14 (named by the amending rulebook); the amendment's issue not printed | koncesije-rs.org: the 2014 rulebook as a Word .doc (clean Cyrillic), the 2017 amendment as a PDF with the same 'п'/'о' font | **Ingested in MH-308** (65/14, 61/17) |
| rs | Uputstvo za procjenu postojanja javnog interesa kod samoinicijativne ponude (čl. 25 st. 8); 'Pravila o postupku javnog nadmetanja' and an 'Odluka' on the register of concession contracts (titles of PDFs posted in 2025 and 2022) | not known | koncesije-rs.org PDFs, not opened | The Uputstvo **ingested in MH-308** (103/05); the 2025 and 2022 PDFs see MH-308 |
| fbih | Pravila o postupku dodjele koncesija (Komisija za koncesije FBiH; the Government's consent 17/06, 68/06), Pravila o utvrđivanju naknada za koncesije (Commission; Odluka o dopuni 34/17, consent 27/17) | Službene novine FBiH 17/06, 68/06, 34/17 (the act lists name the consents and the 2017 addition; the rules themselves are not listed apart) | The act lists 2002–2026 (`--match KONCESIJ`; 2012/072, 2018/090, 2019/059, 2019/061, 2022/004–005 unchecked) name only the consents and the 2017 addition; sluzbenilist.ba issue pages of Službene novine FBiH link no act text (subscription; checked on 34/17). Also listed: Uredba o sadržaju ugovora o koncesiji za istraživanje i eksploataciju nafte i plina (Government, 70/14; a petroleum-law act) and the agricultural-land rulebook (78/09, 31/24; agricultural land law) | Not ingested: no free official text (MH-308) |
| brcko | Pravilnik under čl. 5 st. 4 (Government) and Pravilnik o registru ugovora o koncesijama (Direkcija za finansije, čl. 59 st. 8) | Službeni glasnik Brčko distrikta (if adopted; due by spring 2026) | The Assembly register holds laws only; bdcentral.net, which publishes the gazette, did not answer from the runner (2026-12-15) | Not ingested: no source reachable (MH-307, MH-308) |

## Concession bylaws (MH-308)

Roadmap phase 4, public procurement sweep, stage 1b, part 3 (the rest of MH-307). Recipe:
`scripts/corpus/rs_concession_bylaws.py`. Gazette numbers of the RS Commission's acts are those its 'Pravni okvir' page
gives (Bosnian version, `koncesije-rs.org/bs/zakoni/`, read 2026-12-15: register rulebook 65/14; assignment rulebook 65/14
and 61/17; Uputstvo 103/05); the Cyrillic page only links the files. The Commission's PDFs were written by Word with
Calibri and Cambria embedded as CID fonts whose /ToUnicode tables are wrong ('п' for both 'о' and 'п', 'о' for 'њ'); the
embedded TrueType fonts keep their own `cmap` table, which maps those glyphs correctly, and `scripts/corpus/font_cmap.py`
reads the text through it (no letter guessed; `--diff` lists the corrections). The same fault in another PDF is fixed the
same way, as long as the fonts are embedded with their cmap.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о садржају и начину вођења регистра уговора о концесијама (Commission; čl. 35 st. 5, 59 st. 1 tač. d) | Službeni glasnik Republike Srpske 65/14 | Commission's PDF `2019/06/Pravilnik-o-sadr.-nac.-vodj-ug-Cir.pdf` (retyped; `font_cmap.py`); annexes in `Prilozi-Cir.docx` | **Ingested** (15); annexes not ingested |
| rs | Правилник о поступку уступања уговора о концесији и промјени власничке структуре концесионара (Commission; čl. 42, 59 st. 1 tač. g) | 65/14, 61/17 | Commission's Word file `2019/06/Pravilnik-o-postupku-ustupanja-ug-Cir.doc` (retyped, clean) and the 61/17 PDF `2019/06/Pravilnik-za-SAJT-KOMISIJE-cir.pdf` (`font_cmap.py`); a vladars.rs file of 61/17 (Ministry of Energy and Mining, `…/mper/PAO/Documents/Izmjene Pravilnik o postupku ustupanja … broj 6117.pdf`) is indexed by search engines but neither answers from the runner nor is in the Wayback Machine | **Ingested** (20), 61/17 applied (9 edits) |
| rs | Упутство за процјену постојања јавног интереса код самоиницијативне понуде (Commission, 2005, under the law 25/02; čl. 68 st. 4 of the 2013 law keeps it until a new one) | 103/05 | Commission's PDF `2019/06/UPzaProcjenuPSamoIn-Cir.pdf` (text layer, fonts correct) | **Ingested** (27); the explanatory statement and two undated articles '9 а', '9. б' printed after it not ingested |
| rs | Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије (Minister of Industry, Energy and Mining; čl. 30n, 31) | 79/18 | Gazette page posted by the Ministry (vladars.net `…/mper/PAO/Documents/Pravilnik o koncesionim naknadama i garancijama  broj 7918.pdf`, Wayback Machine 25. 1. 2022) | **Ingested** (15) |
| rs | Other ministries' fee rulebooks under čl. 30n and 31 (subsections 1.2–1.6: trade and tourism; transport; agriculture, forestry and water management; communal services, waste and protected areas; sport) | 102/19 (trade, tourism, hospitality), 101/14 (agricultural land and public water property); the others not known | No free official text found | Not ingested: see "Concession fee rulebooks of the other ministries (MH-309)" |
| rs | 'Pravila o postupku javnog nadmetanja' (2025) and 'Odluka' on the register of concession contracts (`2022/03/01-494-Odluka-Registar-Ugovora-o-koncesiji-1.pdf`, a scan without text layer) | not known | Commission's site | Not ingested: the Odluka is a scan (no OCR), the 2025 rules were not found on the 'Zakoni i pravilnici' page; internal acts of the Commission rather than bylaws the law delegates |
| fbih | Pravila o postupku dodjele koncesija; Pravila o utvrđivanju naknada za koncesije (Komisija za koncesije FBiH) | Službene novine FBiH 17/06, 68/06 (consents; web pages found by search cite the procedure rules as '68/06' and the fee rules as '67/06', not checked), 34/17 | No free text: the Commission's domain does not resolve from the runner, the Government's register (`fbihvlada.gov.ba/bosanski/zakoni/2005/odluke/dodatak 309.pdf` holds the Commission's policy document, not the rules) and web searches (2026-12-15) give no copy | Not ingested: no free official text |
| brcko | Pravilnik (Government, čl. 5 st. 4, 65 st. 2) and Pravilnik o registru ugovora o koncesijama (Direkcija za finansije, čl. 59 st. 8) of the Zakon o koncesijama 39/25 | Službeni glasnik Brčko distrikta (if adopted) | bdcentral.net, which publishes the gazette, does not answer from the runner (2026-12-15); the Assembly's register holds laws only; no copy found by web search | Not ingested: no source reachable |

Found on the way: the Ministry of Energy and Mining's document folder on vladars.net (Wayback Machine, January 2022 and
March 2023 captures) also holds the gazette pages of the RS Zakon o koncesijama 70/20 (`ZakonIzmjeneDopuneZakonKoncesijama7020.pdf`)
(text layer) and 111/21 (`Izmene Zakon o koncesijama 11121.pdf`, a one-page scan without text layer), for which MH-306 found none. MH-310 compared both word by word with the Assembly's adopted texts and follows the
gazette where they differ (8 places in 70/20, 2 in 111/21; see the act's `meta.json`).

## Concession fee rulebooks of the other ministries (MH-309)

Roadmap phase 4, public procurement sweep, stage 1b, part 4 (the rest of MH-308). The RS Zakon o koncesijama čl. 30n and 31
(`corpus/rs/zakon-o-koncesijama`) oblige the ministry competent for each area of Glava V odjeljak 1 to adopt a rulebook on the
concession fee and guarantees: 1.1 electricity, energy sources, mining and geology (79/18, ingested in MH-308); 1.2 trade,
tourism and hospitality; 1.3 transport and communications; 1.4 agriculture, forestry and water management; 1.5 communal
services, waste management and protected areas; 1.6 sport (added by 111/21). Spas (health) are no subsection of their own.
The Komisija za koncesije RS's report for 2024 (`koncesije-rs.org/wp-content/uploads/2025/08/Izvjestaj-2024.pdf`, read
2026-12-15) says 'Појединачним правилницима дефинисане су концесионе накнаде и гаранције у области' all six areas, but names
only two besides 79/18. **None of the five was ingested: no free official text was found.** Searched on 2026-12-15:

- **Ministry folders on vladars.net / vladars.rs** (Wayback Machine CDX, one ministry at a time, every capture of the
  ministry's path filtered for 'koncesi'/'концес' in Latin and percent-encoded Cyrillic, and every PDF capture listed):
  Ministry of Agriculture, Forestry and Water Management (`mps`, 423 PDF captures on vladars.net, 31 on vladars.rs), Transport
  and Communications (`msv`, 25 and 125), Trade and Tourism (`MTT`, 27 and 42), Spatial Planning, Construction and Ecology
  (`mgr`, 265 and 213), Family, Youth and Sport (`mpos`, 58 and 9), Health and Social Welfare (`mzsz`). None holds a
  concession fee rulebook. `mps` holds public calls for agricultural-land concessions (2016, 2017, 2023 scans without a text
  layer; a 2022 one truncated in the archive) and a report form; MTT's 'Подзаконски акти у области туризма' page was
  captured only in 2017, before its rulebook. Many CDX queries failed with 504 or 'Temporarily Offline' and were repeated
  one at a time; the `vladars.rs` listing for `mper` never answered.
- **Komisija za koncesije RS** (koncesije-rs.org, reachable): its 'Pravni okvir' page lists only the Commission's own acts;
  its public calls (189 pages found by its site search for the rulebooks' wording) cite 79/18, the **Правилник о
  критеријумима за одређивање висине концесионе накнаде и висине банкарске гаранције за коришћење пољопривредног земљишта
  и јавног водног добра** ('Службени гласник Републике Српске', број 101/14; also in the 2024 report, which speaks of the
  'важећим Правилником') and the **Правилник о концесионим накнадама и гаранцијама у области трговине, туризма и угоститељства**
  (број 102/19; the call for tourism infrastructure in Teslić). No call cites a rulebook for transport, communal services
  or sport. The Commission posts no copy of either text.
- **Poreska uprava RS** (poreskaupravars.org, reachable; it collects the fees): its page 'Прописи о накнадама –
  подзаконски акти' lists only the repealed Правилник о начину утврђивања концесионе накнаде за кориштење минералних
  сировина 05/03 and its addition 59/05.
- **Službeni glasnik Republike Srpske**: issue PDFs (`online.slglasnik.org/sr/propisi/<nn-yyyy>/pdf/…`) redirect to the
  login; only the advertisement part ('oglasi') is free.
- Web searches (2026-12-15) found the two titles only on private databases and in news items, and no gazette page of
  101/14 or 102/19 on any official site.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о критеријумима за одређивање висине концесионе накнаде и висине банкарске гаранције за коришћење пољопривредног земљишта и јавног водног добра (Ministry of Agriculture, Forestry and Water Management; subsection 1.4) | 101/14 (the Commission's calls and 2024 report); adopted before 16/18 added čl. 30ž–30k | none free | Not ingested: no free official text |
| rs | Правилник о концесионим накнадама и гаранцијама у области трговине, туризма и угоститељства (Ministry of Trade and Tourism; subsection 1.2) | 102/19 (the Commission's Teslić call) | none free | Not ingested: no free official text |
| rs | Rulebooks for transport and communications (1.3), communal services, waste and protected areas (1.5) and sport (1.6) | not known | none found | Not ingested: neither text nor gazette number found |
| rs | Amendments of 79/18 (MH-308's rulebook) | — | The Ministry of Energy and Mining's folder on vladars.net (captures to 27. 11. 2025) holds none; the Commission's 2024 report cites it as the 'последњим Правилником' and its calls cite 79/18 alone | No amendment found; one cannot be excluded |

## Banking and AML laws (MH-117)

Roadmap phase 4, banking and AML sweep, stage 1: the laws on banks and banking agencies, the state AML law and the Central Bank
law (the bylaws are MH-118). Recipe: `scripts/corpus/banking.py`. Searched on 2026-12-15: the act lists of Službeni glasnik BiH,
Službene novine FBiH and Službeni glasnik Republike Srpske 2000–2026 (`gazette_toc.py --match PRANJ --match "CENTRALNOJ BANCI"
--match "O BANKAMA" --match "AGENCIJI ZA BANKARSTVO"`), the Government of FBiH's registers (old 2017–2018, new 2019–2026), the
National Assembly of RS's list of adopted laws (`combine=bankama`, `Agenciji za bankarstvo`, `pranja novca`, `Centralnoj banci`),
the Brčko Assembly's register and the Central Bank's site. AML is a state matter since the Zakon o sprečavanju pranja novca 29/04:
the FBiH law 8/00 was repealed by 70/04 and the RS law by 41/05 (act lists); the Brčko law 14/03, still in the Assembly's register, ceased to apply when the state law 29/04 came into force (its čl. 43, read in MH-320; row below).

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (13/24) | sluzbenilist.ba act page `/page/akt/2ekHY3XoeXY=` (free HTML); repealed 47/14, 46/16 (čl. 104) | **Ingested** |
| state | Zakon o Centralnoj banci Bosne i Hercegovine (1/97, 29/02, 8/03, 13/03, ispravka 14/03, 9/05, 76/06, 32/07) | Službeni glasnik BiH before 2009 has no free act text (its PDF editions, `/page/PdfDownload?…`, need a subscription). The Central Bank (cbbh.ba, 'Zakonska regulativa', `/Content/Read/14?lang=bs`; files `/content/DownloadAttachment/?id=<guid>&langTag=bs`, guids in `banking.py`; a request with no browser-like User-Agent was refused in MH-117, the project's User-Agent works) posts the law in ten chapter PDFs plus an index ('OBJAVLJEN: Službeni glasnik BiH 1/97'): **the original 1/97 text**, no amendment worked in (checked against each amending act, MH-319); and the amending acts 29/02, 8/03, 13/03, 14/03, 9/05 and 76/06 as PDFs (text layer; 76/06 is the proposal's wording with its 'Obrazloženje'). 32/07 (the Parliamentary Assembly's 'Zakon o usvajanju' of the HR's 8/03 law, act list of 30. 4. 2007) is in the act lists only; no free official copy found (a web search finds other 32/07 adoption laws on tuzilastvobih.gov.ba, not this one) | **Ingested** (MH-319): 1/97 with the six amending acts applied (43 edits), `banking.py --only state-cbbh`; 32/07 not read |
| fbih | Zakon o bankama (27/17, 22/25, dopuna 2026) | Government of FBiH, old register `2017/zakoni/12b.html` (Bosnian; 'lj'/'nj' often typed with the Cyrillic 'ј'; section titles 'Odjelјak' so typed, read by `fetch_act.py` since MH-117); 22/25 and the Zakon o dopuni of 2026 on the new register (`/bs/18-zakon-o-izmjenma-i-dopunama-zakona-o-bankama`, `/bs/19-zakon-o-dopuni-zakona-o-bankama`; UTF-8 pages that declare their charset late, read by `fbih_register.decode` since MH-117). 27/17 repealed the earlier law 39/98 … 66/13 (čl. 253) | **Ingested**, 22/25 and 2026 applied (46 edits) |
| fbih | Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (75/17) | Government of FBiH, old register `2017/zakoni/18.html`; repealed the law 9/96 … 77/12 (čl. 53) | **Ingested** |
| rs | Zakon o bankama Republike Srpske (4/17, 19/18, 54/19, 63/24, 45/25) | National Assembly adopted texts (ZIP per law; `/la/akti/usvojeni-zakoni?combine=bankama`): the law (.doc; page says 3/17), `zakon-o-izmjeni-zakona-o-bankama-republike-srpske` (54/19), `zako-o-dopuni-zakona-o-bankama-republike-srpske` (63/24), `zakon-o-izmjenama-i-dopunama-zakona-o-bankama-republike-srpske-0` (45/25). **Gazette pages** posted by the Ministry of Finance, read through the Wayback Machine (CDX of `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/` and of `vladars.rs/…/mf/`, matchType=prefix, file names in Cyrillic): `mf/Documents/Закон о банкама Републике Српске СГ РС 4-17.pdf` (4/17, text layer; it goes on into the agency law's amendment and stops in its čl. 1), `…_исправка СГ РС 19_18.pdf` (19/18, a scan with an OCR text layer), `mf/PAO/PublishingImages/Pages/default/Закон о измјени и допуни Закона о банкама СГ 54_19.pdf` (54/19), and on vladars.rs `…/Закон о допуни Закона о банкама Републике Српске, СГ РС 63-24.pdf` (63/24) and `…/Закон о измјенама и допунама Закона о банкама Републике Српске СЛГЛ 4525.pdf` (45/25; the snapshot holds the issue's pages with other laws too). The Banking Agency of RS (abrs.ba) posts no text of this law that the runner could find (its 'Закони' page loads its list by script; the uploads in the Wayback CDX hold its bylaws); its decisions of late 2025 cite the 2024 act as '65/24' (it is 63/24) | **Ingested** (MH-318): base compared word by word with the gazette page (35 corrections), 102 edits; recipe `scripts/corpus/rs_banking.py` |
| rs | Zakon o Agenciji za bankarstvo Republike Srpske (59/13, 4/17) | National Assembly adopted texts (.doc in ZIP): `zakon-o-agenciji-za-bankarstvo-republike-srpske` (59/13), `zakon-o-izmjenama-i-dopunama-o-agenciji-za-bankarstvo-republike-srpske` (page says 3/17; the act list and gazette say 4/17; the .doc holds the law twice). **Gazette page** of 59/13 posted by the Ministry of Finance (`mf/Documents/Закон о Агенцији за банкарство Републике Српске СГ РС 59_13.pdf`, Wayback; its font puts Cyrillic letters on shifted code points, decoded by `shifted_cyrillic.py`); of 4/17 only the start, in the bank law's PDF. The Banking Agency posts `abrs.ba/wp-content/uploads/2023/10/Zakon_o_ABRS.pdf`: the adopted text of 59/13 followed by the 4/17 amending law, not a consolidation | **Ingested** (MH-318): 7 corrections, 16 edits; 4/17 checked against its gazette page only up to čl. 1 point d) |
| brcko | Zakon o bankama u Brčko distriktu Bosne i Hercegovine (5/03, 19/07, 3/22) | Assembly register, folder 'Zakon o bankama Brc--ko Distrikta BiH': PDFs of 5/03, 19/07 and 3/22 (text layer); 5/03 repealed the Zakon o bankama Brčko distrikta of 2000 (also in Službeni glasnik BiH 28/00) | **Ingested**, 19/07 and 3/22 applied (11 edits) |
| brcko | Zakon o sprečavanju pranja novca u Brčko distriktu Bosne i Hercegovine (14/03) | Assembly register, folder 'Zakon o sprec--avanju pranja novca': one PDF, '000 14-03 Zakon o sprec--avanju pranja novca.pdf' (adopted 10 July 2003, broj 0-02-022-212/03), printed with **Win2PDF**: its č, ć, đ, š, ž, Č are drawn as outlines, so the text layer drops them. `scripts/corpus/win2pdf.py` reads it since MH-320 (bold š, ž, Ć, the bold č drawn like a regular Č, and the en dash added); all 31 articles read with no unread glyph outside the Assembly's stamp. **Repealed**: the state Zakon o sprečavanju pranja novca (Službeni glasnik BiH 29/04, published 28. 6. 2004 per its act list; in force six months after publication, čl. 42) čl. 43: 'Danom stupanja na snagu ovog zakona prestaje važiti Zakon o sprečavanju pranja novca u Federaciji Bosne i Hercegovine ("Službene novine Federacije BiH", broj 8/00), Zakon o sprečavanju pranja novca u Republici Srpskoj ("Službeni glasnik Republike Srpske", broj 52/01) i Zakon o sprečavanju pranja novca ("Službeni glasnik Distrikta Brčko Bosne i Hercegovine", broj 14/03).' Read in the Bosnian edition posted by the Prosecutor's Office of BiH (tuzilastvobih.gov.ba, `/files/docs/zakoni/zakon_o_sprecavanju_pranja_novca_29_04_-_bos.pdf`; the English edition `…_29_04_-_eng.pdf` cites the Brčko law as 'No. 13/03'); Službeni glasnik BiH of 2004 has no free act text. The later state laws (47/14, now 13/24) bind the whole country. Nothing else read ends it: the Assembly's 'Odluke' register 2006–2024 (2025 and 2026 list no file) holds no decision on it, no Brčko law in `corpus/` names it, and the register still lists the folder | **Not ingested** (MH-320): no longer in force since the end of 2004 (repealed acts are not ingested); the text can be read with `win2pdf.py` if it is ever needed |

## Banking and AML bylaws (MH-118)

Roadmap phase 4, banking and AML sweep, stage 1b. Recipe: `scripts/corpus/banking_bylaws.py`. Listed on 2026-12-15 from the act
lists of Službeni glasnik BiH 2014–2026 (`gazette_toc.py --match PRANJ --match TERORIST --match BANKAMA --match BANKARSTV`), Službene
novine FBiH 2017–2026 (`--match BANK --match KREDITN --match KAPITAL --match PRANJ`, issuing body Agencija za bankarstvo FBiH) and
Službeni glasnik Republike Srpske 2013–2026 (the same words, issuing body Агенција за банкарство Републике Српске), and from the two
agencies' pages of bylaws. Texts:

- **State**: the free act pages of Službeni glasnik BiH on sluzbenilist.ba. AML is a state matter (Zakon o sprečavanju pranja novca
  13/24 čl. 5); the entities and Brčko have no AML bylaws of their own, but the AML law names the banking agencies as supervisors
  (čl. 93), and they adopt AML decisions for the entities they supervise (below).
- **FBiH**: the Agencija za bankarstvo FBiH posts its decisions on fba.ba ('Podzakonski akti - Banke', `/bs/podzakonski-akti-banke`,
  one page per act linking a PDF under `/upload/docs/` or `/images/…`): the text adopted by its Upravni odbor, mostly with a text
  layer, some as scans. Not the gazette page (Službene novine FBiH has no free act text). The site sends its certificate without the
  intermediate; `banking_bylaws.fetch` adds the intermediate named in the certificate (Sectigo DV R36, from crt.sectigo.com), so
  verification stays on; `curl` needs `--http1.1` there (HTTP/2 requests got no answer).
- **RS**: the Агенција за банкарство Републике Српске posts its decisions on abrs.ba (WordPress; the category pages load their lists
  by script, but `/wp-json/wp/v2/posts?categories=<id>` returns each topic's post with links to the PDFs under `/wp-content/uploads/`:
  category 61 'Систем управљања и управљање ризицима', 67 'Издавање дозволе за рад банке …', 64 'Остали прописи', 60 'Капитал и
  адекватност капитала'). Text layers in Cyrillic, some pages or amending acts scanned. Not the gazette page.
- **Brčko**: none. The Brčko Zakon o bankama leaves licensing and supervision to the entity banking agencies (čl. 2, 9) and the
  Central Bank (čl. 7, 11); no Brčko banking or AML bylaw was found.

| Legal order | Act | Gazette | Status |
|---|---|---|---|
| state | Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (CoM) | 8/26 (`/page/akt/dqohz4nh78h771NRZTYCg=`) | **Ingested** (48); replaced 41/15, 24/23 |
| state | Uputstvo o primjeni ciljanih i proporcionalnih mjera prema rizičnim neprofitnim organizacijama … (CoM) | 35/26 (`/page/akt/d3LQnldnmaU=`) | **Ingested** (27) |
| state | Decisions of the Central Bank on buying and selling KM and foreign cash with banks | 64/18, 22/21 | Not ingested: operational decisions of the Central Bank, not bylaws of the banking or AML laws listed in the roadmap |
| fbih | Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke | 90/17 | **Ingested** (18) |
| fbih | Odluka o uslovima i ograničenjima u obavljanju poslova s licima u posebnom odnosu s bankom i obavezi banke o obavještavanju Agencije | 89/24 | **Ingested** (8); replaced 81/17 |
| fbih | Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti | 79/24 | **Ingested** (48, MH-321): the Agency's 25-page scan transcribed by hand (`scripts/corpus/transcribed/`); its čl. 47 st. 2 repeals the decision of the same title 10/24 |
| fbih | Odluka o sistemu internog upravljanja u banci | 39/21, 35/25 | **Ingested** (90, MH-321); 35/25 applied (10 edits); replaced six decisions of 2017 (81/17, 90/17) from 31. 12. 2021 |
| fbih | Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka | 100/25 | **Ingested** (37, MH-321); applied from 30. 6. 2026, replacing 44/19, 37/20, 35/25; tables and formulas written a row or formula per line; Prilog 1 not ingested |
| fbih | Odluka o superviziji banaka i postupcima Agencije za bankarstvo FBiH | 90/17, 94/21, 35/25 | **Ingested** (26, MH-321); 94/21 and 35/25 applied (15 edits) |
| fbih | Odluka o izračunavanju kapitala banke | 98/23, Ispravka 13/24 | **Ingested** (150 + Prilog I–II, MH-322): the Agency's 99-page PDF (text layer); its 22 tables and the formulas set in a symbol font, which the text layer scatters or (čl. 41 st. 11, čl. 132 st. 3) leaves out as pictures, were each read on a pdf.js rendering and written a row or formula per line (`scripts/corpus/fbih_capital.py`); the Ispravka (Director of the Agency, 13. 2. 2024; text layer) applied to čl. 149 st. 6; Prilog III and IV (lists of exchanges and third countries) not ingested |
| fbih | Odluka o velikim izloženostima | 98/25 | **Ingested** (27, MH-322); replaced 81/17, 35/25 |
| fbih | Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti | 90/17 | **Ingested** (12, MH-324): found missing by MH-120 (cited by 39/21 čl. 77 and 82 and by the licence decision 90/17 čl. 9); the Agency's PDF (text layer, /images/banke_podzakonski_2/Odluka_Izbor_no_i_uprava_bos.pdf); two articles printed 'Član 10.' kept as published; Prilog 1 (Upitnik) not ingested; replaced the Uputstvo za licenciranje i druge saglasnosti 37/15 |
| rs | Одлука о управљању ризиком од прања новца и финансирања терористичких активности | 22/24 | **Ingested** (47) |
| rs | Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност у Републици Српској | 96/25, 18/26 | **Ingested** (43); 18/26 applied (3 edits); the PDF's last page (36) is a scan, transcribed; replaced 4/18 … 35/23 |
| rs | Одлука о пословању банака са лицима у посебном односу са банком | 109/24, 115/24 | **Ingested** (5); 115/24 (a one-page scan, transcribed) applied; replaced 15/18, 99/20 |
| rs | Одлука о систему управљања у банци | 62/21, 26/22, 35/23, 106/25 | **Ingested** (87, MH-321); 26/22 and 35/23 (scans, transcribed) and 106/25 applied (26 edits); Прилог 1–3 not ingested, so 106/25 čl. 15 not applied |
| rs | Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака | 50/26 | **Ingested** (35, MH-321); applied from 1. 7. 2026, replacing 48/19 … 106/25; tables, diagram and formula written a row or formula per line; ПРИЛОГ 1 not ingested |
| rs | Одлука о начину провођења надзора банака и предузимању мјера надзора | 96/25 | **Ingested** (23, MH-321); replaced 116/17, 103/21, 43/25 |
| rs | Одлука о израчунавању капитала банака | 6/24, 70/26 | **Ingested** (149 + Prilog 1–2, MH-323): the Agency's 95-page PDF (text layer, category 60 of abrs.ba); its 22 tables and the formulas, partly in a math font the text layer scatters, each read on a pdf.js rendering and written a row or formula per line (`scripts/corpus/rs_capital.py`); 70/26 (a 2-page scan, transcribed) applied (16 edits), applies from 31. 12. 2026; Прилог 3–4 not ingested; replaced 74/17 … 26/22 |
| rs | Одлука о великим изложеностима | 106/25, 103/26 | **Ingested** (25, MH-323; category 61); 103/26 (УО-304/26, a 4-page scan, transcribed; found on the Agency's page and in the gazette's table of contents) applied (8 edits: čl. 3a–3c added), its čl. 1 st. 1 and čl. 2 apply from 31. 12. 2026; replaced 89/17, 117/17 |

Part 2 (MH-321, 2026-12-15): the same recipe; act lists re-read with `gazette_toc.py` (FBiH 2017–2026, RS 2019–2026, the decisions'
titles). New hooks in `banking_bylaws.py`: `transcription` (a hand transcription of a scan in `scripts/corpus/transcribed/`, with page
markers and [[uncertain]] readings listed in `meta.json`), `replace_lines` and `tables` (tables and formulas the text layer gives cell
by cell, written a row per line with cells joined by " | ", formulas linearised; every replacement named in `meta.json`),
`join_lower` (only lines starting with a lower-case letter continue the line above; capitalised lines are the acts' own unnumbered
sentences), `join_preamble`, `split_titles`, `append_lines`, `title_below_in`, `cyrillic_headings` ("Члaн 24." typed with a Latin
"a"). The FBiH AML decision 79/24 is a 25-page scan with no text layer and no text-layer copy on another official site was found
(fba.ba posts only the scan; the gazette has no free act text): it was rendered with pdf.js and transcribed by hand, page by page.

Part 3 (MH-322, 2026-12-15): the FBiH capital decision 98/23 (with its Ispravka 13/24) and large exposures decision 98/25, same recipe; act lists re-read with `gazette_toc.py --gazette fbih --from 2023 --to 2026 --match "IZRACUNAVANJU KAPITALA" --match "VELIKIM IZLOZENOSTIMA" --match Ispravka` (no amendment of either). New hooks in `banking_bylaws.py`: `subtitles` (unnumbered sub-titles in capitals under a numbered part, into `section`), `split_before` (list items the text layer runs into the line above), `annexes` (annexes after the signature kept as entries, `Prilog I`), and `replace_lines` with `after` (the replaced lines start after an anchor line, for formulas whose first line is a stray glyph) and `at_count`; the tables and formulas of the capital decision are in `scripts/corpus/fbih_capital.py`. Renderings: pdf.js 4 in node with `@napi-rs/canvas` (no browser), `standardFontDataUrl` given as a file path, not a URL, or the PDF's non-embedded Times glyphs are dropped.

Part 4 (MH-323, 2026-12-15): the RS capital decision 6/24 and large exposures decision 106/25, same recipe, from abrs.ba (`/wp-json/wp/v2/posts?categories=60` and `=61`, posts 'О израчунавању капитала банака и извјештавању' and 'О великим изложеностима'). Tables of contents re-read with `gazette_toc.py --gazette rs --from 2023 --to 2026 --match "izracunavanju kapitala" --match "velikim izlozenost" --match "AGENCIJA ZA BANKARSTVO"` (issues 2024/074 and 2024/104 not conclusive): the capital decision is amended only by 70/26 (УО-289/26), and the large exposures decision by 103/26 (УО-304/26 of 2 November 2026), which MH-323 did not name; both amending decisions are scans, transcribed from renderings (`TRANSCRIBED_70_26`, `TRANSCRIBED_103_26`) and both apply partly or wholly from 31. 12. 2026. Tooling: `replace_lines` takes `exact` (a caption "Табела 1" is not "Табела 10"); `annexes` reads headings "ПРИЛОГ 1. …"; `fetch_act.titles_above` no longer takes a table row (cells joined by " | ") ending the article above as part of the next article's title; the tables and formulas of the capital decision are in `scripts/corpus/rs_capital.py`, each replacement checked word by word against the text-layer lines it replaces. The 16 acts of parts 1–3 rebuild unchanged.

Part 5 (MH-324, 2026-12-16): the FBiH decision on consents for supervisory and management board members (90/17), same recipe (`fbih-board-consents`). Act lists re-read with `gazette_toc.py --gazette fbih --from 2017 --to 2026 --match "SAGLASNOSTI ZA IZBOR" --match "CLANOVA NADZORNOG ODBORA I UPRAVE" --match "AGENCIJ\w* ZA BANKARSTVO"` (issues 2018/090, 2019/059, 061, 2022/004, 005 not conclusive): 90/17 and no amendment; the Agency's page lists the same. Tooling: `numbered_twice` (an article number printed twice, kept as published; the rest of the sequence still checked) and `merged_titles` keys 'čl. 10#2' (the second article of that number). On the runner, /tmp is a tmpfs with a per-user quota that earlier sessions' caches had filled; the gazette cache went to ~/.cache instead.

The agencies' many other decisions (reporting forms, fees, temporary COVID-19 and flood measures, microcredit, leasing and factoring
companies, restructuring) are not main implementing bylaws of the bank laws in the sense of the roadmap and are not listed.

## Health insurance laws (MH-123)

Roadmap phase 4, health insurance sweep, stage 1: the laws on health insurance and the health care laws (which set the
rights to health care that insurance pays for) at every level that has them; the bylaws are MH-124. Recipe:
`scripts/corpus/health_insurance.py` (the FBiH Zakon o zdravstvenom osiguranju: `scripts/corpus/fbih_health_insurance.py`, MH-340; the RS Zakon o obaveznom zdravstvenom osiguranju: `scripts/corpus/rs_health_insurance.py`, MH-341; the RS Zakon o zdravstvenoj zaštiti: `scripts/corpus/rs_health_care.py`, MH-342). Searched on 2026-12-16: the Federal Ministry of Health's law pages
(`fmoh.gov.ba/zakoni/<n>/<slug>`, n = 3 … 24; 1, 2 and 25–30 answer 404), the RS Health Insurance Fund's list of laws
(`zdravstvo-srpske.org/propisi-i-dokumenti/propisi/zakoni/`), the National Assembly of RS's adopted laws (`combine=zdravstvenom
osiguranju`), the Brčko Assembly's register and the act lists of Službeni glasnik BiH 2009–2026, Službene novine FBiH 2010–2026
and Službeni glasnik Republike Srpske 2022–2026 (`gazette_toc.py --match "ZDRAVSTVEN…"`). The FBiH Health Insurance and
Reinsurance Institute (zzofbih.ba) posts no law texts; the Brčko Health Insurance Fund's site was not found. Health is a matter of the
entities and Brčko District: **the state has no health insurance or health care law** (the act lists of Službeni glasnik BiH 2009–2026, `--match ZDRAVSTVEN`, list no such law; issues whose page lists no act and whose PDF was not conclusive, 0–5 a year, are not covered). They list state bylaws for MH-124: the Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata međunarodna zaštita u Bosni i Hercegovini (Ministry for Human Rights and Refugees, 16/17, Pravilnik o dopuni 17/26; an earlier Pravilnik of 54/10).

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o zdravstvenom osiguranju (30/97, 7/02, 70/08, 48/11, 36/18, 61/22) | Federal Ministry of Health, `/zakoni/4/zakon-o-zdravstvenom-osiguranju`: PDFs of the law and each amending act under `/uploads/files/`. 30/97 (`Zakon_o_zdravstvenom_osiguranju-30_97_1.pdf`) is the gazette pages 653–667 in the old YU font (`^lan`, `[`, `~`, and `‘` for ž, which `yu_font.py` does not map; Bosnian text, then Croatian from 'Članak 1.'); 7/02 and 70/08 are retyped (70/08 in its Croatian version, 'Ď' for đ); 48/11 and 61/22 are whole gazette pages with other acts (48/11 in the YU font); the text layer of 36/18 is broken (Cyrillic in fragments). **Amending acts taken from the Government's registers** (Bosnian): old register `2002/zakoni/zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20zdravstvenom%20osiguranju_bos.htm` (7/02), `2008/zakoni/27bos.htm` (70/08), `2011/zakoni/15bos.html` (48/11), `2018/zakoni/10.htm` (36/18); new register `/bs/34-zakon-o-izmjeni-i-dopunama-zakona-o-zdravstvenom-osiguranju` (61/22, register 2022). The Ministry's 7/02 agrees with the register on the clauses compared. No official consolidated text found; act lists 1997–2026 show these five amending acts only (issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 unchecked) | **Ingested** (MH-340), consolidated by hand with `scripts/corpus/fbih_health_insurance.py` (61 edits) |
| fbih | Zakon o zdravstvenoj zaštiti (46/10, 75/13) | Federal Ministry of Health, `/zakoni/3/zakon-o-zdravstvenoj-zastiti`: `zakon_o_zdravstvenoj_zastiti_46-10 (1).pdf` (retyped, text layer; fonts map č, Č, ž, Ž, đ to 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' and the bullet to U+F0B7, as the Ministry's copy of the infectious diseases law, MH-283; the footnote 'Zakon objavljen 02.08.2010.godine' is drawn inside čl. 3), `ZZZ_75_13.pdf` (gazette pages 3–4 of 75/13: Serbian, Bosnian and Croatian versions one after another). The act lists 2010–2026 show 46/10 and 75/13 only (hits for the Zakon o zdravstvenom osiguranju: 48/11, 36/18, 61/22, as on the Ministry's page; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 unchecked) | **Ingested**, 75/13 applied (1 edit) |
| rs | Zakon o obaveznom zdravstvenom osiguranju (93/22, 132/22, 67/26) | National Assembly adopted texts (Latin; ZIP): `/la/akti/usvojeni-zakoni/zakon-o-obaveznom-zdravstvenom-osiguranju` (93/22, DOCX, 118 articles), `zakon-o-izmjenama-i-dopunama-zakona-o-obaveznom-zdravstvenom-osiguranju` (132/22, DOCX, 19 articles) and `…-0` (67/26, .doc, 42 articles). Gazette PDFs on the Health Insurance Fund's list: 93/22 (`/wp-content/uploads/2025/12/Zakon-o-obaveznom-zdravst_siguranju-22.pdf`) and 132/22 (`2022-132_dopune-ZOO.pdf`: three pages of the issue that **do** hold the amending law, between other acts) in a font with Cyrillic on shifted code points (`shifted_cyrillic.py`, which this file extended by Ћ), 67/26 (whole issue, clean Cyrillic). The two decisions of the Assembly published with 132/22 (retroactive effect of čl. 114a; early entry into force) are on the Assembly's list 'Odluke'. Act lists 2022–2026 show no other amending act | **Ingested** (MH-341), consolidated by hand with `scripts/corpus/rs_health_insurance.py` (159 edits, every inserted text checked against adopted text and gazette page) |
| rs | Zakon o zdravstvenoj zaštiti (57/22, 62/25, 59/26) | National Assembly adopted texts (ZIP; `combine=zdravstvenoj zaštiti`): `/la/akti/usvojeni-zakoni/zakon-o-zdravstvenoj-zastiti-0` (57/22, Latin DOCX, 229 articles), `zakon-o-izmjenama-i-dopunama-zakona-o-zdravstvenoj-zastiti-0` (62/25, Latin .doc, 75 articles) and `zakon-o-izmjeni-i-dopunama-zakona-o-zdravstvenoj-zastiti` (59/26, Cyrillic DOCX stored under `…/akti/javna_rasprava/`, 4 articles; the list's other two entries are the repealed law 106/09 and 44/15). Gazette PDFs on the Health Insurance Fund's list, clean Cyrillic text layer: 57/22 (`/wp-content/uploads/2026/03/2022-057_Zakon-o-ZdrZastiti.pdf`), `/2025/12/Izmjene_i_dopune_Zakona_o_zdravstvenoj_zastiti_65-25_compressed.pdf` (named '65-25' but pages 29–37 of **62/25**, 18.7.2025, by its running headers) and `/2026/12/Zakon-o-izmjeni-i-dopunama-Zakona-o-zdravstvenoj-zastiti.pdf` (59/26). The adopted DOCX of 57/22 drops 16 item numbers and differs from the gazette in 20 words, 6 punctuation marks and 23 capitalisations (corrected); act lists 2022–2026 show no other amending act (issues 2022/116, 2024/074, 104 unchecked) | **Ingested** (MH-342), 62/25 and 59/26 applied (215 edits) |
| brcko | Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine (19/20 prečišćeni tekst, 14/24) | Assembly register, folder 'Zakon o zdravstvenom osiguranju Brc--ko Distrikta BiH': the official consolidated text 19/20 ('precisceni tekst 07B19-20 …', of the 2002 law, cited there as '01/03', and 7/02, 19/07, 2/08, 34/08, 34/19) and 14/24 ('08B14 -24 …'), text layer with proper Unicode | **Ingested**, 14/24 applied (4 edits) |
| brcko | Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine (5/23 prečišćeni tekst, 7/23, 31/24, 38/26) | Assembly register, folder 'Zakon o zdravstvenoj zas--titi Brc--ko Distrikta BiH': the official consolidated text 5/23 (of 38/11 … 16/20) and 7/23, 31/24, 38/26 (adopted 2 December 2026); also the earlier consolidated text 52/18 and 50/18, 34/19, 16/20, which 5/23 includes. Some article titles are on the line of the first paragraph in the text layer ('(Izjava) Direktor …') | **Ingested**, 7/23, 31/24, 38/26 applied (16 edits) |

## Health insurance bylaws (MH-124)

Roadmap phase 4, health insurance sweep, stage 1b: the main implementing bylaws of the health insurance laws, at most
about twelve acts. Recipe: `scripts/corpus/health_insurance_bylaws.py` (the build of `labour_bylaws.py`). Searched on
2026-12-16: the RS Health Insurance Fund's page 'Propisi → Pravilnici' (`zdravstvo-srpske.org/propisi-i-dokumenti/propisi/pravilnici/`;
the page answers scripts with an empty body, its HTML is read through the WordPress API, `/wp-json/wp/v2/pages/25979`; the
site's PDFs and API answers are cut at 4 096 bytes when fetched with curl from the runner, but not with Python's urllib),
the Federal Ministry of Health's pages (`fmoh.gov.ba`, 'Lista zakonskih i podzakonskih akata' and the law page
`/zakoni/4/zakon-o-zdravstvenom-osiguranju`), the FBiH Health Insurance and Reinsurance Institute's documents
(`zzofbih.ba/dokumenti-zavoda/`, `/ostali-dokumenti/`), and the act lists (`gazette_toc.py`) of Službeni glasnik BiH
2009–2026 (`--match ZDRAVSTVEN`), Službene novine FBiH 2008–2026 (health insurance, basic package, co-payment, sick-leave
pay) and Službeni glasnik Republike Srpske 2023–2026 (health insurance, participacija, spriječenost, zdravstvenu zaštitu,
medical devices and rehabilitation, treatment outside RS).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata međunarodna zaštita u BiH (Ministry for Human Rights and Refugees; Zakon o azilu čl. 78, 81) | Službeni glasnik BiH 16/17, Pravilnik o dopuni 17/26 (it repealed 54/10) | sluzbenilist.ba act pages | **Ingested** (14 articles), 17/26 applied (1 edit) |
| rs | Правилник о поступку остваривања права на здравствену заштиту у Републици Српској (Minister; čl. 28 st. 3) | 53/25, 105/26 | Fund's gazette pages (text layer) | **Ingested** (26), 105/26 applied (8 edits) |
| rs | Правилник о висини и начину плаћања партиципације (Minister; čl. 49 st. 5) | 112/25, 85/26 | Fund's gazette pages | **Ingested** (17), 85/26 applied (3 edits) |
| rs | Правилник о поступку утврђивања привремене спријечености за рад (Fund's Management Board; čl. 76 st. 5) | 82/26 (it repealed 15/26) | Fund's gazette pages | **Ingested** (25) |
| rs | Правилник о поступку обављања контроле извршавања закључених уговора и поступку заштите права осигураних лица (Minister; čl. 47 st. 4) | 58/24 | Fund's gazette pages | **Ingested** (15) |
| rs | Правилник о условима и поступку за обезбјеђивање медицинских средстава (Fund's Management Board; čl. 44 st. 12) | 14/25, 20/25 (correction of a form), 28/26 | Fund's gazette pages | **Ingested** (58), 28/26 applied (6 edits); the list and price list of devices not ingested |
| rs | Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације (Fund's Management Board; čl. 43 st. 7) | 69/24, 53/26 | Fund's gazette pages | **Ingested** (20), 53/26 applied (7 edits); Прилог 1–2 in the 53/26 version and as first published in 69/24 (MH-467) |
| rs | Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству | 106/23 (act lists 2024–2026: no amendment) | Fund's PDF `2025/12/2023-106_Pravilnik.pdf`: 17 scanned pages, no text layer | **Ingested in MH-425** (transcribed by hand; see MH-416 below) |
| rs | Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице | 48/23, 72/23, 11/24, 52/25, 102/25 | Fund's PDFs: 48/23 and 72/23 have a text layer whose Cyrillic is not decoded (neither `pdf_text.py` nor `font_cmap.py` reads it); 11/24, 52/25, 102/25 read | Not ingested; see MH-395 below |
| rs | Упутство о садржају медицинске и финансијске документације за поврат исплаћене накнаде плате и новчане накнаде; Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања; Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова | 15/26, 82/26; 48/24; 44/23, 98/26 | Fund's gazette pages | MH-395 below: the instruction and 48/24 ingested; 44/23 not readable |
| rs | Правилник о основима за закључивање уговора са даваоцима здравствених услуга у 2026. (97/25, 6/26, 34/26) и 2027. години (99/26); Одлука о специјалистичко-консултативној здравственој заштити … (96/25); the Fund's internal information-security rulebook and policy | — | Fund's page | Not ingested: yearly contracting rules and internal acts, not rules on the insured's rights |
| fbih | Odluka o utvrđivanju osnovnog paketa zdravstvenih prava (Parliament, 21/09); Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja (Federal Ministry; dopuna 20/19; the base act is not in the act lists 2008–2026, so older); Naredba o standardima i normativima zdravstvene zaštite iz obaveznog zdravstvenog osiguranja (82/14, 107/14, 58/18, 1/26); Pravilnik o obimu prava na biomedicinski potpomognutu oplodnju na teret sredstava obaveznog zdravstvenog osiguranja (50/20, 21/22, 78/22); Sporazum o načinu i postupku korištenja zdravstvene zaštite van područja kantonalnog zavoda (Institute; amendments 14/17, 88/18, 27/22, 94/24, 2/26); Odluka o listi lijekova obaveznog zdravstvenog osiguranja (Government, 91/26 the latest) | Službene novine FBiH (act lists) | **No free official text found**: the gazette texts need a subscription; the Federal Ministry's list of acts names only the law, and its infertility page posts the rulebook financed from the Federation budget (a different act); zzofbih.ba posts the Institute's own decisions (co-financing, reimbursement of medicines, tariff) and the contribution-registration rulebook, not these | MH-395 below: 31/02 with 20/19 ingested; 21/09 and the Naredba found (MH-400, MH-401); 21/09 ingested (MH-400); the Naredba ingested with 107/14 and 58/18 (MH-401), moved to its Bosnian text and 1/26 applied (MH-411) |
| brcko | Bylaws of the Zakon o zdravstvenom osiguranju Brčko distrikta (Government and Fund) | Službeni glasnik Brčko distrikta | bdcentral.net, which publishes the gazette, does not answer from the runner (2026-12-16, as in MH-257, MH-308); the Assembly register holds laws; no site of the Brčko Health Insurance Fund resolves (`fzobd.ba`, `fzo-bd.ba`) | Not available |
## Health insurance bylaws, part 2 (MH-395)

The rest of MH-124 (above). Recipe: `scripts/corpus/health_insurance_bylaws.py`, extended. Searched on 2026-12-16: the RS
Fund's page 'Propisi → Pravilnici' (WordPress API, as in MH-124; PDFs fetched with Python's urllib), the Wayback Machine
(CDX of the Fund's old folders `zdravstvo-srpske.org/files/` and `/images/`, 3 274 and 134 PDF captures, and of the RS
Ministry of Health and Social Protection's folders `vladars.net|vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mzsz/`, 334 and 203),
web searches for the FBiH acts, which found the gazette pages that the **Uprava za inspekcijske poslove Županije
Zapadnohercegovačke** (the inspection authority of West Herzegovina Canton) posts on `uip-zzh.com/zakoni-detaljno?id=5`
('Legislativa → Inspektorat zdravstva i veterinarstva'; files `/Datoteke/Legislativa/5_<date>_<name>.pdf`, PDFium copies of
the gazette pages with a text layer) and the Sarajevo Canton Ministry of Health's files (`mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/`),
and the act lists of Službeni glasnik Republike Srpske 2023–2026 (`gazette_toc.py --gazette rs`, patterns for standards and
norms, refund, insured status, treatment outside RS and the medicines list; complete except issues 2024/074 and 104, which
list no act) and of Službene novine FBiH 2002–2007 (`--match "OSTVARIVANJA PRAVA IZ OBAVEZNOG" --match "OSNOVNOG PAKETA"`;
2008–2026 were read in MH-124).

The RS act lists give the dates: 44/23 (16. 5. 2023), 48/23 (1. 6. 2023), 51/23 (9. 6. 2023, a rulebook of the same title as
106/23), 72/23 (15. 8. 2023), 106/23 (8. 12. 2023), 113/23 and 36/24 (the refund instruction 15/26 repealed),
11/24 (2. 2. 2024), 48/24 (6. 6. 2024), 52/25 (20. 6. 2025), 102/25 (20. 11. 2025), 15/26 (23. 2. 2026), 82/26 (2. 9. 2026),
98/26 (20. 10. 2026).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Упутство о садржају медицинске и финансијске документације за поврат исплаћене накнаде плате и новчане накнаде (director of the Fund; čl. 87 st. 6) | 15/26, 82/26 | Fund's gazette pages (text layer) | **Ingested** (16 points, stored as `čl. 1`–`čl. 16`); 82/26 replaces annexes only |
| rs | Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања (Minister; čl. 45 st. 5) | 48/24 (it repealed 18/11, 83/11, 76/12, 14/14) | Fund's gazette pages (text layer) | **Ingested** (42); annexes 1–20 not ingested |
| rs | Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице | 48/23, 72/23, 11/24, 52/25, 102/25 | Fund's PDFs of 48/23 and 72/23 were printed with 'Microsoft: Print To PDF': the Cyrillic letters are drawn as vector outlines and are not text at all (only Latin letters, digits and punctuation are text, with a /ToUnicode map), so neither `pdf_text.py`, `font_cmap.py` nor `shifted_cyrillic.py` can read them. The Fund's old folder has captures of the same file names (2024-05, of about the same size, not downloaded; 2024-11, cut at 1 MiB) and `Pravilnik-o-postupku-utvrdj-svojstva-osig-lica_vodj-podataka-u-mat_evidenciji-i-EZK.pdf` (capture 2023-05-05), which is the Fund's **draft** (ПРИЈЕДЛОГ, March 2023), not the published text. The Ministry's archived folders hold no copy | **Ingested in MH-416** (48/23 and 72/23 transcribed by hand from renderings, below) |
| rs | Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству | 106/23 | Fund's PDF (17 scanned pages, no text layer; the old folder's capture of 2024-05 is of about the same size, that of 2024-11 is cut at 1 MiB); no other copy found | **Ingested in MH-425** (MH-416 found it a traced scan that renders cleanly; transcribed by hand, below) |
| rs | Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова | 44/23, 98/26 | Fund's PDF of 44/23 (`2025/12/2023-044_Pravilnik-lijekovi_liste.pdf`) is a 'Print To PDF' file like 48/23 (Cyrillic drawn as outlines); the old folder's `Pravilnik-o-postupku-stavljanja-promjeni-statusa-ili-brisanju-lijekova.pdf` is the March 2023 draft; 98/26 reads cleanly | **Ingested in MH-416** (44/23 transcribed by hand from renderings, below) |
| fbih | Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja (Federal Minister; čl. 35 st. 4, čl. 122) | 31/02, 20/19 | uip-zzh.com: 31/02 gazette pages (Bosnian only; old YU font, decoded by `yu_font.decode`; the text layer splits words, e.g. 'med i cine', corrected and listed in `meta.json`) and the 20/19 page (Serbian, Bosnian, Croatian; Unicode) | **Ingested** (42 + čl. 38a), 20/19 applied (1 edit) |
| fbih | Odluka o utvrđivanju osnovnog paketa zdravstvenih prava (Parliament; čl. 35 st. 2 of the law) | 21/09 | uip-zzh.com: the gazette pages, **Croatian version only** (13 pages, YU font; the text layer splits many words: 'provo - đenje', 'aktiv nosti', 'pro gram', 'rehab ilitacija'); mz.ks.gov.ba: a retyped Bosnian copy (Word, 20 pages, the Ministry's file `Odluka o utvrdjivanju Osnovnog paketa slnFBiH21-09.pdf`) that is not a gazette page. The decision is divided into points I.–XX. with annexes (the list of orthopaedic aids, the cost estimate) | **Ingested** (MH-400): the Croatian gazette text, 20 points stored as `čl. I`–`čl. XX`, 87 corrections of words the text layer splits or joins (each listed in `meta.json`) and checked against the Bosnian copy, which differs in language only; pp. 6–13 of the PDF are the annexes as scanned images (Prilog 1, the list of orthopaedic and other aids; Prilog 2, the cost estimate), not ingested; the act lists 2009–2026 show no amending act (six issues not conclusive, listed in `meta.json`) |
| fbih | Naredba o standardima i normativima zdravstvene zaštite iz obaveznog zdravstvenog osiguranja u Federaciji BiH (Federal Minister; čl. 35 st. 4) | 82/14, 107/14, 58/18, 1/26 | uip-zzh.com: 82/14 (pp. 36–52: the end of the Bosnian annex, the whole **Croatian** text with Prilog 1, the Serbian text to point IX) and 107/14 (p. 73, Croatian and Serbian, Unicode); its '58/18' file is one page of another act (a decision of the Federal Ministry of Agriculture on the veterinary medicines commission). **mz.ks.gov.ba** (Sarajevo Canton Ministry of Health, 'Propisi ministarstva'): 82/14 gazette pp. 20–36 with the whole **Bosnian** text (`files/2023-08/naredba_plava_knjiga.pdf`, text layer), 107/14 (`nomenklatura.pdf`) and 58/18 (`microsoft_word_-_broj058_stand_i_normat.pdf`), no 1/26. zzjzfbih.ba (FBiH Institute of Public Health): all of 107/14 (pp. 73–74 in three languages and Prilog 2). fmoh.gov.ba: 58/18 (`images/federalno_ministarstvo_zdravstva/novosti/dokumenti/Naredba_standardi_58_18.pdf`, pp. 21–37, three languages and the new Prilog 1). **1/26** (9. 1. 2026): found by MH-411 on **dztuzla.ba** (JZU Dom zdravlja Tuzla, a public health centre; news page 'Novi standardi i normativi u Federaciji Bosne i Hercegovine', `wp-content/uploads/2026/02/Standardi-i-normativi-iz-obaveznog-zdravstvenog-osiguranja-FBIH.pdf`): gazette pp. 106–133 as a **scan with no text layer** (Canon compact PDF: CCITT text masks over a JPEG background), holding the end of the Serbian text, the whole Bosnian text (pp. 106–107) and the new Prilog 1 and 2, not the Croatian text. Searched without result for 1/26 (MH-401 and MH-411): uip-zzh.com; fmoh.gov.ba (the news posts of December 2025 to May 2026, the list of acts, the law's page; in MH-401 also the Wayback Machine's captures of its `uploads/` and `images/` folders; the Wayback Machine was offline on 2026-12-16 during MH-411); mz.ks.gov.ba; zzjzfbih.ba; the cantonal health insurance institutes zzotk.ba (Tuzla: 'Pravni propisi', contracting and planning 2026, WordPress media search), zzofbih.ba (FBiH Institute for Health Insurance and Reinsurance: 'Dokumenti zavoda', 'Ostali dokumenti', media search), zzousk.ba (Una-Sana), zzobpk.ba (Bosnian-Podrinje), zzo.ba (Herzegovina-Neretva) and zzohbz.ba (Canton 10); the institutes of Zenica-Doboj, Central Bosnia, Posavina, West Herzegovina and Sarajevo Canton have no site found by web search or DNS (zzoks.ba does not resolve); web searches | **Ingested** (MH-401, Croatian; moved to the **Bosnian** text by MH-411): points I.–XVII. as `čl. 1`–`čl. 17`, with 107/14, 58/18 and 1/26 applied (16 edits; 1/26 transcribed from the scan, applies from 1. 1. 2027); Prilog 1 and 2 not ingested |
| fbih | Sporazum o načinu i postupku korištenja zdravstvene zaštite van područja kantonalnog zavoda (amendments 14/17, 88/18, 27/22, 94/24, 2/26) | Službene novine FBiH | Not on uip-zzh.com, mz.ks.gov.ba or the cantonal institutes' sites found by web search; 31/02 čl. 5 cites the agreement of the cantonal institutes as 41/01 | **No free official text found** |
| brcko | Bylaws of the Zakon o zdravstvenom osiguranju Brčko distrikta | Službeni glasnik Brčko distrikta | bdcentral.net timed out again (https) and gave 'no route to host' (http), 2026-12-16 | Not available |

## Health insurance bylaws, part 3 (MH-416)

The three RS rulebooks part 2 (MH-395) could not read. Searched again on 2026-12-16: the Fund's page 'Propisi → Pravilnici'
(WordPress API) holds the same files; the Wayback Machine's captures of the Fund's old folder `files/dokumenti/` hold only the
March 2023 drafts (ПРИЈЕДЛОГ) of 44/23 and 48/23, with a text layer, and the Fund's 2017 rulebook on treatment outside RS
(58/17); the National Assembly and the Government do not publish the Fund's or the Ministry's rulebooks. No readable official
copy exists, so the acts were transcribed by hand:

- **44/23, 48/23, 72/23** ('Microsoft: Print To PDF'): the Cyrillic letters are vector outlines, but digits, Latin letters
  and punctuation are text in embedded TrueType fonts. `scripts/corpus/render_outlines.py --text` (MH-416) draws both, so a
  page renders complete; the transcriptions are in `scripts/corpus/transcribed/`, and `scripts/corpus/check_transcription.py`
  checks on every build that their digits, Latin letters and punctuation are, in order, the PDF's text layer (a line-end
  hyphen may be dropped). The Cyrillic letters were proofread against the drafts (word differences checked again on the
  rendering: one slip found and fixed in 44/23). Since MH-455 they are machine-checked too: the Fund's copies are set in
  the font of 71/23 and 49/23 (MH-414, MH-447), so `scripts/corpus/outline_text.py` reads them glyph by glyph with a glyph
  table per file (`scripts/corpus/outline_glyphs/`: the 49/23 table plus the shapes it lacks, labelled from drawings; 48/23
  is printed scaled on a Letter page, so 39 of its letters round to a size one unit off), and every build compares that
  reading with the transcription word by word from the enacting sentence to the 'Број:' line
  (`check_transcription.cross_check`). The comparison found no letter read differently (3 125, 4 791 and 301 words);
  the only differences are artefacts of the reader, listed with their reasons in each act's notes (a hyphen at a line
  end in '11/06-505-63-3/23' and in '“e-beba”', where the page cannot tell a hyphenated word from a hyphen the word has
  and the transcription keeps 'e-beba'; the letter-spaced title 'П РАВИЛНИК', which the reader closes up since MH-461).
- **106/23**: not a bitmap scan but a scan traced to filled vector paths, with a white page background as the first fill;
  `render_outlines.py` now skips white fills and renders it cleanly. No text at all, but MH-455 found that its paths
  repeat letter by letter (26 435 fills on the act's pages, 280 distinct shapes, none shared with the font of 49/23).
  Since MH-461 it is machine-checked: `outline_text.py` reads it with a glyph table of its own
  (`scripts/corpus/outline_glyphs/rs-pravilnik-o-lijecenju-izvan-rs-106-23.json`, 195 shapes labelled from drawings;
  digits and punctuation are outlines too, and '(' / ')' and '“' / '”' share a shape, told apart by where the path
  starts), taking word spaces from the gaps alone on a page with no text layer, and every build compares that reading
  with the transcription word by word from the enacting sentence to 'Број: 11/06-505-186/23'. All 3 651 words agree,
  letters, digits, punctuation and case, except two line breaks after 'и/' ('и/ или' read for 'и/или', čl. 8 st. 1 and
  čl. 10 st. 2), listed as artefacts of the reader: the transcription is unchanged.
  Transcribed in MH-425 from column crops (the gazette pages sit scaled on Letter pages with mirrored margins: columns
  at x 52–266 and 279–493 on odd gazette pages, 65–279 and 292–506 on even ones; rendered at scale 3.5), every column
  proofread a second time at scale 5 and the two printing slips kept ('из ст 1. и 2.', 'Иноообразац') confirmed at
  scale 10–12. No copy to compare with: the Fund's 2017 file on the Wayback Machine (`files/dokumenti/2017_058_izvan_RS_.pdf`)
  is the amending rulebook 58/17, which shares no sentence with 106/23, no copy of 51/23 (the rulebook it repealed) was
  found, and the Fund's WordPress media hold only the proposal form of Прилог 2 and the lists of contracted institutions.
  The act lists 2023–2026 (`gazette_toc.py --gazette rs --match "LIJECENJA IZVAN|ODOBRAVANJA LIJECENJA|ZDRAVSTVENE ZASTITE
  U INOSTRANSTVU"`) list only 51/23 and 106/23: no amending act.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице | 48/23, 72/23, 11/24, 52/25, 102/25 | Fund's PDFs; 48/23 (pp. 20–26) and 72/23 (p. 23) transcribed, 11/24, 52/25, 102/25 text layer | **Ingested** (38 articles; 72/23 and 52/25 applied, 3 edits; 11/24 and 102/25 replace forms only); forms not ingested |
| rs | Правилник о поступку стављања, промјени статуса или брисању лијекова са листе лијекова и програма лијекова | 44/23, 98/26 | Fund's PDFs; 44/23 (pp. 39–42) transcribed, 98/26 text layer | **Ingested** (22 articles; 98/26 replaces čl. 4); form Прилог 1 not ingested |
| rs | Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству | 106/23 | Fund's PDF (traced scan, pp. 15–31); the rulebook pp. 15–19 transcribed (MH-425) | **Ingested** (29 articles); Прилог 1 (list of services, pp. 19–29) and the forms Прилог 2–3 (pp. 30–31) not ingested |

## Health insurance bylaws, repealed rulebook on medical rehabilitation (MH-447)

The RS Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације 49/23, which 69/24 repealed and still
applies to requests on proposals issued before 69/24 (its čl. 16 and 17; BIH-0156). Searched on 2026-12-17: the Fund's
page 'Propisi → Pravilnici' (WordPress API, page 25979) and media library (`/wp-json/wp/v2/media?search=…`) hold only 69/24,
53/26, the forms and an information leaflet ('Pravo-na-rehabilitaciju_2023.pdf', not the act). The Wayback Machine's CDX
listing of the Fund's old site (`www.zdravstvo-srpske.org/files/*`) holds the March 2023 draft
(`files/dokumenti/Pravilnik-o-uslov-i-postup-za-obezbjedj-med-rehabilitacije.pdf`, ПРИЈЕДЛОГ, text layer), the gazette pages
of 69/24 (`images/Pravilnik_o_uslovima_i_postupku_za_obezbjeđivanje_medicinske_rehabilitacije.pdf`), the rulebooks of 2018
and 2020–2021 it replaced (`files/regulativa/osig/2018_017_pravilnik_rehabilitacija.pdf`, `files/dokumenti/2020-106-pravilnik_rehab.pdf`,
`2021-9_rehab.pdf`), and **issue 49/23 itself, `files/dokumenti/2023-049_Pravilnik-med-reh.pdf`** (capture of 13 May 2024, the
whole issue, 15 pages; the live URL answers 404). The Fund printed it with 'Microsoft: Print To PDF' like 44/23 and 48/23
(MH-416): Cyrillic letters are vector outlines. Being set in the font of 71/23, it is read glyph by glyph by
`scripts/corpus/outline_text.py` with a table taken from 71/23's (MH-414) plus 11 shapes, not transcribed by hand
(`health_insurance_bylaws.py`). Other 2023 issues on the same path (`2023-043_Pravilnik-bolovanje.pdf`,
`2023-049_Pravilnik-med-sredstva_.pdf`, `2023-050_…`) may be read the same way. The act lists of Službeni glasnik Republike
Srpske 2023–2024 list no act amending 49/23.

The annexes of 49/23 (MH-467, 2026-12-17): the same file holds them **complete**, Прилог 1 (the List) from under the
signature on the PDF's page 5 to page 15 (gazette pp. 8–18) and Прилог 2 (the proposal form) on page 15, before the next act;
MH-447 read only the act (it stops at y = 350 on page 5). Their Cyrillic is outlines like the act's (the glyph table had all
but 3 bold shapes of the group titles, added in MH-473); the ICD codes, Latin names and digits are text. They are read glyph
by glyph by `scripts/corpus/rs_rehabilitation_annexes_49_23.py` (cells from the stroked table rules; MH-473), entries
`Prilog 1` and `Prilog 2`, and compared word by word with the draft annexes below. No other official copy
with a text layer was found: the Fund's current site posts only 69/24 and 53/26 with their annexes; the old site's CDX listing
holds the draft annexes of March 2023 (`files/dokumenti/Prilog1-Lista-bolesti-stanja-i-posljedica-povreda-za-koje-se-obezb-med-rehabilitacija.pdf`,
`files/dokumenti/Prilog2-Prijedlog-za-obezbjedjivanje-med-rehabilitacije.pdf`, captures of 5 May 2023, posted with the draft
rulebook, so a draft, not the adopted text) and a separate proposal form (`files/dokumenti/Prijedlog-za-obezbjedjivanje_med-rehabilitacije.pdf`,
capture of 21 February 2024, a Fund form, not a gazette page); the gazette's own issue PDFs need a login.
The annexes of 69/24 as first published and as replaced by 53/26 (its čl. 1 and 2) are on the gazette pages the Fund posts for
69/24 (pp. 9–17) and 53/26 (pp. 24–36), both with a text layer; `scripts/corpus/rs_rehabilitation_annexes.py` reads them
(entries `Prilog 1`, `Prilog 2`, `Prilog 1 (69/24)`, `Prilog 2 (69/24)`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о условима и поступку за обезбјеђивање медицинске рехабилитације | 49/23 (repealed by 69/24 from 14. 8. 2024) | Fund's old site, Wayback capture of `files/dokumenti/2023-049_Pravilnik-med-reh.pdf`; read by `outline_text.py` (PDF pp. 1–5) and `rs_rehabilitation_annexes_49_23.py` (PDF pp. 5–15) | **Ingested** (21 articles; MH-447); Прилог 1 (list, 60 rows) and Прилог 2 (proposal form) from the same file (MH-473) |

## Property and inheritance laws (MH-135)

Roadmap phase 4, inheritance and property sweep, stage 1: the laws on real rights (stvarna prava), inheritance and land
registers at every level that has them; the bylaws are MH-136. Recipe: `scripts/corpus/property.py`. Searched on
2026-12-16: the Brčko Assembly's register, the Government of FBiH's old register (`fbih_register.py list`, 2002–2018) and its
newer yearly registers (2022), the National Assembly of RS's adopted laws (`combine=stvarnim pravima`, `nasljeđivanju`,
`premjeru i katastru`, `zemljišnim knjigama`) and the act lists of Službene novine FBiH 2002–2026 and Službeni glasnik
Republike Srpske 2008–2026 (`gazette_toc.py --match "STVARNIM PRAVIMA" --match NASLJE --match "ZEMLJISNIM KNJIGAMA"`, for RS also
`NASLE`, `PREMJERU I KATASTRU`). Real rights, inheritance and land registers are matters of the entities and Brčko District: **the state has no such law** (the act lists of Službeni glasnik BiH 2009–2026, `--match "STVARNIM PRAVIMA" --match NASLJE --match "ZEMLJISNIM KNJIGAMA" --match VLASNI`, list none; the hits are laws on intellectual property, 40/26, and decisions on the property of the former SFRY; issues whose page lists no act and whose PDF was not conclusive, 0–13 a year, are not covered).

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o stvarnim pravima (66/13, 100/13) | Government register, `/bosanski/zakoni/2013/zakoni/26bos.html` (Bosnian) and `40bos.html` (100/13). The Bosnian page prints 31 sub-titles as HTML lists (`<ol start="2" type="1">`) whose numbers and letters are not text, some lists with no number at all; the Croatian page (`26hrv.html`) prints them as text, and its labels are used (`property.py`, `FBIH_PROPERTY_LABELS`). The page breaks lines inside sentences (`<br>`). The act lists show no other amending act; a 2016 Government working body to analyse the law (48/16) | **Ingested**, 100/13 applied (3 edits) |
| fbih | Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine (80/14) | Government register, `/bosanski/zakoni/2014/zakoni/43.htm` (Croatian: `43h.htm`). Titles above 'Član N.'; the nesting DIO › 'II.' › 'A.' › '1. CAPITALS' › 'a)' is repaired in `property.py` (`fbih_inheritance`). Bylaws for MH-136 in the act lists: Pravilnik o načinu vođenja registra testamenata i drugih nasljednopravnih poslova u FBiH (Federal Ministry of Justice, 23/15) and an instruction on it (18/16) | **Ingested** (no amending act) |
| fbih | Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine (19/03, 54/04, 61/22) | Government register, `/bosanski/zakoni/2003/zakoni/11bos.htm` and `2004/zakoni/37bos.htm` (54/04); 61/22 from the newer register, item 33 of 2022 (`/bs/33-zakon-o-dopuni-zakona-o-zemljisnim-knjigama-federacije-bosne-i-hercegovine`; the yearly page lists it as item 34 with no link). The High Representative's decision imposing the law (58/02) is in the act lists; the Parliament's law 19/03 replaced it. The page keeps the gazette's line-end hyphens with a space ('zemljišno- knjižni'), kept | **Ingested**, 54/04 and 61/22 applied (3 edits) |
| rs | Zakon o stvarnim pravima (124/08, Ispravka 3/09, 58/09, 95/11, 60/15, 18/16 – U-27/14, 107/19, 1/21 – U-5/20, 119/21 – U-105/20, 21/26) | National Assembly ZIPs for 124/08 (.doc), 95/11 (.doc holding two texts: of 13 September 2011, number left blank, then of 2 June 2011, 01-887/11), 107/19 (DOCX) and 21/26 (.doc); the pages of 58/09 and 60/15 link no file but **print the law's text on the page** (HTML, `fetch_act.lines_of`). **Gazette pages** (MH-404): the Republička uprava za geodetske i imovinsko-pravne poslove (rgurs.org, 'Zakonska regulativa' > 'Zakoni') posted 'Закон о стварним правима са измјенама и допунама' (`/uploads/laws/60_1. …pdf`), one PDF with a text layer holding the gazette pages of 124/08, the Ispravka 3/09, 58/09, 95/11, 60/15 and 107/19, all the Cyrillic edition (124/08, 3/09 and 58/09 in the Cyrillic YU font 'CirTimes New Roman', read as Latin by `yu_font.decode` for the comparison with the Assembly's Latin text and as Cyrillic by `yu_font.cyrillic_paragraphs` for the act's Cyrillic text, MH-412); rgurs.org does not answer from the runner, so it is read from the Wayback Machine (captures 2023–2025, one digest). Its older site had 124/08 and 95/11 alone in a RAR (`/dokumenti/zakoni/Zakon o stvarnim pravima.rar`, the same text). The Wayback CDX search of rgurs.org lists both (the CDX API was offline for part of 2026-12-16); look there first for other RS property and cadastre acts (it also holds older gazette issues, `/text/Sluzbeni_glasnik_RS_broj…pdf`). Before MH-404 the base was compared only with the Ministry of Justice's Cyrillic copy of the adopted text (vladars.net, `/mpr/Documents/`, Wayback; FAOLEX has the same PDF). The 95/11 page prints the text of 13 September 2011 (Broj: 01-1342/11). Decisions of the Constitutional Court of RS read as PDFs (`ustavnisud.org/database/pdf/U-27_14.pdf`, `U-5_20.pdf`, `U-105_20.pdf`; the site's search answered 'Održavanje sajta'). No gazette page of 21/26 found; its Cyrillic adopted text is `usvojeni_zakoni/ci/Zakon o izmj Zakona o stvarnim pravima.zip` (MH-412) | **Ingested**, consolidated by hand (`rs_property.py`, 295 corrections to the gazette's wording, 76 edits; MH-389, MH-404), in Cyrillic (MH-412) |
| rs | Zakon o nasljeđivanju (1/09, Ispravka 55/09, 91/16, 28/19 odluka Ustavnog suda, 82/19) | National Assembly ZIPs for 1/09 (legacy .doc), 91/16 (legacy .doc; law page `zakon-o-izmjenama-i-dopunama-zakona-o-nasljedjivanju`, whose title spells 'naslјeđivanju' with a Cyrillic 'ј', so `combine=nasljeđivanju` misses it: try such spellings when the list's search finds nothing) and 82/19 (DOCX). No gazette page found; the base text was compared with the Ministry of Justice of RS's Cyrillic PDF of the law as adopted (`vladars.net/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/закон о насљеђивању.pdf`, Wayback Machine, capture of 23 May 2012): the same token for token. Constitutional Court decision U-24/18 (28/19) on čl. 30 st. 2: `ustavnisud.org/database/pdf/U-24_18.pdf`. The Ispravka 55/09 is in the act lists only (the current list prints it under the Statistics Institute; the old site's list of the issue, Wayback capture of 13 October 2010 of `www.slglasnik.org/slgl/documents/2009/055/?lang=s`, prints 'Исправка Закона о насљеђивању' last, after the BiH Competition Council, with the correction of the Zakon o krivičnom postupku); its text was not found on a free official site. Searched in MH-390: the Assembly's list, the Ministry of Justice's 207 Wayback captures of `mpr/Documents/`, web searches. Searched in MH-399 (2026-12-16): the Wayback captures of the Ministry's other folders (`mpr/PAO/`, `mpr/Ispiti/`, `mpr/media/`, 2,545 URLs in all: only the law as adopted and two news pages on the 2019 amendment); the old gazette site in the Wayback Machine, where each issue's PDF was `static/uploads/documents/secure/<year>/<language>/broj_NNN.pdf` (host `81.94.2.51`) and every captured one, 2009 included, answers 401 (login), the act HTML under `restricted/html/` has no 2009 capture, and `free/` holds two acts of 2004; Wayback URL searches for 'nasljeđ'/'насљеђ'/'ispravk' on esrpska.com (the Government's citizen portal; not reachable from the runner live), ustavnisud.org (only the 2012 correction of the law on the Court) and vrhovnisud-rs.org (none); the High Judicial and Prosecutorial Council's portal (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/<n>`, downloads 17262–17292 and 18118–18136: RS laws posted by courts, such as the Zakon o notarima and the Zakon o vanparničnom postupku, not this law); web searches in Cyrillic and Latin for the correction and for čl. 12 st. 3 ('očev dio', 'majčin dio'): only commercial or law-office copies (paragraf.ba, advokat-prnjavorac.com, advokati-blagojevic.com, legalist.ba, harmonius.org), not sources of this corpus. The Wayback Machine refused URL searches over all of vladars.net, pravosudje.ba and narodnaskupstinars.net (504/503) | **Ingested** (MH-390, `scripts/corpus/rs_inheritance.py`; 91/16 and 82/19 applied, 19 edits); **55/09 not applied**: searched in MH-399 and not found; it needs the gazette's paid edition or a library copy of issue 55/09 |
| rs | Zakon o premjeru i katastru Republike Srpske (6/12, 110/16, 22/18 Constitutional Court U-6/17, 62/18, 95/19 Constitutional Court U-74/18, 90/23) | National Assembly ZIPs for 6/12 (`zakon_o_katastru_0.zip`, legacy .doc), 110/16, 62/18 and 90/23; gazette pages of all four in one PDF from the Republic Administration for Geodetic and Property Affairs (rgurs.org, 'Propisi → Zakoni', `/sr-lat/zakon/1/zakoni`, file `48_1. Закон о премјеру и катастру Републике Српске са измјенама и допунама.pdf`; the server omits its intermediate certificate, which `rs_cadastre.py` fetches from the certificate's AIA address). The 6/12 pages' text layer spaces words into syllables, compared letter by letter (`rs_education` option `spaced`). Constitutional Court decisions as PDFs on ustavnisud.org (`/database/pdf/U-6_17.pdf`, `U-74_18.pdf`). 90/23 čl. 47 asked the Legislative Committee for a consolidated text; none is in the act lists (2011–2026, 1,925 issues). Bylaws for MH-136 in the act lists: Pravilnik o načinu osnivanja i održavanja katastra nepokretnosti Republike Srpske (11/14, amended 25/14, 31/15), Pravilnik o načinu osnivanja i održavanja katastra vodova (11/14, amended 14/21, 33/26), Pravilnik o katastarskom klasiranju i bonitiranju zemljišta (Government consent 67/14) | **Ingested**, consolidated by hand with `scripts/corpus/rs_cadastre.py` (90 corrections, 211 edits) |
| rs | Zakon o zemljišnim knjigama Republike Srpske (74/02, the High Representative's decision 59/02 imposing it; 67/03, 46/04, 109/05, 119/08), which čl. 189 and 198 of the Zakon o premjeru i katastru RS keep in force for the use and maintenance of the land register until the cadastre of real property is established in a cadastral municipality | rgurs.org, 'Propisi → Zakoni' (`/sr-lat/zakon/1/zakoni`), `85_1. Закон о земљишним књигама Републике Српске са измјенама и допунама.pdf`: the gazette pages of 74/02 with the decision, 67/03, 46/04, 109/05 and 119/08 with their ukazi. The pages are the **Cyrillic** edition set in the YU Cyrillic font ('CirTimes New Roman', glyph widths of Cyrillic letters), whose text layer carries the letters on ASCII keys like the Latin YU font: decoded to Cyrillic by `yu_font.cyrillic_paragraphs` (only text in that font; Roman numerals are set in Times New Roman). The certificate chain lacks the intermediate (fetched as in `rs_cadastre.py`). No adopted text on the National Assembly's site (its list starts in December 2003; MH-135 found 119/08's page with no file) | **Ingested** (`rs_land_register.py`, MH-402): 67/03 with 46/04, 109/05, 119/08 applied (20 edits); 74/02 compared word by word as a check |
| rs | Older registration laws that čl. 189 and 198 of the Zakon o premjeru i katastru RS keep in force for the use and maintenance of the older registers until the cadastre of real property is established in a cadastral municipality: Zakon o zemljišnim knjigama Republike Srpske (74/02, the High Representative's decision 59/02 imposing it, 67/03, 46/04, 109/05, 119/08), Zakon o premjeru i katastru nepokretnosti (34/06, 110/08, 15/10), Zakon o održavanju premjera i katastra zemljišta (19/96, 15/10) | rgurs.org posts each 'sa izmjenama i dopunama' as gazette pages in the old YU font (`85_1. Закон о земљишним књигама …pdf`: 74/02 with the decision, 67/03 and the later amending laws; `84_1. Закон о премјеру и катастру непокретности …pdf`; `83_1. Закон о одржавању премјера и катастра земљишта …pdf`); 19/96 is older than the National Assembly's list | **Not ingested**: they still apply in part (MH-391 read čl. 187, 189–192 and 198); filed as MH-402 (land register law) and MH-403 (the two cadastre laws). MH-402 ingested the Zakon o zemljišnim knjigama Republike Srpske (row above). MH-403 ingested the Zakon o premjeru i katastru nepokretnosti (next row); MH-409 ingested the Zakon o održavanju premjera i katastra zemljišta (19/96, 15/10; corpus row 'Закон о одржавању премера и катастра земљишта'): rgurs.org's `83_1. …pdf` holds 19/96 as a fax scan with no text layer (pages 1–3, 13 CCITT G4 strips each), which `scripts/corpus/g4.py` (standard library) renders to PNG for a hand transcription (`scripts/corpus/transcribed/rs-zakon-o-odrzavanju-premjera-i-katastra-zemljista-19-96.txt`, not machine-checked; the recipe checks the PDF's SHA-256 so that a changed file is read again), and 15/10 with a YU-font text layer (page 4); the National Assembly's page prints 15/10 (HTML). No other copy of 19/96 was looked for |
| rs | Zakon o premjeru i katastru nepokretnosti (34/06, 110/08, 15/10), one of the older laws of the row above | National Assembly: 34/06 as a ZIP (`Zakon_o_premjeru_i_katastaru_nepokretnosti_0.zip`, legacy .doc without its Word list numbers), 110/08 and 15/10 printed on their law pages (HTML, `zakon-o-izmjenama-i-dopunama-zakona-o-premjeru-i-katastru-nepokretnosti-1`, `zakon-o-dopunama-zakona-o-premjeru-i-katastru-nepokretnosti`); the list also has the earlier law of the same title (55/03, 46/04, 67/05), which 34/06 čl. 51 repealed. Gazette pages of all three in rgurs.org's `84_1. Закон о премјеру и катастру непокретности са измјенама и допунама.pdf` (34/06 pp. 14–22, 110/08 pp. 23–24, 15/10 pp. 20–21): text layer in the old YU Cyrillic fonts ('CirTimes'), Cyrillic on ASCII code points, read as Cyrillic by `yu_font.py` `cyrillic_paragraphs` (`rs_education` gazette page option `"decode": "yu_cyrillic"`, MH-413; MH-403 read it as Latin); no Cyrillic adopted text of 34/06 was found on the Assembly's site (`…_ci.zip`, `…_ci.doc`: 404). Act lists 2006–2011 read for MH-403 (`gazette_toc.py --match "PREMJERU I KATASTRU"`, 2011–2026 for MH-391) | **Ingested** (MH-403, `scripts/corpus/rs_cadastre.py`; 61 corrections to the gazette's wording, 26 edits; recorded in Cyrillic since MH-413); still applies in part (6/12 čl. 185, 187, 189, 198; the act's notes) |
| brcko | Zakon o vlasništvu i drugim stvarnim pravima (8/24 prečišćeni tekst) | Assembly register, folder 'Zakon o vlasnis--tvu i dr.stvarnim pravima': the official consolidated text 8/24 ('003 8-24 …', of 11/01, 8/03, 40/04, 19/07, 26/21, 44/22; established 7 February 2024), and the base law and five amending acts; clean text layer | **Ingested** (official consolidated text, nothing later in the folder) |
| brcko | Zakon o nasljeđivanju Brčko distrikta BiH (36/17) | Assembly register, folder 'Zakon o nasljedjivanju Brc--ko distrikta BiH' ('001 36-17 …'); clean text layer, the Assembly's letterhead repeated on page 2, four article titles on the line of the text | **Ingested** (no amending act in the folder) |
| brcko | Zakon o registru zemljišta i prava na zemljištu (11/01, 1/03, 14/03, 19/07, 2/08) | Assembly register, folder 'Zakon o registru zemljis--ta i prava na zemljis--tu' ('000 11-01 …', '000 1-03 …', '000 14-03 …', '000 19-07 …', '000 2-08 …'; the folder's Croatian and Serbian pages hold the same five acts). No consolidated text. 11/01 and 14/03 are **Win2PDF** files: 14/03 in the font `win2pdf.py` already read, 11/01 in **Courier**, whose caron and acute accent have the same point counts (told apart by the accent's shape; second table in `win2pdf.py`, MH-392). 1/03 (Distiller), 19/07 and 2/08 (wPDF, 'clicktoconvert' watermark) have text layers; 19/07 and 2/08 print no number, date or signature, and 14/03 has no article on entry into force | **Ingested** (MH-392): 11/01 with the four acts applied (29 edits); čl. 161–224 emptied as repealed by 2/12 čl. 90 (`meta.json` `repealed`) |
| brcko | Zakon o premjeru i katastru nekretnina u Brčko distriktu BiH (2/12, 31/13, 37/15, 48/18, 19/23; Appellate Court judgment 7/24 on 19/23 čl. 1) | Assembly register, folder 'Zakon o premjeru i katastru nekretnina u Brc--ko distriktu BiH'; text layers | **Not ingested** (MH-392): it governs geodetic work, the cadastre and licensed surveyors (čl. 1), not the registration of rights; its čl. 90 repeals čl. 161–224 of the land register law from 1. 7. 2012 (čl. 91), which is applied there. Belongs to a cadastre or spatial-planning sweep if one is planned |
| brcko | Zakon o upisu stvarnih prava na nekretninama u vlasništvu Brčko distrikta BiH (26/04) | Assembly register, folder 'Zakon o upisu stvarnih prava' ('000 26-04 …'); text layer | **Ingested** (MH-392); no amending act in the folder |

## Property and inheritance bylaws (MH-136)

Roadmap phase 4, inheritance and property sweep, stage 1b: the main implementing bylaws of the laws on real rights,
inheritance, land registers and the cadastre in `corpus/` (MH-135, MH-389–MH-392, MH-402, MH-403). Recipe:
`scripts/corpus/property_bylaws.py` (the build of `labour_bylaws.py`). The laws' own delegations were read first (grep for
'pravilnik', 'propis', 'uputstvo', 'uredb', 'donijet' in each `articles.jsonl`). Searched on 2026-12-16. Amendment checks:
the act lists of Službeni glasnik Republike Srpske 2011–2026 (`gazette_toc.py --gazette rs --match "JAVNOG KONKURSA ZA RASPOLAGANJE" --match "KATASTRA NEPOKRETNOSTI" --match "REGISTRA CIJENA" --match "MASOVNE PROCJENE" --match "FINANSIRANJU KOMISIJA" --match "KATASTRA VODOVA" --match TESTAMENAT`;
1 925 issues, 14 listing no act with an inconclusive PDF, named in each act's notes) and of Službene novine FBiH 2002–2026
(`--match TESTAMENAT --match "JAVNOG KONKURSA" --match OSTAVINSK --match ZEMLJISNOKNJIZN --match "ZEMLJISNE KNJIG" --match "ZEMLJISNIH KNJIGA" --match ETAZN --match "STVARNIM PRAVIMA"`;
2 365 issues; 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 list no act and were not conclusive). Brčko: the Judicial
Commission's list (below); Službeni glasnik Brčko distrikta BiH has no free act lists.

- **State**: no property or inheritance law (MH-135), so no bylaws.
- **FBiH**: the laws call for the Pravilnik on the register of wills (Zakon o nasljeđivanju čl. 124 st. 2, čl. 271 st. 1;
  Federal Minister of Justice) and the one on notaries' fees in probate (čl. 267 st. 2, čl. 268 st. 1), the rulebook on the
  public tender for disposing of real property owned by the Federation, cantons and municipalities (Zakon o stvarnim pravima
  čl. 363 st. 2) and a Government regulation on the costs of registering condominium ownership (čl. 349 st. 7), and the
  land register bylaws (Zakon o zemljišnim knjigama čl. 14 st. 2 and čl. 91–92: education and examination of land register
  clerks; čl. 34: instruction on receiving requests; čl. 81 st. 2: electronic land books). **No free official text found**:
  the Federal Ministry of Justice (fmp.gov.ba, WordPress; `/wp-json/wp/v2/media?search=…` lists only the bar exam and civil
  service exam rulebooks; its page 'zk-referenti' cites the Pravilnik o obrazovanju i stručnom ispitu za zemljišnoknjižnog
  referenta, Službene novine FBiH 5/03, 53/06, 72/07, 22/13, without its text); the Government's registers hold laws only;
  Službene novine FBiH texts need a subscription; no site of the Notarska komora FBiH was found. Gazette numbers, from the act lists: Pravilnik o načinu vođenja registra testamenata … 23/15 and the Uputstvo o primjeni … 18/16; Pravilnik o visini nagrade i
  naknade troškova notara kao povjerenika suda u ostavinskom postupku 57/17 (it replaced 23/15, 59/15, 59/16); Pravilnik o
  postupku javnog konkursa … 17/14; Pravilnik o postupanju u zemljišnoknjižnim stvarima 5/03, 10/07, 80/11, 6/22, 101/23;
  Pravilnik o elektronskom načinu vođenja zemljišnih knjiga 5/03, 103/18, 101/23; Pravilnik o obrazovanju i stručnom ispitu za
  zemljišnoknjižnog referenta 5/03, 53/06, 22/13 (the Ministry's page also names 72/07, which the act lists do not show under
  that title); no regulation under ZSP čl. 349 st. 7 found in them. Filed as MH-419.
- **RS**: the Republic Administration for Geodetic and Property Affairs (RUGIPP) posts the gazette pages of its rulebooks
  under 'Propisi → Pravilnici' (`https://www.rgurs.org/sr-lat/zakon/2/pravilnici`; 'Uredbe' is `/zakon/3/…`, 'Odluke i
  uputstva' `/zakon/4/…`), each 'са измјенама и допунама' file holding the amending rulebooks after the base text; the server
  omits its intermediate certificate (fetched from the certificate's AIA address, as in `rs_cadastre.py`). The pages of 2012
  space words into syllables in their text layer (`pdf_text.py` `syllable_spaces`). The Zakon o nasljeđivanju RS calls for no
  bylaw. Ingested five (table). Not ingested (filed as MH-419): Правилник о поступању у земљишно-књижним стварима са
  измјенама и допунама (under the Zakon o zemljišnim knjigama RS), Правилник о начину оснивања и одржавања катастра водова са
  измјенама и допунама (the file holds 11/14 and a later rulebook with its amendment), Правилник о катастарском класирању и
  бонитирању земљишта, the rulebooks on the books of deposited contracts (књига уложених уговора), the Notary Chamber of RS's
  Одлука о висини накнаде за вођење Уписника тестамената (68/23, 35/26, act lists), and the Government's
  uredbe under Zakon o stvarnim pravima čl. 348 st. 10 and čl. 348a st. 3 (not on rgurs.org; vladars.net does not answer from
  the runner). The technical rulebooks of the cadastre law (geodetic works, licences, examinations, digital plans and archive,
  GIS, data issue, building outlines, survey reports; ZPK čl. 179) are left to a cadastre sweep, if one is planned.
- **Brčko District**: the Judicial Commission of Brčko District (Pravosudna komisija) lists its bylaws on the judicial portal
  (`https://pkbd.pravosudje.ba/vstvfo/B/683/kategorije-vijesti/117642/117827/117828`; the page is a Next.js app whose data is in
  the `__NEXT_DATA__` script: 30 entries in December 2026). The three acts under the Inheritance Act (čl. 128 st. 2, čl. 272
  st. 1, čl. 275) are not on that list but are downloads of the same portal (`https://portalfo1.pravosudje.ba/vstvfo-api/
  vijest/download/78974`–`78976` Latin, `78980`–`78982` Cyrillic), the texts as adopted and signed, not gazette pages. The
  Zakon o vlasništvu i drugim stvarnim pravima calls for no bylaw; the zemljišnoknjižni poslovnik of the Zakon o registru
  zemljišta i prava na zemljištu (čl. 262 st. 1) was not found (filed as MH-419). Službeni glasnik Brčko distrikta BiH has
  no free act lists, and bdcentral.net does not answer from the runner.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Правилник о поступку јавног конкурса за располагање непокретностима у својини Републике Српске и јединица локалне самоуправе (20/12) | rgurs.org `138_1. Правилник о поступку јавног конкурса.pdf` (gazette pages, syllable-spaced text layer) | **Ingested** (27 articles) |
| rs | Правилник о начину оснивања и одржавања катастра непокретности Републике Српске (11/14, 25/14, 31/15) | rgurs.org `136_1. … са измјенама и допунама.pdf` (gazette pages of all three) | **Ingested**, 25/14 and 31/15 applied (14 edits); forms not ingested |
| rs | Правилник о финансирању комисија за излагање на јавни увид података о непокретностима и утврђивање права на непокретностима (25/14) | rgurs.org `135_1. …pdf` | **Ingested** (5 articles) |
| rs | Правилник о садржају и начину вођења Регистра цијена непокретности (2/18) | rgurs.org `149_1. …pdf` | **Ingested** (30 articles); Прилог 1–2 not ingested |
| rs | Правилник о начину оснивања и одржавања система масовне процјене вриједности непокретности и садржају и начину вођења Регистра процијењених вриједности непокретности (92/24, 81/26) | rgurs.org `208_1. … СА ИЗМЈЕНАМА И ДОПУНАМА.pdf` | **Ingested**, 81/26 applied (7 edits); Прилог 1–5 not ingested |
| brcko | Pravilnik o načinu vođenja Registra testamenata i drugih nasljednopravnih poslova u Brčko distriktu BiH (13/18) | judicial portal, download 78974 | **Ingested** (38 articles) |
| brcko | Pravilnik o visini nagrade i naknade troškova notara kao povjerenika suda u ostavinskom postupku (2018; gazette number not found) | judicial portal, download 78975 | **Ingested** (13 articles) |
| brcko | Uputstvo o primjeni Pravilnika o načinu vođenja Registra testamenata … (2018; gazette number not found) | judicial portal, download 78976 | **Ingested** (55 points as articles); forms not in the PDF |
| fbih | register of wills 23/15 + uputstvo 18/16; notaries' fees in probate 57/17; public tender 17/14; land register procedure 5/03 …; electronic land books 5/03 …; land register clerks 5/03 … | — | **Not found** on a free official source; MH-419 |

## Property and inheritance bylaws, part 2 (MH-419)

The remainder of MH-136 (above), same recipe (`scripts/corpus/property_bylaws.py`). Searched on 2026-12-16. Amendment checks: the
act lists of Službeni glasnik Republike Srpske 2002–2026 (`gazette_toc.py --gazette rs --from 2002 --to 2026 --match ZEMLJISNO
--match "ULOZENIH UGOVORA" --match KLASIRANJ --match BONITIRANJ --match "KATASTRA VODOVA" --match TESTAMENAT`; 2 988 issues, the
inconclusive ones named in the acts' notes) and, for FBiH, MH-136's scan of Službene novine FBiH 2002–2026 (`ZEMLJISNOKNJIZN`).

- **FBiH**: the Cantonal Court in Livno (Kantonalni sud u Livnu) posts the gazette pages of the Pravilnik o postupanju u
  zemljišnoknjižnim stvarima and of its four amending acts under 'Dokumenti → Zakonska regulativa → Ostali propisi'
  (`https://ksud-livno.pravosudje.ba/vstvfo/B/10/article/156349`, item of 29. 12. 2023; downloads
  `https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/153991`–`154000`, the five files posted twice). The file of 5/03
  holds only the Croatian version, so the act is built in Croatian (80/11 only in Bosnian); pages of 2003–2022 are set in a
  Latin YU font (`CC-TimesRoman`), decoded glyph by glyph (`property_bylaws.yu_latin_lines`). The judicial portal also holds a
  typed copy of the Bosnian 5/03 text (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/1990`, 2006; not a gazette page,
  not used). The Federal Administration for Geodetic and Property Affairs (fgu.com.ba, 'Nacrti izmjena pravilnika') posts only
  the 2023 drafts of the amendments to this rulebook and to the Pravilnik o elektronskom načinu vođenja zemljišnih knjiga.
  **Not found on a free official source**: the Pravilnik on the register of wills (23/15) and its Uputstvo (18/16); the
  Pravilnik on notaries' fees in probate (57/17); the Pravilnik o postupku javnog konkursa … (17/14; many municipal tender
  notices cite it — Stari Grad Sarajevo, Breza, Doboj Jug, Živinice, Mostar — none posts the text); the Pravilnik o
  elektronskom načinu vođenja zemljišnih knjiga (5/03, 103/18, 101/23); the Pravilnik o obrazovanju i stručnom ispitu za
  zemljišnoknjižnog referenta (fmp.gov.ba/zk-referenti cites it without text). Checked: fmp.gov.ba (WordPress media search for
  testament, notar, pravilnik: exam rulebooks only) and its Wayback Machine captures (CDX of `www.fmp.gov.ba` PDFs, 2 093 rows,
  none of these; `fmpravde.gov.ba` has no captures); no site of the Notarska komora FBiH (guessed domains do not resolve,
  notari.ba answers 404); the land register pages of the municipal courts of Sarajevo, Zenica and Tešanj (forms only);
  zk.pravosudje.ba did not answer.
- **RS**: rgurs.org 'Propisi → Pravilnici' (MH-136): ingested the land register procedure rulebook (`150_1. …pdf`, 105/03 with
  23/07, YU Cyrillic font `CirTimes`), the rulebook on the cadastre of utility lines (`139_1. …pdf`: 11/14 with its amending
  rulebooks 14/21 and 33/26, one rulebook in force, not two) and the rulebook on cadastral classification and grading
  (`142_1. …pdf`, 74/14). **Not ingested**: the rulebooks on the books of deposited contracts, `146_1. …pdf` (the base text is three
  scanned pages without a text layer; only the amending rulebook 6/02 has text) and `147_1. …pdf` (60/05:
  only its first page, čl. 1–7, has a text layer; p. 18 with čl. 8–13 and the forms are scans; the amending rulebook 29/18 has
  text); filed as a
  follow-up. The Notary Chamber of RS (`notarrs.com`, WordPress; its media API answers only with a browser User-Agent) posts
  the Одлука о висини накнаде за вођење Уписника тестамената 68/23 (gazette pages with a text layer, decision 1805/2023)
  and 35/26 (`wp-content/uploads/2026/05/ODLUKA-UT-2026-22052026125730.pdf`, a scan without a text layer; decision 1036/2026,
  which repeals 1805/2023 and is made under the Minister of Justice's Pravilnik o vođenju upisnika o sačinjenim, pohranjenim,
  opozvanim i proglašenim testamentima, 6/26, also a scan on the same site); the act lists show 11/17, 68/23 and 35/26 under
  that title. Not ingested: the decision in force is a scan (and the Pravilnik 6/26 implements the notaries law, not the
  inheritance law); filed as a follow-up with the 146/147 rulebooks. The Government's uredbe under the Zakon o stvarnim pravima
  čl. 348 st. 10 and čl. 348a st. 3: not on rgurs.org's 'Uredbe' list; vladars.net and vladars.rs time out from the runner and
  the Wayback Machine's CDX answered 503/504 for the queries tried. Not found.
- **Brčko District**: the zemljišnoknjižni poslovnik (Zakon o registru zemljišta i prava na zemljištu čl. 262 st. 1) is not
  on the Judicial Commission's lists (all categories of `pkbd.pravosudje.ba`), nor on the Basic Court's land register pages
  (forms and information only); the portal's download ids are shared by all judicial portals, so neighbouring ids
  (78950–79010) hold unrelated documents; the gazette site `sg.skupstinabd.ba` needs a login. Not found.

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Pravilnik o postupanju u zemljišnoknjižnim stvarima (5/03, 10/07, 80/11, 6/22, 101/23) | Cantonal Court in Livno, gazette pages (downloads 153991–154000) | **Ingested** (Croatian version; 47 articles; 10 edits) |
| rs | Правилник о поступању у земљишнокњижним стварима (105/03, 23/07) | rgurs.org `150_1. …pdf` | **Ingested** (44 articles; 2 edits) |
| rs | Правилник о начину оснивања и одржавања катастра водова (11/14, 14/21, 33/26) | rgurs.org `139_1. …pdf` | **Ingested** (49 articles; 21 edits); Прилог 1–11 not ingested |
| rs | Правилник о катастарском класирању и бонитирању земљишта (74/14) | rgurs.org `142_1. …pdf` | **Ingested** (59 articles) |
| rs | Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова (45/01, 6/02); Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда … (60/05, 29/18) | rgurs.org `146_1.`, `147_1. …pdf` | Not ingested here (base texts scanned); **ingested in MH-430** (part 3, below) |
| rs | Одлука Нотарске коморе о висини накнаде за вођење Уписника тестамената (35/26; 68/23 repealed) | notarrs.com | Not ingested here (35/26 is a scan); **ingested in MH-430** (part 3, below) |
| fbih | register of wills 23/15 + uputstvo 18/16; notaries' fees 57/17; public tender 17/14; electronic land books; land register clerks | — | **Not found** |
| rs | uredbe under Zakon o stvarnim pravima čl. 348 st. 10, čl. 348a st. 3 | — | **Not found** |
| brcko | zemljišnoknjižni poslovnik (Zakon o registru zemljišta čl. 262 st. 1) | — | **Not found** |

## Property and inheritance bylaws, part 3 (MH-430)

The three RS acts part 2 (MH-419, above) found only as scans, same recipe (`scripts/corpus/property_bylaws.py`, act option
`read_scanned`: the PDF pages with a text layer are read from it, act `text_pages`, and the scanned pages from a hand
transcription in `scripts/corpus/transcribed/`, in the format of MH-416). Read on 2026-12-16. The scans were rendered with
pdf.js (the JPEG of `147_1.`, the 35 bilevel image strips a page of `146_1.`, the CCITT fax image of the notarrs.com file),
each column zoomed, transcribed and proofread a second time against the renderings; none had an uncertain reading. Nothing
transcribed is machine-checked (no text layer to compare with). Amendment checks: MH-419's scan of the act lists of
Službeni glasnik Republike Srpske 2002–2026 and a new scan of 1996–2002 (`gazette_toc.py --gazette rs --from 1996 --to
2002 --match "ULOZENIH UGOVORA" --match "UPISNIKA TESTAMENATA"`; 349 issues, 100 of them list no act and their PDFs were not
conclusive, named in the act's notes), which gives the base rulebook of `146_1.` as 45/01 (18. 9. 2001, also on the scan's
running header) and an earlier Упутство о вођењу књиге уложених уговора о откупу стамбених зграда и станова (29/97, not
read; the rulebook neither names nor repeals it).

- **Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда, пословних просторија и гаража**
  (60/05, 29/18): PDF p. 1 (gazette p. 17, čl. 1–7) from its text layer (YU Cyrillic font, `yu_cyrillic`), p. 2 (gazette p.
  18, čl. 8–13) transcribed; the forms (Прилог 1–5) not ingested. 29/18 (p. 6, text layer) applied.
- **Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова** (45/01, 6/02): the base rulebook
  (gazette p. 942) transcribed; the forms (pp. 943–944) not ingested; 6/02 (p. 4, text layer) applied.
- **Одлука о висини накнаде за вођење Уписника тестамената** of the Notary Chamber of RS (35/26): transcribed. Its legal
  basis was checked first, as the issue asked: the Chamber's Statute (83/23) čl. 23 and 50 and the Minister of Justice's
  Правилник о вођењу уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима (6/26) čl. 15 st. 2. That
  Pravilnik (a two-page gazette scan on notarrs.com, `wp-content/uploads/2026/01/PRAVILNIK-TESTAMENTI-29012026092928.pdf`;
  its enacting sentence read) is made under the Zakon o vanparničnom postupku čl. 207 st. 3 and the Zakon o republičkoj
  upravi čl. 76 st. 2, not under the notaries law as part 2 noted; the register of wills serves the probate procedure, so the
  decision is taken as an inheritance bylaw. The Pravilnik 6/26 itself (it repeals the rulebook 61/15) and the Zakon o
  vanparničnom postupku are not in corpus/; the Pravilnik is filed as MH-434.
- **Правилник о вођењу Уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима** of the Minister of Justice
  (6/26; MH-434, read 2026-12-17): the Notary Chamber's two-page scan (`PRAVILNIK-TESTAMENTI-29012026092928.pdf`, gazette
  pp. 6–7, no text layer; the server answers only a browser User-Agent) transcribed by hand from pdf.js renderings (each
  column in five overlapping parts zoomed four times, proofread a second time against renderings cut differently; no
  uncertain reading), read by `read_scanned` with no `text_pages`. The rulebook starts in the lower left column of p. 6
  after two Government decisions (not read). Amendments: the act lists of 2026 (`gazette_toc.py --gazette rs --from 2026
  --to 2026 --match TESTAMEN`, issues 1–120, all listing acts) list the rulebook (6/26) and the fee decision (35/26) only.
  Note for later scans: `--match TESTAMENT` misses 'тестамената' (TESTAMEN-ATA) and `--match TESTAMENAT` misses
  'тестаментима'; `TESTAMEN` finds both. The repealed rulebook 61/15 (Правилник о вођењу Уписника о сачињеним, похрањеним
  и проглашеним нотарским тестаментима) is not ingested: no longer in force. **The Zakon o vanparničnom postupku of RS**
  (36/09, 91/16, 16/23, 27/24), the law the rulebook is made under (čl. 207 st. 3), is not in corpus/ and no planned issue
  covers it (MH-85, the civil procedure sweep's ingest, names the civil procedure and enforcement laws only); MH-399's search saw it posted by courts on the
  judicial portal (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/<n>`, in the ranges 17262–17292 and 18118–18136). Filed as MH-440.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда, пословних просторија и гаража (60/05, 29/18) | rgurs.org `147_1. …pdf` (p. 17 text layer, p. 18 scan) | **Ingested** (13 articles and čl. 1a; p. 18 transcribed; 4 edits) |
| rs | Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова (45/01, 6/02) | rgurs.org `146_1. …pdf` (45/01 scan, 6/02 text layer) | **Ingested** (11 articles and čl. 10a, 10b; transcribed; 3 edits) |
| rs | Одлука о висини накнаде за вођење Уписника тестамената (35/26) | notarrs.com `ODLUKA-UT-2026-22052026125730.pdf` (scan) | **Ingested** (6 articles; transcribed) |
| rs | Правилник о вођењу Уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима (6/26) | notarrs.com `PRAVILNIK-TESTAMENTI-29012026092928.pdf` (scan) | **Ingested in MH-434** (17 articles; transcribed) |

## Pension and disability insurance laws (MH-129)

Roadmap phase 4, pensions sweep, stage 1: the laws on pension and disability insurance at every level that has them; the
bylaws are MH-130 (below). Recipe: `scripts/corpus/pension.py`. Searched on 2026-12-16: the Government of FBiH's registers (old
register 2018, `fbih_register.py list 2018 --match PENZIJ`; new register, the yearly 'Hronološki registar zakona' pages
2019–2026), the Parliament of FBiH's 'Usvojeni materijali_2021' folder, the National Assembly of RS's adopted laws
(`combine=penzijskom`, Latin and Cyrillic lists), the Brčko Assembly's register (201 laws) and the act lists of Službeni
glasnik BiH 2009–2026, Službene novine FBiH 2017–2026 and Službeni glasnik Republike Srpske 2011–2026 (`gazette_toc.py
--match PENZIJ --match MIROVIN`). The pension institutes' own sites (FBiH: mio.ba does not resolve; RS: fondpiors.org) did
not answer from the runner; the Wayback Machine holds the RS Fund's uploads of 2025-08, among them a copy of the RS law
and the gazette pages of 103/15, 111/21 and 15/22 (CDX `fondpiors.org/`, `filter=mimetype:application/pdf`; read in MH-393, recipe
`scripts/corpus/rs_pension.py`); the gazette pages of 134/11 and 82/13 are in the RS Ministry of Labour's vladars.net folder (MH-405, see the RS table). Constitutional Court of RS decisions on the RS law (MH-393): the act lists name them by number only
('Одлука број: У-38/12'), so they were searched on ustavnisud.org: the decision list (`Odluke.aspx?tip=1&id=35&cat=13&subcat=39&lang=bos&str=1`)
answers a POST with the hidden fields of a first GET and `DDLKategorija` 70 ('Penzijsko invalidsko osiguranje'), 69 ('Penzije') or
`TBKeyword`; further pages are GETs of `…&str=N` in the same session; decision texts at `OdlukeTxt.aspx?id=<odldet>`. The site
dropped connections after some dozens of requests ('No route to host'); pausing between requests and retrying worked.

**The state has no pension and disability insurance law**: the act lists of Službeni glasnik BiH 2009–2026 (`--match PENZIJ --match MIROVIN`) list none; the hits are customs and licence 'suspenzije', the Council of Ministers' Odluka o načinu i postupku ostvarivanja prava na otpremninu prilikom odlaska u penziju u institucijama Bosne i Hercegovine (58/09, a severance payment, not insurance) and an appointment in the Ministry of Civil Affairs' sector for pensions (40/24). Issues whose page lists no act and whose PDF was not conclusive (0–13 a year; 2022: 13) are not covered.

**Brčko District has no pension and disability insurance law**: the Assembly's register lists none (folders matching
'penz', 'invalid', 'mirov', 'osigur': health insurance, insurance business, disabled persons' employment, veterans' rights
only). The entity laws name Brčko District in some provisions (FBiH čl. 82 st. 2–3 and čl. 147 st. 1 as amended by 6/26; RS
čl. 19 as replaced by 103/15 čl. 2, voluntary insurance of residents of the Republic or of Brčko District).

| Legal order | Act | Source | Status |
|---|---|---|---|
| fbih | Zakon o penzijskom i invalidskom osiguranju (13/18, 90/21, 19/22, 47/24, 19/25, 6/26) | Government of FBiH, old register `2018/zakoni/7.htm` (Bosnian; Croatian `7h.htm`), the text as published; 90/21 from the Parliament's PDF of the law as adopted (`/v2/userfiles/file/Usvojeni materijali_2021/Zakon-izm- PIO_bos.pdf`; the Government's 2021 register lists it without a page); 19/22, 47/24, 19/25, 6/26 from the new register (`/bs/10-zakon-o-izmjenama-i-dopunama-zakona-o-penzijskom-i-invalidskom-osiguranju`, `/bs/zakon-o-izmjeni-i-dopuni-zakona-o-penzijskom-i-invalidskom-osiguranju`, `/bs/12-zakon-o-izmjenama-zakona-o-penzijskom-i-invalidskom-osiguranju`, `/bs/4-zakon-o-izmjenama-i-dopuni-zakona-o-penzijsko-invalidskom-osiguranju`). The 6/26 page writes one 'č' decomposed (c + combining caron); `labour_bylaws.squeeze` now compares NFC. No official consolidated text found; act lists 2017–2026 show these five amending laws only, besides two special laws on pensions under the state Zakon o službi u Oružanim snagama BiH (25/22, 81/23), which do not amend it (issues 2018/090, 2019/059, 061, 2022/004, 005 unchecked) | **Ingested**, consolidated by hand with `scripts/corpus/pension.py` (41 edits) |
| rs | Zakon o penzijskom i invalidskom osiguranju (134/11, 82/13, 96/13 Constitutional Court U-38/12, 103/15, 111/21, 15/22, 132/22, 43/23 Constitutional Court U-95/21, 105/24 Constitutional Court U-76/23) | National Assembly adopted texts: `/la/akti/usvojeni-zakoni/zakon-o-penzijskom-i-invalidskom-osiguranju` (134/11, `Zakon_o_PIO_6.zip`, legacy `.doc`, Latin, paragraph and item numbers kept as Word list numbering), `zakon-o-izmjenama-i-dopunama-…` (82/13, text in the page body), Cyrillic `/ci/…/zakon-o-izmjenama-i-dopunama-…-0` (103/15, `.doc`; the Latin page answers 'Stranica nije pronađena'), `zakon-o-izmjeni-…-0` (15/22, DOCX), `zakon-o-dopuni-…` (132/22, DOCX). The Assembly's page of 111/21 (`zakon-o-izmjeni-…`, both scripts) attaches the Zakon o izmjenama i dopunama Zakona o Penzijskom rezervnom fondu RS instead. The Pension and Disability Insurance Fund's uploads of 2025-08 in the Wayback Machine (CDX `url=fondpiors.org/&matchType=prefix&filter=mimetype:application/pdf`; fondpiors.org itself does not answer): a Cyrillic Word copy of 134/11 printed to PDF (`268_zakon-o-pio.pdf`, ends with the Assembly's signature block, **not a gazette page**), the gazette pages of 103/15 (text layer), 111/21 (`zakon-o-izmjeni-zakona-o-penzijskom-i-invalidskom-osiguranju.pdf`, text layer) and 15/22 (`zakon-o-izmjeni-zakona-o-pio.pdf`, a scan, transcribed); `broj-96.-novi.pdf` is an unrelated one-page scan. Gazette pages of 134/11, 82/13 and 132/22 (MH-405): the Ministry of Labour and Veterans' and Disabled Persons' Protection's folder in the Wayback Machine (CDX `url=vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/&matchType=prefix&filter=mimetype:application/pdf`, answered in seconds where the domain-wide query timed out; the Latin `sr-SP-Latn/…/mpb/` prefix lists nothing, `vladars.rs/…/mpb/` holds no pension law text) holds `PAO/Documents/Zakon-PIO.pdf` (134/11, issue pages 1–17, text layer with a space at every hyphenation point) and `Zakon-PIO-Izmjene1.pdf` (82/13, issue pages 1–2), and `Zakon-PIO-Izmjene2`–`4` (pages of 103/15, 15/22, 111/21); 132/22 is on issue page 20, one of the three pages the Health Insurance Fund of RS posts for its own law (zdravstvo-srpske.org `2025/12/2022-132_dopune-ZOO.pdf`, shifted Cyrillic code points). The Fund's older uploads (`fondpiors.org/uploads/`, `/wp/wp-content/uploads/`, `/docs/`) hold no other gazette page of this law: `uploads/zakon_o_pio.pdf` (2011-12-16) and `docs/zakon_pio.pdf` (2009) are the 2005 consolidated text of the earlier law (32/00 … 67/05), `Pages-from-116.pdf` is part of a budget law and `Broj-96.-NOVI.pdf` a page of 96/21 (statistics). The gazette page of 134/11 differs from the adopted text (and from the Fund's Word copy, which follows it) in some 100 places of wording and punctuation, corrected to the gazette. Constitutional Court decisions on ustavnisud.org (search below) | **Ingested** (MH-393), consolidated by hand with `scripts/corpus/rs_pension.py` (60 edits); base text and every amending law checked against a gazette page (MH-405); the gazette pages of the three decisions not read |
| state | — | — | No pension and disability insurance law (see above) |
| brcko | — | — | No pension and disability insurance law (see above) |

## Pension and disability insurance bylaws (MH-130)

Roadmap phase 4, pensions sweep, stage 1b: the main implementing bylaws of the FBiH (13/18 …) and the RS (134/11 …) Zakon o
penzijskom i invalidskom osiguranju; the state and Brčko District have no such law (MH-129, above). Recipe:
`scripts/corpus/pension_bylaws.py` (the build of `labour_bylaws.py`). Searched on 2026-12-16:

- the provisions of the two laws that call for bylaws (FBiH čl. 33, 51, 78, 79, 102, 131; RS čl. 32 st. 5, 34 st. 8, 53
  st. 2, 85 st. 4, 124 st. 2);
- the act lists of Službene novine FBiH 2018–2026 (`gazette_toc.py --gazette fbih --match VJESTACENJ --match "UVECANIM
  TRAJANJEM" --match "PROFESIONALNIH BOLESTI" --match PENZIJ --match INVALIDSK --match "OPCEG BODA"`; 917 issues; not
  conclusive: 2018/090, 2019/059, 061, 2022/004, 005) and of Službeni glasnik Republike Srpske 2012–2026 (the same
  patterns and `--match "TJELESNIH OSTECENJA"`; 1 791 issues; not conclusive: 2012/050, 080, 108; 2014/039, 105; 2016/075,
  099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104);
- the Wayback Machine: the RS Ministry of Labour and Veterans' and Disabled Persons' Protection's folders
  (`vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/`, 336 PDFs, and `vladars.rs/…/mpb/`), the RS Pension and Disability
  Insurance Fund (`fondpiors.org`, 372 PDFs), the Federal Ministry of Labour and Social Policy (`fmrsp.gov.ba`, 915 PDFs;
  the site does not answer from the runner) and the Federal Pension Institute (`mio.ba`: no captures, the domain does not
  resolve);
- the West Herzegovina Canton inspection authority's legislation pages (`uip-zzh.com/zakoni-detaljno?id=1…12`; id=1 posts the FBiH law's amending laws and the FBiH Constitutional Court's Presuda U-36/18 on čl. 116,
  Službene novine FBiH 93/19, but no pension bylaw) and web searches for the exact titles.

What was not ingested is filed as MH-414. MH-414 (2026-12-16) searched again: the Pension Fund's live site (`http://www.fondpiors.org`, page of regulations `?page_id=91`, which lists the complete 71/23), the Wayback captures since November 2025 of the Fund's uploads and of the RS Ministry's folders on `vladars.rs` (the drafts of the 103/25 rulebooks), the act lists of Službeni glasnik Republike Srpske 2023–2026 and of Službene novine FBiH 2018–2026, the Sarajevo Canton Ministry of Interior's files and web searches for the exact titles. The Internet Archive was offline for part of the day (CDX and snapshots answered 'Temporarily Offline'), so some queries may deserve a second run.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о поступку утврђивања радних мјеста на којима се стаж осигурања рачуна са увећаним трајањем (Minister; čl. 34 st. 8) | 57/13, 45/14 | Ministry's folder: `PAO/Documents/Pravilnik-Radna-mjesta-uvecani-staz.pdf` and `…-Izmjena1.pdf` (gazette pages, text layer) | **Ingested** (16 + čl. 12a), 45/14 applied (1 edit); Прилог 1 (methodology) not ingested |
| rs | Правилник о Листи професионалних болести (Minister; čl. 53 st. 2) | 84/18 (it repealed 116/12); amended 103/25 | Ministry's folder: `PAO/Documents/Pravilnik o listi profesionalnih bolesti.pdf` (snapshot 2022-03-08, gazette pages 84/18, text layer); the older `Pravilnik-Lista-prof-bolesti.pdf` is 116/12. 103/25: not in the Ministry's or the Fund's captures (MH-130), not on the Fund's live page of regulations (MH-414); the Ministry's folder `mpb/Documents/` holds the **draft** for consultation, `Нацрт Правилника о измјени Правилника о Листи професионалних болести листа.docx` (October 2025, Wayback capture 2025-11-23): it replaces Прилог 1 and inserts 'најкасније' after 'иновира се' in čl. 6 st. 2. Web searches found only a commercial copy (paragraf.ba) | **Ingested** (8); the list (Прилог 1) not ingested; **103/25 not applied**: adopted text not found (a draft is not the text; MH-414) |
| rs | Правилник о Листи тјелесних оштећења (Minister; čl. 32 st. 5) | 84/18 (it repealed 116/12); amended 103/25 | Ministry's folder: `PAO/Documents/Pravilnik o listi tjelesnih ostecenja.pdf` (gazette pages 84/18); `Pravilnik-Lista-tjelesnih-ostecenja.pdf` is 116/12. 103/25: as for the list of professional diseases; the draft `Нацрт Правилника о измјени Правилника o Листи тјелесних оштећења.doc` (October 2025, capture 2025-11-23) replaces Прилог 1 and inserts 'најкасније' in čl. 4 st. 2 | **Ingested** (6); the list not ingested; **103/25 not applied**: adopted text not found (MH-414) |
| rs | Уредба о медицинском вјештачењу у пензијском и инвалидском осигурању (Government; čl. 124 st. 2) | 71/23 (10. 8. 2023; it repealed 2/13, its čl. 45) | **The Pension Fund's live copy, complete**: `http://www.fondpiors.org/wp-content/uploads/2025/08/uredba.pdf` (10 380 214 bytes, SHA-256 7f6f832f…cd214; listed on the Fund's page of regulations, `?page_id=91`; only over http, and the host answered intermittently on 2026-12-16). Like the earlier copies (the Ministry's `Uredba o medicinskom vjestacenju u PiO osiguranju.pdf`, snapshot 2024-04-24; the Fund's `wp/wp-content/uploads/2023/08/Uredba.pdf`; all held by the Wayback Machine cut at 1 MiB or 5 MiB, the 2025 upload too, capture of 2026-01-19), a 'Print to PDF' file of the gazette pages 1–15 of issue 71 whose Cyrillic is drawn as vector outlines, one filled path per glyph. Read by `scripts/corpus/outline_text.py` (MH-414): glyph shapes keyed by their path operators and size, labelled once (`scripts/corpus/outline_glyphs/rs-uredba-o-medicinskom-vjestacenju-71-23.json`), letter case from height. 2/13: Ministry's folder `PAO/Documents/Uredba-Medicinska-vjestacenja-PIO.pdf` (read in MH-130, 46 articles) | **Ingested** (MH-414): 71/23, 46 articles; Прилог 1 (forms) and Прилог 2 (list of medical documentation) not ingested; act lists 2023–2026 show no amending act. 2/13 not ingested (repealed) |
| rs | Pravilnik of the Minister of Finance (čl. 158 st. 3, čl. 181 st. 2) | — | čl. 157–159 were deleted (MH-393) | Not applicable |
| rs | Одлука о одређивању износа најниже пензије, Одлука о (ванредном) усклађивању пензија и општег бода (Government; čl. 84a, 85) | yearly (e.g. 4/25, 64/26) | — | Not ingested: yearly amounts, not rules |
| fbih | Pravilnik o radnim mjestima na kojima se staž osiguranja računa sa uvećanim trajanjem, postupku utvrđivanja i postupku revizije radnih mjesta na kojima se staž osiguranja računa sa uvećanim trajanjem (Federal Ministry; čl. 33 st. 1, čl. 149) | 26/19 (it repealed 64/12), amended 13/20 ('o izmjenama i dopunama') and 63/25 ('o dopuni') | 26/19: the Ministry's download `fmrsp.gov.ba/?wpdmpro=pravilnik-o-radnim-mjestima-…&wpdmdl=5132` (Wayback 2021-05-17, 2022-07-05, 2024-08-29): the gazette pages 14–17 of issue 26/19 (19. 4. 2019), **a scan** (JPEG background with the text in CCITT layers; read in MH-130, legible). 63/25: the copy on the Sarajevo Canton Ministry of Interior's site (`mup.ks.gov.ba/sites/mup.ks.gov.ba/files/2025-08/Pravilnik o dopuni pravilnika o radnim mjestima …pdf`) answers 404 (2026-12-16, again in MH-414), and the Wayback Machine has no capture of it (CDX of `mup.ks.gov.ba/sites/mup.ks.gov.ba/files/`, MH-414). 13/20: not found (web searches for the title, MH-130 and MH-414) | **Not ingested**: a transcription of 26/19 without 13/20 and 63/25 would not be the text in force |
| fbih | Pravilnik o listi profesionalnih bolesti (Federal Ministry; čl. 51) | 45/19, dopuna 92/20; a new rulebook of the same title 91/26 (18. 11. 2026) | Not on the Ministry's captured downloads; web searches (MH-130, MH-414) found only the RS rulebook, a Croatian law and a 2020 news item on the dopuna (COVID-19) | **No free official text found** |
| fbih | Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja (Institut za medicinsko vještačenje zdravstvenog stanja; čl. 102 st. 2) and Uputstvo o provođenju postupka za ostvarivanje prava po osnovu invalidnosti i fizičke onesposobljenosti i provođenju postupka medicinskog vještačenja zdravstvenog stanja | 63/21; 46/18 | The Institute's site was not identified; web searches (MH-130, MH-414) found only a court decision that cites the Institute's 2010 rulebook | **No free official text found** |
| fbih | The Federal Pension Institute's rulebooks: Pravilnik o naknadi troškova sahrane (pogrebnih troškova) u slučaju smrti korisnika penzije (Government consent 47/18; amendments 48/22, 2/25, 21/26), Pravilnik o postupku i potrebnoj dokumentaciji za ostvarivanje prava na isplatu razlike penzije … do iznosa najniže penzije iz člana 81. (52/22, 31/25, 25/26); Pravilnik o postupku utvrđivanja i postupku revizije radnih mjesta … (96/18, 98/18, before the Ministry's 26/19) | Službene novine FBiH (act lists) | `mio.ba` does not resolve and has no captures | **No free official text found** |
| fbih | Odluke o usklađivanju penzija and o usklađivanju vrijednosti općeg boda (Institute, with the Government's consent; čl. 78, 79) | yearly | — | Not ingested: yearly amounts |
| state, brcko | — | — | No pension and disability insurance law (MH-129) | Not applicable |

## Education bylaws (MH-143)

Roadmap phase 4, education sweep, stage 1b: the main implementing bylaws of the education laws in `corpus/` (MH-142,
MH-240–MH-249), at most about twelve acts. Recipe: `scripts/corpus/education_bylaws.py` (the build of
`labour_bylaws.py`). Searched on 2026-12-16: the RS Ministry of Education and Culture's pages (vladars.rs/vladars.net, not
reachable from the runner, read from the Wayback Machine: the CDX of `…/Ministarstva/mpk/` PDFs, 454 + 116 captures, and
from 2023 on another 382, and its page of secondary-education regulations, `mpk/PAO/Pages/Srednje_obrazovanje.aspx`,
capture of 13 January 2026); JU Gimnazija Prnjavor's 'Propisi' (school copies of gazette pages and of the Ministry's
rulebooks; their text layer lacks most Cyrillic letters); the state agencies APOSO (`aposo.gov.ba`, 'Zakoni i propisi':
only laws, strategies and its internal rulebook) and HEA (`hea.gov.ba/Content/Read/dokumenti-akreditacije`: the Agency's
decisions, rulebooks, instructions and recommendations); sluzbenilist.ba act pages; web searches for Brčko education
bylaws; and the act lists of Službeni glasnik Republike Srpske 2018–2026 (`gazette_toc.py --gazette rs`, patterns for each
title and 'OBRAZOVANJ'; complete except issues 2018/055 and 110, 2020/113, 2021/003, 2022/116, 2024/074 and 104, which
list no act) and of Službeni glasnik BiH 2024–2026 (`--gazette bih`, 'OBRAZOV', 'AKREDIT', 'VISOKOSKOL'; issues listing no act and with
no conclusive PDF unchecked, 2–5 a year), which found the amendment 36/26 of the register rulebook.

The Ministry's PDFs are its own copies of the signed acts (a cover page, the act, its signature, then forms and the
explanatory statement), with a clean Cyrillic text layer; they are not gazette pages, and the gazette texts (login
needed) could not be compared. The Ministry's page still links some acts the gazette lists as replaced, so each act's
currency was checked in the act lists, not on the page.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о оцјењивању ученика у настави и полагању испита у средњој школи (Minister; Zakon o srednjem obrazovanju i vaspitanju čl. 78 st. 11) | 24/19 | Ministry's copy | **Ingested** (48) |
| rs | Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем (čl. 108 st. 5) | 24/19 | Ministry's copy | **Ingested** (25) |
| rs | Правилник о упису и начину полагања испита ванредних ученика (čl. 98 st. 5) | 98/19 | Ministry's copy | **Ingested** (15) |
| rs | Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца (čl. 46 st. 5) | 5/24 (the earlier rulebook 65/19, 12/21 is not repealed by name) | Ministry's copy | **Ingested** (20); form not ingested |
| rs | Правилник о поступку спровођења стручно-педагошког надзора у средњој школи (čl. 166 st. 4) | 6/21 | Ministry's copy | **Ingested** (13) |
| rs | Правилник о садржају и начину полагања матурског испита у гимназији (čl. 80 st. 12) | 34/25 | Ministry's copy | **Ingested** (37) |
| rs | Правилник о стандардима рада наставника и стручних сарадника у средњој школи (čl. 105 st. 6) | 75/23 | Ministry's copy | **Ingested** (13); Прилог 1 not ingested |
| rs | Правилник о упису ученика у први разред средњих школа (čl. 63 st. 12) | 31/19, amended 36/25 and 36/26 | Ministry's copy of 31/19 only; the two amending rulebooks were not found (Ministry's folders, web search) | **Not ingested** (it would be out of date) |
| rs | Правилник о полагању стручног испита у средњој школи (čl. 112) | 66/21 (it replaced 26/19), amended 89/26 | The Ministry posts only the 2019 rulebook (26/19), labelled as current | **Not ingested** (66/21 and 89/26 not found) |
| rs | Правилник о садржају и начину вођења Регистра средњих школа (čl. 23 st. 4) | 70/23 | Ministry's copy without number and date in its signature line (an unsigned version) | Not ingested |
| rs | Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама, … у музичким школама; Правилник о условима и поступку избора и разрјешења директора средње школе (8/24); Правилник о садржају и начину вођења документације … у средњој школи (58/24 amends it); Правилник о 40-часовној радној седмици у средњој школи (three amendments); Правилник о нормативима и стандардима за финансирање средњих школа (with a correction); Уредба о педагошким нормативима за средње образовање и васпитање; Правилник о стручним профилима и звањима наставника … у гимназији (mostly a table) | 34/25 and others | Ministry's page (most) | Left for the follow-up issue |
| rs | Bylaws of the Zakon o osnovnom vaspitanju i obrazovanju 81/22 (e.g. директора основне школе 70/23, школског одбора 72/23, наставни план и програм 74/23, 77/24, 112/25, стручни испит у основној школи 103/26) and of the Zakon o visokom obrazovanju 67/20 | 2023–2026 | The Ministry's folders hold mostly the bylaws of the repealed primary law 44/17 and of the old higher-education law; higher education moved to the Ministry for Scientific-Technological Development and Higher Education | Left for the follow-up issue |
| state | Pravilnik o vođenju Državnog registra akreditiranih visokoškolskih ustanova u Bosni i Hercegovini (HEA director; Okvirni zakon o visokom obrazovanju čl. 49 al. 8) | 87/24 (it repealed 91/11), amended 36/26 | sluzbenilist.ba act pages (also HEA's PDF of 87/24) | **Ingested** (15), 36/26 applied (1 edit); annexes and forms not ingested |
| state | Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i Hercegovini (96/16); Odluka o kriterijima za akreditaciju studijskih programa prvog i drugog ciklusa studija (47/17) | 96/16, 47/17 | sluzbenilist.ba act pages: three articles and an annex of criteria, which the page prints **out of order** (the points of one criterion under the heading of another, the criteria in reverse); HEA posts PDFs | Not ingested; the annex needs the HEA PDF or a gazette page |
| state | Odluka o normama kojima se određuju minimalni standardi u području visokog obrazovanja u Bosni i Hercegovini (100/11, with an amending decision) | 100/11 | sluzbenilist.ba: points I–III and the 'Pravila' annex in prose (recommendations, 'treba') | Not ingested (no articles; an annex of guidance) |
| state | The Agency's other acts (criteria and procedure for selecting experts, instructions, recommendations) and APOSO's | — | HEA's page | Not ingested: internal procedure and recommendations |
| fbih | — | — | Education is a cantonal competence (MH-142) | No FBiH education bylaws |
| brcko | Bylaws of the Zakon o obrazovanju u osnovnim i srednjim školama and of the Zakon o visokom obrazovanju (Government, Odjeljenje za obrazovanje) | Službeni glasnik Brčko distrikta | bdcentral.net, which publishes the gazette, does not answer from the runner (2026-12-16); the Assembly's register holds laws only; web searches found no copy on an official site | **Not available** |

## Asylum law (MH-415)

The state Zakon o azilu, parent law of the health insurance Pravilnik for persons under international protection (MH-124,
MH-126). Recipe: `scripts/corpus/state_asylum.py`. Searched on 2026-12-16: the act lists of Službeni glasnik BiH 2016–2026
(`gazette_toc.py --gazette bih --match AZIL --match 'MEĐUNARODN.*ZAŠTIT'`, 972 issues; 57 issues list no act and their PDFs
were not conclusive, listed in the act's notes).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Zakon o azilu (Parliamentary Assembly) | Službeni glasnik BiH 11/16, Ispravka 16/16 (no amending act found) | sluzbenilist.ba act pages `/page/akt/inCqYohz4nh78h77PG4gI=` (11/16) and `/page/akt/c2pUXEz6Nok=` (16/16), free HTML | **Ingested** (83 articles), the Ispravka applied (3 edits); 440 norms |
| state | Pravilnik o azilu (Ministry of Security; čl. 81 st. 1), Pravilnik o dopunama Pravilnika o azilu | 69/16, 75/21 | act lists only (not opened) | Not ingested: outside this issue (procedure, forms, documents) |
| state | Pravilnik o standardima funkcioniranja i drugim pitanjima značajnim za rad centra za prihvat i smještaj tražilaca azila (Council of Ministers; čl. 81 st. 4) | 85/22 | act list only (not opened) | Not ingested: outside this issue |
| state | Zakon o kretanju i boravku stranaca i azilu, Chapter VII (36/08, 87/12) | — | — | Not ingested: ended by čl. 82 st. 1; applies only to cases pending on 27. 2. 2016 (čl. 82 st. 3) |

## Preschool and adult education laws (MH-418)

Roadmap phase 4, education sweep, a gap found in MH-144: the laws on preschool and on adult education at every level that
has them (FBiH none: education is cantonal, see the FBiH table). Recipe: `scripts/corpus/education.py`. Searched on
2026-12-16: APOSO's media list (`/bs/wp-json/wp/v2/media?search=zakon`, `search=predskol`), the National Assembly of RS's
adopted laws (`combine=predškolskom`, `combine=obrazovanju odraslih`, `combine=odraslih`; law pages give the gazette
numbers), the Brčko Assembly's register (directory listing `https://skupstinabd.ba/3-zakon/ba/`, folders matching 'pred',
'odrasl', 'obrazov', 'vaspit', 'odgoj') and the act lists of Službeni glasnik BiH 2007–2026 and Službeni glasnik Republike
Srpske 2021–2026 (`gazette_toc.py --match PREDSKOLSK --match ODRASLIH`).

**The state has no law on adult education**: the act lists of Službeni glasnik BiH 2007–2026 (`--match ODRASLIH`) list
none, and APOSO, which posts the state framework laws, lists none. The hits are two decisions of the Council of Ministers,
not laws: Odluka o usvajanju Principa i standarda u oblasti obrazovanja odraslih u BiH (39/14) and Odluka o usvajanju
Strateške platforme razvoja obrazovanja odraslih u kontekstu cjeloživotnog učenja u BiH (96/14); not ingested. For preschool
the act lists show only the framework law and the Zakon o Agenciji za predškolsko, osnovno i srednje obrazovanje (both 88/07),
no amending act (issues listing no act: 2007/017, 025 and a few a year from 2013 unchecked, as `gazette_toc.py` prints).

| Legal order | Act | Source | Status |
|---|---|---|---|
| state | Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (88/07) | APOSO, `/sadrzaj/uploads/Okvirni-zakon-o-predškolskom-odgoju-i-obrazovanju-u-Bosni-i-Hercegovini.pdf`: a page of Službeni glasnik BiH 88/07 (20. 11. 2007), text layer with two YU-font letters in titles | **Ingested** (MH-418); no amending law in the act lists |
| rs | Zakon o obrazovanju odraslih (111/21; repealed 59/09, 1/12) | National Assembly, `/la/akti/usvojeni-zakoni/zakon-o-obrazovanju-odraslih-0` (`Zakon. o obrazovanju odraslih_la.zip`, DOCX; `--word-numbering`). Gazette page 11 of 111/21 (čl. 50 st. 2–55) in the RS Ministry of the Interior's PDF of the Zakon o dopunama Zakona o republičkoj upravi (mup.vladars.rs, Wayback 20240714110116); the Ministry of Education and Culture's copy of the law (vladars.rs `PAO/PublishingImages/Pages/Srednje_obrazovanje/Закон о образовању одраслих.pdf`, Wayback 20260113134836, 7 pages) has no text layer and no filled outlines `render_outlines.py` can draw | **Ingested** (MH-418); čl. 1 to čl. 50 st. 1 not checked against the gazette |
| rs | Zakon o predškolskom vaspitanju i obrazovanju (100/25, 59/26; 100/25 replaced the law 79/15, 63/20, 64/22) | National Assembly, `/la/akti/usvojeni-zakoni/zakon-o-predskolskom-vaspitanju-i-obrazovanju-0` (`lat_zakon_o_predskolskom_vaspitanju_i_obrazovanju.zip`; Cyrillic `/ci/…/zakon_o_predskolskom_vaspitanju_i_obrazovanju.zip`), both legacy `.doc`, and 59/26 (`/akti/javna_rasprava/Zak o izmj i dop Zak o predskol vaspit.zip`, DOCX). Gazette page of 100/25 (issue pages, Cyrillic, text layer): Savez sindikata RS, `savezsindikatars.org/wp-content/uploads/2026/07/zakon-o-predskolskom-25.pdf` (the file moved from `/2025/11/`; the site's WordPress media list, `/wp-json/wp/v2/media?search=predskol`, finds it); its text layer runs the words of three lines together (`rs_education` `layer_fixes`). The Ministry's copies on vladars.rs (`PAO/PublishingImages/Pages/Predskolsko_Obrazovanje/`) are unreachable, not in the Wayback Machine for 2025–2026, and Save Page Now fails on them. No gazette page of 59/26 was found | **Ingested** (MH-423): `scripts/corpus/rs_education.py`, the .doc's 142 Word list numbers taken from the gazette page (the same numbers the .doc's own list tables give, read as a check in MH-423), 3 words and 2 commas corrected to the gazette; 59/26 checked against its adopted text only |
| brcko | Zakon o obrazovanju odraslih u Brčko distriktu Bosne i Hercegovine (50/18) | Assembly register, folder 'Zakon o obrazovanju odraslih' (`001 50-18 Zakon o obrazovanju odraslih B.pdf`), the only file | **Ingested** (MH-418) |
| brcko | Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine (13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25) | Assembly register, folder 'Zakon o preds--kolskom odgoju i obrazovanju': the original 13/07, each amending act, and an unofficial consolidated version of 2022 ('Neslužbena prečišćena verzija', to 13/21; footnote numbers and quotation marks of amended text run into the text, some paragraph numbers skip: čl. 18, 24, 31) | **Ingested** (MH-424) as a hand consolidation: 13/07 with all ten amending acts applied (`scripts/corpus/education.py`, every inserted text checked against its amending act; 13/22 čl. 1 as one edit per occurrence). The unofficial version is a re-edited Serbian-variant text and was read only for comparison. No gazette page checked: bdcentral.net does not answer from the runner |

## Education bylaws, part 2 (MH-420)

The rest of MH-143 (above), at most about twelve acts; recipe `scripts/corpus/education_bylaws.py`. Searched on
2026-12-16: the act lists of Službeni glasnik Republike Srpske 2018–2026 (`gazette_toc.py --gazette rs`, patterns
'OBRAZOVANJ', 'SKOL', 'UCENIK', 'STRUCNOG ISPITA', 'MATURSK', 'ZAVRSN'; complete except the issues listing no act listed under
MH-143) and of Službeni glasnik BiH 2011–2026 (`--gazette bih`, 'AKREDIT', 'VISOKOSKOL'; 1–13 issues a year listing no act
and with no conclusive PDF unchecked); the Wayback Machine's CDX of the RS Ministry of Education and Culture's folders
(`…/Ministarstva/mpk/*`, `…/mpk/PublishingImages/*`, `…/mpk/Pages/*`, `…/PAO/PublishingImages/Pages/Osnovno_obrazovanje/*`,
on vladars.rs and www.vladars.net) and its captures of the pages 'Средње образовање' (13 January 2026), 'Основно
образовање' (12 August 2025), 'Закони и правилници у образовању' (4 February 2026) and 'Полагање стручног испита' (1
October 2026); the Republic Pedagogical Institute (rpz-rs.org: 'Документациони центар', 'Корисни материјали', no
bylaws); web searches for each title; the HEA's page of accreditation documents. vladars.rs refuses connections from the
runner and from the fetch tool (2026-12-16), so only archived copies could be read.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама (čl. 80 st. 12) | 34/25 | Ministry's copy (page 'Средње образовање', Wayback) | **Ingested** (36: the copy numbers čl. 1–37 and has no 'Члан 21.'; čl. 26 cites čl. 21, LINT-00071) |
| rs | Правилник о садржају и начину полагања матурског испита у музичким школама (čl. 80 st. 12) | 34/25 | Ministry's copy | **Ingested** (34) |
| rs | Правилник о садржају и начину вођења документације и евиденције и обрасцима јавних исправа у средњој школи (čl. 151 st. 5) | 71/19, amended 58/24 | Ministry's copies of both | **Ingested** (37), 58/24 applied (10 edits); forms not ingested |
| rs | Правилник о упису ученика у први разред средњих школа (čl. 63 st. 12) | 31/19, amended 36/25 and 36/26 (act lists) | Ministry's copy of 31/19 only; no copy of 36/25 or 36/26 in the Ministry's folders (CDX), on its pages, on rpz-rs.org or found by web search | **Not ingested** (it would be out of date) |
| rs | Правилник o полагању стручнoг испита у средњој школи (čl. 112) | 66/21 (it replaced 26/19), amended 89/26 (act lists) | The Ministry posts only 26/19 (labelled current); its exam page (capture of 1 October 2026) links schedules and decisions, not the rulebook; no copy found elsewhere | **Not ingested** (neither 66/21 nor 89/26 found) |
| rs | Правилник о условима и поступку избора и разрјешења директора средње школе | 8/24 (act lists) | Not linked on the Ministry's page; no copy in its folders or found by web search | **Not ingested** (not found) |
| rs | Правилник о садржају и начину вођења Регистра средњих школа (čl. 23 st. 4) | 70/23 (act lists) | Ministry's copy without number and date in its signature line (an unsigned version); no signed copy or gazette page found | **Not ingested** |
| rs | Правилник о условима и поступку избора и разрјешења директора основне школе; Правилник о раду и поступку избора и разрјешења чланова школског одбора (Zakon o osnovnom vaspitanju i obrazovanju 81/22) | 70/23; 72/23 (act lists) | The Ministry's page 'Основно образовање' (capture of 12 August 2025) links PDFs of both titles (which versions they hold could not be read); vladars.rs refuses connections and the Wayback Machine holds no copy of either PDF (CDX and its availability API) | **Not ingested** (not readable); the other primary bylaws it links are of the repealed law 44/17 or older |
| rs | Правилник о 40-часовној радној седмици у средњој школи (82/21; amended 74/22, 70/23, 80/25); Правилник о нормативима и стандардима за финансирање средњих школа (109/23; Исправка 5/24); Уредба о педагошким нормативима за средње образовање и васпитање | — | Ministry's page (copies of most) | Not in this issue's list; ingested by MH-427 (below) |
| state | Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i Hercegovini | 96/16 | sluzbenilist.ba act page; HEA's PDF compared | **Ingested** (3 + Kriteriji) |
| state | Odluka o kriterijima za akreditaciju studijskih programa prvog i drugog ciklusa studija u Bosni i Hercegovini | 47/17 | sluzbenilist.ba act page; HEA's PDF compared | **Ingested** (3 + Kriteriji) |
| brcko | Education bylaws | — | bdcentral.net retried 2026-12-16: connection timed out (https and http) | **Not available** |

MH-143 noted that sluzbenilist.ba prints the annexes of 96/16 and 47/17 out of order. On 2026-12-16 both pages print the
criteria in order, in their HTML and in their text, and agree word for word with the HEA's PDFs except for punctuation,
the signature block and two spellings (listed in each act's notes); the page text is the one ingested.

## Education bylaws, part 3 (MH-427)

The RS secondary-school bylaws the Ministry of Education and Culture posts with their amendments, which MH-420 left
(above); recipe `scripts/corpus/education_bylaws.py`. Searched on 2026-12-16: the Ministry's page 'Средње образовање'
(`mpk/PAO/Pages/Srednje_obrazovanje.aspx`, Wayback capture of 13 January 2026), which links all seven files; the Wayback
Machine's CDX for each file on vladars.rs and www.vladars.net (one capture each on vladars.rs, of 13 January 2026; the
base rulebook and 74/22 also on www.vladars.net, 2023); and the act lists of Službeni glasnik Republike Srpske 2010–2026
(`gazette_toc.py --gazette rs`, patterns '40-CASOVN', '40 CASOVN', 'FINANSIRANJE SREDNJIH', 'NORMATIV.*SREDNJ', 'PEDAGOSKIM
NORMATIVIMA' for 2015–2026 and 'PEDAGOSKIM NORMATIVIMA', 'PEDAGOSKIM STANDARDIMA', '40-CASOVN', 'FINANSIRANJ.*SREDNJIH' for
2010–2014; issues listing no act with no conclusive PDF unchecked: 2010/045, 048, 051, 130, 2012/050, 080, 108, 2014/039,
105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104). vladars.rs refuses connections from the
runner, so only archived copies could be read.

The two rulebooks are the Ministry's own copies of the acts (a cover page, cut off; the financing rulebook also its
explanatory statement, cut off), with a Cyrillic text layer; not gazette pages. The Uredba's file is a copy of the gazette
pages themselves, printed with 'Microsoft: Print To PDF', every glyph drawn as an outline in blocks of whole words (so
`outline_text.py`, which needs one glyph per block, does not read it) and no text layer; it was transcribed by hand from
renderings (`render_outlines.py`, `scripts/corpus/transcribed/`), not machine-checked.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о 40-часовној радној седмици у средњој школи (Minister; Zakon o srednjem obrazovanju i vaspitanju čl. 114 st. 4) | 82/21, amended 74/22, 70/23, 80/25 (act lists: 10. 9. 2021, 5. 8. 2022, 8. 8. 2023, 16. 9. 2025) | Ministry's copies of all four (page 'Средње образовање', Wayback); the copy of 70/23 is unsigned ('Број: МИНИСТАР Датум:', no number or date) | **Ingested** (26, čl. 13 deleted by 74/22), the three amendments applied (15 edits). Article headings written 'Члaн' with a Latin 'a' (three of them open a page, which `pdf_text.py` would drop as running headers): read with `latin_a_lines` and corrected; the other 1 056 mixed-script words kept as published and counted in the notes |
| rs | Правилник о нормативима и стандардима за финансирање средњих школа (Minister; čl. 158 st. 7) | 109/23 (19. 12. 2023), Исправка 5/24 (19. 1. 2024) | Ministry's copies of both; the rulebook's copy is unsigned (no number or date) but has '3.' in čl. 11 st. 1–3 where the Исправка says the published text has it, so it is the published text | **Ingested** (38), the Исправка applied (3 edits) |
| rs | Уредба о педагошким нормативима за средње образовање (Government; Zakon o srednjem obrazovanju i vaspitanju 74/08 čl. 14 st. 4) | 4/11 (21. 1. 2011); no amending act and no new decree in the act lists 2010–2026 | Gazette pages 1–2 posted by the Ministry (the file named '… за средње образовање и васпитање') | **Ingested** (16), transcribed by hand. Still applied: the 2018 law requires a new Уредба о педагошким нормативима за средње образовање и васпитање (čl. 16 st. 2, čl. 172 st. 1) and until then applies bylaws of the law 74/08 not contrary to it (čl. 175); none was adopted. The tables of norms (čl. 10, 11 st. 2) were left for a separate publication, not in the gazette |
| rs | Уредба о педагошким стандардима за средње образовање (Government) | 5/10, amended 76/11, 70/13, 120/14 (act lists) | Not looked for (named in čl. 3 st. 2 of the Uredba above) | Not ingested: outside this issue |

## Sports law (MH-433)

Not a domain sweep: the RS Zakon o sportu was read for candidate BIH-0151 (the RS bylaw 48/24 čl. 38 st. 2 refers to "закон
којим се уређује област спорта"). Searched on 2026-12-16: the National Assembly of RS's adopted laws (`combine=sportu`: this
law, 79/20, and 73/08, an amending law of the earlier law 4/02) and the act lists of Službeni glasnik Republike Srpske
2020–2026 (`gazette_toc.py --gazette rs --match SPORT --match SPORTIST`; unchecked issues 113/20, 3/21, 116/22, 74/24, 104/24).

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Zakon o sportu Republike Srpske (79/20; repealed the law 4/02, 66/03, 73/08, 102/08) | National Assembly, `/la/akti/usvojeni-zakoni/zakon-o-sportu-republike-srpske` (`Pr zakona o sportu RS - lat_la.zip`, DOCX, Word list numbering; the Cyrillic `… - cir_ci.zip` is a legacy .doc). Gazette page of 79/20 (the issue's pages with the act, Cyrillic, text layer): High Judicial and Prosecutorial Council of BiH, `portalfo1.pravosudje.ba/vstvfo-api/vijest/download/88052` ('Zakon o sportu RS-79-2020.pdf'), found by a web search | **Ingested** (MH-433), `scripts/corpus/rs_sport.py`; 44 corrections to the gazette; norms for the athletes' and health-care provisions only (`norms_partial`) |
| rs | Правилник о здравственој заштити спортиста (47/21, 24. 5. 2021; Minister of Health and Social Protection with the consent of the Minister of Family, Youth and Sport, under the law's čl. 121; repealed the rulebook 28/02) | The whole issue 47/21 (24 pages, Cyrillic, text layer; PDF created 24 May 2021) as posted by the Sportski savez Republike Srpske, the sports association of the Republic: `ssrepublikesrpske.org/files/broj_47_21.pdf`, found by a web search (MH-439, 2026-12-17). Not a government site: the Ministry of Family, Youth and Sport posts the rulebook's pages on vladars.net (`mpos/Documents/Правилник о здравственој заштити спортиста_237941966.pdf`, its first page headed '8 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 47 24.5.2021. 889' as a web search indexes it, the header of page 8 of the association's file), but vladars.net refuses connections from the runner (also to a web-fetch agent) and the Wayback Machine has no capture of that file or of any other copy in the Ministry's folders (`mpos/`, `MZSZ/`, CDX read 2026-12-17). Also searched: the Ministry of Health's folders (`MZSZ/Documents`, `MZSZ/dokumenti/Documents`, Wayback), the JZU Zavod za medicinu rada i sporta Republike Srpske (`medicinaradaisporta.net`, pages 'Regulativa' and 'Dokumenti': they link only to a commercial database), the gazette's own notice of the issue (`slglasnik.org`, act list only; issue PDFs need a login). Amendments: act lists 2021–2026 (`gazette_toc.py --gazette rs --match SPORTIST`): none | **Ingested** (MH-439), `scripts/corpus/rs_sport_bylaws.py` (SHA-256 of the issue's PDF checked); 16 articles, 54 norms |

## RS Criminal Code, chapters for BIH-0318 (MH-584)

Not a domain sweep: the RS Krivični zakonik was read for candidate BIH-0318 (which offences of violence against a child fall
outside the groups of the RS Zakon o srednjem obrazovanju i vaspitanju čl. 102 st. 4). Only six chapters are ingested
(meta.json `excerpt`; `rs_education.build` option `chapters`). Searched on 2026-12-18: the National Assembly's adopted laws
(`combine=Krivičnog zakonika`, `combine=Krivični zakonik`, `combine=prestanku važenja`), the act lists of Službeni glasnik
Republike Srpske 2017–2026 (`gazette_toc.py --gazette rs --match KRIVICN --match "USTAVNOG SUDA"`; unchecked issues 55/18,
110/18, 113/20, 3/21, 116/22, 74/24, 104/24), and the Constitutional Court of RS's search form (`Odluke.aspx`, keyword
'Кривичног законика'; an ASP.NET postback: its hidden fields are posted back with `TBKeyword`). The court's PDFs
(`/database/pdf/U-NN_YY.pdf`) exist for older decisions (U-69/17) but answer 404 for the 2023–2025 ones; their decision
pages (`Odluke.aspx?…&odluka=N&odldet=M`) print the full text. The gazette's PDF editions (`online.slglasnik.org/sr/propisi/<n>-<year>/pdf/sr`)
need a login.

| Legal order | Act | Source | Status |
|---|---|---|---|
| rs | Krivični zakonik Republike Srpske (64/17, 104/18 U-69/17, 15/21, 89/21, 73/23, 105/24 U-73/23, 19/25, 31/25, 85/25 U-77/24, 92/25, 25/26, 78/26) | National Assembly, `/la/akti/usvojeni-zakoni/krivicni-zakonik-republike-srpske` (`Krivicni zakonik Republike Srpske_la.zip`, a legacy .doc; Word list numbers lost); amending laws on their law pages (15/21, 73/23 Latin DOCX; 31/25 Cyrillic though named `_la`; 89/21, 19/25, 25/26 under `usvojeni_zakoni/la/`, 78/26 under `javna_rasprava/`). 92/25 is the Zakon o prestanku važenja zakona (`usvojeni_zakoni/la/zakon_o_prestanku_vazenja_zakona.zip`), which repeals 19/25 among other laws. Base text compared with the **Prosecutor's Office of BiH's Cyrillic copy** (`tuzilastvobih.gov.ba/files/docs/Krivicni_zakonik_Republike_Srpske_64_17_s.pdf`; needs a browser User-Agent and `Accept` header, else 406), a typed copy, not gazette pages: the same word for word with case and punctuation. Constitutional Court: U-69/17 (`/database/pdf/U-69_17.pdf`; čl. 2, 56), U-73/23 (`Odluke.aspx?cat=13&subcat=39&lang=cir&odluka=1680&odldet=5023`; čl. 190 st. 6 in part), U-77/24 (`…odluka=1762&odldet=5269`; čl. 46a st. 3) | **Ingested in part** (MH-584), `scripts/corpus/rs_criminal_code.py`: GLAVA XI, XII, XIV, XV, XVI, XXV (63 articles), with 15/21, 73/23, 31/25 and U-73/23 applied (28 edits); the other amending acts touch only chapters left out. Norms for čl. 123 st. 1 tač. 7, 131, 132, 187, 190 (`norms_partial`) |

## Non-contentious procedure law (MH-440)

The RS Zakon o vanparničnom postupku, parent law of the Ministry of Justice's Pravilnik on the register of wills (6/26, čl.
207 st. 3; found in MH-434) and, through it, of the Notary Chamber's fee decision 35/26. Recipe:
`scripts/corpus/rs_noncontentious.py` (rs_education.build). Searched on 2026-12-17: the National Assembly of RS's adopted laws
(`combine=vanparničnom`: five law pages, the law, three amending laws and the 74/05 amendment of the 1989 law); the Ministry of
Justice of RS's folder `mpr/Documents/` in the Wayback Machine (the CDX list MH-399 made); the High Judicial and Prosecutorial
Council's portal (downloads 18127 and 17285, typed copies posted by courts); act lists of Službeni glasnik Republike Srpske
2009–2026 (`gazette_toc.py --gazette rs --from 2009 --to 2026 --match VANPARNI`; 2 179 issues, the 19 inconclusive ones named in the act's notes).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Zakon o vanparničnom postupku (National Assembly) | 36/09, 91/16, 16/23, 27/24 | Assembly ZIPs: 36/09 `Zakon_o_vanparnicnom_postupku_0.zip` (legacy .doc, paragraph and section numbers kept as Word list numbering), 91/16 `Zakon o izmj i dop Zakona o van postupku_la.zip` (.doc; 'lj'/'nj' typed with a Cyrillic 'ј'), 16/23 `Zak o izmj Zakona o vanparnicnom postupku_la.zip` (DOCX), 27/24 `lat_zakon_o_izmj_i_dop_zakona_o_vanparnicnom_postupku_la.zip` (.doc; zero-width non-joiners in 'd‌jeteta'). No gazette page found; the base text was compared with the Ministry of Justice of RS's Cyrillic PDF of the law as adopted (`vladars.net/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/zakon o vanparnicnom postupku.pdf`, Wayback Machine capture of 23 May 2012, the same file through February 2024): the same token for token once its paragraph and section numbers were put back. The courts' typed copies on the judicial portal (`portalfo1.pravosudje.ba/vstvfo-api/vijest/download/18127`: 36/09; `…/17285`: with 91/16) are edited (not the text) but agree with the 91/16 edits as applied. The Assembly's pages date 16/23 and 27/24 three to seven days after the act lists (20. 2. 2023, 26. 3. 2024); the act lists' dates are taken | **Ingested** (270 articles, 74 edits; 704 norms, coverage complete) |
| rs | Constitutional Court decisions on the law | — | Act lists name decisions by number only; a web search and the citations in 91/16, 16/23, 27/24 and the rulebook 6/26 name none | None found (not conclusive) |

## Treaty dates (MH-445)

The entry into force of the Sporazum između BiH i SR Jugoslavije o socijalnom osiguranju (Međunarodni ugovori 16/03,
čl. 44 st. 2: the first day after the month in which the instruments of ratification were exchanged). BiH publishes no
notice of it in Međunarodni ugovori (act lists 2001–2026, MH-438, MH-441). Searched on 2026-12-17; the date, 1 January
2004, and the quotes are in the agreement's `meta.json` notes. The day of the exchange itself was found nowhere.

| Body | Site | Access from the runner | Result |
|---|---|---|---|
| Ministry of Foreign Affairs of the Republic of Serbia | https://mfa.gov.rs (`/gradjani/usluge/sporazumi-o-socijalnom-osiguranju`, `/lat/…`, `/en/citizens/services/social-insurance-agreements`) | Yes | **The date**: per state, the agreement, its entry into force and the Serbian gazette (BiH: 1 January 2004; Službeni list SCG – Međunarodni ugovori 7/2003). A good first stop for any treaty Serbia is party to. |
| Federalni zavod za penzijsko i invalidsko osiguranje (FBiH liaison body, čl. 30) | https://www.fzmiopio.ba (`/rad-u-inostranstvu/`) | Yes, with a full browser user agent (406 to a bare `Mozilla/5.0`); WordPress search API `/wp-json/wp/v2/search?search=…` | **The date** ('stupio na snagu 01.01.2004.godine'), with the entry into force of BiH's other social security agreements and their gazette numbers. |
| Republički fond za penzijsko i invalidsko osiguranje (Serbia) | https://www.pio.rs (`/sr/medunarodni-ugovori`, `/medunarodni-ugovori/sporazumi/bih`, `/en/international-agreements`) | Yes | The agreement's text in Serbian, Cyrillic (`/sites/default/files/old/images/dokumenta/Sporazumi/bih.pdf`) and Latin (`/sites/default/files/Medjunarodni%20ugovori/ENG%202020/BiH-srp.pdf`, headed '"Službeni list SCG" - Međunarodni ugovori, broj 7/03'); no date. |
| Zavod za socijalno osiguranje (Serbia; liaison body) | https://www.zso.gov.rs (`/doc/sporazumi/BiH/…`) | **No**: the TLS chain does not verify, and with verification off every page returns the eUprava error page | Not read; search engines list the administrative agreement and the 2010 amendment there. |
| Republički fond za zdravstveno osiguranje (Serbia) | https://www.rfzo.rs | **No**: connection fails (http redirects to https, which fails) | Not read. |
| Fond zdravstvenog osiguranja Republike Srpske | https://zdravstvo-srpske.org (`/propisi-i-dokumenti/dokumenti/medjunarodni-sporazumi/`) | Yes | The agreement's text in Serbian, Latin (`/wp-content/uploads/2025/12/YU-Sporazum.pdf`); no date. |
| Fond za penzijsko i invalidsko osiguranje Republike Srpske | http://www.fondpiors.org (`/?page_id=91`, 'propisi'; https fails) | Yes, over http | The agreement's text as a Word file (`/wp-content/uploads/2025/08/sporazum-o-socijalnom-osiguranju-izmedju-bih-i-srj1.doc`, a CEKOS IN copy); no date. |
| Ministry of Civil Affairs of BiH; Ministry of Foreign Affairs of BiH | https://www.mcp.gov.ba, https://www.mvp.gov.ba | **No**: connection fails (http and https) | Not read. |

Not official, not used: a Radio Slobodna Evropa report on the 2010 amendment that web search results show giving the same date (not opened), paragraf.rs/.ba.

## Unsko-sanski kanton: health care laws (MH-150)

Roadmap phase 5. Health care in the canton is governed by the FBiH laws (Zakon o zdravstvenoj zaštiti 46/10 and the
others); the canton acts on it mostly by Government and Assembly decisions (founding and keeping the health institutions,
lists of medicines, the insurance of uninsured persons), which are not laws. Searched on 2026-12-17: the archive's issue
lists now need a subscriber's login (`/kategorija/N` redirects to `/kategorija/login`; the yearly 'Hronološki registar'
PDFs it links on vladausk.ba answer with the 'Nova web stranica je u izradi' page), but every issue still downloads without
one through `do.php?form=download&id=N`, which redirects to the file. Ids 1–780 were requested (698 issues, 1995 to 28/26,
the last id 738; some issues were uploaded twice under other ids, e.g. 2000 nos. 1–9 and Službeni list nos. 1–4) and the text layer of
each issue searched for law titles in capitals and in the tables of contents ('Zakon o …' with 'zdravstv', 'bolnic',
'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn', 'medicin', 'lječilišt') and for citations of cantonal laws ('Zakona o …
(„Službeni glasnik Unsko-sanskog kantona" / „Sl. glasnik USK" …)'). Not searchable: the issues of 1995–1999, 2000 nos.
1–9, 2001 no. 1 and 2005 no. 16 are scans without a text layer (no OCR on the runner); 8/10 answers 404; 5/98 is a damaged
file. No later issue cites a cantonal health law from those years; the Government's work programmes of 2014–2017 list the
hospital law as still to be drafted and a 'Zakon o bolničkoj djelatnosti' as planned (no such law found to 28/26).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Zakon o uvjetima za rad Kantonalne bolnice (Assembly, 19. 6. 2017; 'u vezi sa članom 100. Zakona o zdravstvenoj zaštiti' of the FBiH) | 12/17 (item 460) | Whole issue, id 391 (`files/599ab34ca13f8_12.pdf`, text layer; the first page's title block is read after its left column and dropped: `usk_education.cut`, `drop`) | **Ingested** (MH-150), `scripts/corpus/usk_health.py`; no amending law to 28/26 |
| canton-unsko-sanski | Pravilnik o uvjetima za rad Kantonalne bolnice (cantonal Minister of Health, Labour and Social Policy; the law's čl. 5 st. (1) and čl. 9) | 21/17 (item 935, pp. 1285–1307, 96 articles), Pravilnik o dopunama **24/20** (25. 9. 2020, item 875; first listed here as 20/20, which is id 515 of 21. 8. 2020 and does not contain it) | Whole issues, ids 404 (`files/5a2500c1e42c7_21.pdf`) and 519 (`files/5f6dab7252751_24.pdf`), text layer; bullets are the Symbol font's private-use U+F0B7 (read as '•'); paragraphs are not numbered and not indented, so one per printed line (`usk_education` options `line_paragraphs`, `breaks`, `continues`, `list_item`, read on the pages); 24/20 draws č, ž, đ as 'ĉ', 'ţ', 'Ċ' | **Ingested** (MH-477), `scripts/corpus/usk_health.py`, 24/20 applied by `amend.py`; the issues 22/17–28/26 (ids 405–738, all with a text layer) searched for further amending acts: none |
| canton-unsko-sanski | Odluka o zadržavanju prava i obaveza osnivača prema zdravstvenoj ustanovi Kantonalna bolnica "Dr. Irfan Ljubijankić" Bihać (Assembly) | 9/98, 18/12 | 9/98 is a scan without a text layer | Not ingested (a founding decision, not a law) |

## FBiH rulebook on space, equipment and staff of health institutions (MH-495)

The Federal Minister of Health's Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene
djelatnosti u zdravstvenim ustanovama (Zakon o zdravstvenoj zaštiti čl. 55 st. (4)), which the USK Zakon o uvjetima za rad
Kantonalne bolnice (12/17) čl. 6 and 7 apply to the Cantonal Hospital, citing it as 26/12, 23/13, 90/13, 15/14, 82/14 and
83/15. Recipe: `scripts/corpus/fbih_health_facilities.py`. Searched on 2026-12-17: the act lists of Službene novine FBiH
2012–2026 (`gazette_toc.py --gazette fbih --from 2012 --to 2026 --match "PROSTORA, OPREME I KADRA" --match "BLIZIM UVJETIMA
PROSTORA" --match "BLIZIM USLOVIMA PROSTORA"`; issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 not conclusive): the
rulebook in 26/12 (23. 3. 2012), its amendments 23/13 (Pravilnik o izmjeni), 90/13 (o dopuni), 15/14 and 82/14 (o izmjenama i
dopunama), 83/15 (o izmjeni), **58/18** (o izmjenama i dopunama) and **89/18** (o izmjenama), which the USK law does not
cite, and **a new rulebook of the same title in 5/20** (22. 1. 2020), whose čl. 221 repeals 26/12 with all eight acts, and
**a Pravilnik o izmjenama i dopunama of 5/20 in 1/26** (9. 1. 2026; after the Naredba o izmjenama i dopunama Naredbe o
standardima i normativima in the same issue), the only act amending it to 97/26. The Federal Ministry of Health's page of the Zakon o zdravstvenoj zaštiti (`fmoh.gov.ba/zakoni/3/…`)
posts only the repealed 26/12 (`uploads/files/Pravilnik_uvjetima_za_zdravstvene_ustanove.pdf`: gazette pp. 37–104, the
Croatian, Serbian and Bosnian texts, text layer); its list of regulations ('LISTA PROPISA - za WEB -azurirana 20072023.pdf')
cites the rulebook as 5/20. Web searches found 5/20 on uip-zzh.com only (the Uprava za inspekcijske poslove of Županija
Zapadnohercegovačka, an official cantonal body, already a source for MH-395), not on mz.ks.gov.ba, zzjzfbih.ba or the
Ministry's site.

**1/26 searched again on 2026-12-17 (MH-516).** Found on the site of the **Komora doktora stomatologije Federacije BiH**
(stomatoloskakomora.ba; the dental chamber, a professional body under the Zakon o stomatološkoj djelatnosti; WordPress, it
answers 406 to a bare `Mozilla/5.0` User-Agent and serves the PDF to the corpus User-Agent): its notice 'Novine u važećim
pravilnicima u oblasti stomatologije' of 12. 1. 2026 attaches `wp-content/uploads/2026/01/PRAVILNIK-ustanove-izmjena-2026.pdf`
(the Bosnian text, 11 pages, smallpdf export of a typed copy with a text layer, headed 'Službene novine Federacije BiH, broj
1/26', with the Ministry's number 02-02-7225-2/25 of 6. 1. 2026 and the minister's signature, not the gazette pages; SHA-256
`1ad52d0d…cc7d`) and the Pravilnik o dopuni Pravilnika o uvjetima za obavljanje privatne prakse of the same issue
(`…/Pravilnik-privatna-praksa-izmjena-2026-3.pdf`, not read). The notice says both were published on 6. 1. 2026 and enter
into force on publication; the act lists date 1/26 9. 1. 2026 and the copy's čl. 21 says the eighth day. Searched without
another copy: fmoh.gov.ba (the Wayback Machine's CDX of `fmoh.gov.ba/uploads/*` from 2025: every PDF and document
captured from 2025 on: the 46 hashed `file_manager` PDFs and documents by their text layer, the two scans captured in
2026 by their first page (a decision on funds of 31. 12. 2025 and a job notice), the other scans and two truncated files
by capture or creation date before 2026; the named `files/` uploads by title, the newest rulebook among them the
amendment of the immunisation rulebook, 53/25); uip-zzh.com (its four legislation pages
`zakoni-detaljno?id=1…6`: health uploads stop at November 2025; the CDX of `Datoteke/Legislativa/` holds only 5/20);
mzrss-zzh.com (the West Herzegovina Canton Ministry of Health: cantonal pharmacy rulebooks only); mz.ks.gov.ba (its page of
5/20, node 7664: **a 30-page scan of 5/20 with no text layer**, by its file name the gazette pages of 5/20,
`sites/mz.ks.gov.ba/files/2023-08/pravilnik_prostor_kadar_i_oprema_za_zdr._ustanove_sl._nov._fbih_5-20.pdf`, CCITT strips
too narrow for `g4.py`; no 1/26); vladahbz.com (Canton 10 Ministry of Health's regulations page: 26/12 and 15/14 only);
web searches for the title, the gazette number and phrases of the new čl. 118a. The act lists of 2026 were read again
(`gazette_toc.py --gazette fbih --from 2026 --to 2026`, 98 issues): 1/26 is the only act amending 5/20.

**The Bosnian text of 5/20 (MH-524).** Searched on 2026-12-17 for a Bosnian copy with a text layer: web searches for the
title with '5/20' and 'Član 1.' found only the uip-zzh.com copy (above) and the repealed 26/12; the Sarajevo Canton
legislation portal propisi.ks.gov.ba lists the rulebook (a search result, page
`content/pravilnik-o-bližim-uvjetima-prostora-opreme-i-kadra-za-osnivanje-i-obavljanje-zdravstvene`), but the site did not
answer the runner (timeout), the page answers 404 to a fetch from elsewhere, and the Wayback Machine has no readable capture
of it (its one capture answers 404, the Archive was 'Temporarily Offline' for the CDX of the site's files). So the act was
moved to the **scan on mz.ks.gov.ba** (node 7664; SHA-256 `985b7cb8…d239`, 30 pages = gazette pp. 44–73: the end of the
Serbian text, the whole Bosnian text from p. 44 to the signature on p. 73, 'MFP Locker @ Kanton Sarajevo', scanned
5. 2. 2020). Its pages are Konica Minolta mixed raster content: a JPEG background (baseline, quality 30) under a
2000 × 2700 CCITT mask with most of the text and small CCITT masks for pieces in another shade; part of the list dashes
are only in the JPEG background. `scripts/corpus/g4.py --place` draws all of it (`scripts/corpus/jpeg_gray.py` decodes the
background's luminance), and the text was transcribed by hand into
`scripts/corpus/transcribed/fbih-pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-5-20.txt`, checked by
`fbih_health_facilities.py` against the Croatian text (structure and numbers) and against the Bosnian text layer of p. 73
of the uip-zzh copy.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama (Federal Minister of Health) | 5/20 (22. 1. 2020; in force 30. 1. 2020) | mz.ks.gov.ba `sites/mz.ks.gov.ba/files/2023-08/pravilnik_prostor_kadar_i_oprema_za_zdr._ustanove_sl._nov._fbih_5-20.pdf`: gazette pp. 44–73, the **whole Bosnian text**, a scan with no text layer (above). uip-zzh.com `Datoteke/Legislativa/5_20251117_1012_pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-5-20.pdf`: gazette pp. 73–102, the end of the Bosnian text (čl. 219–222), the **whole Croatian text** and the start of a judgment of the Constitutional Court of the Federation; text layer with proper Unicode. The Serbian text (ending on p. 44, where the scan begins) is not ingested | **Ingested**, the **Bosnian** text transcribed from the scan (MH-524), 222 articles; until MH-524 the Croatian text (MH-495), now a check of the transcription |
| fbih | Pravilnik o izmjenama i dopunama Pravilnika o bližim uvjetima prostora, opreme i kadra … (Federal Minister of Health) | 1/26 (9. 1. 2026; in force 17. 1. 2026, applied from 1. 1. 2027 with the exceptions of its čl. 20) | The **Bosnian** text only: the dental chamber's typed copy (above; not the gazette pages). Not found on sluzbenilist.ba (subscription), fmoh.gov.ba, uip-zzh.com, mzrss-zzh.com, mz.ks.gov.ba, vladahbz.com, dztuzla.ba (MH-411) or in web searches (MH-495, MH-516) | **Applied** to 5/20 (MH-516; 25 edits); with the Bosnian text of 5/20 (MH-524) the act is in one language |
| fbih | The same title, 26/12 with 23/13, 90/13, 15/14, 82/14, 83/15, 58/18, 89/18 (repealed by 5/20 čl. 221 from 30. 1. 2020) | 26/12 … 89/18 | 26/12: the Federal Ministry of Health (above); the seven amending acts were not looked for | Not ingested (repealed) |

## Agricultural land law (MH-471)

The RS Zakon o poljoprivrednom zemljištu, which the candidate BIH-0229 needs for the notion of agricultural land (gap found
in MH-466). Recipe: `scripts/corpus/rs_agricultural_land.py` (rs_education.build, option "cyrillic"). Searched on
2026-12-17: the National Assembly of RS's adopted laws (`combine=poljoprivrednom zemlji`, Latin and Cyrillic lists: the law,
six amending laws, and 49/04, which amended the earlier law 14/04); the Ministry of Agriculture, Forestry and Water
Management's folder `mps/Documents/` in the Wayback Machine (CDX of `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/`); rgurs.org
in the Wayback Machine (CDX); act lists of Službeni glasnik Republike Srpske 2006–2026 (`gazette_toc.py --gazette rs --from
2006 --to 2026 --match "POLJOPRIVREDNOM ZEMLJI" --match "POLJOPRIVREDNO ZEMLJI"`) and of Službeni glasnik BiH 2020 (for
U-8/19; it lists no decision of the Constitutional Court); ustavnisud.ba; web searches.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Zakon o poljoprivrednom zemljištu (National Assembly) | 93/06, 86/07, 14/10, 5/12, 58/19, 119/21, 106/22 | Assembly: 93/06 `Zakon_o_poljoprivrednom_zemljistu_2.zip` (legacy .doc, Latin; `_0.zip` is the Cyrillic .doc), 86/07 text printed on its law page, 14/10 `izmjene_i_dopune_Zakona_o_poljoprivrednom_zemljistu_0.zip` (.doc), 58/19 `Zakona izmj dop Zak poljoprivrednom zemljistu_ci.zip` (Cyrillic .doc; **the Latin `_la.zip` holds an empty file**), 119/21 and 106/22 `lat … _la.zip` (DOCX). **5/12: the Assembly's page (`…-zakona-o-poljoprivrednom-zemljistu-1`) attaches the 2006 law** (Latin `_1.zip` and Cyrillic `_0.zip` alike), so it has no adopted text. **Gazette pages of all seven laws**: rgurs.org `uploads/laws/81_1. Закон о пољопривредном земљишту са измјенама и допунама.pdf` (Wayback capture 2023-03-14; rgurs.org does not answer), 35 pages: 93/06, 86/07 and 14/10 in the Cyrillic YU font 'CirTimes New Roman' (`yu_font.cyrillic_paragraphs`; superscripts marked by `pdf_text.py`, read with the page option `superscripts`), 5/12 with a space at every hyphenation point (`syllable_spaces`), 58/19, 119/21, 106/22 plain; the Assembly's older site had the same law in `/dokumenti/zakoni/Zakon o poljoprivrednom zemljistu.rar` (2016 capture, not used). The Ministry of Agriculture's `mps/Documents/закон о пољопривредном земљишту 93 06.pdf`, `… 86 07.pdf`, `… 14 10.pdf` are Cyrillic printouts of the adopted texts, not gazette pages | **Ingested**, consolidated by hand (78 corrections to the gazette's wording, 173 edits; MH-471), in Cyrillic |
| state | Constitutional Court of BiH, U-8/19 (6 February 2020): čl. 53 of the law not in conformity with the BiH Constitution, annulled | Službeni glasnik BiH (issue not identified) | ustavnisud.ba `uploads/odluke/_bs/U-8-19-1212620.pdf` (text layer); found by a web search | Applied (čl. 53 kept without text, meta.json `repealed`) |
| rs | Constitutional Court of RS decisions on the law | — | Act lists name decisions by number only; the citations in the amending laws name none | None found (not conclusive) |

## Rulebook on election to academic titles (MH-484)

The RS Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања, the rulebook the
minister adopts under the Zakon o visokom obrazovanju čl. 87 st. 1 and from whose entry into force čl. 138 st. 3 applies the
law's minimum conditions for election (čl. 81–85). Recipe: `scripts/corpus/education_bylaws.py` (the act `pravilnik-o-uslovima-za-izbor-…`).
Searched on 2026-12-17: act lists of Službeni glasnik Republike Srpske 2020–2026 (`gazette_toc.py --gazette rs --from 2020
--to 2026`, patterns 'IZBOR U NAUCNO', 'SARADNICKA ZVANJA', 'IZBOR U ZVANJ', 'KATEGORIZACIJ.*CASOPIS', 'VISOKOM
OBRAZOVANJU'; 850 issues, not conclusive: 2020/113, 2021/003, 2022/116, 2024/074, 104); web searches for each title (Latin and
Cyrillic) and gazette number; the Wayback Machine's CDX for the Ministry's folder (`…/Ministarstva/mnrvoid/`: 14 captures,
none of the rulebooks; the Archive answered 'Temporarily Offline' to part of the requests). vladars.rs was not tried again
(it refuses the runner, MH-420).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања (first rulebook; Minister for Scientific-Technological Development, Higher Education and Information Society) | 2/22 (17. 1. 2022) | Only a copy in the style of a commercial consolidation ('("Сл. гласник РС", бр. 2/2022)', no enacting sentence or signature) on the site of the University of Bijeljina (ubn.rs.ba), not an official source; its čl. 9 there reads 'ступа на снагу осмог дана од дана објављивања' | **Not ingested** (no official copy); repealed by 69/23 čl. 40 |
| rs | Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања (Minister; Zakon o visokom obrazovanju čl. 87 st. 1) | 69/23 (2. 8. 2023) | Gazette pages of issue 69/23 (acts 1702–1707, text layer) posted by the Faculty of Orthodox Theology of the University of East Sarajevo (`bogoslovski.ues.rs.ba/wp-content/uploads/2024/02/Sluzbeni-glasnik-RS-69-23-…pdf`) | **Ingested** (41), 53/24 applied (4 edits) |
| rs | Правилник о измјенама и допунама Правилника о условима за избор … (Minister for Scientific-Technological Development and Higher Education) | 53/24 (18. 6. 2024) | The Ministry's signed copy (number and date) posted by the University of East Sarajevo (`ues.rs.ba/wp-content/uploads/2025/09/13.1.-Pravilnik-o-izmjenama-izbor-u-zvanja.pdf`); no gazette page found | Applied to 69/23 |
| rs | The same acts in English and a consolidated text of 69/23 with 53/24 | — | University of East Sarajevo (translations, 2026) and ubn.rs.ba (consolidation in the style of a commercial database) | Not used as text; the ingested text was compared with the ubn.rs.ba consolidation word for word only to look for reading errors (it agrees except where that copy drops the hyphen of a compound broken at a line end) |

## Unsko-sanski kanton: internal affairs laws (MH-152)

Roadmap phase 5. Searched on 2026-12-17 in the text of every issue of the gazette archive that MH-150 mapped (ids 1–738 of
`do.php?form=download&id=N`, 1995 to 28/26; ids 739 and later are still empty), for law titles in capitals that name
'unutrašnjim poslovima', 'policijskim službenicima' or 'plaćama i naknadama policijskih' (also spaced, 'Z A K O N'), and for
citations of cantonal laws ('Zakona o unutrašnjim poslovima / policijskim službenicima … („Službeni glasnik …", broj: …)'),
whose gazette lists give the amendments: the latest issues cite '13/16, 16/17 i 8/24' and '27/24' (or '27/24 – prečišćeni
tekst'). The scans of 1995–2000 were not searched (no text layer); the acts in force replaced those of that time (the 13/16
law repealed the Zakon o unutrašnjim poslovima 1/97, 1/02, 6/02, 8/02, 11/03; the police officials law of 14/06 is the
base of the 27/24 consolidated text). A 'Zakon o plaćama i naknadama policijskih službenika' is listed in the Government's
2013 work programme only; no such law was found to 28/26.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Zakon o unutrašnjim poslovima Unsko-sanskog kantona (Assembly, 25. 8. 2016) | 13/16 (item 643), Zakon o izmjeni 16/17 (item 660), Zakon o izmjenama i dopunama 8/24 (item 313) | Whole issues, ids 20 (`files/sl_glasnik_2016/Sl.gl.13-16.pdf`), 398 (`files/59db1e3d1bb48_16.pdf`), 646 (`files/65eb246986bf0_08.pdf`), text layer | **Ingested** (MH-152), `scripts/corpus/usk_internal_affairs.py`; amendments applied by hand (no consolidated text found) |
| canton-unsko-sanski | Zakon o policijskim službenicima Unsko-sanskog kantona – prečišćeni tekst (Assembly commission, 30. 5. 2024; of 14/06, 5/08, 3/14, 31/18, 8/24) | 27/24 (item 1253) | Whole issue, id 665 (`files/66f2b262cba9d_27.pdf`, text layer; the act ends at the commission chair's signature line, which starts 'Predsjedavajuća Komisije za ustavna, Broj:': `usk_education.cut`, `end`) | **Ingested** (MH-152); 8/24 (item 314) read to check the consolidation |
| canton-unsko-sanski | Zakon o oružju i municiji Unsko-sanskog kantona (15/21, id 542), Zakon o izmjenama i dopuni 16/22 (id 580); earlier Zakon o oružju i municiji 11/07 (id 209) | 15/21, 16/22 | Whole issues, text layer | Not ingested: weapons law of the Ministry's field, outside 'internal affairs and police officials' (the issue's scope) |
| canton-unsko-sanski | Zakon o javnom redu i miru (8/02, id 301) | 8/02 | Whole issue, text layer (old font) | Not ingested (public order; amendments not checked) |
| canton-unsko-sanski | Zakon o slobodi mirnog okupljanja (4/24, id 642) | 4/24 | Whole issue, text layer | Not ingested (public assembly) |
| canton-unsko-sanski | Uredba o stavljanju van snage Uredbe o uspostavljanju Policijskog odbora za policijske službenike USK (Government, 27/24, item 1254; repeals the Uredba 17/06), and the minister's rulebooks under both laws | various | Whole issues | Not ingested (bylaws) |
## Spatial planning and legalisation laws (MH-490)

The RS Zakon o uređenju prostora i građenju and the Zakon o legalizaciji bespravno izgrađenih objekata, on which the RS Zakon o
poljoprivrednom zemljištu makes the change of purpose of agricultural land depend (gap found in MH-483). Recipe:
`scripts/corpus/rs_spatial_planning.py` (rs_education.build, option "cyrillic"). Searched on 2026-12-17: the National
Assembly of RS's adopted laws (`combine=uređenju prostora`, `combine=legalizacij`, `combine=bespravno`, Latin and Cyrillic
law pages); the Ministry for Spatial Planning, Civil Engineering and Ecology's folder `mgr/Documents/` in the Wayback Machine
(CDX of `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mgr/`; a wider CDX search of vladars.net failed, the Internet Archive
being offline that afternoon); act lists of Službeni glasnik Republike Srpske 2013–2026 (`gazette_toc.py --gazette rs --from
2013 --to 2026 --match "UREDJENJU PROSTORA" --match "UREDENJU PROSTORA" --match LEGALIZACIJ --match BESPRAVNO`); every
decision of the Constitutional Court of RS listed in 2/15 and 104/18 (ustavnisud.org `/database/pdf/U-NN_YY.pdf`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| rs | Zakon o uređenju prostora i građenju (National Assembly) | 40/13, 106/15, 3/16 (ispravka), 84/19 | Assembly: 40/13 `Zakon_o_uredjenju_prostora_i_gradjenju.zip` (legacy .doc, Latin; the section numbers are Word list numbering, not in the text), its Cyrillic page `Zakon_o_uredjenju _prostora_i_gradjenju.zip`; 106/15 `zakon o uredjenju prostora i gradjenju_la.zip` and `Zakon_o_uredjenju_prostora_i_gradjenju_ci.zip` (DOCX); 84/19 `Zak o izmj i dop Zak o uredjenju prostora i gradjenju_la.zip` (DOCX) and `…_ci.zip` (legacy .doc). **Gazette text of 40/13**: the Ministry's `mgr/Documents/Закон о уређењу простора и грађењу_005673978.pdf` (Wayback capture 2015-05-28), 45 pages in the gazette's typesetting with 'с.р.' but without running headers or page numbers; spaces at every hyphenation point (`syllable_spaces`); Latin look-alike letters inside 21 Cyrillic words (page option `lookalikes`). The Ministry's PDFs of 106/15 (`…_599100601.pdf`, 2018) and 84/19 (`…_300077961.pdf`, 2020) are Cyrillic copies of the adopted texts, **not gazette pages**; no gazette page of 106/15 or 84/19 was found. 3/16: the Ministry's PDF of the correction (`Исправка …_334317133.pdf`, 2019). `mgr/PAO/Documents/Zakon_o_uredjenju_prostora_i_gradjenju.pdf` is the Government's draft of 2007 (another law), not used | **Ingested**, consolidated by hand (102 corrections, 121 edits; MH-490), in Cyrillic; chapter V (legalisation) deleted by 84/19 |
| rs | Constitutional Court of RS, U-82/13 (22 December 2014; čl. 161, 162, 163 st. 1–3 and 5, 164 unconstitutional) and U-3/16 (31 October 2018; čl. 160а) | 2/15, 104/18 | ustavnisud.org `U-82_13.pdf`, `U-3_16.pdf` (text layer); the other decisions listed in 2/15 (U-46/13, 57/13, 60/13, 66/13, 67/13) and 104/18 (U-47/17, 62/17, 69/17, 101/17, 104/17) concern other acts | Applied (the articles were later deleted by 106/15 and 84/19) |
| rs | Zakon o legalizaciji bespravno izgrađenih objekata (National Assembly) | 62/18, 93/22 | Assembly: 62/18 `Zakon o legal bespravno izgradjenih objekata_la.zip` (legacy .doc, Latin) and `Zak legal izgradjenih objekata_ci.zip`; 93/22 `lat Zakon o izmj i dop Zakona o legalizaciji bespravno izgradjenih objekata_la.zip` (DOCX) and `Zakona o izmj i dop … , hp_ci.zip` (legacy .doc). The Ministry's `mgr/Documents/Закон о легализацији бесправно изграђених објеката_046787303.pdf` (Wayback capture 2022-10-06) is a Cyrillic copy of 62/18 as adopted (no 'с.р.'), used as `base_copy`. **No gazette page of 62/18 or 93/22 was found** | **Ingested** (0 corrections, 7 edits; MH-490), in Cyrillic |
| rs | Uredba o uslovima, načinu obračuna i plaćanju naknade za legalizaciju objekata (Government) | 97/13, 23/16 | Act lists; the Ministry's `mgr/Documents/uredba o uslovima, nacinu obracuna i placanju naknade za legalizaciju.pdf` (Wayback, 2019) | Not ingested: a bylaw of the 2013 law's chapter V, which 84/19 deleted |

## Unsko-sanski kanton: spatial planning and construction (MH-154)

Roadmap phase 5. Searched on 2026-12-17 in the text of every issue of the gazette archive that MH-150 mapped (ids 1–738 of
`do.php?form=download&id=N`, 1995 to 28/26; ids 739–750 still redirect to an empty `files/`), for law titles in capitals
that name 'prostornom uređenju', 'građenju', 'gradnji', 'građevinsk…', 'urbanis…', 'zemljišt…', 'legalizacij…' (also
spaced, 'Z A K O N'), and for citations of the law ('Zakon(a) o prostornom uređenju i građenju … („Službeni glasnik …",
broj: …)'), whose gazette lists give its history: 10/11, 13/11, 19/11; prečišćeni tekst 12/13; 3/16, 15/20, 10/22, 23/23,
7/24, 13/24, 1/25; Novi prečišćeni tekst 8/25; 8/26. One law covers both fields; it repealed the Zakon o prostornom
uređenju 9/02, 4/04 and the Zakon o građenju 6/05, 22/07 (8/25 čl. 194). The scans of 1995–2000 were not searched.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-unsko-sanski | Zakon o prostornom uređenju i građenju – Novi prečišćeni tekst (Assembly's legislative commission, 6. 3. 2025; of 12/13 – prečišćeni tekst, 3/16, 15/20, 10/22, 23/23, 7/24, 13/24, 1/25) | 8/25 (item 435, pp. 1–57) | Whole issue, id 687 (`files/67ef839783d9a_08.pdf`, text layer; the act ends at the commission chair's line, `end`; čl. 187's two-line title and čl. 195's two-line indent rejoined, `continues`, `relines`) | **Ingested** (MH-154), `scripts/corpus/usk_spatial.py` |
| canton-unsko-sanski | Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju (Assembly, 24. 3. 2026; čl. 71, 91, 107; in force 22. 4. 2026) | 8/26 (item 346) | Whole issue, id 718 (`files/69df34104e815_08.pdf`, text layer; the first page's title block is drawn inside the new čl. 71 st. (4) and dropped, `amending_act_text` option `drop`) | **Applied** (MH-154) by `amend.py`; no later amending law, correction or court decision in the issues to 28/26 |
| canton-unsko-sanski | Zakon o prostornom uređenju i građenju 10/11 (Assembly, 15. 6. 2011; in force 5. 7. 2011) and the laws amending it before 8/25: 13/11, 19/11, 8/13 (named only by the consolidated text 12/13, not by 8/25 čl. 195), 3/16, 15/20, 10/22, 23/23, 7/24, 13/24, 1/25; the consolidated text 12/13 | 10/11 … 1/25 | Whole issues, ids 124, 127, 133, 64, 68, 10, 509, 574, 631, 645, 651, 680 (text layer; 2011–2016 files under `files/sl_glasnik_<year>/`) | **Read** (MH-598): mastheads and final articles checked and written to the act's amending_acts.jsonl by `scripts/corpus/usk_spatial_history.py`, the dates in meta.json `validity` (`enacted_by` 10/11), the edits law by law in documentation/leads/mh-598-usk-spatial-history.md; not ingested as acts (their text is in 8/25) |
| canton-unsko-sanski | Zakon o legalizaciji bespravno izgrađenih građevina i zahvata | 19/18 (id 442) | Whole issue, text layer | Not ingested: repealed by the Zakon o stavljanju van snage … 28/19 (id 488; procedures begun under it are finished under it unless the party asks for the Zakon o prostornom uređenju i građenju) |
| canton-unsko-sanski | Zakon o socijalnom stanovanju USK (15/23, id 623), Zakon o korištenju, upravljanju i održavanju zajedničkih dijelova i uređaja zgrada (id 664), Zakon o komunalnim djelatnostima (and its amendments, e.g. id 698) | various | Whole issues, text layer | Not ingested: housing and communal services, outside spatial planning and construction |
| fbih | Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije BiH (2/06 … 72/24), which the cantonal law cites (čl. 32 st. (5)) | Službene novine FBiH | See 'FBiH spatial planning framework law (MH-501)' | **Ingested** (MH-501) |

## FBiH spatial planning framework law (MH-501)

The FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine, the framework the
cantonal spatial planning laws work within (USK Zakon o prostornom uređenju i građenju čl. 32 st. (5); needed by MH-155 and
MH-227). Recipe: `scripts/corpus/fbih_spatial.py` (procurement.build_act; `--compare` diffs the rebuild against the Ministry's
consolidation). Searched on 2026-12-17: the Government of FBiH's old register of laws 2006–2018 (`fbih_register.py list`) and
its new registers 2019–2026 (the 2021 register names 85/21 and 92/21 without a page; 2024 links 72/24); the Federal Ministry
of Spatial Planning's page of laws (`fmpu.gov.ba/legislativa/zakoni/`); act lists of Službene novine FBiH 2006–2026
(`gazette_toc.py --gazette fbih --from 2006 --to 2026 --match "PROSTORNOM PLANIRANJU" --match "KORI.TENJU ZEMLJI" --match
"PROSTORNI PLAN"`).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Parliament) | 2/06 (18. 1. 2006) | Government's old register `bosanski/zakoni/2006/zakoni/5bos.htm` (Bosnian; `5hrv.htm` Croatian), not a gazette page; its title line misprints 'PLANIRANU'. **No free gazette page of 2/06** (sluzbenilist.ba needs a subscription). The Ministry's link to a PDF of '2/06 … 45/10' (`wp-content/uploads/2020/07/Zakon-o-prostornom-planiranju-…-45-10.pdf`) answers 404 | **Ingested** (MH-501) |
| fbih | Amending laws 72/07, 32/08, 4/10, 13/10, 45/10 (Parliament) | 72/07, 32/08, 4/10, 13/10, 45/10 | Government's old register: `2007/zakoni/17bos.htm`, `2008/zakoni/13bos.htm`, `2010/zakoni/3bos.htm`, `2010/zakoni/20bos.htm`, `2010/zakoni/38bos.html`. 4/10's lists in čl. 22b, 46b, 46c, 55a are printed without labels (Bosnian and Croatian pages alike) | **Applied** (MH-501) |
| fbih | Zakon o dopunama 85/21, Zakon o dopuni 92/21, Zakon o izmjenama i dopunama 72/24 (Parliament) | 85/21, 92/21, 72/24 | Gazette pages on the Ministry's site (`wp-content/uploads/2021/12/…-85-21.pdf`, `…-92-21.pdf`, `2024/09/Zakon_prostorno_izmjene_i_dopune_72-24.pdf`; text layers). 92/21's page is set in three columns whose text layer interleaves the three versions; its Bosnian text was read from pypdf's layout extraction (transcription in the recipe). 72/24 breaks words with an en dash and a space ('dokume– nata') and three compounds after their hyphen | **Applied** (MH-501) |
| fbih | Unofficial consolidated text (the Ministry, 13 September 2024, through 72/24) | — | `wp-content/uploads/2024/09/Zakon_prostorno_precisceni_nesluzbeno_sept2024.doc` (legacy Word, `doc_text.py`) | Compared, not used: it rewords the text in places (ekavian 'opštine', 'urediće'; 'regulacionih') and numbers lists the amending law prints without labels |
| fbih | Constitutional Court of FBiH decisions on the law | — | Not searched | — |

## FBiH framework laws for the cantonal internal affairs laws (MH-499)

Gap found in MH-153: the USK Zakon o unutrašnjim poslovima cites the federal Zakon o unutrašnjim poslovima (čl. 81 st. 1) and
applies the Zakon o ministarskim, vladinim i drugim imenovanjima 'ukoliko nije drugačije određeno' (čl. 32 st. 5; Zakon o
policijskim službenicima USK čl. 125 st. 8). Searched on 2026-12-17 in the act lists of Službene novine FBiH 2003–2026
(`gazette_toc.py --gazette fbih --match 'UNUTRASNJIM POSLOVIMA' --match MINISTARSKIM`; unchecked issues 2012/072, 2018/090,
2019/059, 061, 2022/004, 005) and in the Government's registers (old register 2002–2018 via `fbih_register.py list`; the
newer yearly registers 2019–2026, whose 2023, 2025 and 2026 pages did not load, list neither law).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine | 81/14 (3. 10. 2014) | Government register, `/bosanski/zakoni/2014/zakoni/44.htm` (Bosnian; no Croatian page linked) | **Ingested** (MH-499), `scripts/corpus/fbih_interior.py`; no amending act in the act lists |
| fbih | Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (earlier laws) | 19/03 with Ispravka 21/03; 49/05 with Zakon o dopunama 75/13 | Government register (`2003/zakoni/3bos.htm`, `2005/zakoni/30bos.htm`, `2013/zakoni/33bos.html`) | Not ingested: repealed by 81/14 čl. 102 (49/05, 75/13); the issue named 49/05, which no longer applies |
| fbih | Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine | 12/03 (HR's Odluka kojom se donosi Zakon o ministarskim i vladinim imenovanjima FBiH, 28. 3. 2003), 34/03 (Parliament, 25. 7. 2003), 65/13 (Zakon o izmjenama i dopunama, 23. 8. 2013) | Government register, `2003/zakoni/44bos.htm` (34/03; the 2003 register starts with 19/03, so 12/03 was not read) and `2013/zakoni/21bos.html` (65/13); Croatian pages `44hrv.htm`, `21hrv.html` not used | **Ingested** (MH-499): 34/03 with 65/13 applied by `amend.py` (no official consolidated text found) |

## FBiH Zakon o organizaciji organa uprave (MH-513)

Gap found in MH-499: the Zakon o unutrašnjim poslovima FBiH 81/14 bases federal–cantonal relations on 'čl. od 83. do 86.
Zakona o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH, br. 35/05)' (čl. 65) and
lets the federal bodies perform a canton's tasks directly 'u skladu sa čl. 85. i 86.' (čl. 67); the USK Zakon o unutrašnjim
poslovima cites it too (čl. 22). Searched on 2026-12-17 in the act lists of Službene novine FBiH 2005–2026 (`gazette_toc.py
--gazette fbih --match 'ORGANIZACIJI ORGANA UPRAVE' --match 'ORGANIZACIJI UPRAVE' --match 'ORGANA UPRAVE U FEDERACIJI' --match
'ZAKON O UPRAVI'`; unchecked issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005) and in the Government's registers (old
register 2005–2018 via `fbih_register.py list`; newer yearly registers 2019–2022 and 2024, the 2023, 2025 and 2026 pages did not
load). The Government's site and sluzbenilist.ba each stopped answering for a while during the session and came back.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine | 35/05 (20. 6. 2005) | Government register, `/bosanski/zakoni/2005/zakoni/26bos.pdf` (Bosnian PDF with a text layer; `26hrv.pdf` Croatian, not used) | **Ingested** (MH-513), `scripts/corpus/fbih_administration.py`; no amending act in the act lists |
| fbih | Zakon o upravi u Federaciji Bosne i Hercegovine | 28/97, 26/02 | — | Not ingested: repealed by 35/05 čl. 155 |
| fbih | Pravilnik o obliku i sadržaju iskaznice inspektora organa uprave u FBiH (Federal Ministry of Justice) | 73/06, 15/08 | Act lists only | Not ingested: the inspector's identity card, no bearing on federal–cantonal relations |

## FBiH Zakon o inspekcijama (MH-530)

Gap found in MH-523: the Zakon o organizaciji organa uprave čl. 117 applies its inspection articles to inspections organised in
special inspection administrations 'samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena'.
Searched on 2026-12-17 in the act lists of Službene novine FBiH 2005–2026 (`gazette_toc.py --gazette fbih --match INSPEKCIJAMA`;
unchecked issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005), in the Government's old register (2005–2018, `fbih_register.py
list`) and in the decision search of the Constitutional Court of FBiH (ustavnisudfbih.ba: the form at `/bs/odluke/odluke_pretraga.php`
posts to `/bs/search_results.php`; its full-text and 'Osporeni akt' queries returned nothing from the runner, but a query by decision
number (`broj_odluke`, the option values of the form) works, and each decision's text is at `/bs/open_page_nw.php?l=bs&pid=<value>`;
the 'Osporeni akt' list names three challenges to the inspection laws, found by querying every decision of 2014–2017). The gazette
act lists do not show the Court's judgments under the law's title.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o inspekcijama Federacije Bosne i Hercegovine | 73/14 (10. 9. 2014) | Government register, `/bosanski/zakoni/2014/zakoni/34.htm` (Bosnian HTML; `34h.htm` Croatian, not used) | **Ingested** (MH-530), `scripts/corpus/fbih_inspections.py`; no amending act in the act lists |
| fbih | Presuda Ustavnog suda FBiH U-1/15 (13. 12. 2016): čl. 37 and čl. 44 st. 1 and 3 not in conformity with the FBiH Constitution | 19/17; Rješenje o neizvršenju 79/18 | ustavnisudfbih.ba, `pid=492` | **Applied** (MH-530): the provisions are removed, čl. 37 recorded in `repealed` |
| fbih | Presuda Ustavnog suda FBiH U-25/17 (24. 1. 2023): čl. 40 does not violate Tuzla's right to local self-government | 15/23 | ustavnisudfbih.ba, `pid=796` | Read: no change to the text |
| fbih | Zakon o inspekcijama Federacije Bosne i Hercegovine, consolidated by the Federal Administration for Inspection Affairs ('73/2014 i 19/2017 – odluka US') | — | fuzip.gov.ba, `/wp-content/uploads/2022/11/Zakon_o_inspekcijama_federacije_bih_sl_novine_fbih_broj_73_2014_19_2017_odluka_us.pdf` (WordPress media search 'inspekcijama') | Not a source of text; compared word by word with the register page: agrees except for the annulled provisions |
| fbih | Zakon o inspekcijama u Federaciji BiH | 69/05 | Government register, `2005/zakoni/40bos-OK.htm` | Not ingested: repealed by 73/14 čl. 178 st. 1 (the Court's 'Osporeni akt' list also names a challenge to 69/05, not read) |
| fbih | Zakon o tržišnoj inspekciji Federacije BiH | 2/95 | — | Not ingested: repealed by 73/14 čl. 178 st. 2 |

## Posavski kanton: health care laws (MH-159)

Roadmap phase 5. Health care in the Županija is governed by the FBiH laws (Zakon o zdravstvenoj zaštiti 46/10 and the
others) and by one cantonal law, the **Zakon o zdravstvenoj zaštiti** (6/03, amended by 1/13, 13/19, 7/26); the
Županija acts otherwise by Government and Assembly decisions (founding and funding health institutions, lists of
medicines, programmes of health care measures) and ministerial rulebooks, which are not laws. Searched on 2026-12-17 in
the gazette archive the Government links (Proton Drive share, `scripts/corpus/proton_drive.py`, 1/96 to 14/26): the
yearly 'Kronološki registar' of 1998–2009, 2015 and 2018–2025, and for the years without one (1996, 1997, 2010–2014,
2016, 2017, 2026) the text of every issue of Narodne novine, for law titles ('Zakon o …' with 'zdravstv', 'ljekarn',
'apotek', 'bolnic', 'lijekov', 'pacijent', 'zarazn', 'medicin', 'lječilišt') and amending laws. The Ministry of Health
and Social Policy's page on zupanijaposavska.ba lists no regulations; the site's media library holds only drafts and
calls for funding. A commercial register (paragraf.ba, not used for text) lists the same amending law 7/26.

**Implementing bylaws (MH-522).** Searched on 2026-12-17 in the same share: the text of every issue of Narodne novine
from 6/03 to 14/26 (Word files 2003–2009, PDFs with a text layer from 2010; 335 files) for enacting clauses citing the
Zakon o zdravstvenoj zaštiti of the Županija ('Na temelju / Temeljem … Zakona o zdravstvenoj zaštiti („Narodne novine
Županije Posavske" …)', not those citing the FBiH law in Službene novine FBiH) and for rulebook, instruction and order
titles on health. Besides the acts below, the hits are individual acts (appointments of boards and directors, consents
to statutes, commissions for the conditions of work of named institutions, the founding decision of the Zavod za javno
zdravstvo 2/04, the consent to its statute 1/10 and the statute itself in 11/22, the exam board's appointment 1/22). No rulebook was found on the liječnički konzilij (čl. 26 st. 5) or on the
inspector's card and record (čl. 104a st. 3), for which 7/26 čl. 28 gave the minister 90 days from 13. 6. 2026; the
working hours (čl. 68 st. 9, čl. 127) are set by the Naputak 11/25.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| canton-posavski | Zakon o zdravstvenoj zaštiti (Assembly, 28.11.2003, Broj 01-02-162/03) | 6/03 | '2000-2009/2003/Broj 6-03.doc' (Word 97; list labels from the document's list tables) | **Ingested** (MH-159), `scripts/corpus/zp_health.py`, with 1/13, 13/19, 7/26 applied |
| canton-posavski | Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti (31.01.2013) | 1/13 | '2010-2019/2013/Narodne Novine NN Broj 1-13.pdf' | Applied (9 articles) |
| canton-posavski | Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti (3.12.2019) | 13/19 | '2010-2019/2019/Narodne novine ŽP broj 13_.pdf' | Applied (20 articles) |
| canton-posavski | Zakon o izmjenama i dopunama Zakona o zdravstvenoj zaštiti (26.05.2026) | 7/26 | '2026/Narodne novine ŽP br. 7.pdf' | Applied (27 articles; čl. 28, the 90 days for the minister's regulations, stays in the amending law) |
| canton-posavski | Pravilnik [o] izgledu, sadržaju i načinu vođenja Registra zdravstvenih ustanova i privatne prakse u zdravstvu na području Županije Posavske (the minister, under čl. 39a; the title printed without "o") | 12/26 | '2026/Narodne novine ŽP br. 12.pdf' | **Ingested** (MH-522), `scripts/corpus/zp_health.py`, with Prilog 1 (the register's form) |
| canton-posavski | Pravilnik o pripravničkom stažu i stručnom ispitu zdravstvenih djelatnika više i srednje stručne spreme (the minister, under čl. 80, 126) | 3/25 | '2025/Narodne novine ŽP br. 3.pdf' | **Ingested** (MH-522); Prilog 1–7 (plan and programme, forms) not ingested |
| canton-posavski | Pravilnik o vježbeničkom stažu i stručnom ispitu zdravstvenih djelatnika (the minister, under čl. 80, 126 t. 1, 2), amended by the Pravilnik o izmjenama i dopuni 9/13 and the Pravilnik o dopunama 1/14 | 4/04, 9/13, 1/14 | '2000-2009/2004/Broj 4-04.doc' and the PDFs of 9/13, 1/14 | Not ingested: repealed by 3/25 čl. 28 from 19. 3. 2025 |
| canton-posavski | Pravilnik o uvjetima i načinu priznavanja vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu (the minister, under čl. 77a) | 9/13 | '2010-2019/2013/Narodne Novine NN Broj 9-13.pdf' | **Ingested** (MH-522) |
| canton-posavski | Pravilnik o uvjetima rada zdravstvenih djelatnika u javnim zdravstvenim ustanovama izvan punog radnog vremena (the minister, under čl. 126 st. [1 t.] 4 with čl. 70 st. 3) | 7/04 | '2000-2009/2004/Broj 7-04.doc' | **Ingested** (MH-522) |
| canton-posavski | Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske (the minister, under čl. 68 st. 9) | 11/25 | '2025/Narodne novine ŽP br. 11.pdf' | **Ingested** (MH-522) |
| canton-posavski | Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske (the minister, under čl. 68 st. 9 and čl. 127) | 7/04 | '2000-2009/2004/Broj 7-04.doc' | Not ingested: repealed by the Naputak 11/25 (čl. 16) |
| canton-posavski | Odluka o utvrđivanju visine naknade upravnih vijeća zdravstvenih ustanova u Županiji Posavskoj (the minister, under čl. 40 st. 4; a general decision) | 4/23 | '2023/Narodne novine ŽP br. 4_.pdf' | **Ingested** (MH-522) |
| canton-posavski | Odluka o utvrđivanju visine mjesečne naknade za rad predsjednika i članova Upravnih vijeća ustanova zdravstvene zaštite u Županiji Posavskoj (the minister, under čl. 40 st. 4) | 2/12 | '2010-2019/2012/Narodne Novine NN Broj 2-12.pdf' | Not ingested: repealed by 4/23 (point III) |
| canton-posavski | Odluka o organizaciji hitne medicinske pomoći za područje općina Orašje i Domaljevac-Šamac (the minister, under čl. 68 st. 9) | 4/14 | '2010-2019/2014/Narodne Novine NN Broj 4-14.pdf' | Not ingested: an organisational decision addressed to two named health centres and the health insurance institute (shared night and weekend duty from 1. 7. 2014), not a rulebook; whether it still applies was not established |
| canton-posavski | Naredba o određivanju uspostavljanja «Humanitarne ljekarne» (the minister, under čl. 53, 54) | 3/14 | '2010-2019/2014/Narodne Novine NN Broj 3-14.pdf' | Not ingested: a temporary order for the 2014 floods (a provisional branch of the hospital pharmacy), not a bylaw |
| canton-posavski | Program mjera zdravstvene zaštite o pružanju zdravstvenih usluga iz obveznog zdravstvenog osiguranja (the Ministry, under čl. 17; yearly, e.g. for 2022 in 17/21, for 2023 in 16/22, and for 2024–2027) | 17/21 … | the yearly issues | Not ingested: a yearly plan of health care measures (tables of services and teams), not a rulebook |

## FBiH law on citizenship of the Federation (MH-517)

Follow-up of MH-500 (BIH-0400): which tasks a cantonal ministry of internal affairs performs on acquisition of the
Federation's citizenship is set by the federal citizenship law. Searched on 2026-12-17 in the act lists of Službene novine
FBiH 2016–2026 (`gazette_toc.py --gazette fbih --match DRZAVLJANSTV`; unchecked issues 2018/090, 2019/059, 061, 2022/004,
005) and in the Government's registers (old register 2001–2018 via `fbih_register.py list --match državljanstv`; the newer
yearly registers 2019–2026 list no citizenship law).

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| fbih | Zakon o državljanstvu Federacije Bosne i Hercegovine | 34/16 (4. 5. 2016) | Government register, `/bosanski/zakoni/2016/zakoni/10.html` (Bosnian; Croatian `10h.html` not used) | **Ingested** (MH-517), `scripts/corpus/fbih_citizenship.py`; no amending act in the act lists |
| fbih | Zakon o državljanstvu Federacije Bosne i Hercegovine (earlier law) | 43/01, 22/09, 61/09, 65/11 | Government register (`2001/zakoni/23%20bos.htm`, `2009/zakoni/11bos.htm`; 61/09 and 65/11 are not linked under that title) | Not ingested: repealed by 34/16 čl. 50 |
| fbih | Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana | 85/16, 38/22, 26/25 (Federal Ministry of Internal Affairs, 34/16 čl. 48) | act lists only | Not ingested: not needed for BIH-0400; text not looked for |

## Texts for education candidates BIH-0317, BIH-0318, BIH-0320 (MH-580)

Recipe: `scripts/corpus/rs_education_witnesses.py`. Searched on 2026-12-18.

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o zapošljavanju stranih državljana i lica bez državljanstva | 24/09, 117/11, 56/22 | National Assembly adopted texts of 24/09 and 56/22 (legacy .doc in ZIPs); 117/11 has no Assembly page and was read from the copy of its gazette page in FAOLEX (faolex.fao.org/docs/pdf/bih205511.pdf, UN FAO, free), the only copy found, which 56/22 confirms | **Ingested** (MH-580), 18 articles, 76 norms |
| Правилник о врсти стручне спреме наставника и стручних сарадника у средњим техничким и средњим стручним школама | 29/12, 80/14, 83/15 | gazette pages linked from the Ministry of Education and Culture's page 'Средње образовање' (vladars.rs, through the Wayback Machine; the CDX of `…/Ministarstva/mpk/` from both hosts) | **Ingested** (MH-580): articles and Prilog 2–14; Prilog 1 not ingested |
| Krivični zakonik Republike Srpske | 64/17 … 78/26 | Assembly adopted texts (64/17 and amendments, 92/25 not found); BiH Prosecutor's Office copies (tuzilastvobih.gov.ba) | **Not ingested** here: about 410 articles with ten amending laws and Constitutional Court decisions, too big for this issue; filed as MH-584, which ingested GLAVA XI, XII, XIV, XV, XVI and XXV (see "RS Criminal Code, chapters for BIH-0318 (MH-584)"; 92/25 is the Zakon o prestanku važenja zakona) |

Notes for later sessions:

- vladars.rs and vladars.net do not answer from the runner. The Internet Archive was offline for part of the session (HTTP 503); retrying after a few minutes worked.
- The 29/12 gazette pages draw the annexes in TrueType subsets whose /ToUnicode tables give glyph names ('/g617') instead of letters. The fonts' /Differences name the glyphs by Times New Roman glyph id: g570–g633 = А–я, g556–g569 = U+0401–U+040E, g634–g648 = U+0451–U+045F. `rs_education_witnesses.glyph_names_fixed` rebuilds the tables, checked on words such as ЗАНИМАЊЕ, ГЕОЛОГИЈА, ЖЕЉЕЗНИЧКОГ. Other RS gazette pages of 2010–2013 may need the same reader.
- The profiles rulebook that Zakon o srednjem obrazovanju i vaspitanju 41/18 čl. 104 st. 12 calls for, for technical and vocational schools, was not found: not on the Ministry's page (capture of 7 August 2025) and not in the act lists 2017–2026. The rulebook on profiles 'наставника, стручних сарадника и васпитача' (77/09, 86/10, 25/14, 76/15) and those for the gymnasium (34/15, 83/15; 120/20) are other acts.
- The Assembly's list of adopted laws has no page for some laws: 117/11 of this act, and 92/25 of the Criminal Code. Check the gazette act lists (`gazette_toc.py`) before trusting the list.

## Gaps (filed as issues or for the owner)

- **PDF text extraction: done for text-layer PDFs (MH-54).** The runner has no `pip` or `pdftotext`;
  `scripts/corpus/pdf_text.py` uses a vendored pypdf wheel (`scripts/corpus/requirements.txt`) and
  its own layout step (it honours /ActualText, which the BiH Constitution needs for its word spaces).
  It drops running headers, footers, page numbers and footnotes (listed on stderr; parlament.ba and
  the RS Constitution put amendment history there) and undoes line-end hyphenation. Checked on the
  BiH Constitution (ustavnisud.ba), the RS Constitution (narodnaskupstinars.net), a parlament.ba
  consolidated law and a Kanton Sarajevo Assembly PDF. **Still open: scanned PDFs** (Kanton 10, parts
  of SBK and BPK) need OCR, which is out of scope for now. PDFs whose text is drawn as vector outlines
  (Službene novine KS 1/18 on kuip.ks.gov.ba) can be rendered with `render_outlines.py` and read; short
  amending laws were transcribed that way (MH-226), a whole act would need OCR.
- **FBiH Constitution after 2008: done (MH-59), not applied.** The HR's Decisions 06/22 (Amendments CX–CXXX, Službene
  novine FBiH 79/22; 80/22 only corrects the numeral CXXIX), 09/23 (Amendment CXXXI, 31/23, in force 1. 5. 2024) and,
  found on the way, 44/07 (32/07: correction of čl. VI.C st. 7, which the House of Representatives' text also lacks)
  are ingested from their Bosnian pages on ohr.int as their own acts (`scripts/corpus/fbih_constitution_amendments.py`);
  the Constitution's `meta.json` maps each to the article it changes. No consolidated text including them was found
  on an official site (House of Representatives: still I–CIX; fbihvlada.gov.ba, ustavnisudfbih.ba: no constitution;
  the House of Peoples' domain domnarodapfbih.gov.ba does not resolve; 2026-12-14). Their gazette pages (79/22,
  80/22, 31/23, 32/07) need a subscription and were not read. If an official consolidated text turns up, update
  its source in `scripts/corpus/constitutions.py` and re-ingest (`--only fbih`).
- **Unreachable from the runner:** mpr.gov.ba, vijeceministara.gov.ba, mhrr.gov.ba, mvp.gov.ba, vladars.rs/vladars.net,
  bdcentral.net (connection timeouts, possibly geo- or network-blocked).
- **No automatable official source yet:** Hercegovačko-neretvanski and Zapadnohercegovački (JavaScript apps).
  Posavski has one since MH-159 (the Proton Drive share, `scripts/corpus/proton_drive.py`). Unsko-sanski has one since MH-148 (www.sluzbeniglasnikusk.com, whole issues).
- **No FBiH law on a state of emergency (MH-283).** The act lists of Službene novine FBiH 2001–2026 (gazette_toc.py, `--match VANREDN --match IZVANREDN`) show no act on a 'vanredno' or 'izvanredno stanje' (issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004–005 unchecked; lists before 2001 not free), and the FBiH Constitution in corpus/ has no provision on one. The Zakon o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća counts 'vanredno stanje' among the 'druge nesreće' (čl. 3 tač. 3). During COVID-19 the federal acts speak of a 'proglašena nesreća' (a disaster under that law) and an epidemic declared by the Federal Ministry of Health (48/20).
- **FBiH laws before 2019** are not on the Government register and the gazette needs a
  subscription. MH-53 used a municipal consolidated text (Općina Centar) checked against the
  amending laws; the 1998 base text of Zakon o upravnom postupku could not be checked against an
  official copy. Check the FBiH Parliament's pages for older laws before relying on such copies.
- **RS laws before December 2003** are not on the National Assembly's list and the gazette needs a
  login; the Government's site (vladars.net) is unreachable, its files are read from the Wayback
  Machine (see the RS table). Whether archived copies of official sites are acceptable is noted in
  the MH-53 report for the owner. Acts without any official consolidated text are rebuilt from the original gazette text and an edit list per
  amending act (`scripts/corpus/amend.py`; first used for the RS Zakon o opštem upravnom postupku, MH-57, recipe
  `scripts/corpus/rs_zoup.py`). The gazette page of the 2018 amendment (66/18) was not found; its text is the Assembly's.
- **RS decrees with force of law of the 2020 state of emergency** (Službeni glasnik 32/20 … 46/20): the National Assembly lists only its decisions confirming them, and the gazette needs a login. Some were posted by the ministries (vladars.net, read from the Wayback Machine: the decrees on primary education, tax measures and gambling fees in 35/20). The decree amending the Zakon o srednjem obrazovanju i vaspitanju (35/20) was not found there or on the President's site (predsjednikrs.rs, title only) or rpz-rs.org (MH-242); its gazette pages were found on a school's site (JU Gimnazija Prnjavor, see 'Public schools of RS' above) and transcribed (MH-249). To find another such decree, look for the schools or institutions that apply it.
- **Treaties published before 2009 in Službeni glasnik BiH** (MH-244): the gazette texts of the European Convention
  with Protocol 6 (6/99) and of the ratification of the ICCPR Second Optional Protocol (27/00, 31/00) need a
  subscription. Protocol 6 is ingested from the European Court's Bosnian translation and the Second Optional Protocol
  from the Ministry of Human Rights' text; quote them for a certified finding only after comparing with the gazette, or
  say in the finding which text was read.

## Županija Posavska: education laws (MH-157)

Roadmap phase 5, Posavski kanton, education. Recipe: `scripts/corpus/zp_education.py`; the issues are read from the
Government's Proton Drive share with `scripts/corpus/proton_drive.py` (MH-159; names compared after NFC normalisation
since MH-157, as the 2011 folder stores 'Ž' decomposed). Searched on 2026-12-17.

| Act | Gazette | Status |
|---|---|---|
| Zakon o osnovnom školstvu | Narodne novine Županije Posavske 12/19 – prečišćeni tekst (of 3/04, 4/04, 8/08, 7/12, 10/13, 10/16), 18/21, 11/22, 14/22, 7/23, 7/24 | **Ingested**, the five amending laws applied |
| Zakon o srednjem školstvu | 12/19 – prečišćeni tekst (of 3/04, 4/04, 3/08, 8/08, 4/11, 7/12, 10/13, 10/16), 18/21, 11/22, 7/24 | **Ingested**, the three amending laws applied |
| Zakon o visokom obrazovanju | 1/10, 4/11 | **Ingested**, 4/11 applied |
| Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj | 8/08 (Word file '2000-2009/2008/Broj 8-08.doc'), 10/16, 11/22, 6/26 | **Ingested** (MH-528), the three amending laws applied; 6/26 (16. 5. 2026) was found by searching the 2026 issues |
| Zakon o obrazovanju odraslih | 10/19 (not 11/19 or 12/19: the 2019 register gives issue 10, page 589), 4/26 | **Ingested** (MH-528), 4/26 applied |

How the current versions were found: the yearly chronological registers in the share (2010, 2015, 2018–2025) and, for
the years without one (2011–2014, 2016, 2017, 2026), the text of every issue of Narodne novine of the year, searched for
amending laws and consolidated texts of the three laws. They show the amending laws above, those the 12/19 consolidated
texts include, and the Assembly's decision to consolidate the two school laws (2/14); in 2026 the laws are cited only as
legal bases of bylaws, with the gazette numbers used here (1/26 "12/19 - prečišćeni tekst, 18/21, 11/22, 7/24" for the
secondary law, 7/26 "12/19, 18/21, 11/22, 14/22, 7/23, 7/24" for the primary law, 8/26 "1/10 i 4/11" for the higher
education law). Paragraphs of the two school laws are not numbered; the recipe reads them from the justified two-column
layout (a line that reaches its column's right edge continues its paragraph), which agrees with every paragraph number
the amending laws give but one (7/24 čl. 1 on čl. 2 of the primary law counts one paragraph fewer than the layout shows;
the edit carries a note).

## Županija Posavska: internal affairs laws (MH-161)

Roadmap phase 5, Posavski kanton, internal affairs. Recipe: `scripts/corpus/zp_internal_affairs.py` (the layout functions
of `zp_education.py`); the issues are read from the Government's Proton Drive share with `scripts/corpus/proton_drive.py`.
Searched on 2026-12-19: the chronological registers in the share (1998–2009, 2015, 2018–2025) for law titles naming
'unutarnj'/'unutraš' or 'polic', and the text of every issue of Narodne novine of 2007, 2008 and 2018 to 2026 (1/26 to
15/26, the last in the share) for those titles, for amending laws and corrections of the two acts and for the gazette
numbers later acts cite. The interior law of 1996 (4/96, amended 2/02, 4/02, 5/02, 8/02, 2/07, 2/13, 4/13, 14/20) was
replaced by the law of 14/21; the police officials law of 2007 (8/07, amended 2/08, 1/12, 2/13, 3/18, 11/20) by the law of
17/25. In 2026 the acts are cited only as '14/21' and '17/25' (legal bases of bylaws and appointments).

| Act | Gazette | Source | Status |
|---|---|---|---|
| Zakon o unutarnjim poslovima Županije Posavske (Assembly, 1. 10. 2021, Broj: 01-02-79/21) | 14/21 | '2021/Narodne novine ŽP br. 14_ .pdf' (text layer; the 2021 fonts draw č, ž, đ as 'ĉ', 'ţ', 'Ċ') | **Ingested** (MH-161), no amendment |
| Zakon o policijskim službenicima Županije Posavske (Assembly, 17. 12. 2025, Broj: 01-02-93/25) | 17/25 | '2025/Narodne novine ŽP br. 17.pdf' (text layer) | **Ingested** (MH-161), no amendment |
| Zakon o unutarnjim poslovima Županije Posavske (1996) and Zakon o policijskim službenicima Županije Posavske (2007), with their amending laws | 4/96 … 14/20; 8/07 … 11/20 | the share | Not ingested: repealed (14/21 čl. 86, 17/25 čl. 139) |
| Zakon o oružju i streljivu (2018), Zakon o prekršajima protiv javnog reda i mira (2000, amended 2021), Zakon o sigurnosti prometa na cestama u Županiji Posavskoj (2020) | various | the share | Not ingested: weapons, public order and road safety, outside 'internal affairs and police officials' (as for Unsko-sanski, MH-152) |
| Bylaws of the Government, the minister and the police director under both laws (14/21 čl. 83, 84; 17/25 čl. 136–138) | various | the share | Not ingested (bylaws) |
