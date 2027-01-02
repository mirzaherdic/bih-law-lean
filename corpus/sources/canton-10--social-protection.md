# Sources: Kanton 10 / Hercegbosanska županija: social protection, the unemployed, child and maternity allowances

Part of `corpus/sources/canton-10.md`, which names the other parts.

## Kanton 10: social protection, employment mediation, allowances (MH-3053)

Recipe: `scripts/corpus/hbz_social_protection.py` (files and hashes: `hbz_social_protection_acts.py`; notes:
`hbz_social_protection_notes.py`); edit lists `scripts/corpus/amendments/canton-10-<slug>.json`. Searched and read on 2026-12-29.

**Where the texts are.** The ministry of labour, health, social protection and displaced persons posts extracts of the gazette on
https://www.vladahbz.com/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/propisi-ministarstva/, with the page headers
(issue, date, page). It has issues of 2026 that the Government's gazette archive keeps for subscribers. All have the gazette's text layer
but 5/98, a scan with poor OCR, transcribed by hand against the page images.

| Gazette | File | SHA-256 |
|---|---|---|
| 5/98 | `…/sadrzaj/dokumenti/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/2021/Zakon%20o%20socijalnoj%20skrbi%20HB%C5%BD%205-98.pdf` | 5502a25f9132… |
| 6/23 | `…/sadrzaj/slike/objave/2024/10/Izmjene-Zakona-o-soc.skrbi-NN-6-23.pdf` | 3c2b435919ae… |
| 6/23 rodilja | `…/sadrzaj/slike/objave/2024/04/Odluka-o-pravu-na-novcanu-pomoc-neuposlenoj-rodilji.pdf` | c6083e5fddf1… |
| 1/13 | `…/sadrzaj/dokumenti/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/Zakon%20o%20posredovanju%20pri%20%20uposljavanju%20i%20socijalnoj%20sigurnosti%20neuposlenih%20osoba%20NN%20HB%201-13.pdf` | 3bb97b7173aa… |
| 1/13 naknada | `…/sadrzaj/slike/objave/2026/11/1-13-1.pdf` | 346c834e7153… |
| 6/15 | `…/sadrzaj/slike/objave/2026/11/6-15.pdf` | 16801b1c116e… |
| 10/26 naknada | `…/sadrzaj/slike/objave/2026/11/10-26.pdf` | 66f6b7a22963… |
| 10/26 | `…/sadrzaj/slike/objave/2026/10/Odluka_o_djecjem_doplatku_.pdf` | 920ee32ee18d… |
| 3/18 | `…/sadrzaj/slike/objave/2024/10/Odluka-o-visini-doplatka-za-djecu-NN-3-18.pdf` | ab71dd113802… |
| 4/24 | `…/sadrzaj/slike/objave/2024/10/Odluka-o-izmjeni-Odluke-o-visini-doplatka-za-djecu-NN-4-24.pdf` | ff925ea85172… |
| 10/23 (replaced, MH-3512 below) | `…/sadrzaj/slike/objave/2024/10/Odluka-o-visini-osnovice-pomoci-za-uzdrzavanje-NN-10-23.pdf` | 4e4ef1a06117… |
| 3/21 | `…/sadrzaj/slike/objave/2024/10/Naputak-za-primjenu-Zakona-NN-3-21.pdf` | 0afd1ef1de29… |
| 8/21 | `…/sadrzaj/slike/objave/2024/10/Naputak-o-izmjeni-Naputka-o-primjeni-Zakona-NN-8-21.pdf` | 373c3a1e9c75… |
| 10/25 | `…/sadrzaj/slike/objave/2026/01/Naputak.pdf` | fa0d400fc7aa… |
| 2/26 | `…/sadrzaj/slike/objave/2026/01/Ispravka-Naputka.pdf` | 05310e9cdeda… |
| 5/26 | `…/sadrzaj/slike/objave/2026/10/UREDBA-o-novcanoj-potpori-u-prvoj-godini-zivota-djeteta.pdf` | 32e0ed173783… |

The acts and their versions are in `corpus/index/canton-10.md` and in each `meta.json`. The ministry's unofficial consolidated text of the
maternity decision (1/13, 6/15, 10/26) was used to compare the applied amendments, not as a source.

The veterans' law and its bylaws (MH-3303) and the bylaws under the social protection law (MH-3304) are ingested: the next two sections.

**Not found.** A cantonal family law, a law on families with children (the allowances rest on the federal law 52/22, 58/24 and on
decisions of the Assembly), a decision on the amount of the child allowance after 10/26, and the forms of the instruction 10/25 as text (images).

**Amendment check.** The text layers of the free issues to 10/25 were searched for each act's title and number: only 6/23 amends 5/98,
nothing amends 1/13. Without a text layer, so not searched: 1, 13, 14, 15/1999; 1, 2, 3, 10–13/2001; 7/2002; 15/2003; 5/2005; 2/2006;
3 and 8/2010. The 'oglasni dio' supplements and the 2026 issues the ministry does not post were not read.

