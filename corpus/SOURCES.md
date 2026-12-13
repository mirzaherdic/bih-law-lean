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
| Parliamentary Assembly of BiH | https://www.parlament.ba/law/Read?categoryId=3 | PDF (text layer) | Latin | **Yes**: "Neslužbeni prečišćeni tekst" (unofficial consolidated text), about 50 dated entries, several laws in more than one version (criminal code and procedure, VAT, public procurement, civil service, election law, …) | Yes | List paginated with `&page=N`; each `/law/LawDetails?lawId=N` links `/law/DownloadDocument?lawDocumentId=<guid>&langTag=bs` (also `hr`, `sr`). Adopted laws by status: `/law/Read?categoryId=2`, current-term bills `/olaw/GetCurrentLaws`. PDF extraction works (MH-54). After the base law's last article the consolidated texts quote the final articles of each amending law ("Član 2.", "Član 4.", …). When they are introduced by "***" and a gazette line ("“Službeni glasnik BiH“, broj 12/04"), as in Zakon o upravnom postupku (August 2016), the splitter cuts them (MH-53); otherwise it reports an irregular sequence: cut or check by hand (seen in Zakon o plaćama i naknadama u institucijama BiH, version juli 2025: 62 articles, then the amending laws' provisions). The note on the consolidation can be printed in the body size with a plain-digit mark ("tekst1"); pdf_text.py drops it as a footnote. Footnotes give the amending act per article. |
| Constitutional Court of BiH | https://www.ustavnisud.ba/bs/ustav-bosne-i-hercegovine | PDF | Latin (bs/hr/sr/en) | Base text with Amendment I printed after the annexes (not applied in the text) | Yes | Constitution of BiH (Annex 4, Dayton), Bosnian translation by the OHR: `/uploads/documents/ustav-bih-bs_1611076095.pdf` (ingested MH-55; a table of contents comes first, the entities' declarations follow Annex II). Court decisions on the same site. |
| Agency for Preschool, Primary and Secondary Education (APOSO) | https://aposo.gov.ba/bs/informacije/zakoni-i-propisi/ | PDF (text layer) | Latin | No (original texts) | Yes | State agency; posts the state framework laws on preschool, primary and secondary, and vocational education under `/sadrzaj/uploads/` (WordPress; `/bs/wp-json/wp/v2/media?search=zakon` lists the files). Retyped texts, except the preschool law, which is a page of Službeni glasnik BiH 88/07. The primary/secondary law's PDF prints some capital 'Š' as 'š' and two letters in a YU font (fixed with `--line-start`, `--replace`, `--translate`, MH-142). Used because Službeni glasnik BiH before 2009 has no free act texts. |
| Agency for Development of Higher Education and Quality Assurance (HEA) | https://www.hea.gov.ba/Content/Read/zakoni | PDF (text layer) | Latin | No | Yes | State agency; links `/Content/Open/<id>` PDFs: the state framework law on higher education (file named "59/07 i 59/09", text of 59/07 only), its 2009 amendment, and the higher education laws of RS, Brčko and the cantons. Its RS copy ("Sl. glasnik RS, br. 67/2020 i 107/2024", nj written "nJ") looks like a commercial consolidation: use it to find amendments, not as text. |
| Ministry of Justice of BiH, Council of Ministers | https://www.mpr.gov.ba, https://www.vijeceministara.gov.ba | — | — | — | **No**: connection times out from the runner | Not needed while sluzbenilist.ba works. |
| Office of the High Representative | https://www.ohr.int | HTML | Latin, English | No | Yes | High Representative's decisions imposing or amending laws; cite the gazette where the decision was published. The Legal Department's English texts (`/ohr-dept/legal/laws-of-bih/pdf/…`) include consolidated translations of the entity constitutions marked "for internal use" with the gazette list (used in MH-55 to find RS 27/08 and 48/11) and the HR's 2022 FBiH constitutional amendments (`2022/2022_HR_79-22.pdf`, Službene novine FBiH 79/22). Use them to find what changed; quote only the Bosnian/Serbian/Croatian official text. |

