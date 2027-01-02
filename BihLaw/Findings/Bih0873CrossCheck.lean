import BihLaw.Defeasible

/-!
# BIH-0873, cross-check (MH-3697): public documents of an institution licensed while short of teachers

Kanton 10, Zakon o visokom obrazovanju (9/09) čl. 25 st. 4 against čl. 44 st. 2, with čl. 25 st. 1, 2, 3 and 5 and
čl. 26. Written without opening the first formalization.
-/

namespace BihLaw.Findings.Bih0873CrossCheck

open BihLaw

/-- A university or college (the two kinds of higher education institution, čl. 10 st. 1) and one of its students. -/
structure Case where
  /-- theological faculties, schools and academies are outside the law (čl. 163) -/
  theological : Bool
  /-- criteria, standards and norms of the Government (čl. 25 st. 1) -/
  standardsMet : Bool
  /-- the other 'kadrovske uvjete' of čl. 25 st. 2 -/
  otherStaffConditionsMet : Bool
  /-- art academies are excepted from the share of teachers (čl. 25 st. 2) -/
  artAcademy : Bool
  /-- teachers needed for the compulsory subjects of all cycles -/
  needed : Nat
  /-- of these, in an employment relationship -/
  employed : Nat
  /-- staff of a health institution who teach on a medical study under a special contract (čl. 25 st. 3) -/
  healthStaff : Nat
  /-- entered in the Ministry's and the court register (čl. 26 st. 2, 3) -/
  registered : Bool
  /-- has the licence, in the ordinary way or under čl. 25 st. 5 -/
  licensed : Bool
  /-- years since a licence under čl. 25 st. 5 -/
  yearsSinceLicence : Nat
  /-- the student has completed a part of the study programme, shown in the official records (čl. 42, 43) -/
  partCompleted : Bool
  /-- the student asks for the document -/
  requested : Bool

/-- Teachers counted under čl. 25 st. 2 and 3. -/
def Case.counted (c : Case) : Nat := c.employed + c.healthStaff

/-- The conditions of čl. 25 st. 1, 2 and 3: the standards, the staff conditions and, except at art academies, 'u radnom
odnosu najmanje dvije trećine od ukupnog broja nastavnika'. -/
def Conditions123 (c : Case) : Prop :=
  c.standardsMet = true ∧ c.otherStaffConditionsMet = true ∧ (c.artAcademy = true ∨ 2 * c.needed ≤ 3 * c.counted)

/-- Čl. 25 st. 5: 'koja nema u radnom odnosu najmanje dvije trećine potrebnog broja nastavnika, a ima najmanje polovicu,
može se izdati rješenje … i dozvola za rad uz uvjet da u razdoblju od tri godine zapošljava nastavnike do potrebnog
broja'. -/
def ConditionalLicence (c : Case) : Prop :=
  3 * c.counted < 2 * c.needed ∧ c.needed ≤ 2 * c.counted ∧ c.licensed = true ∧ c.yearsSinceLicence < 3

/-- Whether the document is issued on the request. -/
abbrev Issued := Bool

def source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Hercegbosanske županije 9/09"
    article := article }

/-- Čl. 25 st. 4: 'Visokoškolska ustanova koja ne ispunjava uvjete iz stavka (1), (2) i (3) ne može izdavati javne
isprave.' No exception, and st. 5 is not among the paragraphs it names. -/
def ban : Norm Case Issued :=
  { source := source "čl. 25 st. 4", enacted := 20091128
    scope := fun c => c.theological = false ∧ ¬ Conditions123 c
    deontic := .duty fun _ i => i = false }

/-- Čl. 44 st. 2: 'Na zahtjev studenta, visokoškolska ustanova izdaje javnu ispravu o savladanom dijelu studijskog
programa'. The institution must exist and be at work, so it is registered (čl. 26 st. 2, 3) and licensed (čl. 32;
without a licence čl. 46 st. 1 makes the documents of čl. 44 void). -/
def issue : Norm Case Issued :=
  { source := source "čl. 44 st. 2", enacted := 20091128
    scope := fun c => c.theological = false ∧ c.registered = true ∧ c.licensed = true ∧ c.partCompleted = true ∧
      c.requested = true
    deontic := .duty fun _ i => i = true }

