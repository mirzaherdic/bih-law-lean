# Sources: Republika Srpska: administrative procedure and disputes, access to information

Part of `corpus/sources/rs.md`, which names the other parts; moved here word for word.

## Administrative procedure bylaws (MH-58)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| RS ZOUP čl. 37a (66/18) | Single administrative point (Vlada Republike Srpske) | Not found | **Not available**: Službeni glasnik RS needs a subscription (no free act lists), vladars.rs is unreachable and its archived Ministry of Administration and Local Self-Government files (Wayback CDX, `/Ministarstva/muls/`) hold none; web searches find only Serbia's 2023 decree of a similar name |
| RS ZOUP čl. 276v (66/18) | Manner of reporting administrative cases (ministry for administration) | Not found | **Not available**, as above |

## Administrative disputes (MH-2316)

`corpus/rs/zakon-o-upravnim-sporovima`, built by `scripts/corpus/rs_administrative_disputes.py`. Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Zakon o upravnim sporovima | 109/05 (8. 12. 2005) | Assembly's adopted text (`zakon_o_upravnim_sporovima_0.zip`); Government's Cyrillic copy `www.vladars.net/pdf/zakon_o_upravnim_sporovima.pdf` (Wayback Machine, 15. 11. 2007) |
| izmjene i dopune | 63/11 (21. 6. 2011) | printed on the Assembly's law page itself, no file; most letters 'e' are the Cyrillic 'е' |

- The Government's copy is the text as promulgated, not a gazette page. A Latin one is beside it (`…_lat.pdf`), not used.
- **Amendment check**: act lists 2005 to 124/26 (`gazette_toc.py --match 'UPRAVNIM SPOROVIMA' --match 'UPRAVNOM SPORU'`): no other amending law; 32 issues list no act and were not conclusive (`meta.json`).
## Law on free access to information (MH-2331)

`corpus/rs/zakon-o-slobodi-pristupa-informacijama`, built by `scripts/corpus/access_to_information.py --only rs`. Read on 2026-12-26.

| Text of 20/01 | Where | Use |
|---|---|---|
| Cyrillic | City of Kozarska Dubica, `http://kozarskadubica.org/uprava/Zakon_o_slobodi_prisupa_informacijama_RS.pdf` | The text |
| Latin | Municipality of Ugljevik, `opstinaugljevik.net/…/zospi_lat.pdf`, Internet Archive | Compared (`--compare`): spelling slips and small variants only |
| English | High Representative, `ohr.int/?p=24074` | Number and date of the gazette only |

- The National Assembly's site begins in December 2003.
- **Amendment check**: act lists of Službeni glasnik Republike Srpske 2001–2026 (`gazette_toc.py --gazette rs --match "PRISTUPA INFORMACIJAMA"`): no amending law. Of the 70 issues of 2001 the lists of 37 were not conclusive, 20/01 among
  them; all inconclusive issues are in `meta.json`.
- **Not read**: the gazette page; decisions of the Constitutional Court of RS on this law.