## Kanton 10: base of the maintenance aid, and the issues of 2024 and 2025 again (MH-3512)

Searched and read on 2027-01-02. MH-3053 took the decision of 10/23 (130 KM) from the ministry's page, which still lists only that one. Two later decisions
of the same title stand in whole issues of the Government's archive (https://www.vladahbz.com/narodne-novine/):

| Gazette | Act | File | SHA-256 |
|---|---|---|---|
| 3/25 of 14. 2. 2025, item 67, p. 437 | 01-02-29-1/24 of 27. 1. 2025: 145 KM, repeals 10/23; read, not ingested | `…/sadrzaj/slike/objave/2025/02/18-02-narodne-novine-3_compressed.pdf` (file page 17) | df0c4c85cdbf… |
| 8/25 of 26. 9. 2025, item 389, p. 957 | 01-02-29-2/25 of 21. 7. 2025: 160 KM, repeals 3/25; in `corpus/` | `…/sadrzaj/slike/objave/2025/10/narodne-novine-8-compressed.pdf` (file page 17) | 51fd5b87e4a1… |

**The other acts of MH-3053.** All 20 issues of 2024 and 2025 (1/24 to 10/24, 1/25 to 10/25), 11/23 and the 19 announcement supplements the archive has for
11/23 to 10/25 (none for 2/24 and 1/25) were searched for each act's title, joined over line ends and hyphens, and their lists of contents for related words, decisions
without a title and corrections: nothing beyond 4/24 (amount of the child allowance) and 10/25 (the instruction on health insurance), both already applied. The rest only
cites the acts: the budget laws (11/23, 2/24, 1/25), staff rules on pay during maternity leave (7/24, 6/25), the yearly decisions on health insurance of
religious officials (5/24, 3/25) and the centres rulebook (MH-3304). Many pages inside the issues are images (budgets, financial plans, annexes); the lists of
contents show no act of these titles there.

**Not read.** The issues of 2026 (subscription); the site's search and a web search found no decision of 2026 on the base.

## Kanton 10: supplementary rights of veterans (MH-3303)

