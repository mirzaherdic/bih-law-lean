# Sources: Bosnia and Herzegovina (state): conventions on money laundering and the financing of terrorism

Part of `corpus/sources/state.md`, which names the other parts.

## Conventions on money laundering and the financing of terrorism (MH-3138)

Recipe: `scripts/corpus/aml_treaties.py` (`--offline` uses `raw/`), with the notes and word fixes in `aml_treaties_data.py`. All three texts come from the
free PDF of a whole issue of Službeni glasnik BiH – Međunarodni ugovori
(`https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja=<no>&NivoIzdavanja_FK=7&GodinaIzdanja=<year>`), Bosnian edition. Read on 2027-01-01.

| Treaty | Gazette | In force for BiH | Source of the status | Status |
|---|---|---|---|---|
| UN convention on the financing of terrorism, 9 December 1999 | 3/03 (consent in the same issue) | 10 July 2003 | UN Treaty Collection XVIII-11; Dutch treaty database 009247 | **Ingested** (28 articles and Aneks) |
| Council of Europe convention on laundering, search, seizure and confiscation, 8 November 1990 (ETS 141) | 4/06 (consent 12/05) | 1 July 2004, by signature without reservation of ratification | Dutch treaty database 004283 | **Ingested** (44) |
| Council of Europe convention on laundering and on the financing of terrorism, Warsaw, 16 May 2005 (CETS 198) | 14/07 (consent 12/07) | 1 May 2008 | Dutch treaty database 011299 | **Ingested** (56 and Aneks) |

The database is `https://verdragenbank.overheid.nl/en/Treaty/Details/<number>_p`.

**198 and 141.** The newer convention did not replace the older one as a whole. By čl. 49 st. 6 of 198 its parties apply it between themselves, and go on applying
141 with states that are parties to 141 only. By čl. 49 st. 5 a party to 141 cannot join 198 with lesser duties. So both bind BiH; between BiH and another party to 198 only 198 applies.

**The Aneks of 198 was amended** on 22 October 2014, in force on 25 October 2015 for all parties (`https://zoek.officielebekendmakingen.nl/trb-2016-5.html`, with the
English and French text). The gazette text is the one of 2005; no Bosnian text of the amendment was seen in the act lists. The act's `meta.json` lists the changes.

Norms: MH-3409 (`corpus/notes/state--money-laundering.md`), which also read the English texts.

**Not settled: reservations of BiH to 198** (čl. 53). The Dutch database lists only the declaration on the central authority. Extracts a search engine gave of reports of the
Conference of the Parties (C198-COP) point to declarations of BiH, but rm.coe.int refused the requests (403), and the treaty office of the Council of Europe refuses automated requests.

**Amendments and denunciations**: none in the act lists of Međunarodni ugovori 2001-2026 (`gazette_toc.py --gazette mu`, title words PRANJ, TERORI, ODUZIMANJ,
ZAPLJEN); not checked: 2002: 9; 2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9. An additional protocol to 198 was opened for signature on 14 October 2026 (Dutch treaty database
014151); BiH is not among its signatories.

Seen in the same lists and not ingested: the Council of Europe convention on the prevention of terrorism of 2005 (14/07, consent 12/07) with its protocol (1/17, consent 7/16), the European
convention on the suppression of terrorism (consent 11/03) with its protocol (2/06), the UN conventions on terrorist bombings (7/03, 10/03) and nuclear terrorism (4/17, consent 3/17),
and bilateral agreements on police cooperation against terrorism. They belong to criminal law and police cooperation.
