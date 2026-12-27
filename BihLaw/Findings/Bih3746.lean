import BihLaw.Defeasible

/-!
# BIH-3746: term of a member of the Governing Board of the Central Bank who fills a vacancy: the rest of the predecessor's term (Zakon o Centralnoj banci BiH čl. 13) vs six years (Ustav BiH čl. VII st. 3)

Formalized in MH-2475.

* Law čl. 13: 'Svako slobodno mjesto u Upravnom vijeću se popunjava imenovanjem novog člana Upravnog vijeća u skladu s članom 8. s tim da njegov mandat traje do isteka mandata člana na čije je
  mjesto došao.'
* Constitution čl. VII st. 3: 'Nakon tog perioda, Upravni odbor Centralne banke Bosne i Hercegovine će se sastojati od pet lica koja imenuje Predsjedništvo na period od 6 godina.' 'Tog perioda' is
  the six-year term of the first Board (st. 2).

**Does the Constitution speak of replacements?** Not expressly. Its sentence covers all five persons of the Board and whomever the Presidency appoints, and a replacement is one of them. St. 1 leaves
the bank's powers ('Nadležnosti') to the Parliamentary Assembly, not the terms. Where the Constitution leaves a vacancy to a law it says so: čl. V st. 1 tač. a on the Presidency ('Bilo koje upražnjeno
mjesto … u skladu sa zakonom'). Against this: 'na period od 6 godina' can be the regular term only, which keeps the members' terms as they were staggered; then nothing collides
(`no_conflict_if_regular_term_only`). The text does not decide between the two.

**Priority.** Same legal order, two ranks: the Constitution is the norm to apply (`constitution_prevails`), which does not settle the pair.
-/

namespace BihLaw.Findings.Bih3746

open BihLaw

/-- An appointment to the Governing Board by the Presidency. Times in months. -/
structure Appointment where
  /-- the term of the first Board is over (Constitution čl. VII st. 2, 3) -/
  firstBoardOver : Bool
  /-- the seat fell vacant before the predecessor's term ended -/
  vacancy : Bool
  /-- what is left of the predecessor's term; 0 where the term ran out -/
  left : Nat
  deriving Repr

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article := "čl. 13" }

def constitution : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article := "čl. VII st. 3" }

/-- Law čl. 13 (quoted above). Condition: a seat that fell vacant while a term was running. The conduct is the length of the new member's term. -/
def restOfTerm : Norm Appointment Nat :=
  { source := lawSource
    scope := fun s => s.vacancy = true ∧ 0 < s.left
    deontic := .duty fun s term => term = s.left }

/-- Constitution čl. VII st. 3 (quoted above). Condition: the time after the first Board. Every appointment is for six years. -/
def sixYears : Norm Appointment Nat :=
  { source := constitution
    scope := fun s => s.firstBoardOver = true
    deontic := .duty fun _ term => term = 72 }

/-- A member resigns after four years (law čl. 12). -/
def witness : Appointment := { firstBoardOver := true, vacancy := true, left := 24 }

/-- The witness in words: a member of today's Board resigns after four of the six years, and the Presidency appoints a successor. The law ends that term after two years; the Constitution has the
Presidency appoint for six. -/
theorem conflict : GenuineConflict restOfTerm sixYears :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- Every early vacancy collides: the rest of a six-year term is always shorter than six years. -/
theorem every_early_vacancy (s : Appointment) (h : s.firstBoardOver = true) (hv : s.vacancy = true) (h0 : 0 < s.left) (h1 : s.left < 72) :
    Collide restOfTerm sixYears s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hv, h0⟩, Norm.applies_of_no_exceptions rfl h,
    fun _ hc => Nat.ne_of_lt h1 (hc.1.symm.trans hc.2)⟩

/-- The Constitution is the higher act: its norm is the one to apply. -/
theorem constitution_prevails : Prevails sixYears restOfTerm witness :=
  have h1 : sixYears.applies witness := Norm.applies_of_no_exceptions rfl rfl
  have h2 : restOfTerm.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩
  (superior_beats_posterior (a := sixYears) (b := restOfTerm) rfl (by decide) id id h1 h2).2

/-- The reading not taken: six years as the regular term only, silent on early vacancies. -/
def regularTermOnly : Norm Appointment Nat :=
  { sixYears with scope := fun s => s.firstBoardOver = true ∧ s.vacancy = false }

theorem no_conflict_if_regular_term_only : ¬ GenuineConflict restOfTerm regularTermOnly := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.vacancy = true := ha.1.1
  have h2 : s.vacancy = false := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3746