/-- A college needs 30 teachers and employs 18: at least half (15), less than two thirds (20). It meets the standards,
was licensed under čl. 25 st. 5 a year ago, is registered and has enrolled students. One of them has completed the
first year and asks for a document on it. -/
def witness : Case :=
  { theological := false, standardsMet := true, otherStaffConditionsMet := true, artAcademy := false
    needed := 30, employed := 18, healthStaff := 0, registered := true, licensed := true, yearsSinceLicence := 1
    partCompleted := true, requested := true }

/-- The law lets this institution work. -/
theorem witness_licensed : ConditionalLicence witness := by
  simp [ConditionalLicence, witness, Case.counted]

/-- An institution licensed under čl. 25 st. 5, other than an art academy, never meets the conditions of st. 2. -/
theorem short_of_teachers {c : Case} (h : ConditionalLicence c) (ha : c.artAcademy = false) : ¬ Conditions123 c := by
  intro ⟨_, _, h3⟩
  rcases h3 with h3 | h3
  · rw [ha] at h3; cases h3
  · have := h.1; omega

theorem witness_ban : ban.scope witness := ⟨rfl, short_of_teachers witness_licensed rfl⟩

theorem witness_issue : issue.scope witness := ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- The conditions cross: the ban reaches institutions nobody asks for a document, the duty those with enough
teachers. -/
theorem unsettled : ¬ Settled ban issue ∧ ¬ Settled issue ban := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := { witness with requested := false })
      ⟨rfl, short_of_teachers (by simp [ConditionalLicence, witness, Case.counted]) rfl⟩
      (fun h => absurd h.2.2.2.2 (by decide))
  · exact not_moreSpecific_of (t := { witness with employed := 20 }) ⟨rfl, rfl, rfl, rfl, rfl⟩
      (fun h => h.2 ⟨rfl, rfl, Or.inr (by decide)⟩)

/-- Every student of such an institution who asks is in the same position. -/
theorem collide_of {c : Case} (ha : c.artAcademy = false) (hl : ConditionalLicence c) (hi : issue.scope c) :
    Collide ban issue c := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hi.1, short_of_teachers hl ha⟩, Norm.applies_of_no_exceptions rfl hi, ?_⟩
  intro i ⟨h1, h2⟩
  have h1' : i = false := h1
  have h2' : i = true := h2
  rw [h1'] at h2'
  cases h2'

/-- **Conflict.** The college of the witness does not employ two thirds of its teachers, so čl. 25 st. 4 forbids it any
public document; the student has a completed part and asks, so čl. 44 st. 2 orders it to issue one. -/
theorem conflict : GenuineConflict ban issue :=
  ⟨witness, collide_of rfl witness_licensed witness_issue, unsettled⟩

/-! ## Controls: three readings under which nothing collides -/

/-- An institution with enough teachers is under no ban. -/
theorem no_ban_with_two_thirds {c : Case} (h : Conditions123 c) : ¬ ban.scope c := fun hb => hb.2 h

/-- Čl. 25 st. 5 read as an exception from st. 4 as well as from st. 2: the licence given for three years would carry the
right to issue documents. St. 5 speaks only of the decision and the licence. -/
def banWithException : Norm Case Issued :=
  { ban with exceptions := [{ source := source "čl. 25 st. 5", holds := ConditionalLicence }] }

theorem no_collision_if_licence_lifts_ban {c : Case} (h : ConditionalLicence c) : ¬ Collide banWithException issue c :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Čl. 25 st. 4 read as a limit of čl. 44 st. 2: only an institution allowed to issue public documents would owe one.
Čl. 44 st. 2 does not say so; the student would study up to three years without any right to a document. -/
def issueWithLimit : Norm Case Issued :=
  { issue with exceptions := [{ source := source "čl. 25 st. 4", holds := fun c => ¬ Conditions123 c }] }

theorem no_collision_if_ban_limits_duty (c : Case) : ¬ Collide ban issueWithLimit c :=
  fun h => not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h.1.1.2⟩ h

end BihLaw.Findings.Bih0873CrossCheck
