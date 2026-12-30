# Sources: Republika Srpska: smoking, tobacco advertising, tobacco and minors, spas

Part of `corpus/sources/rs.md`, which names the other parts.

## Smoking in public places, tobacco advertising, tobacco and minors; spas (MH-3099)

Four acts built by `scripts/corpus/rs_smoking_and_spas.py` (`--offline` rebuilds from `raw/`). Read on 2026-12-30. The exact addresses, with archive timestamps, are in `scripts/corpus/rs_smoking_and_spas.json`.

Which number changes which law (act lists of Službeni glasnik Republike Srpske):

| Law of 46/04 (21 May 2004) | 74/04 | 96/05 | 92/09 |
|---|---|---|---|
| Smoking in public places | yes | no | yes |
| Tobacco advertising | yes | yes | yes |
| Sale to and use by minors | yes | yes | yes, **text not found** |

| Text | Source | Second copy |
|---|---|---|
| 46/04, 74/04, 96/05, all three laws | whole gazette issues (Cyrillic YU font) kept by tobaccocontrollaws.org (`assets.tobaccocontrollaws.org/uploads/legislation/Bosnia and Herzegovina/…-native.pdf`) | the Ministry of Health's retyped PDFs, `vladars.net/…/MZSZ/Documents/` (archived 2020 and 2022): about 30 small differences in 46/04, listed in the specification; the gazette is followed |
| 92/09, smoking and advertising | the Ministry's retyped PDFs (archived 25 January 2022) | none |
| Spas 20/18 (9 March 2018) | text adopted by the National Assembly, Latin, `faolex.fao.org/docs/pdf/bih175966.pdf` | none |

- **Hosts that did not answer directly**: narodnaskupstinars.net, vladars.rs, vladars.net, zdravstvo-srpske.org. web.archive.org answered some twenty requests and then returned 429 for the rest of the session.
- **No newer law.** A law on protection from tobacco products (draft of 2025, `bl.komorars.ba`; its closing articles repeal the three laws of 2004) was adopted in December 2025, returned by the acting President and voted down on 18 March 2026. This is from press reports seen as search results; the act lists of 2025 and 2026 show only the conclusion on the draft (58/25).
- **File names mislead**: `vladars.net/…/MTT/PPP/Documents/Zakon_o_banjama.pdf` seems from search excerpts to be the repealed law 24/09, not 20/18; it was not opened.

### Not found: the law amending the minors law, 92/09

- The act list of 92/09 (16 October 2009) shows it, and the Government's draft of 2025 and a Doboj gazette of 2025 cite it. The corpus therefore holds the text to 96/05 only, in a folder named `…-46-04`, marked as not current.
- Searched: web search by title and number in both scripts, the Ministry's archived folder (its index shows only the original law under a full name), tobaccocontrollaws.org, FAOLEX, the Ombudsman for Children (`djeca.rs.ba`, answered 503), a law office's copy (404).
- **Best lead**: the Ministry's page `vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/MZSZ/dokumenti/Pages/Javno_zdravstvo.aspx` lists a law with this title. It timed out, and the archive's copy could not be opened because of the 429.

### Bylaws seen in the act lists, not ingested

Marking of tobacco packages 125/11 (it replaced 36/11), amended by 104/21; order banning smoking and tobacco sale in health institutions 7/07; criteria for declaring a spa 36/12 (under the repealed law 24/09); tourist facilities in spas 57/18. The law on tobacco (growing and trade) 72/12, 58/19 belongs to agriculture.