Two places, read on 2. 1. 2027. Whole issues of the gazette with a text layer: the Government's archive
(https://www.vladahbz.com/narodne-novine/). Bylaws in force as signed scans without a text layer: the page of the Uprava za pitanja
branitelja i stradalnika Domovinskog rata HVO-a (https://www.vladahbz.com/uprava-za-pitanja-branitelja/dokumenti/). Recipe:
`scripts/corpus/hbz_veterans.py` (sources and full SHA-256 in `hbz_veterans_acts.py`; transcriptions in `scripts/corpus/transcribed/`).

| Act | Issue or number | File under `https://www.vladahbz.com/sadrzaj` |
|---|---|---|
| Zakon o dopunskim pravima branitelja | 11/06 of 16. 10. 2006, item 240 | `/dokumenti/narodne-novine/2006/NN_11_2006.pdf` |
| Uredba o novčanoj egzistencijalnoj naknadi razvojačenim braniteljima | 5/21, item 131 | `/slike/objave/2022/05/Narodne-novine-broj-5.pdf` (running headers misprint 'Broj 4') |
| its amendments | 6/23, item 233; 9/24, item 467 | `/slike/objave/2023/07/narodne-novine-6.pdf`, `/slike/objave/2024/10/narodne-novine-9_compressed.pdf` |
| Pravilnik o stambenom zbrinjavanju branitelja … | 10-01-37-100.6/24 of 18. 11. 2024; consent in 10/24, item 569 | `/slike/objave/2025/07/Pravilnik-o-stambenom-zbrinjavanju.pdf` (scan) |
| its amendments | 10-01-02-7.6/26 of 2. 4. 2026 | `/slike/objave/2026/04/Pravilnik-stambeno.pdf` (scan) |
| Pravilnik … za pomoć u slučaju smrti … | 10-01-02-6.6/26 of 2. 4. 2026 | `/slike/objave/2026/04/Pravilnik-sahrane-sa-obrascem.pdf` (scan) |
| Pravilnik … na jednokratnu novčanu pomoć … | 10-01-02-3.5/26 of 3. 2. 2026 | `/slike/objave/2026/02/Pravilnik-jednokratne.pdf` (scan) |

**Not in force, not ingested.** The two rulebooks of 5/07 (one-off aid, item 99; aid in case of death, item 100), repealed by those of
2026; the housing rulebook 7/18 (item 277), repealed by that of 2024; the decree on housing criteria before it (amended in 1/06).

**Not ingested, individual or yearly.** The public call in 1/22 (pp. 190–195) and its annulment in 7/24 (p. 763); the decisions consenting to
yearly spending programmes (5/15, 4/18, 4/24, 7/24, 10/24, 2/25, 4/25, 10/25); the conclusion in 3/23 asking for the change of the decree;
the programmes, three-year plans and calls on the Uprava's page.

**Not found.** The gazette issues of 2026 that printed the three rulebooks of that year (subscription); the text of the housing rulebook in
10/24, whose contents list only the consent; the bylaws čl. 14, 17, 22, 30 and 31 of the law announce (orthopaedic aids, spa treatment, rehabilitation,
enrolment fees, scholarships), neither in the issues searched nor on the Uprava's page; the forms of the housing rulebook.

**Amendment check.** The text layers of the issues of 2002 to 10/25 were searched for the law's title, '11/06' and the bylaws' titles: nothing amends the
law, only 6/23 and 9/24 amend the decree. Without a text layer: 7/2002, 15/2003, 5/2005, 2/2006, 3 and 8/2010; 10/24, 1/25 and 2/25 have scanned
pages inside.

## Kanton 10: bylaws under the social protection law (MH-3304)

Recipe: `scripts/corpus/hbz_social_protection.py` (files, hashes, acts and notes: `hbz_social_protection_bylaws_acts.py`); edit lists
`scripts/corpus/amendments/canton-10-<slug>.json`; tables and a form printed as images transcribed by eye in `scripts/corpus/transcribed/canton-10-*`.
Searched and read on 2027-01-02.

Two kinds of file, both with the gazette's text layer: extracts on the ministry's page (address above) and, for 5/24 and 8/25, whole issues from
the Government's archive, https://www.vladahbz.com/narodne-novine/.

| Gazette | File | SHA-256 |
|---|---|---|
| 2/12 | `…/sadrzaj/dokumenti/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/2018/Pravilnik%20o%20uvjetima%20i%20na%C4%8Dinu%20ostvarivanja%20prava%20na%20osposobljavnje...%20.pdf` | 17e0c6dd2dec… |
| 8/18 | `…/sadrzaj/slike/objave/2024/10/Izmjena-Pravilnika-osposobljavanje_NN-broj-8-18.pdf` | 1e11080d91c6… |
| 2/13 | `…/sadrzaj/slike/objave/2024/10/Pravilnik-uvjeti-u-CZSS-NN_2_13.pdf` | 82a39dfcdd25… |
| 4/24 centri | `…/sadrzaj/slike/objave/2024/10/Izmjena-Pravilnika-o-uvjetima-CZSS_NN-4_24.pdf` | c4f2e6dc1f99… |
| 5/24 | `…/sadrzaj/slike/objave/2024/07/narodne-novine-5-1_pdftodo_f4zq0iw33q4jlzjwgp4hr2ve_compressed-1.pdf` (whole issue, file pages 159–160) | 116ab2a178e7… |
| 8/25 | `…/sadrzaj/slike/objave/2025/10/narodne-novine-8-compressed.pdf` (whole issue, file pages 192–193) | 51fd5b87e4a1… |
| 2/19 domovi | `…/sadrzaj/slike/objave/2024/10/Pravilnik-Domovi-za-starije_NN_2-19.pdf` | be16910343e1… |
| 2/19 naknade | `…/sadrzaj/slike/objave/2024/10/Odluka-o-visini-naknade-za-otvaranje-ustanova-socijalne-skrbi_NN_-2-19.pdf` | a6ff75cc4f44… |
| 5/15 | `…/sadrzaj/slike/objave/2024/10/Pravilnik-o-Javnom-pozivu-udruge_NN-broj_5_15.pdf` | e3d5a89164f3… |

**What the issue list missed.** The rulebook on the centres has a second amendment, 8/25 (item 460, pp. 1132–1133: čl. 28a–28e, the procedure
for establishing that the conditions are met), which the ministry's page does not list. 5/24 (item 296, p. 503) only prints 4/24 again.

**The rulebook on the public call (5/15) was ingested**: it states general rules (who may apply, limits on costs, points) and no single call; decisions
of 2017 to 2019 apply it (8/17, 5/18, 8/18, 6/19, 8/19), and no act ending it was found. A rulebook of the same title was printed in 12/14
(item 304, p. 890); it was not ingested.

**Left out.** The forms (obrasci 1 to 12) of the training rulebook: scanned pages after p. 56 of 2/12, to p. 113, and a RAR file on the
ministry's page. Three pages were looked at (forms 1, 8 and 12: blanks without rules), the others were not read. The single decisions
that found commissions or apply these acts (5/20, 10/23 and those above) are not general acts.

**Not found.** The ministry's decision 09-01-35-52/09 of 9. 1. 2009, which the fee decision ends; it was not in the searched issues.

**Amendment check.** The text layers of 302 files of the archive (issues and announcement supplements, 1996 to 10/25) were searched for each
act's title: 8/18 amends the training rulebook; 4/24, 5/24 and 8/25 the one on centres; nothing amends the other three. Not searched: the issues
without a text layer named above, all older than these acts, and the issues of 2026 (for subscribers).
