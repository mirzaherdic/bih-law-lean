# Sources: Bosnia and Herzegovina (state): deposit insurance, decisions of the Central Bank

Part of `corpus/sources/state.md`, which names the other parts. The Central Bank law and the AML laws and bylaws are in
`corpus/sources/state--finance.md` (MH-117, MH-118, MH-319).

## Deposit insurance (MH-3129)

Built by `scripts/corpus/state_deposit_insurance.py`. Read on 2027-01-01. All texts are act pages of sluzbenilist.ba (`https://www.sluzbenilist.ba/page/akt/<id>`), free, each compared with the free PDF of its issue.

| Act | Gazette | Act page | Status |
|---|---|---|---|
| Zakon o osiguranju depozita u bankama Bosne i Hercegovine | 32/20 (9. 6. 2020) | `e31HpNPfs1A=` | **Ingested** (41 articles), in force 17. 6. 2020. The Agency's copy (`aod.ba/wp-content/uploads/2021/10/ZOD_bos.docx`) has the same words |
| Statut Agencije za osiguranje depozita Bosne i Hercegovine | 48/23 (11. 7. 2023) | `1nxrJcjwco0=` | **Ingested** (26 articles), in force 6. 6. 2023, before its publication |
| Odluka o iznosu pokrića osiguranih prikladnih depozita: 100.000 KM | 75/26 (9. 10. 2026) | `ohz4nh78h77hriJyxHV2g=` | **Ingested**, applied from 1. 11. 2026 |
| The same: 70.000 KM | 70/22 (21. 10. 2022) | `WdjubNFUmfI=` | **Ingested**, applied from 1. 11. 2022 to 31. 10. 2026 |
| Odluka o visini stope premije za 2027. godinu: 0,26 % | 75/26 | `J8luQIohz4nh78h77i8WU=` | **Ingested**, applied from 1. 1. 2027 |
| Odluka o visini članarine za 2027. godinu: 0,02 % | 75/26 | `dUpohz4nh78h77qg0skCs=` | **Ingested**, applied from 1. 1. 2027 |

**Found, not ingested**

| Act | Gazette | Where | Why |
|---|---|---|---|
| Coverage of 50.000 KM, decision of 27. 11. 2013 | 94/13 | `aod.ba/wp-content/uploads/2021/07/depozit_50000.pdf` | Ended on 1. 11. 2022 by 70/22 čl. 3 |
| Premium and membership fee of earlier years | 2023: 70/22 (`sUYVIw2l5YE=`, `jZohz4nh78h77ohz4nh78h77CFcBnrY=`); 2024: 81/23 (`N2rOOObPjoY=`, `uPH7PYK2Llc=`); 2025: 77/24 (`AktJJWFgJik=`, `74AYRgztz5k76kjn45hy1SYk=`); 2026: 59/25 (`J2sBQ5jxwOY=`, `fbo2BsE2DCA=`) | act pages; aod.ba, 'Odluke' | Each for its own year. Those for 2026 have the same rates as 2027 (read on aod.ba) |
| Odluka o kriterijima za učešće banaka u programu osiguranja depozita | 71/05, 88/09, 75/13 | `aod.ba/wp-content/uploads/2021/07/kriteriji_odluka.pdf` (with 88/09), `…/2021/10/ODLUKA-O-IZMJENAMA-I-DOPUNAMA-KRITERIJA_BOS.pdf` (75/13); found by the site's media search, not linked from its pages | Made under the earlier law, which 32/20 čl. 40 ended without keeping its bylaws. It asks for conditions of membership (capital of 15 million KM, rank 3), while 32/20 čl. 7 makes every licensed bank a member. No act ending it by name was found, so whether it still applies is open |
| The earlier law with its amendments to 58/13 | 20/02, 18/05, 100/08, 75/09, 58/13 | `aod.ba/wp-content/uploads/2021/07/zakon_o_osiguranju_depozita_2013.pdf` | Ended by 32/20 čl. 40 |
| Yearly reports and financial plans | the last in 47/26 | act pages | No rules |