## Federation of BiH

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| Government of FBiH, laws register | https://fbihvlada.gov.ba/bs/zakoni | HTML per law | Latin (bs/hr), Cyrillic (sr) | No | **Yes** | Yearly pages "Hronološki registar zakona objavljenih u Službenim novinama FBiH u YYYY. godini" (2019–2026) list the laws with their gazette numbers and link to pages with the full text as published (e.g. `/bs/1-zakon-o-advokaturi-federacije-bosne-i-hercegovine`). Older laws: not on this register. Also `/bs/propisi` (uredbe, odluke). |
| Službene novine FBiH, publisher JP NIO Službeni list BiH | https://www.sluzbenilist.ba/Docs/index/fbih | Issue pages list titles only; PDF per issue | Latin | No | **Partly**: issue lists free (`nivoIzdavanja_FK=2`), act texts and PDFs need a subscription | Use to find the gazette number of an act; take the text from fbihvlada.gov.ba or the Parliament. `scripts/corpus/gazette_toc.py --gazette fbih` searches the act lists of all issues of a range of years (MH-141); whole-issue PDFs are not free, so issues listing no act stay unchecked. |
| Parliament of FBiH, House of Representatives | https://predstavnickidom-pfbih.gov.ba | HTML/PDF | Latin | Constitution only (unofficial, to 88/08) | Yes | Akti → Ustav FBiH (`/ustav-fbih`) links `/files/Ustav FBiH/Ustav FBIH sa amandmanima Visokog predstavnika u BIH - B.pdf`: "neslužbeni prečišćeni tekst" with Amendments I–CIX (up to Službene novine FBiH 88/08), PDF with a text layer, ingested in MH-55. It does **not** include the HR's Amendments CX–CXXX (79/22) or CXXXI (2023). `parlamentfbih.gov.ba` answers with a stub page; `www.parlamentfbih.gov.ba` does not resolve. |
| Constitutional Court of FBiH | https://www.ustavnisudfbih.ba | HTML | Latin | — | Reachable (small stub page) | No constitution text here; fbihvlada.gov.ba has none either (`/bs/ustav…` returns 404). The FBiH Constitution is on the House of Representatives site. |
| Parliament of FBiH (v2 site) | https://parlamentfbih.gov.ba/v2/ | PDF | Latin | No | Yes | Adopted laws as PDF under `/v2/userfiles/file/Usvojeni materijali_YYYY/` (e.g. the 2022 amendment to Zakon o upravnom postupku); drafts under `Materijali u proceduri_YYYY/`. |
| (no FBiH education laws) | — | — | — | — | — | Education is a cantonal competence (FBiH Constitution čl. III.4 b: "utvrđivanje obrazovne politike, uključujući donošenje propisa o obrazovanju"); the education laws are cantonal (roadmap phase 5). Checked for MH-142 in the act lists of Službene novine FBiH 2008–2026 (see INDEX.md note). |
| Municipal and cantonal administrations | e.g. https://www.centar.ba (Općina Centar Sarajevo), https://mz.ks.gov.ba (Kanton Sarajevo ministries) | PDF | Latin | Sometimes | Yes | Older FBiH laws (before 2019) are often only here: Općina Centar publishes consolidated texts (used for Zakon o upravnom postupku 2/98, 48/99, 61/22, MH-53); cantonal ministries post gazette pages of FBiH laws. Official bodies, but not the legislator: check every amendment against its own gazette text and say so in `meta.json`. The copies on `propisi.ks.gov.ba` that search engines list return 404. |

## Republika Srpska

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| National Assembly of RS | https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni | DOCX inside ZIP per adopted law | Latin (`/la/`) and Cyrillic (`/ci/`) site; the sampled DOCX is in Latin | No (adopted text, not the gazette print) | **Yes** | 67 pages of adopted laws (`?page=N`); each law page links `/sites/default/files/upload/dokumenti/akti/…/<name>.zip`. Constitution of RS: `/la/akti/ustav` → `/sites/default/files/upload/dokumeti/kodeks/ustav_republike_srpske_lat.pdf` (PDF, text layer). It is consolidated up to Amendment CXXI (117/05; its čl. 79 also has the wording of CXXII, 48/11), ingested MH-55; per-article footnotes give the amendment history, and two body lines are the editor's notes ("prim. aut."). The adopted text can differ from the gazette by technical edits: cite the gazette number shown on the law page. The list starts in December 2003: earlier laws (e.g. Zakon o opštem upravnom postupku 13/02) are not there. Older attachments are legacy Word `.doc` inside the ZIP, read by `doc_text.py` (MH-53); some `.doc` files number articles with Word list numbering, which is not part of the text ("Član" without a number). The adopted text can also differ from the gazette in wording, not only in punctuation (50/10: "provođenjem" where the gazette prints "sprovođenjem"): when an amending law is applied by hand, check its inserted text against the gazette page where one is available (MH-57). |
| National Assembly of RS: education laws | https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=… | DOCX in ZIP | Latin | No | Yes | The list's full-text filter (`combine=visokom obrazovanju`) finds a law and its amending laws with their gazette numbers on each law page (MH-142): Zakon o visokom obrazovanju 67/20, amended 107/24; Zakon o osnovnom vaspitanju i obrazovanju 44/17, amended 31/18, 84/19, 59/26; Zakon o srednjem obrazovanju i vaspitanju 41/18, amended 92/20, 55/23. Amendments made by other laws or Constitutional Court decisions do not show up this way: check the gazette numbers a ministry or HEA copy lists. |
| Službeni glasnik Republike Srpske | https://www.slglasnik.org, https://online.slglasnik.org/sr/pregled | PDF per issue; e-RP database | Cyrillic and Latin | e-RP (paid) | **No**: issue PDFs redirect to `/login`; e-RP is a subscription | Free: the table of contents of the latest issue on `online.slglasnik.org/sr/pregled`. Use only to find gazette numbers. |
| Government of RS | https://www.vladars.rs (also vladars.net) | PDF | Cyrillic and Latin | No | **No**: connection times out from the runner (again 2026-12-13) | Ministries' sites are under the same domain. The Wayback Machine (web.archive.org) holds many of their PDFs, including gazette pages of laws (e.g. `/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/`): list them with the CDX API (`/cdx/search/cdx?url=vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/&matchType=prefix&filter=mimetype:application/pdf`) and fetch the raw file with `/web/<timestamp>id_/<url>`. Cite the original vladars.net URL and the snapshot. Gazette pages from around 2002 encode Latin letters in an old YU font (`~` č, `` ` `` ž, `{` š, `}` ć, `\|` đ, `w` nj, `q` lj, `x` dž); `scripts/corpus/yu_font.py` decodes them and paragraphs them by first-line indent (MH-57, Zakon o opštem upravnom postupku 13/02). 2010 Cyrillic pages extract with spaces inside words: compare them with a text after removing whitespace and hyphens (`rs_zoup.squeeze`). File names are not reliable: `IzmeneZakonOpštiUpravniPostupak6618.pdf` holds pages 34-35 of 66/18 with another act. |
| Constitutional Court of RS | https://www.ustavnisud.org | HTML/PDF | Cyrillic/Latin | — | Reachable | Decisions annulling provisions. |

