# Sources: Bosnia and Herzegovina (state): treaties on work and social rights

Part of `corpus/sources/state.md`, which names the other parts.

## Treaties on maternity protection at work (MH-1970)

`scripts/corpus/maternity_treaties.py` (`--offline` uses `raw/`). Full URLs in each `meta.json`.

| Treaty | Binds BiH? | Published | Status |
|---|---|---|---|
| European Social Charter (revised), 1996 | Yes, since 1 December 2008 (ratified 7 October 2008; čl. K st. 3). Accepted: čl. 1, 2, 4 st. 3, 5, 6, 7, **8 whole**, 9, 11, 12 st. 1–2, 13 st. 1–3, 14, 16, 17, 20–23, 28. No collective complaints | Međunarodni ugovori 8/08, decision 01-011-1697-22/08; consent 206/08 | **Ingested** (46 articles, Dodatak; 7 norms) |
| ILO Convention 183, 2000 | Yes, since 18 January 2011 (ratification registered 18 January 2010) | Međunarodni ugovori 8/09, decision 01-011-2157-25/09; consent 401/09 | **Ingested** (21 articles, 19 norms) |
| CEDAW, 1979 | Yes, by succession (notified 1 September 1993, no reservation seen); BiH Constitution Aneks I tač. 9 | No gazette of BiH found; only the Optional Protocol (Međunarodni ugovori 5/02) | **Ingested** from the UN Mission in Kosovo's Bosnian translation (30 articles, 6 norms) |
| ILO Recommendation 191, 2000 | No: a recommendation binds no state, though the decision of 8/09 "ratifies" it | Međunarodni ugovori 8/09, after the Convention | Not ingested |
| European Social Charter, 1961 | Not as a treaty: no ratification by BiH found. It is item 8 of the Annex to the FBiH Constitution ("1961. i dopunski protokol 1."), so it counts in the FBiH through that Constitution | No official Bosnian text found | Not ingested. Read in English (rm.coe.int/168006b642): čl. 8 st. 2 makes a notice during maternity leave unlawful, not one during pregnancy as such |
| ILO Convention 103, 1952 | Bound by succession from 2 June 1993 (UNTS vol. 1736, A-2907); revised by Convention 183 čl. 13. Whether it ended for BiH when 183 came into force was not read | None found | Not ingested: 183 regulates the same matter later |
| ILO Convention 3, 1919 | No longer: denounced | Međunarodni ugovori 8/11 (Presidency 01-50-1-3082-28/11, 10 October 2011) | Not ingested |

- **Where the status was read**: Council of Europe, factsheet on BiH and the Charter (rm.coe.int/1680b0e59e); the Dutch government's treaty database
  (treatydatabase.overheid.nl, treaty 010507) for Convention 183, as NORMLEX refuses the runner (403); UN Treaty Collection, chapter IV-8, for CEDAW.
- **Text**: the act pages of sluzbenilist.ba have only the ratification decisions; the treaties are in the free PDFs of the issues (`PdfDownload?…NivoIzdavanja_FK=7`), in
  the old YU font. 8/08 sets some words with wide letter gaps ('stan dard'): the script lists each repair. Each issue prints three language editions; the Bosnian is first in 8/08, third in 8/09.
- **CEDAW**: ohchr.org refuses the runner and mhrr.gov.ba times out; the translation read is unofficial.
- **Declaration to Convention 183** (čl. 4 st. 2; Dutch database): leave of one year, 28 days of it before the birth; 18 months for twins and later children.
- **Amendments and denunciation**: act lists of Međunarodni ugovori 2001–2026 (2026-12-25) show none for the ingested treaties; issues not checked are in `meta.json`.

## Social security agreements with Croatia, Slovenia, Montenegro, North Macedonia and Austria (MH-3033)

`scripts/corpus/social_security_treaties.py` (`--offline` uses `raw/`), texts and notes in `social_security_treaties_notes.py`. All from the free
whole-issue PDFs of Službeni glasnik BiH – Međunarodni ugovori, Bosnian edition; decision numbers and consents are in each `meta.json`.

| State | Treaty | Implementing agreement | In force (source) |
|---|---|---|---|
| Croatia, signed 4 October 2000 | 6/01, 47 articles | 6/01, 18 articles | 1 November 2001 (Narodne novine – Međunarodni ugovori 14/2001) |
| Slovenia, 19 February 2007 | 8/07, 38 articles, čl. 5 as amended (3/11) | 1/08, 18 articles; no ratification decision printed | 1 July 2008 (fzmiopio.ba) |
| Montenegro, 19 March 2025 | 10/25, 42 articles | 10/25, 22 articles | 1 December 2025 (fzmiopio.ba) |
| North Macedonia, 17 February 2005 | 1/06, 45 articles | 1/06, 24 articles | 1 April 2006 (fzmiopio.ba) |
| Austria, 12 February 1999 | 2/01, 38 articles | 2/01, protocol, 18 articles | 1 October 2001 (Austrian Ministry of Social Affairs) or 1 November 2001 (fzmiopio.ba): **unresolved** |

- **Slovenian amendment** (17 December 2010): 3/11 prints the consent decision and, on PDF pages 15-16, the whole text under the Presidency's decision on
  provisional application (15 June 2011). Applied to čl. 5. Date of definitive entry into force **not found**: no ratification decision in the act lists of
  2011-2026; pages of uradni-list.si returned no usable text (Uradni list RS 23/2011 is the reference a web search gives; not read).
- **Other amendments**: none listed for the five states (act lists 2001-2026, read 2026-12-29). Issues with no act listed and no conclusive PDF:
  9/02, 6/03, 4, 5, 10, 11/08, 1, 3, 4/12, 9/22.
- **Not read**: the Parliamentary Assembly's consent decisions, the Croatian and Serbian editions, the other states' publications of the texts, the forms the
  liaison bodies agree on, and the earlier Austrian–Yugoslav agreement (Austria čl. 37 st. 3).
- **Free issues**: the whole-issue PDFs 2/01, 6/01, 1/06, 8/07, 1/08, 3/11 and 10/25 are free and have a text layer (until 2011 in the old YU font, 10/25 in
  Unicode), so the row for Međunarodni ugovori in `corpus/SOURCES--state.md` ("PDFs of 2003 free") holds for other years too.
