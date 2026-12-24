import BihLaw.Findings.Bih1720

/-!
# BIH-1721 (rejected): the Kanton 10 research law (čl. 24) names no earlier title for election to a higher one, and the state instruction (čl. 6 tač. b, c) asks for a period in the title below; the conditions are cumulative

Formalized in MH-1267. The candidate, the titles and čl. 24 with čl. 29 are those of `BihLaw.Findings.Bih1720`, which quotes them.

* Zakon o znanstvenoistraživačkoj djelatnosti (Narodne novine Hercegbosanske županije 5/99) čl. 24 st. 2 lists for viši znanstveni
  suradnik and znanstveni savjetnik a doctorate, works and training of researchers, and no earlier title. St. 4 counts 'pri izboru u
  isto ili više znanstveno zvanje' only works since the last election; it presupposes an earlier election where there was one and
  requires none. St. 5 leaves 'bliži uvjeti' to the statute. The law nowhere says that an earlier title may not be asked for.
* Uputstvo … za izbor u naučna zvanja (Službeni glasnik BiH 47/12) čl. 6: 'b) Za višeg naučnog saradnika može biti biran kandidat
  koji: 1) ima proveden najmanje jedan izborni period u zvanju naučnog saradnika u odgovarajućoj naučnoj oblasti'; 'c) Za naučnog
  savjetnika … 1) … u zvanju višeg naučnog saradnika'.

Modelling choices. The law's silence on an earlier title is not a permission to elect without one. Both articles limit whom a
council may elect and neither obliges it to elect. The points of the instruction are left to BIH-1720, so that only the
period is compared here. The instruction is read at its widest, as if it bound the council directly.
-/

namespace BihLaw.Findings.Bih1721

open BihLaw.Findings.Bih1720 (Candidate Decision LawConditions cantonElection cantonAlone)

def stateSource : Source :=
  { Bih1720.stateSource with article := "čl. 6 tač. b podtač. 1, tač. c podtač. 1" }

/-- Instruction čl. 6 tač. b no. 1 and tač. c no. 1. Condition: a candidate for one of the two higher titles. Only a candidate who
has spent at least one election period in the title below may be elected. -/
def statePeriod : Norm Candidate Decision :=
  { source := stateSource
    enacted := 20120619
    scope := fun k => k.title ≠ .suradnik
    deontic := .duty fun k d => d = .elect → k.periodBelow = true }

/-- Not electing a candidate without the earlier title honours both norms. -/
theorem no_collision (k : Candidate) : ¬ Collide cantonElection statePeriod k := by
  rintro ⟨_, _, h⟩
  exact h .notElect ⟨(nomatch ·), (nomatch ·)⟩

/-- No genuine conflict in any situation: the rejection of BIH-1721. -/
theorem not_genuine : ¬ GenuineConflict cantonElection statePeriod := by
  rintro ⟨k, hk, _⟩
  exact no_collision k hk

/-- A doctor of science who worked in industry and never held a title: results of own research in application and membership in a
committee for a master's thesis (čl. 24 st. 3), a candidate for viši znanstveni suradnik. -/
def witness : Candidate :=
  { title := .visiSuradnik, group := .one, doctorate := true, papers := 0, monograph := false, appliedResults := true,
    training := true, periodBelow := false, statuteMet := true, consent := true, points := 0, row1 := 0, row2 := 0,
    nationalPaper := false }

/-- What the rejection rests on: only if čl. 24 st. 2 is read as a permission to elect whoever meets it do the norms collide. -/
theorem collide_if_enough_alone : Collide cantonAlone statePeriod witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (fun h => nomatch h), .elect, trivial, ?_⟩
  intro h
  exact nomatch h rfl

end BihLaw.Findings.Bih1721