## Brčko District

| Source | URL | Format | Script | Consolidated | Runner access | Notes |
|---|---|---|---|---|---|---|
| Assembly of Brčko District, laws register | https://skupstinabd.ba/index.php/ba/zakon.html | PDF per gazette publication (text layer, no ToUnicode maps in the sample) | Latin (`/ba/`, `/hr/`), Cyrillic (`/sr/`) | Not checked (folders sampled hold the original and amendments) | **Yes** | About 200 laws; each `zakon.html?lang=ba&id=/<Law title>` lists PDFs `https://skupstinabd.ba/3-zakon/ba/<Law title>/<NNN><gazette no.> <title>.pdf` — the original and every amendment, named by gazette number (e.g. `001B19-02` = Službeni glasnik BD 19/02). Resolutions and decisions: `ing-registar.html?id=/Odluke`. The Statute is not in this register: it is under Važni dokumenti (`/index.php/ba/vazni-dokumenti.html` → `/images/dokumenti/ba/statut-brcko-distrikta.pdf`), the Assembly's consolidated text of 14 January 2010 (17/08 + 39/09), whose fonts map ž, č, đ to ţ, ĉ, Ď (fixed with `--translate`, MH-55); the same page has the Arbitral Award and its Annex. Some folders also hold the Assembly's "Neslužbena prečišćena verzija" (unofficial consolidated version, e.g. Zakon o upravnom postupku up to 23/19, MH-53): it marks amended text with „…“ and footnotes per amending act, and its wording can follow a different language edition than the Bosnian amending law. The server answers 406 to a bare "Mozilla/5.0" user agent; the fetcher's user agent works. |
| Government of Brčko District | https://www.bdcentral.net | — | — | — | **No**: connection times out from the runner | Službeni glasnik Brčko distrikta is also published here; not needed while the Assembly register works. |

## Cantons (FBiH)

All ten publish their gazette as PDF per issue; none was found with HTML act texts or
consolidated texts. Every gazette below needs PDF extraction; scanned issues need OCR.

