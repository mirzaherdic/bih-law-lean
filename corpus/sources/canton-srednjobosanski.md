# Sources: Srednjobosanski kanton

Records of the sources of particular acts of Srednjobosanski kanton / Kanton Središnja Bosna (`canton-srednjobosanski`): one section per ingest or follow-up issue, with the URLs, file names and source quirks of single acts. Where official texts are and how to fetch them: `corpus/SOURCES.md`; its last section lists every heading and the files that hold it.

## SBK: health care laws (MH-195)

Roadmap phase 5, Srednjobosanski kanton, health. **No act ingested: the canton's one health care law has no free
official text.** The issue was handed back to the owner to obtain the gazette pages. Searched on 2026-12-20.

| Act | Gazette | Status |
|---|---|---|
| Zakon o zdravstvenoj zaštiti (Croatian edition: the same title, 'Kantona Središnja Bosna') | Službene novine Srednjobosanskog kantona 13/00, 13/02, 13/03, as the canton's own acts cite it in 2024–2026 (below) | **Not ingested**: the issues of 2000–2003 are on no free official site; waiting for the owner |
| Zakon o zdravstvenom osiguranju | 13/00, 13/02, 11/04, 5/05, 12/09, 10/12, 12/15, 11/21 (as the 12/25 amending law cites it), Zakon o izmjeni 12/25 (item 1221, p. 4842; Assembly, XXIII session, 12. 11. 2025, Broj: 01-02-1219/25; read) | Not ingested: health insurance, not health care (as MH-168, MH-177 and MH-186 left the cantonal insurance laws); its base text is in the same unavailable issues 13/00 and 13/02 |

How it was searched:

- The Government's gazette archive (`https://www.sbk-ksb.gov.ba/index.php/dokumenti`; the old site's year categories
  `/bs/component/phocadownload/category/2-službene-novine.html`, read in the Wayback Machine, list 2013 to 2023 and
  nothing earlier): no issue before 2013 is posted, and the directory `/media/documents/sluzbene/2003/` answers 404.
- The Wayback Machine's list of every archived URL of `sbk-ksb.gov.ba` (77 062 lines, CDX API, 2026-12-20): no file whose
  name holds 'zdrav', 'bolnic', 'ljekarn' or 'apotek' is a law; the Ministry of Health and Social Policy's 'Propisi' page
  (`/bs/propisi-min-zdravstva.html`, snapshot of 15. 8. 2022) lists no document. The current site's page of the Ministry
  (`/index.php/ministarstva/main-92-ministarstvo-zdravstva-i-socijalne-politike`) links no law.
- The Assembly's site (`https://skupstina.sabor.sbk-ksb.gov.ba/index.php/hr/rad-sabora/zakoni/zakoni-2023` … `-2026`)
  lists the laws adopted in 2023–2026 only (PDFs under `/images/…`): the one health law among them is the Zakon o izmjeni
  Zakona o zdravstvenom osiguranju (2025). 'Temeljni akti → Propisi' holds the Assembly's own decisions.
- The chronological registers posted by the Government (2016: phocadownload `download=59`, read in the Wayback Machine;
  2023: `/media/documents/Hronoloki registar propisa objavljenih u Slubenim novinama SBK u 2023 godpdf.pdf`; 2024:
  `/media/documents/BHS_kronoloski registar 2024-PRINT.pdf`; 2025: `/media/documents/hronol dn.pdf`) searched for law
  titles with 'zdravst', 'zdravlj', 'bolnic', 'ljekarn', 'apotek', 'lijek', 'medicin', 'zavod': the only health law is
  the insurance law's amendment 12/25.
- The text of the latest issues posted (10/24, 11/24; 1, 2, 3, 4, 7, 9, 12, 13/25; 1 to 13/26; read with `pdf_text.py`)
  searched for 'zdravstvenoj zaštiti' and for cantonal laws on hospitals, health institutions, pharmacies or public
  health institutes: the cantonal law is cited as 'Zakona o zdravstvenoj zaštiti („Službene novine Srednjobosanskog
  kantona“, broj: 13/2000, 13/02 i 13/03)' by the Kolektivni ugovor … doktora medicine i stomatologije (10/24, item 1094,
  čl. 1, on čl. 33; again 13/26, item 1040, 'broj 13/00, 13/02 i 13/03') and as 'Zakona o zdravstvenoj zaštiti
  Srednjobosanskog kantona („Službene novine Srednjobosanskog kantona“, broj: 13/2000 i 13/2002 )' by the Government's
  programmes for equipping health institutions (12/25; 5/26, on čl. 46); every other citation is of the FBiH law
  (46/10, 75/13). No other cantonal law on health care or a health institution is cited.
- The cantonal Institute of Public Health (`https://www.zzjz-sbkksb.ba/`) posts no laws. Web searches found the full
  text only in a commercial database (paragraf.ba, which `corpus/SOURCES.md` excludes; not opened) and as a user upload
  on scribd.com (not official; not opened).

What the owner can do: obtain the pages of Službene novine Srednjobosanskog kantona 13/00, 13/02 and 13/03 (the
Government's Ured za zakonodavstvo, the Assembly's Stručna služba or the Ministry of Health and Social Policy in Travnik,
e.g. by a request under the Zakon o slobodi pristupa informacijama FBiH, or a library holding the gazette). Then this
issue ingests the law; the same issues hold the insurance law's base text.
