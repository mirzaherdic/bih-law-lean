# Sources: Unsko-sanski kanton: health insurance and health care bylaws

Part of `corpus/sources/canton-unsko-sanski.md`, which names the other parts.

## Unsko-sanski kanton: health insurance bylaws not yet in the corpus (MH-3105)

Searched on 2026-12-30. A survey: titles and numbers come from the gazettes' contents, registers and enacting clauses and from the institute's site; an act below is in the corpus only where the section on MH-3402 says so, and may not be cited before. MH-3402 read the acts and corrected the survey where that section differs. 'Site only' means that no gazette number was found: the ingest looks for one first.

**Basis.** The canton has no health insurance law of its own; the federal one applies. The institute's site is `https://www.zzousk.ba`; the gazette's issues download without login from `https://www.sluzbeniglasnikusk.com/do.php?form=download&id=N` (the id is given in brackets). Ingest: MH-3402.

| Subject | Act | Gazette (Službeni glasnik USK) | State |
|---|---|---|---|
| Co-payment | Decision on the insured persons' share, consolidated text | 17/22 (581, item 760); changes 2/24 (640), 26/24 (664, decision of 9. 9. 2024), 2/25 (681). Earlier: 17/05 (257), 1/09 (160), 4/09, 18/10 (156), 4/12 (86), 9/14 (44), 20/14, 25/19 (485), 7/20 (501), 25/20 (520), 4/22 (566) | Readable |
| Medical devices, scope | Decision on the scope of the right to devices | 8/10, 19/11, change 11/21 (538, item 329), 17/22 (581) | Readable; 8/10 answers 404 in the archive |
| Medical devices, list | Unified list of devices | 22/21 (549), changes 31/21 (558), 22/24 (660, item 983), 1/26, 5/26, 16/26 (726) | Readable |
| Medical devices, procedure | Instruction | 29/18 (452); earlier 2/10, 5/17 | Readable |
| Treatment outside the canton and abroad | Decision on the conditions | 27/19 (487, about item 949) | Readable |
| Travel and ambulance costs | Decision | 27/19 (487, item 950); travel costs 15/13 (71, item 709), 19/13 (75), 4/14 (39) | Readable; which of them applies is to be settled |
| Refund of treatment abroad | Rulebook | 4/15 (24) | Readable by OCR; the reading also shows the year 2007, so check the number |
| Sick leave, procedure | Decision or rulebook on temporary incapacity | 12/07 (210, item 208), change 16/07 (214) | Readable |
| Sick pay | Decision 15/06, change 15/07 (213); highest amount 29/12 (111, item 970) | as named | Readable |
| Rehabilitation in spas | Criteria | 3/20 (496) | Readable |
| Free choice of doctor | Rulebook | 17/16 (375, item 907), 34/18 (457) | Readable |
| Pharmacies | Register 6/12 (88), 31/24 (673); contracts 16/08 (197); locations each year, last 4/26 (714) | as named | Readable |
| Examination of the dead | Decision 25/26 (735); before it 10/23 (618) with 29/23, 2/24, 22/24, 29/24, 32/24, 6/25, 18/25, 4/26, 23/26 | as named | Readable |
| Medicines | Lists | 21/19, 8/22, 18/22, 22/23 | Readable; lists, low priority |
| Other | Insurance premium 1/19 (460), 4/22 (566); recovery claims 19/10 (157); contributions 20/04; health council 4/13, 24/18 | as named | Readable |

- **Text not found**: the institute's statute 12/15, 9/19 (cited only).
- **Site only**: MammaPrint and prenatal tests (17. 4. 2026), glucagon (27. 6. 2024).
- **Waiting lists**: no act of the canton found. The federal rules apply where they exist; nothing further to search.

## Unsko-sanski kanton: health insurance and health care bylaws, ingested (MH-3402)

Read on 2027-01-02 from the whole issues of Službeni glasnik USK (`https://www.sluzbeniglasnikusk.com/do.php?form=download&id=N`, no login; the id in brackets). Script: `scripts/corpus/usk_health_insurance.py`, notes in `usk_health_insurance_notes.py`; the edit lists are in `scripts/corpus/amendments/`. Every act has a gazette number, so none is taken from the institute's site. For later changes the contents pages up to 28/26 (738) and the text of 29/26 (739, 23 December 2026) were searched.

| Subject | Act | Gazette | State |
|---|---|---|---|
| Co-payment | Odluka o neposrednom učešću osiguranih lica | 17/22 (581, item 760, official consolidated text), 2/24 (640, item 10), 26/24 (664, item 1247) | **Ingested**, the two changes applied. 2/25 (681, item 7) is not a change: it sets the premium for 2025 at 5,00 KM |
| Medical devices, scope | Odluka o obimu prava na ortopedska i druga pomagala | 17/22 (581, item 761, official consolidated text of 8/10, 19/11, 11/21) | **Ingested**. 8/10 itself answers 404 and is not needed |
| Medical devices, list | Odluka o jedinstvenoj listi | 22/21 (549, item 752), 16/26 (726, item 737) | **Ingested**. 16/26 replaces the whole list, so 31/21 (558) and 22/24 (660, correction item 1002) are superseded; 1/26 and 5/26 hold no change of it |
| Medical devices, procedure | Uputstvo, 76 articles with forms | 29/18 (452, item 822); earlier 2/10, 5/17 | **Not ingested**: readable, filed as MH-3639. 16/26 čl. 3 orders a new instruction within 15 days; none was found to 29/26 |
| Treatment outside the canton and abroad | Odluka o uvjetima i načinu korištenja | 27/19 (487, item 949) | **Ingested** |
| Travel costs | Odluka o naknadi troškova prijevoza | 27/19 (487, item 950) | **Ingested**. It alone applies: its čl. 12 ended the decisions of 2013 and 2014 (15/13, 19/13, 4/14). Its forms are not printed |
| Refund | Pravilnik o načinu i postupku povrata sredstava | 4/15 (24), 27/19 (487, item 951) | **Ingested**, the change applied. The survey's doubt is settled: 4/15 of 20 May 2015; it covers care in the canton, not abroad |
| Sick leave, procedure | Odluka o postupku i rokovima, with the table of time limits | 12/07 (210, items 208 and 209), 16/07 (214, item 346) | **Ingested**, the change applied. The instruction on the forms (12/07 item 210, 16/07 item 347) holds only forms: not ingested |
| Sick pay | Pravilnik o naknadi plaće | 2/10 (139, item 13) | **Ingested**. It ended 6/09, which had ended 15/06 and 15/07, the acts the survey names |
| Sick pay, highest amount | Odluka o najvišem iznosu | 29/12 (111, item 969, not 970) | **Ingested** |
| Rehabilitation in spas | Pravilnik o kriterijima | 3/20 (496, item 96) | **Ingested** |
| Free choice of doctor | Pravilnik | 17/16 (375, item 907), 34/18 (457, item 980) | **Ingested**, the change applied. The form is not printed |
| Pharmacies | Pravilnik o Registru verificiranih apoteka | 31/24 (673, item 1529) | **Ingested**. Contracts 16/08 and the yearly lists of locations: not ingested |
| Examination of the dead | Odluka o mrtvozorničkoj službi | 25/26 (735, item 1319) | **Ingested**. It ended 10/23 with its changes |
