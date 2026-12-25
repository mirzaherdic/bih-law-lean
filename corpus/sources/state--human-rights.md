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
| First Optional Protocol to the Covenant | not looked for | – | Not ingested: complaints to the Committee |

- **Covenant**: mhrr.gov.ba times out, the Internet Archive was down on the day, and a scan of 7/71 on mineaction.org fails the TLS check. A reprint of the 7/71 text by the Serbian textbook
  institute (`zuov.gov.rs/preuzimanje/452/…`) has OCR faults and editor's notes; the Croatian Ministry of Justice has its own translation. All three agree in substance on čl. 15 st. 1.
- **Convention**: pages of the Court's PDF with Protocols 12, 13 and 16 have decoding faults, so 12 and 16 come from the gazette.
- **Case law** is read on HUDOC (`hudoc.echr.coe.int/app/conversion/docx/html/body?library=ECHR&id=001-…`), which answers the runner. ohchr.org refuses it.
- **Status of the Covenant**: UN Treaty Collection, chapter IV-4 (read 2026-12-25).
- **Amendments and denunciation**: act lists of Međunarodni ugovori 2001–2026 (2026-12-25); issues not checked are in `meta.json`.
