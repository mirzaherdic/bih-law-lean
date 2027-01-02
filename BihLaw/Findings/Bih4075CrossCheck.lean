import BihLaw.Defeasible

/-!
# BIH-4075, cross-check (MH-3971): who bears the costs of an autopsy after a death within 24 hours of admission

Written from the articles, before the first module was opened. Brčko Zakon o zdravstvenoj zaštiti, čl. 153:
* st. 2: 'Obdukcija se obavezno obavlja: … d) ako smrt nastupi u roku od 24 sata od prijema lica u zdravstvenu ustanovu; … i) na zahtjev zdravstvenog radnika koji
  utvrđuje uzrok smrti'.
* st. 3: 'Troškove obdukcije iz stava 2 ovog člana, osim ako nije posebnim propisom drugačije utvrđeno, snosi: a) pod tačkama b) i i) Odjeljenje, b) pod tačkom c), d), e)
  i f) zdravstvena ustanova, c) pod tačkom a), h), g) i j) podnosilac zahtjeva'.

**Who asks (čl. 151).** For a death in the institution its own competent health worker establishes the cause (st. 1); for a death outside it, one the head of the Department
appoints (st. 2, 3). Point i) names both alike. Were it kept to the appointed ones, a case would remain: a person who died within 24 hours of admission, but already
outside the institution (`conflict_if_appointed_only`).

**The clause on special regulations** is written as an exception of both items. Found in the corpus: the criminal procedure law on autopsies the prosecutor orders (čl. 103,
222), whose costs are those of the proceedings. The witness has no suspicion of a crime.

**Priority.** One act and one paragraph, so no *posterior*; the grounds cross, so no *specialis*. No item says that it gives way to another.
-/

namespace BihLaw.Findings.Bih4075CrossCheck

structure Autopsy where
  /-- Hours from the admission to a health institution to the death; `none`: never admitted. -/
  hoursFromAdmission : Option Nat
  /-- The person died in the institution (čl. 151 st. 1), not outside it (st. 2). -/
  diedInside : Bool
  /-- The health worker who establishes the cause of death asked for the autopsy. -/
  askedByCauseWorker : Bool
  /-- A special regulation lays down otherwise who bears the costs. -/
  specialRegulation : Bool

inductive Bearer where
  | department
  | institution
  | applicant
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article := article }

/-- St. 2 tač. d: death within 24 hours of admission. -/
def Within24 (s : Autopsy) : Prop := ∃ h, s.hoursFromAdmission = some h ∧ h ≤ 24

/-- St. 3: 'osim ako nije posebnim propisom drugačije utvrđeno'. -/
def special : Exception Autopsy := { source := src "čl. 153 st. 3", holds := fun s => s.specialRegulation = true }

/-- St. 3 tač. b with st. 2 tač. d: the institution bears the costs. -/
def institutionBears : Norm Autopsy Bearer :=
  { source := src "čl. 153 st. 3 tač. b, st. 2 tač. d"
    enacted := 20111111
    scope := Within24
    exceptions := [special]
    deontic := .duty fun _ c => c = .institution }

/-- St. 3 tač. a with st. 2 tač. i: the Department bears the costs. -/
def departmentBears : Norm Autopsy Bearer :=
  { source := src "čl. 153 st. 3 tač. a, st. 2 tač. i"
    enacted := 20111111
    scope := fun s => s.askedByCauseWorker = true
    exceptions := [special]
    deontic := .duty fun _ c => c = .department }

/-- A patient dies in hospital ten hours after admission; the hospital's doctor who establishes the cause asks for an autopsy. No suspicion of a crime. -/
def witness : Autopsy := { hoursFromAdmission := some 10, diedInside := true, askedByCauseWorker := true, specialRegulation := false }

theorem governed {n : Norm Autopsy Bearer} (he : n.exceptions = [special]) {s : Autopsy} (hs : s.specialRegulation = false) (h : n.scope s) : n.applies s :=
  ⟨h, by
    rw [he]
    intro e hm hh
    cases List.mem_singleton.mp hm
    exact Bool.noConfusion (hs.symm.trans hh)⟩

/-- The witness: the death falls under d), the request under i). One item lays the costs on the institution, the other on the Department. A death after 24 hours with such a
request falls only under i), a death within 24 hours without one only under d). -/
theorem conflict : GenuineConflict institutionBears departmentBears :=
  ⟨witness, ⟨governed rfl rfl ⟨10, rfl, by decide⟩, governed rfl rfl rfl, fun _ h => Bearer.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with askedByCauseWorker := false }) ⟨10, rfl, by decide⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { witness with hoursFromAdmission := none }) rfl (fun ⟨_, h, _⟩ => Option.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Point i) kept to the health workers the Department appoints, for deaths outside an institution. -/
def departmentBearsAppointed : Norm Autopsy Bearer :=
  { departmentBears with scope := fun s => s.askedByCauseWorker = true ∧ s.diedInside = false }

/-- Even then the items collide: a person discharged or moved after admission dies at home ten hours after it. -/
theorem conflict_if_appointed_only : GenuineConflict institutionBears departmentBearsAppointed :=
  ⟨{ witness with diedInside := false },
    ⟨governed rfl rfl ⟨10, rfl, by decide⟩, governed rfl rfl ⟨rfl, rfl⟩, fun _ h => Bearer.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := witness) ⟨10, rfl, by decide⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { witness with diedInside := false, hoursFromAdmission := none }) ⟨rfl, rfl⟩ (fun ⟨_, h, _⟩ => Option.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Point i) read as a remainder: only where the autopsy was not already obligatory under d). The list does not say so. -/
def departmentBearsRemainder : Norm Autopsy Bearer :=
  { departmentBears with exceptions := [special, { source := src "čl. 153 st. 2 tač. d", holds := Within24 }] }

/-- On that reading nothing collides. -/
theorem no_conflict_if_remainder : ¬ GenuineConflict institutionBears departmentBearsRemainder :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl)) hc.1.1

end BihLaw.Findings.Bih4075CrossCheck
