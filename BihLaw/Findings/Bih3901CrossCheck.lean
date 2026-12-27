import BihLaw.Defects

/-!
# BIH-3901, cross-check (MH-2606): fine for a director who does not act 'u roku' under čl. 372, which sets no time

Written from the articles, before the first module was opened. Zakon o privrednim društvima, Službene novine Federacije BiH 81/15
(published 21. 10. 2015, in force the next day, applied after 60 days, čl. 374), 75/21.

* Čl. 370: 'Za prekršaj bit će kažnjen novčanom kaznom u iznosu od 50,00 KM do 20.000,00 KM direktor i član uprave društva koji: … c) u roku ne
  postupi po odredbama člana 372. ovog zakona.'
* Čl. 372: 'Sva privredna društva, uključujući i ona sa učešćem državnog kapitala u vlasničkoj strukturi, dužna su oblik, firmu, osnovni kapital
  i statut društva uskladiti sa ovim zakonom.'

**No time limit.** Čl. 372 names none. The only other rules on time in the final part are čl. 372a (filings made before the law), 373 (end of the
old law) and 374 (entry into force and application of the law): none speaks of the alignment. The law on registration of business entities
(čl. 69 st. 1 tač. 2) speaks of conditions not aligned 'u propisanom roku' and sets no such time itself. The rulebook on identification numbers
(čl. 44 st. 2) cites čl. 372 and names no time either.

**'U roku' is a condition of its own.** Points a) and b) of čl. 370 have no such words; point c) punishes only who misses a time limit. A
misdemeanour must be laid down before the act (Zakon o prekršajima čl. 4), which speaks against supplying a limit. The readings that supply one, or drop
the words, are the controls below: on them the rule lives.
-/

namespace BihLaw.Findings.Bih3901CrossCheck

/-- A person and a company on a day (`YYYYMMDD`). -/
structure Case where
  /-- 'direktor i član uprave društva' (each of them). -/
  directorOrBoardMember : Bool
  /-- 'oblik, firmu, osnovni kapital i statut' are all aligned with the law. -/
  aligned : Bool
  day : Nat

def source : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima",
    gazette := "Službene novine Federacije BiH 81/15, 75/21", article := "čl. 370 tač. c" }

/-- The last day for the alignment that the law sets: none (čl. 372, 372a, 373, 374, read above). -/
def limitInLaw : Option Nat := none

/-- Čl. 370 tač. c, given the last day some provision sets for the alignment. Conditions: a director or member of the management; the company is not
aligned; a time limit is set ('u roku') and has passed. Content: a fine of 50 to 20.000 KM. -/
def fine (limit : Option Nat) : Norm Case Nat :=
  { source := source
    enacted := 20151022
    scope := fun s => s.directorOrBoardMember = true ∧ s.aligned = false ∧ ∃ last, limit = some last ∧ last < s.day
    deontic := .duty fun _ km => 50 ≤ km ∧ km ≤ 20000 }

/-- Whoever the director is, however long the company stays unaligned, no time limit was missed, because none is set. -/
theorem defect : DeadRule (fine limitInLaw) := by
  intro s ⟨_, _, _, h, _⟩
  cases h

/-- Control: with any time limit the rule lives. So the missing limit alone is what kills it. -/
theorem live_with_limit (last : Nat) : ¬ DeadRule (fine (some last)) :=
  not_deadRule_of_scope (s := ⟨true, false, last + 1⟩) ⟨rfl, rfl, last, rfl, Nat.lt_succ_self _⟩

/-- Control, reading not taken: the start of application (čl. 374, about 21. 12. 2015) is the time limit. Čl. 374 speaks of the law's application only. -/
theorem live_if_application_is_limit : ¬ DeadRule (fine (some 20151221)) := live_with_limit _

/-- Reading not taken: 'u roku' says nothing. -/
def fineWithoutTime : Norm Case Nat :=
  { fine limitInLaw with scope := fun s => s.directorOrBoardMember = true ∧ s.aligned = false }

/-- Control: without the words the rule lives. -/
theorem live_without_words : ¬ DeadRule fineWithoutTime :=
  not_deadRule_of_scope (s := ⟨true, false, 20261227⟩) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3901CrossCheck