**Not available.** No text was found of the decision on the fee for the membership certificate (law čl. 10 st. 4), the bylaw on monitoring member banks (čl. 8 st. 2), the membership contract (čl. 10), the reports and records the Agency prescribes (čl. 9), a rule on payout beyond čl. 14 to 16, or the cooperation agreements with the banking agencies (čl. 35). The act lists name none of the first two under the Agency since 2020. Searched: the Agency's pages (Zakon, Odluke, Premija, Proces isplate, Obaveznost članstva) and its media library by the words kriterij, ugovor, pravilnik, politika, statut, sporazum, poslovnik, isplat, investir, zakon; act lists by issuing body. The Agency's depositor form and guide (`Informativni26_BOS.pdf`, `vodic_bos_100hilj.pdf`) repeat the law and are not acts.

**Amendments.** Act lists 2002 to 2026 no. 90 (`gazette_toc.py --gazette bih --match DEPOZIT`; the same with `--match . --body 'OSIGURANJ. DEPOZIT'`): none of 32/20 or 48/23. Issues since 32/20 that list no act and whose PDF was not conclusive: 2020: 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.

**For the search.** The statute ends 'Statut … br. 20/02, 79/09 i 75/13' (čl. 26), but the first statute is in 22/03; 20/02 is the issue of the earlier law.

## Payment systems, settlement finality, instant payments, KM and foreign cash (MH-3134)

Recipe: `scripts/corpus/state_payment_systems.py` (`--offline` re-splits `raw/`); amendments in `scripts/corpus/amendments/state-<slug>.json`,
annexes that are images in `scripts/corpus/transcribed/`. Read on 2027-01-01. The act pages of Službeni glasnik BiH are free; each says 'Ovaj
akt nije unešen na bosanskom jeziku' and carries the Bosnian edition. Every line, the amending acts' too, was looked for in the free issue
PDF; the corrections are in the `meta.json` notes.

| Legal order | Act | Gazette | Source (sluzbenilist.ba) | Status |
|---|---|---|---|---|
| state | Odluka o nadgledanju funkcionisanja platnih sistema | 76/22 | `/page/akt/K3gztz5k76kjn45hq9gdohz4nh78h77MeI=` | **Ingested** (22 articles) |
| state | Odluka o konačnosti poravnanja u platnim sistemima | 39/25 | `/page/akt/v7AaVl3DXzQ=` | **Ingested** (50 articles) |
| state | Odluka o uspostavljanju Instant platnog sistema Bosne i Hercegovine | 50/26 | `/page/akt/XkQRzvPgztz5k76kjn45hvpw=` | **Ingested** (5 articles) |
| state | Odluka o pravilima rada sistema instant plaćanja Centralne banke Bosne i Hercegovine | 50/26 | `/page/akt/ohz4nh78h77o8FKfOhmrI=` | **Ingested** (41 articles) |
| state | Odluka o utvrđivanju operativnih pravila za bruto poravnanje u realnom vremenu | 31/16, 37/19, 9/26 | `/page/akt/LAOaz1RVm94=`, `/page/akt/pTx47mAnngg=`, `/page/akt/2fbtqINF1Yw=` | **Ingested** (27 articles; amendments applied) |
| state | Odluka o operativnim pravilima za žirokliring sistem | 37/19, 9/26 | `/page/akt/WAVX2l4FhlE=`, `/page/akt/vGNeNttPMYw=` | **Ingested** (25 articles; amendments applied) |
| state | Odluka o kupovini i prodaji efektivnog stranog novca za devizna sredstva komercijalnim bankama | 64/18, 22/21 | `/page/akt/inDSKsDbA64=`, `/page/akt/vvJnzikQwDg=` | **Ingested** (7 articles; amendments applied) |
| state | Odluka o kupovini i prodaji konvertibilnih maraka komercijalnim bankama | 64/18, 22/21 | `/page/akt/y9Wp1KWfEys=`, `/page/akt/Jb0ohz4nh78h7751Ta1rk=` | **Ingested** (7 articles; amendments applied) |

- **All bind banks.** The issue allowed the gross settlement, KM and cash decisions to be left out as operational. They were ingested: each sets
  duties, time limits or consequences for banks.
- **Repealed, not ingested.** Odluka o utvrđivanju operativnih pravila za žirokliring sistem 31/16 (`/page/akt/t1yft9PEqc0=`) with 9/17
  (`/page/akt/HR7e7VGvzyk=`), by 37/19 čl. 24. Free: ingest them when a finding needs their period.
- **On the Bank's site only.** The methodology of oversight and the decision on payment system data, both under 76/22: MH-3411, below.
- **Operational, not ingested.** The Governor's decision on the daily schedule of žirokliring (10. 6. 2019, 122-17-2-1537-2/19) and the minimum
  configurations (`/Content/Read/1241`); clearing of international payments 42/07; the instruction on reserve accounts 61/23, 50/26; the
  tariff decisions; the single register of accounts 26/23, 40/24; handling of cash 17/17, 25/26; the reserve requirement (14/26 and earlier).
