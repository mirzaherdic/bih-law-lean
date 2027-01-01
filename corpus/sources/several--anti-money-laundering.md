# Sources: records that cover several legal orders: Money laundering acts of the supervisors

Part of `corpus/sources/several.md`, which names the other parts.

## Money laundering acts of the other supervisors (MH-3145)

Follow-up of the inventory MH-2793, searched on 2027-01-01. Recipe: `scripts/corpus/aml_supervisors.py`. "Sha" is the beginning of the
file's SHA-256 on that day.

**Why guidelines are ingested.** The law 13/24 čl. 10 st. 5 makes obliged entities align their risk assessment with the supervisors' rulebooks,
decisions or guidelines. Guidelines printed in the gazette with articles and duties are therefore ingested as bylaws. Guidelines that
were only posted on a supervisor's page are recorded below.

### Ingested

| Act | Gazette | Text |
|---|---|---|
| FBiH Securities Commission: guidelines for risk assessment and for applying the law (52 articles) | 16/25 | gazette pages on the Commission's page |
| FBiH Insurance Supervision Agency: guidelines on analysing and assessing the risk in insurance (53 articles) | 96/25, 45/26 | the Agency's unofficial consolidated text, compared with its texts of both acts |
| RS Notary Chamber: rulebook on risk assessment (42 articles, indicators) | 71/24, 44/26 | gazette pages on notarrs.com; 44/26 applied by this project |
| RS Securities Commission: rulebook on the reports of obliged entities (9 articles) | 42/25 | gazette page, transcribed by hand |

### RS bar: 38/19 no longer applies

The Bar's rulebook broj 02-14/2019 of 12.4.2019 (38/19) rested on the old law. The Bar's Executive Board replaced it with rulebook broj
02-36/2025 of 24.7.2025, under the law 13/24 čl. 56 st. 1. Its čl. 23 ends the old one and brings the new one into force on the eighth day after
it is posted on the Chamber's notice board. The gazette lists do not show it. So 38/19 is not ingested. The new one is a scan of 23 pages without a
text layer (advokatskakomora.ba, page `bs/normativni-okvir-2/`, sha `263bae38a8f7f333`), left to MH-3443. The Bar's page also links guidelines for
risk assessment; the link is broken.

### Unavailable

**RS Insurance Agency, rulebook on the risk assessment procedure, 114/24 (27.12.2024).** azors.rs.ba timed out on every try, by command line and by
the web tool; the Internet Archive refused requests (429); web searches found no copy. The Agency's page `/sr/io-documents_category/osiguranje/` lists
it, as search engines show, with guidelines of 12.2.2025 for insurance and for voluntary pension insurance. MH-3443 tries again.

### Guidelines not ingested

| Issuer | Guidelines | File |
|---|---|---|
| FBA (fba.ba, `bs/podzakonski-akti-banke`) | risk analysis and assessment, 01-6927/24, 23.12.2024 | `upload/docs/ssmjernice_za_analizu_i_procjenu_rizika_23_12_24_final_d4g.pdf`, sha `35e9a1b1b0e3f7a3` |
| | identifying the beneficial owner, 01-6928/24, 23.12.2024 | `ssmjernice_za_ident_stv_vlasnika_23_12_24_final_DkY.pdf`, sha `e0c01a3c9058df2d` |
| | removing the effects of excessive application (de-risking), 01-755-1/25, 12.2.2025 | `smjernice_za_otkl_neg_poslj_12_02_25_final_002_KDy.pdf`, sha `f45e0f5f65ced900` |
| | politically exposed persons, August 2026 | `2smjernice_za_postupanje_sa_politicki_eksponiranim_licima_31082026_bUS.pdf`, sha `bd3850ad880a6cfc` |
| ABRS (abrs.ba, page on money laundering) | risk analysis and assessment, March 2024 | sha `ed4e7df76ee807bf` |
| | identifying the beneficial owner, March 2024 | sha `51ed0633a77e5ba2` |
| | de-risking, February 2025 (unusable text layer) | `2025/02/SmjerniceSPNFTA070225.pdf`, sha `51257a083cf4aafc` |
| | targeted financial sanctions, October 2026 | `2026/10/SmjerniceSPNFTA141026.pdf`, sha `49ad5792667e07ba` |
| RS Securities Commission (secrs.gov.ba) | guidelines of 18.7.2025 | sha `61a63e6b3f04e586`; MH-3443 |
| RS Ministry of Justice (on notarrs.com) | guidelines for notaries 08.040/020-1471/24, 9.3.2026, replacing those of 15.1.2025 | sha `a8ffd34c97185dfd`; MH-3443 |
| FBiH Insurance Supervision Agency (ano.ba) | list of indicators | `dokumenti/SPNFT/Lista indikatora osiguranje BO.pdf`, sha `95564f481297c5a7` |

The guidelines of the two banking agencies were not printed in the gazette. They explain the agencies' decisions 79/24 (FBiH) and 22/24 (RS),
which are in the corpus and carry the duties. Read them as evidence when a candidate turns on how a decision is meant.

### State lists

- **Public functions** (law čl. 34 st. 6): the Council of Ministers is to adopt a bylaw on how the list is made and published. Neither the bylaw nor a
  list was found.
- **Countries** (law čl. 86): Pravilnik 8/26 čl. 37 regulates both lists. The countries with strategic deficiencies are those
  named in the FATF's statements; the FOO and the supervisors post that list. The list of countries with a higher likelihood of
  money laundering goes to obliged entities through the supervisors and **is not published** (st. 4), so it cannot be ingested.

### Gazette lists read

`gazette_toc.py`, by title words on money laundering. Službene novine FBiH 2024 to 2026: 10/24 and 79/24 (banking agency), 16/25, 96/25, 45/26; nothing of
the FBiH bar or notary chamber. Službeni glasnik RS 2019 and 2024 to 2026: 38/19, 22/24, 71/24, 114/24, 42/25, 44/26 (not conclusive: 2024/074, 104).
Službeni glasnik BiH 2024 to 2026: no list of public functions or countries (not conclusive: 2024/001, 030, 045, 076; 2025/019, 027, 055, 061,
080; 2026/001, 005).

### Follow-ups

MH-3443 ingests the rest. MH-3444 (FBiH) and MH-3445 (RS) extract the norms; MH-3446 searches the four acts for candidates.
