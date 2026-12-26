import BihLaw.Patterns.Numeric

/-!
# BIH-1996, cross-check (MH-1775)

Written from the claim and the corpus text, before the first formalization was opened.

* FBiH Zakon o zaštiti na radu (79/20) čl. 85 st. 1: 'Novčanom kaznom od 4.000,00 do 15.000,00 KM kaznit će se za prekršaj
  investitor ili glavni izvođač ako ne obezbijedi jedinstveni elaborat o uređenju radilišta u slučaju da dva ili više
  poslodavaca koriste isti prostor za radilište, član 13.'
* Čl. 13: '… a glavni izvođač odnosno investitor je obavezan da obezbijedi jedinstveni elaborat o uređenju radilišta.' Read:
  the main contractor, and the investor where there is none.
* Čl. 85 st. 3: 'Za prekršaj iz st. (1) i (2) ovog člana kaznit će se i poslodavac fizičko lice novčanom kaznom od 500,00 do
  1.000,00 KM.' Read as the range for a natural person who is an employer, in place of st. 1. 'Poslodavac' is one who employs
  a worker, and also a farmer or a natural person performing an activity as the only or main occupation (čl. 3 st. 1 tač. a).
  An investor who is neither, such as an owner building a family house, stays under st. 1. St. 4 is for the responsible
  person of a legal person.
* FBiH Zakon o prekršajima (63/14, 19/25) čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za
  fizičko lice do 10.000,00 KM, …'; st. 6 (a craftsman, 20.000 KM); st. 2 (fines as a multiple or percentage, not this one).
* Čl. 12 st. 2 and čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se
  ovaj zakon.' So the limit binds whoever fines (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law").

Both laws are federal; the safety law is later (7. 11. 2020 against 14. 8. 2014), the clause points to the earlier one.
-/

namespace BihLaw.Findings.Bih1996CrossCheck

open BihLaw BihLaw.Patterns

/-- The offender, by the classes of čl. 22 st. 5 and 6. -/
inductive Person where
  | legal
  /-- 'odgovorna osoba u pravnom licu' -/
  | responsible
  /-- a natural person performing a 'samostalna poslovna djelatnost - obrt' -/
  | craftsman
  /-- any other natural person -/
  | natural
  deriving DecidableEq, Repr

inductive Role where
  | investor
  | mainContractor
  | other
  deriving DecidableEq, Repr

/-- One person and one building site. -/
structure Case where
  person : Person
  role : Role
  /-- the site has a main contractor -/
  hasMainContractor : Bool
  /-- how many employers use the same space for the site -/
  employersOnSite : Nat
  /-- the single site plan has been provided -/
  planProvided : Bool
  /-- 'zapošljava jednog ili više radnika' -/
  hasWorkers : Bool
  /-- a farmer, or a natural person performing an activity as the only or main occupation -/
  mainOccupation : Bool
  deriving DecidableEq, Repr

def Case.NaturalPerson (s : Case) : Prop := s.person = .natural ∨ s.person = .craftsman

/-- A natural person who is a 'poslodavac' (čl. 3 st. 1 tač. a). -/
def Case.NaturalEmployer (s : Case) : Prop :=
  s.NaturalPerson ∧ (s.hasWorkers = true ∨ s.mainOccupation = true)

/-- Who must provide the plan: 'glavni izvođač odnosno investitor' (čl. 13). -/
def Case.Obliged (s : Case) : Prop :=
  s.role = .mainContractor ∨ (s.role = .investor ∧ s.hasMainContractor = false)

def safety (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu"
    gazette := "Službene novine Federacije BiH 79/20", article }

def misdemeanours (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Čl. 85 st. 3: a natural person who is an employer has a range of 500 to 1.000 KM. -/
def naturalEmployer : Exception Case :=
  { source := safety "čl. 85 st. 3", holds := Case.NaturalEmployer }

/-- Čl. 85 st. 1 with čl. 13. Conditions: two or more employers use one space for the site; the offender is the main
contractor, or the investor where there is none; the single plan is not provided; not the responsible person (st. 4). -/
def range : Norm Case (Qty .fening) :=
  { source := safety "čl. 85 st. 1"
    enacted := 20201107
    scope := fun s => s.Obliged ∧ 2 ≤ s.employersOnSite ∧ s.planProvided = false ∧ s.person ≠ .responsible
    exceptions := [naturalEmployer]
    deontic := .permission fun _ c => km 4000 ≤ c ∧ c ≤ km 15000 }

/-- Čl. 113 st. 2: the other laws in the Federation. -/
def OtherLaw (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- Čl. 22 st. 6: the craftsman has a limit of 20.000 KM. -/
def craft : Exception Case :=
  { source := misdemeanours "čl. 22 st. 6", holds := fun s => s.person = .craftsman }

/-- Čl. 22 st. 5: for a misdemeanour prescribed by a law, at most 10.000 KM for a natural person. The fine of čl. 85 is a
plain range, so st. 2 is outside this situation type. -/
def ceiling : Norm Case (Qty .fening) :=
  { source := misdemeanours "čl. 22 st. 5"
    enacted := 20140814
    scope := Case.NaturalPerson
    exceptions := [craft]
    overrides := OtherLaw
    deontic := atMost fun _ => km 10000 }

theorem later : PrevailsBy .posterior range ceiling := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [range, ceiling, safety, misdemeanours]

theorem clause : PrevailsBy .express ceiling range :=
  Or.inr ⟨by simp [ceiling, OtherLaw, range, safety], rfl, rfl⟩

theorem unsettled : ¬ Settled range ceiling ∧ ¬ Settled ceiling range :=
  ⟨fun h => h.2 .express clause, fun h => h.2 .posterior later⟩

/-- An owner who has a family house built, employs nobody and has another occupation as an employee. Two firms engaged
separately share the site; there is no main contractor and no single plan. -/
def witness : Case := ⟨.natural, .investor, false, 2, false, false, false⟩

theorem range_applies : range.applies witness := by
  refine ⟨⟨Or.inr ⟨rfl, rfl⟩, by decide, rfl, by decide⟩, ?_⟩
  intro e he
  cases List.mem_singleton.1 he
  simp [naturalEmployer, Case.NaturalEmployer, witness]

theorem ceiling_applies : ceiling.applies witness := by
  refine ⟨Or.inl rfl, ?_⟩
  intro e he
  cases List.mem_singleton.1 he
  simp [craft, witness]

/-- Witness: the court fines the owner 12.000 KM. Čl. 85 st. 1 allows it; čl. 22 st. 5 does not. -/
theorem conflict : GenuineConflict range ceiling := by
  refine ⟨witness, ⟨range_applies, ceiling_applies, km 12000, ⟨by decide, by decide⟩, ?_⟩, unsettled⟩
  intro h
  exact absurd (show (km 12000).val ≤ (km 10000).val from h) (by decide)

/-! ## Controls -/

/-- A natural person who is an employer has the range of st. 3, so nothing collides. -/
theorem no_collision_employer {s : Case} (h : s.NaturalEmployer) : ¬ Collide range ceiling s :=
  not_collide_of_defeated_left ⟨naturalEmployer, by simp [range], h⟩

/-- Where there is a main contractor, the investor is not the one obliged. -/
theorem investor_free_with_main_contractor {s : Case} (hr : s.role = .investor) (hm : s.hasMainContractor = true) :
    ¬ range.applies s := by
  intro h
  rcases h.1.1 with h | h
  · rw [hr] at h; cases h
  · rw [hm] at h; exact absurd h.2 (by decide)

end BihLaw.Findings.Bih1996CrossCheck