| Canton (`canton-<name>`) | Gazette | Where (official) | Format | Runner access | Notes |
|---|---|---|---|---|---|
| Unsko-sanski (`canton-unsko-sanski`) | Službeni glasnik USK | vladausk.ba, skupstinausk.ba | — | **No source**: both show "Web stranica je u izradi" (site under construction) | Individual laws are posted by cantonal bodies (e.g. mupusk.gov.ba) and universities; not a gazette source. Retry later. |
| Posavski (`canton-posavski`) | Narodne novine Županije Posavske | https://www.zupanijaposavska.ba | Link "Narodne Novine" points to a Proton Drive share | **Unclear**: the share is a JavaScript app, not fetchable with plain HTTP | Linked from the official site, so official, but not automatable as is. |
| Tuzlanski (`canton-tuzlanski`) | Službene novine TK | https://skupstinatk.gov.ba/sluzbene-novine-tk (also linked from vladatk.gov.ba/sluzbene-novine-tk) | PDF per issue, text layer with ToUnicode (sample 1/2026) | **Yes** | Direct URLs `/Dokumenti/sl_novine/YYYY/Sluzbene_novine_TK_BR_N-YYYY.pdf`. Laws also on vladatk.gov.ba/zakoni-tk. |
| Zeničko-dobojski (`canton-zenicko-dobojski`) | Službene novine ZDK | https://zdk.ba/preuzimanja/sluzbene-novine | PDF per issue | **Yes** (listing; files via `/component/advlisting/?view=download&format=raw&fileId=N`) | Selected laws: `/preuzimanja/propisi/category/2-zakoni-i-drugi-propisi`. |
| Bosansko-podrinjski Goražde (`canton-bosansko-podrinjski`) | Službene novine BPK Goražde | https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/ | PDF per issue (mixed text and images, sample 5/16) | **Yes** | Assembly laws: `https://bpkg.gov.ba/skupstina/3145/zakoni/`. |
| Srednjobosanski (`canton-srednjobosanski`) | Službene novine SBK/KSB | https://www.sbk-ksb.gov.ba/index.php/dokumenti | PDF per issue (text without ToUnicode plus many images, sample 10/2026) | **Yes** | Extraction quality uncertain; check Croatian/Bosnian characters. |
| Hercegovačko-neretvanski (`canton-hercegovacko-neretvanski`) | Službene novine HNK (earlier Narodne novine HNŽ) | https://vlada.hnzk.ba/hr/zakoni-i-strategije, `/hr/ustav` | JavaScript (Next.js) site | **Unclear**: content rendered client-side; skupstina.hnzk.ba returned HTTP 526; skupstina-hnk.ba reachable but no gazette found | No free official gazette archive found. |
| Zapadnohercegovački (`canton-zapadnohercegovacki`) | Narodne novine ŽZH | https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx (vladazzh.com redirects to vladazzh.gov.ba) | ASP.NET application | **Unclear**: page loads, no document links without JavaScript | Explore the app's requests before ingesting. |
| Kanton Sarajevo (`canton-sarajevo`) | Službene novine Kantona Sarajevo | https://skupstina.ks.gov.ba/propisi | PDF per law and amendment, named by gazette number | **Yes** | The Assembly lists laws with one PDF per gazette publication (e.g. Zakon o pečatu KS: 3/09, 36/15). `propisi.ks.gov.ba` is an empty Drupal install. Gazette issues on sluzbenilist.ba (KS) need a subscription. |
| Kanton 10 / Hercegbosanska (`canton-10`) | Narodne novine HBŽ | https://www.vladahbz.com/narodne-novine/ | PDF per issue, **scanned** (no text layer, sample 1/2025) | **Yes** (download); text needs OCR | Direct URLs under `/sadrzaj/slike/objave/YYYY/MM/`. |

## Gaps (filed as issues or for the owner)

- **PDF text extraction: done for text-layer PDFs (MH-54).** The runner has no `pip` or `pdftotext`;
  `scripts/corpus/pdf_text.py` uses a vendored pypdf wheel (`scripts/corpus/requirements.txt`) and
  its own layout step (it honours /ActualText, which the BiH Constitution needs for its word spaces).
  It drops running headers, footers, page numbers and footnotes (listed on stderr; parlament.ba and
  the RS Constitution put amendment history there) and undoes line-end hyphenation. Checked on the
  BiH Constitution (ustavnisud.ba), the RS Constitution (narodnaskupstinars.net), a parlament.ba
  consolidated law and a Kanton Sarajevo Assembly PDF. **Still open: scanned PDFs** (Kanton 10, parts
  of SBK and BPK) need OCR, which is out of scope for now.
- **FBiH Constitution after 2008:** the HR's Amendments CX–CXXX (Decision 06/22, Službene novine FBiH 79/22)
  (correction of its Bosnian, Croatian and Serbian texts: 80/22)
  and CXXXI (27 April 2023, Službene novine FBiH 31/23) are not in the House of Representatives' consolidated text; only the OHR's English
  version of 06/22 and a scanned cover letter on parlamentfbih.gov.ba were found. Find the official Bosnian text
  (OHR's Bosnian pages, the FBiH Parliament, fbihvlada.gov.ba) and apply them (MH-59).
- **Unreachable from the runner:** mpr.gov.ba, vijeceministara.gov.ba, vladars.rs/vladars.net,
  bdcentral.net (connection timeouts, possibly geo- or network-blocked).
- **No automatable official source yet:** Unsko-sanski (site under construction), Posavski (Proton
  Drive share), Hercegovačko-neretvanski and Zapadnohercegovački (JavaScript apps).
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