- **SWIFT MX messages.** The Bank's notice to all banks (`id=2c887427-0e51-4f92-a0f5-9d1685bd2b02`, a scan with a text layer) sets the change of
  čl. 12 st. 3 and 4 of the gross settlement rules at 2. 11. 2026.
- **Amendments.** `gazette_toc.py --gazette bih --match . --body 'CENTRALNA BANKA'`, 2001–2026 (2026 to its 90th issue), shows none but those
  applied. The Bank's register (`https://www.cbbh.ba/RegistryRegulations?lang=bs`) lists the eight acts with the same gazette numbers.
  Issues that list no act and whose PDF was not conclusive: 2007: 17, 25; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017:
  31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32,
  34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.

Norms: extracted in MH-3412 (`corpus/notes/state--banking.md`). Candidate search: MH-3413.

## Methodology of payment system oversight, data of payment systems (MH-3411)

Recipe: `scripts/corpus/state_payment_oversight.py` (`--offline` re-splits `raw/`). Read on 2027-01-02.

| Legal order | Act | Number | Source (cbbh.ba) | Status |
|---|---|---|---|---|
| state | Odluka o metodologiji nadgledanja platnih sistema | UV-122-01-1-1909-10/22, 27. 10. 2022 | `/content/DownloadAttachment/?id=9810b1e2-e83a-4b42-b315-1a326e95bbf8&langTag=bs` | **Ingested** (12 articles, Prilog 1 in 18 entries, Prilog 2) |
| state | Odluka o dostavljanju podataka o funkcionisanju platnog sistema | UV-122-02-1-1505-4/24, 14. 8. 2024 | `/content/DownloadAttachment/?id=4433de72-1f00-4da4-98a5-78f12056a23b&langTag=bs` | **Ingested** (9 articles) |

- **Published on the Bank's site only.** Both are DOCX files on `https://www.cbbh.ba/Content/Read/1240?lang=bs`. The Bank's register
  (`/RegistryRegulations?lang=bs`) lists them without a gazette number, with a second copy of each (`/content/DownloadDocument?id=…`,
  `48324b98-6c55-410f-95e5-638171b6caa0` and `5bcce864-82ae-451e-8407-60b79802d6d7`): the same text, spaces apart. The act lists of
  Službeni glasnik BiH 2022 to 2026 no. 90 (`gazette_toc.py --gazette bih --match . --body 'CENTRALNA BANKA'`) have neither; the issues
  that could not be checked are listed in the section above.
- **Entry into force.** The methodology: the eighth day after publication on the public site (čl. 12), applied from 1. 1. 2023. The data
  decision: the eighth day after publication on the *intranet* page (čl. 9 st. 1), then also on the public site (st. 2); the Serbian
  edition says the same. Neither day of publication was found. The public page shows 11. 1. 2024 and 5. 8. 2025, days of (later) uploads. The
  Internet Archive refused the query for older copies of the page (HTTP 429).
- **Other editions.** Croatian (methodology only) and Serbian with `langTag=hr`, `sr`; not compared word by word.
- **Left out.** 'Principi za infrastrukture finansijskog tržišta' on the same page (`16f83bcb-ce2a-4448-ae01-bb18c736aa12`): the international
  standard of CPSS and IOSCO, not an act of the Bank. What binds of it is in 76/22 čl. 7 and Prilog 1.

**For the search.** Čl. 70 of the Zakon o Centralnoj banci has the Bank's regulations that concern more than one institution published in the
official gazettes of BiH, the FBiH and RS; these two name the Bank's site (čl. 12) and its intranet page (čl. 9) instead. The act lists of
Službene novine FBiH and Službeni glasnik RS 2022 to 2026 (`gazette_toc.py --gazette fbih` and `rs`, titles on 'nadgledanje', 'metodologija', 'podataka o funkcionisanju',
'konačnost poravnanja'; read 2027-01-02; not conclusive: FBiH 4/22, 5/22, RS 116/22, 74/24, 104/24) have neither, but do have the decisions beside them:
76/22 on oversight in FBiH 3/23 and RS 113/22, 39/25 on finality in FBiH 55/25 and RS 63/25.

Norm extraction: MH-3804. Candidate search: MH-3805.
