# Sources: Bosnia and Herzegovina (state): general human rights treaties

Part of `corpus/sources/state.md`, which names the other parts.

## The Covenant on Civil and Political Rights and the European Convention with its protocols (MH-2059)

`scripts/corpus/human_rights_treaties.py` (`--offline` uses `raw/`). Full URLs in each `meta.json`.

| Treaty | Published for BiH | Text read | Status |
|---|---|---|---|
| Covenant on Civil and Political Rights, 1966 | Službeni list SFRJ – Međunarodni ugovori 7/71; succession notified 1 September 1993, declaration under čl. 41, no reservation | UN Mission in Kosovo, Bosnian translation | **Ingested** (53 articles) |
| European Convention as amended by Protocols 11, 14, 15; Protocols 1, 4, 7 | Službeni glasnik BiH 6/99 (subscription, not read) | European Court of Human Rights, Bosnian translation (`Convention_BOS`) | **Ingested** (59; 6, 7, 10 articles) |
| Protocol 12 | Međunarodni ugovori 8/03, decision 01-1205-16/03; consent 43/03 | the gazette, Bosnian edition, PDF pages 114–115 | **Ingested** (6 articles) |
| Protocol 16 | Međunarodni ugovori 9/20, decision 01-50-1-1430-41/20; consent 01,02-05-2-2093/18 | the gazette, Bosnian edition, PDF pages 51–52 | **Ingested** (11 articles) |
| Protocols 6, 13; Second Optional Protocol to the Covenant | – | – | In `corpus/` since MH-244 |
| Protocols 14 and 15 | Međunarodni ugovori 4/06, 6/06; 1/20, 8/20 | not ingested | They only amend the Convention; its text holds them |
| First Optional Protocol to the Covenant | see below (MH-2872) | UN Mission in Kosovo | **Ingested** by MH-2872 |

- **Covenant**: mhrr.gov.ba times out, the Internet Archive was down on the day, and a scan of 7/71 on mineaction.org fails the TLS check. A reprint of the 7/71 text by the Serbian textbook
  institute (`zuov.gov.rs/preuzimanje/452/…`) has OCR faults and editor's notes; the Croatian Ministry of Justice has its own translation. All three agree in substance on čl. 15 st. 1.
- **Convention**: pages of the Court's PDF with Protocols 12, 13 and 16 have decoding faults, so 12 and 16 come from the gazette.
- **Case law** is read on HUDOC (`hudoc.echr.coe.int/app/conversion/docx/html/body?library=ECHR&id=001-…`), which answers the runner. ohchr.org refuses it.
- **Status of the Covenant**: UN Treaty Collection, chapter IV-4 (read 2026-12-25).
- **Amendments and denunciation**: act lists of Međunarodni ugovori 2001–2026 (2026-12-25); issues not checked are in `meta.json`.

## Economic and social rights, persons with disabilities, prevention of torture (MH-2872)

`scripts/corpus/social_rights_treaties.py` (`--offline` uses `raw/`). Read 2026-12-29.

| Treaty | Published for BiH | Text read | Status |
|---|---|---|---|
| Covenant on Economic, Social and Cultural Rights, 1966 | none found; succession notified 1 September 1993 | UN Mission in Kosovo, `05bosniak/BIntCovEcSocCulRights.pdf` | **Ingested** (31 articles) |
| Its Optional Protocol, 2008 | Međunarodni ugovori 10/11, decision 01-50-1-2603-47/11; consent 4/11 | the gazette, Bosnian edition, PDF pages 181–185 | **Ingested** (22) |
| First Optional Protocol to the Civil Covenant, 1966 | none found; ratified 1 March 1995 | UN Mission in Kosovo, `05bosniak/Boptional1IntCovCivilPoliticalRights.pdf` | **Ingested** (14) |
| Convention on the Rights of Persons with Disabilities, 2006, and its Optional Protocol | Međunarodni ugovori 11/09, decision 01-011-3254/09; consent in the same issue | the gazette, Bosnian edition, PDF pages 76–87 | **Ingested** (50; 18) |
| European Convention for the Prevention of Torture, 1987, with its Protocols 1 and 2 applied | none found | Council of Europe, CPT/Inf/C (2002) 1, Bosnian edition (`rm.coe.int/16806dbaa0`) | **Ingested** (23, appendix) |

- **Finding the UN Mission's files**: the folder `regulations/05bosniak/` has no listing (404) and the names follow no rule; a web search for the treaty's Bosnian title gives them.
- **Free issues**: the whole-issue PDFs of Međunarodni ugovori 11/09 and 10/11 are free (those of 2010 are not, `corpus/SOURCES--state.md`).
- **Editions in one issue**: 11/09 prints the Croatian text first, then the Serbian (Cyrillic YU font, same text layer), then the Bosnian; 10/11 Bosnian, Croatian, Serbian. Tell the
  Serbian one by 'wihove', 'qudska'. Lines are set tight: word gaps from 0.12 em (at 0.2 whole lines run together).
- **Council of Europe PDFs**: `rm.coe.int` answers the runner, the treaty office does not. The same number series has Croatian (`16806dbabf`) and Montenegrin (`16806dbb36`) editions.
- **Not reached**: mhrr.gov.ba (timeout), the Internet Archive (offline on the day). The Yugoslav gazette was not looked for.
- **Status**: UN Treaty Collection, chapters IV-3, IV-3-a, IV-5, IV-15, IV-15-a. The date of ratification of the torture prevention convention was not read.
- **Amendments and denunciation**: act lists of Međunarodni ugovori 2001–2026 and, for the torture prevention convention, of Službeni glasnik BiH 1997–2003; issues not checked are in `meta.json`.
