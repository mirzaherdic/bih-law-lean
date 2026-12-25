import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1873, cross-check (MH-1710)

Second formalization, written without reading `BihLaw.Findings.Bih1873` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1710 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-predskolskom-odgoju-i-naobrazbi/` and
`corpus/canton-zapadnohercegovacki/zakon-o-ustanovama/`.

**The texts.**

* Preschool law, čl. 34 st. 5: "Ako se na raspisani natječaj nitko ne prijavi ili nitko od prijavljenih ne bude izabran, natječaj će se
  ponoviti. Do imenovanja ravnatelja na temelju ponovljenog natječaja imenovat će se vršitelj dužnosti ravnatelja, ali najdulje na
  vrijeme do godinu dana."
* Preschool law, čl. 1 st. 3: "Dječji vrtići su javne ustanove koje djelatnost predškolskog odgoja obavljaju kao javnu službu."
* Preschool law, čl. 35: the provisions "koje se odnose na način izbora i trajanje mandata upravnog vijeća i ravnatelja ne primjenjuju
  se na dječji vrtić koji je osnivala domaća pravna ili fizička osoba iz članka 6. stavka 1. točke 2."
* Institutions law, čl. 41: "Ako na temelju natječaja ravnatelj ustanove ne bude izabran, upravno vijeće će imenovati vršitelja
  dužnosti ravnatelja, ali najduže do šest mjeseci." Until 2/21 (its čl. 5) it said 'godinu dana', as the preschool law still does.

**Readings.**

* Each article sets the longest term of the acting director after a competition that chose nobody. The preschool law's is read as
  what may be done (a term up to a year), the institutions law's as a limit on it.
* A kindergarten is an 'ustanova' by čl. 1 st. 3, and the preschool law sends to the institutions law throughout (čl. 7, 8, 32, 33,
  42). Čl. 41 names every 'ustanova'; unlike its neighbours čl. 37, 39 and 40 it has no 'ako zakonom nije drugačije određeno', so
  nothing is given for `yields`. Who appoints (the board in čl. 41, not said in čl. 34 st. 5) does not change the length of the term.
* Čl. 74 of the institutions law told the laws on single activities to be aligned with it within six months of 1998. That is an order
  to the legislator, not a clause that says which law prevails.

**Priority.** One canton, one rank. The preschool rule is the narrower; the six months of čl. 41 are the later (2/21, in force
20. 2. 2021, against 24. 6. 1998). The two rules point in opposite ways. If čl. 41 were dated by its act of 1998 instead, the two laws
would be of one day and the special one would prevail (`settled_if_dated_1998`); but the words that collide were written in 2021.
-/

namespace BihLaw.Findings.Bih1873CrossCheck

open BihLaw

/-- The founders čl. 6 of the preschool law allows; for another institution, the kind of founder likewise. -/
inductive Founder where
  /-- čl. 6 st. 1 item 1 -/
  | municipality
  /-- čl. 6 st. 1 item 2: a domestic legal or natural person alone -/
  | privatePerson
  /-- čl. 6 st. 2: a municipality and a person together -/
  | joint
  deriving DecidableEq, Repr

/-- An institution ('ustanova' of čl. 1 of the institutions law) in the canton, without a director. -/
structure Situation where
  /-- it is a 'dječji vrtić' (preschool law čl. 1 st. 3) -/
  kindergarten : Bool
  founder : Founder
  /-- a competition for the director was announced -/
  competitionHeld : Bool
  /-- nobody applied, or none of the applicants was chosen -/
  nobodyChosen : Bool
  deriving DecidableEq, Repr

/-- The term, in months, for which an acting director is appointed. -/
abbrev Term := Nat

def preschool (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o predškolskom odgoju i naobrazbi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article }

def institutions (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o ustanovama"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98, 21/12, 2/21", article }

/-- Čl. 35: not for a kindergarten founded by a domestic person alone. The article names the choice and the term of the director; that it
also covers the acting director is the reading least favourable to a conflict. -/
def privateKindergarten : Exception Situation where
  source := preschool "čl. 35"
  holds s := s.founder = .privatePerson

/-- Čl. 34 st. 5. Conditions: a kindergarten; a competition was announced; nobody applied or nobody was chosen. Allowed: an acting
director for a term up to a year. -/
def upToYear : Norm Situation Term where
  source := preschool "čl. 34 st. 5"
  enacted := 19980624
  scope s := s.kindergarten = true ∧ s.competitionHeld = true ∧ s.nobodyChosen = true
  exceptions := [privateKindergarten]
  deontic := .permission fun _ m => 0 < m ∧ m ≤ 12

/-- Čl. 41, as amended by 2/21 čl. 5. Conditions: an institution; no director was chosen on the competition. Duty: the acting
director's term is six months at most. -/
def upToSixMonths : Norm Situation Term where
  source := institutions "čl. 41"
  enacted := 20210220
  scope s := s.competitionHeld = true ∧ s.nobodyChosen = true
  deontic := .duty fun _ m => m ≤ 6

/-- A municipal kindergarten whose competition for the director chose nobody. -/
def witness : Situation :=
  { kindergarten := true, founder := .municipality, competitionHeld := true, nobodyChosen := true }

theorem permission_applies : upToYear.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [upToYear, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  cases h

theorem collide : Collide upToYear upToSixMonths witness :=
  ⟨permission_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, (9 : Nat),
    ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩

theorem more_specific : MoreSpecific upToYear upToSixMonths :=
  ⟨fun _ h => h.2,
    { kindergarten := false, founder := .municipality, competitionHeld := true, nobodyChosen := true },
    ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

theorem unsettled : ¬ Settled upToYear upToSixMonths ∧ ¬ Settled upToSixMonths upToYear :=
  unsettled_specialis_posterior ⟨rfl, rfl, more_specific⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- A municipal kindergarten announces a competition for its director and nobody is chosen; an acting director is appointed for nine
months. The kindergarten is an institution without a director after a competition, so both articles govern: čl. 34 st. 5 of the preschool law allows
the nine months, čl. 41 of the institutions law does not. The special law is the earlier one, so neither is settled over the other. -/
theorem conflict : GenuineConflict upToYear upToSixMonths := ⟨witness, collide, unsettled⟩

/-- Control: a kindergarten founded by a person alone is outside čl. 34 st. 5 (čl. 35), and nothing collides. -/
theorem private_no_conflict (s : Situation) (h : s.founder = .privatePerson) :
    ¬ GenuineConflictAt upToYear upToSixMonths s :=
  not_genuine_of_defeated (Or.inl ⟨privateKindergarten, by simp [upToYear], h⟩)

/-- The reading not taken: čl. 41 dated by the act of 1998. The two laws are then of one day, and the special one prevails. -/
theorem settled_if_dated_1998 : Settled upToYear { upToSixMonths with enacted := 19980624 } := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, more_specific⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, ht, hn⟩ := hp.2.2.2
    exact hn ht.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1873CrossCheck
