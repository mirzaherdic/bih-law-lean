# Sources: Republika Srpska: constitution and elections

Part of `corpus/sources/rs.md`, which names the other parts.

## RS election law, referendum, immunity and party financing (MH-2870)

Built by `scripts/corpus/rs_elections.py` (its notes: `rs_elections_notes.py`; edits: `scripts/corpus/amendments/rs-*.json`). Read on 2026-12-29. The URLs are in the script.

| Act | Gazette | Text used |
|---|---|---|
| Izborni zakon Republike Srpske | 34/02, 35/03, 24/04, 19/05, 24/12, 109/12 | gazette pages, a scan without a text layer: `izbori.ba/Documents/documents/ZAKONI/IzborniZakonRS-18032013-1-A.pdf` (18 pages, newest first), transcribed. Wikisource's copy of 34/02 and the Assembly's adopted text of 24/12 served as drafts and were corrected to the pages |
| the same | 45/18, 18/20 | National Assembly, adopted texts (.docx in a ZIP), Internet Archive copies; **gazette pages not found** |
| Zakon o lokalnoj samoupravi, čl. 168 and 171 (repeals čl. 54–62 of the election law) | 101/04 | National Assembly, adopted text (RTF in a ZIP), Internet Archive copy; not ingested |
| Zakon o referendumu i građanskoj inicijativi | 61/24 | adopted text (.docx), Internet Archive copy; gazette page not found |
| Zakon o imunitetu Republike Srpske | 39/24 | the same; čl. 3 to 7 compared with the quotation in U-14/24 |
| Zakon o finansiranju političkih stranaka iz budžeta Republike, grada i opštine | 65/08 | the same (.doc) |

- **Judgments of the Constitutional Court of BiH** (`ustavnisud.ba/uploads/odluke/_bs/…`): U-12/24 (`U-12-24-1442809.pdf`) and U-14/24 (`U-14-24-1447449.pdf`) were read for their operative parts, effects and quotations;
  of U-35/25 only the interim measure of 9. 12. 2025 (`U-35-25-1507512.pdf`). The final decisions U-13/24 and U-35/25 were not found on the Court's site or by search; their
  operative parts are in its register of RS general acts, `ustavnisud.ba/uploads/documents/opci-akti-institucija-rs-bs_1793622859.pdf`.
- **What the judgments mean for the older laws.** U-12/24 and U-35/25 end 61/24 (election law) and 45/25 from the day of their publication, so before the eighth day on which they, and their clauses
  repealing the older laws, would have entered into force. No judgment says that the older laws stand. That they do is a reading, recorded as such in each `meta.json`.
- **Not ingested**: the election law 61/24 and the law on political organisations 45/25 (out of force as a whole); the earlier referendum law 42/10 with its correction 46/10 (the adopted text of 42/10 is in the
  Internet Archive in Latin script; 46/10 was not found); the earlier immunity law 69/02 and the party financing law 17/00, 62/04.
- **Amendment check**: act lists of Službeni glasnik Republike Srpske 2000 to 124/26 (`gazette_toc.py --gazette rs`, patterns IZBORN, REFERENDUM, IMUNITET, POLITIČKIH, USTAV REPUBLIKE, AMANDMAN):
  no other amending act. A repeal by a law with another title (as 101/04) does not show in such a search. Issues not conclusive: the list in `documentation/tier2/mh-2786.md`, "Sources checked".
- **Constitution of RS**: 48/11 proclaims Amendment CXXII; 27/08 has only a decision fixing a draft (01-469/08). `meta.json` and `scripts/corpus/constitutions.py` corrected.
- **Access**: `narodnaskupstinars.net` and `vladars.net` refused or did not answer; the Internet Archive was at times offline and answered on a second try. Compared for control: the consolidation the
  municipality of Vlasenica posts, which differs from ours only in typing errors, notes and titles.
