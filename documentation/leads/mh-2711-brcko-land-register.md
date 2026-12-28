# MH-2711: Brčko Zakon o registru zemljišta i prava na zemljištu: semantic reading

Record: `documentation/screening/mh-2711.json`. Z = the act (11/01, 1/03, 14/03, 19/07, 2/08; čl. 161–224 repealed by 2/12).

## Earlier work

- **MH-139 had read this act**: `documentation/leads/mh-139-property-candidates.md`, "Cluster H notes", says that every article in force was read, together with the Zakon o vlasništvu and 26/04. It
  found BIH-0253 and BIH-0254 (both rejected) and gives the other pairs it dropped. It is older than the screening records, so the ledger kept `semantic` pending and `docs/releases/v1.0-readiness.md` counts the act as
  having no recorded reading.
- MH-533 read leads for four other techniques (`documentation/bulk/mh-509/steps/reading-mh533.jsonl`).
- **This session found the MH-139 notes only after its own reading**, so this is a second reading, made without them. Compared afterwards: every pair both weighed has the same result, and none of the four candidates below is
  weighed there. MH-139 did not compare the act with the bankruptcy, enforcement or procedure laws.

## Read

- **Z**: čl. 1–160 and 225–274, every paragraph. Čl. 161–224 have no text. Each rule was compared with the others of Z on the same step (deed, application, decision, delivery,
  appeal, note, deletion, joint mortgage, separation, founding of the Register).
- **Compared with it**, at the articles named:

| Brčko act | Articles |
|---|---|
| Zakon o vlasništvu i drugim stvarnim pravima (8/24) | 1–5, 13–15, 29–47, 52–70, 78–88, 90–97, 106, 108–112, 126–160, 170–172, 178–181, 184, 189, 201–211 |
| Zakon o upisu stvarnih prava … (26/04) | whole |
| Zakon o izvršnom postupku (29/26) | 1, 12, 21, 85, 90, 91, 95, 114–128, 131, 179, 247, 252, 253, 256, 275; the other paragraphs that name the land register, by search |
| Zakon o stečaju (18/25) | 1, 3, 22, 66, 98, 108–125, 127 st. 1 and 3, 297–299; the paragraphs that name public records, by search |
| Zakon o vanparničnom postupku (5/01, 36/17) | 1–28; the paragraphs that name the land register, by search |
| Zakon o parničnom postupku | 1; the paragraphs on revision and reopening, by search |
| Zakon o nasljeđivanju, Porodični zakon, Zakon o Poreznoj upravi | 131, 152, 249; 229; 61; the other paragraphs that name the land register, by search |
| Zakon o obligacionim odnosima, Zakon o sudovima, Zakon o krivičnom postupku | the paragraphs that name a mortgage or public books, by search |

## Candidates

| Finding | Provisions | In short |
|---|---|---|
| BIH-3959 | Z čl. 73 st. 3 vs Zakon o stečaju čl. 119 st. 1 | Entry with a reserved priority after the owner's bankruptcy opened |
| BIH-3960 | Z čl. 266 st. 2, 3 vs 26/04 čl. 3 | Right of use of urban building land: carried over as a right to build, or deleted |
| BIH-3961 | Z čl. 237 st. 2 vs čl. 266 st. 4, 267 st. 3 | Mortgage over 30 years old when the Register is founded |
| BIH-3962 | Z čl. 72, 119 st. 2, 3 | The ruling must name a last day that depends on its later delivery (`impossible_duty`) |

The doubts are in each `explanation`.

## Looked at and dropped

| Pair | Why nothing is recorded |
|---|---|
| Z čl. 124, 132 st. 2 (appeal in 15 days) and čl. 256, 257 (8 days) | The land book and the Register: čl. 265 closes one when the other opens |
| Z čl. 123 st. 1, 124 vs Zakon o vanparničnom postupku čl. 16, 18 (8 days, suspensive appeal, late appeal) | Z čl. 90 st. 1 applies that law only 'ako ovim zakonom nije drugačije određeno' |
| Z čl. 258 st. 2 (no extraordinary remedies) vs Zakon o vanparničnom postupku čl. 25 | Z is the later and the narrower rule |
| Z čl. 40 (entry only with the consent of the person entered) vs čl. 54 st. 1 b, 105 st. 2 | Court and agency decisions are the special case |
| Z čl. 145 st. 1 vs st. 2; 146 vs 147, 153, 156; 8 st. 5 vs 128 st. 2; 151 vs 152 | Exceptions in words or narrower rules of the same act |
| Z čl. 128 vs Zakon o vlasništvu čl. 36 st. 3 (three years, from different days) | Different defendants (a third person in good faith; the one who obtained the entry against the rules), and Z čl. 128 st. 1 yields to other laws |
| Z čl. 72 (one year, 60 days) vs Zakon o vlasništvu čl. 137 st. 1 (three years) | Two notes: Z čl. 39 lists reserved priority and the priority kept after a deleted mortgage separately |
| Z čl. 37 st. 4 (joint mortgage paid in proportion) vs Zakon o izvršnom postupku čl. 119, 122 | That law fixes the order on one property's price, not how a joint creditor's claim is spread over several; čl. 37 st. 5 covers the sale of only some |
| Z čl. 87 (rank from the note of a refused enforcement application) vs Zakon o izvršnom postupku čl. 91 st. 2 | Only a limit read a contrario would collide |
| Z čl. 88 st. 3 (deletion on the buyer's application) vs Zakon o izvršnom postupku čl. 131 (by the court) | Both lead to the same deletion |
| Z čl. 45 st. 1 vs Zakon o izvršnom postupku čl. 91 st. 6 (effect from the newspaper notice) | The second is later and narrower |
| Z čl. 86 st. 1 (all co-owners) vs Zakon o vlasništvu čl. 106 (a majority appoints the manager) | That law gives no right to the note |
| Z čl. 267 st. 1, 268 st. 1 (equal shares) | A court decision (čl. 267) or a law (čl. 268) may fix others |
| Z čl. 227 st. 1 items 1, 2 | They send to repealed articles: a stale reference, already noted by MH-533 |

## Limits

- **Not in `corpus/`, so not compared:** the Brčko law on the survey and cadastre (2/12, with its amendments), the laws on notaries, expropriation and land consolidation, the bylaws and decisions of the Judicial Commission under Z
  čl. 250, 252, 260, 262 and 271, and the decision that puts the Register into force, if there is one. Z sends the cadastral data, certified deeds and compensation to them.
- 40/04 and the other acts amending the Zakon o vlasništvu are included in 8/24 but were not read separately (BIH-3960).
- The text of Z is the project's own consolidation. The District's Statut, the Constitution of BiH and the treaties were not compared in this reading.
