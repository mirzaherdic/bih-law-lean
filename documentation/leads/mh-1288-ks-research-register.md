# MH-1288: the Kanton Sarajevo rulebook on the Register of research institutes against the research law and the state instruction 17/15

## 1. Read

- **Whole, within itself and against the law:** the rulebook on the entry of a research institute as an institution in the Register and its deletion
  (Službene novine KS 22/22, "REG", čl. 1–6 and the form).
- **In the articles that meet it:** Zakon o naučnoistraživačkoj djelatnosti (26/16, "RES": čl. 1, 5, 15–19, 34–37); the state instruction 17/15 on the
  minimum conditions for research activity ("ACT", čl. 1–7); by search for registers, the canton's higher education law (36/22, 28/25, "HE").

## 2. The question of BIH-1337: which proof of the number of researchers

| Point | ACT (state, 17/15) | RES (law, 26/16) | REG (22/22) |
|---|---|---|---|
| Proof of staff | čl. 5 st. 1 a: employment contracts **or** statements of intent | čl. 19 st. 1 d: proof of ten employees; f: contracts, pension insurance entries | **nothing**: no list of documents, no word on proofs |
| Founding act | čl. 2 st. 2 a | čl. 19 st. 1 b | – |
| Study | čl. 2 st. 2 b, čl. 3 | čl. 16 st. 4, 5; čl. 19 st. 1 a (the consent to it) | the consent is a column (čl. 4 st. 2 e) |
| Premises, equipment | čl. 4 | čl. 19 st. 1 h | – |
| Decision | not said | on the conditions (čl. 19 st. 6, 7) | on the conditions, then a separate one on the entry (čl. 2, 3 st. 2, 3) |

REG refers to the law for the conditions and the procedure (čl. 2, 3 st. 1). So the pair rests on RES čl. 19 st. 1 d and f alone, where in Tuzlanski kanton
the rulebook too leaves out the statement of intent (`mh-1265-tk-research-bylaws.md`, section 2). BIH-1337 stays a candidate on the open question it shares
with BIH-1265: does ACT bind the Ministry when it decides on the entry?

## 3. Proposed

| Finding | Provisions | Main doubt |
|---|---|---|
| BIH-1785 | RES čl. 19 st. 6 (the decision allows the start of work) vs REG čl. 3 st. 3, 4 (after a further decision and the entry) | 'registrovani' in RES čl. 15 c may mean this Register |
| BIH-1786 (gap) | RES čl. 15 d (staff in the Register), 35 st. 4 (units deleted from it) with čl. 19 st. 7, 8 and REG (only institutes as institutions are entered) | čl. 15 is a list, not a prohibition |

## 4. Compared and dropped

| Pair | Why dropped |
|---|---|
| REG čl. 4 st. 2, 6 (columns a–h; the act on the end of work in g, the reason in h) vs the form (rows a–i; g is the decision on the entry, h the end of work, i the note) | The letters differ by one row the form adds, but st. 6 refers to the columns of st. 2 by letter **and** by content: the act on the end of work goes in the row for it. A slip; an official who follows the letter alone writes in the wrong row |
| REG čl. 4 st. 6 (cross out a to f) vs the form's g | The row of the entry decision stays uncrossed; no harm to the deletion |
| REG čl. 4 st. 4 (correct text above) vs st. 5 (new text below, though it too says 'pogrešno upisani tekst') | Correction of an error and change of data: two cases |
| REG čl. 4 st. 7 (400 pages with the columns) vs st. 10, 11 (title on page one, columns from page two) | A description of the book; both can be met by numbering |
| REG čl. 5 vs RES čl. 35 st. 2–4 | The same: ban and deletion after the inspection's time limit has passed ('u postupku i na način propisan') |
| REG čl. 5 (deletion after a ban) and čl. 4 st. 2 g, 6 (also the end of work) | No article orders the deletion of an institute that stops working by itself; the entry's upkeep by the Ministry covers it, RES does not regulate the end of work |
| REG čl. 3 st. 1 vs RES čl. 19 st. 6 | A copy of the law |
| REG vs RES čl. 19 st. 1 i (check every five years) | REG is silent; the law applies directly |
| REG (13. 5. 2022) vs RES čl. 37 st. 10 (30 days from the law's entry into force in 2016) | Late adoption, no conflict of rules |
| REG vs ACT čl. 2 st. 2, 3, 4 (documents of the application) | REG names no documents; RES čl. 16 and 19 ask for the like (section 2), except data on literature and safety at work (ACT čl. 4 b, c), which RES leaves to the study |

## 5. Tools

- `scripts/bulk/triage.py`: no group. `scripts/corpus/definitions.py`: no definition in REG; the circle in RES čl. 7 st. 1 (the term 'obuhvata' its own parts) is
  a mention, not a definition by itself.
- `scripts/lint/run.py`: 11 chains, no error.

## 6. Certification (MH-1290)

| Finding | Result | Ground |
|---|---|---|
| BIH-1785 | proved once | 'Registrovani' in RES čl. 15 c is the court register: tač. b uses the word for higher education institutions, tač. d names the Register of čl. 19 st. 7 where it means it, and the decree on institutions (RBiH 6/92, 8/93) tells the court register (čl. 46) from special ones (čl. 51). REG čl. 3 st. 4 is read as 'not before', as HE čl. 47 st. 4 and 53. Controls: `no_collision_if_ministry_register`, `no_collision_if_only_permission` |
| BIH-1337 | proved once | Two rules on one file, as BIH-1265 and BIH-1717. REG čl. 2 supports reading (2) of BIH-1717: the entry is made in the procedure of the law, without an application of its own |

The question left open in section 2 (does ACT bind the Ministry when it decides on the entry) is not answered: the proof of BIH-1337 does not need it.
