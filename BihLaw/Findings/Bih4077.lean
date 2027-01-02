import BihLaw.Defeasible

/-!
# BIH-4077: diagnostics a private practice orders for an insured person over 65: paid by the patient (Brčko Zakon o zdravstvenoj zaštiti čl. 146 st. 3) vs from the funds of compulsory health insurance (čl. 8 st. 4)

Formalized in MH-3550.

**The health care law (ZZZ).**
* Čl. 146 st. 1: 'Privatna praksa može osigurati laboratorijsku i drugu dodatnu dijagnostiku koja je potrebna za postavljanje dijagnoze za svog pacijenta, …, zaključivanjem ugovora s najbližom zdravstvenom ustanovom, odnosno privatnom praksom.' St. 3: 'Troškove pružanja zdravstvenih usluga iz stava 1 ovog člana snosi pacijent.'
* Čl. 2 tač. h: a patient is 'svako lice, bolesno ili zdravo, osigurano ili neosigurano'. So čl. 146 st. 3 speaks of insured patients too.
* Čl. 8 st. 4: 'Zdravstvena zaštita lica iz stava 2 ovog člana, koja je obuhvaćena obaveznim zdravstvenim osiguranjem, osigurava se iz sredstava obaveznog zdravstvenog osiguranja u skladu sa Zakonom o zdravstvenom osiguranju.' St. 2 tač. a and c: children, 'lica starija od 65 godina života'.
* Čl. 144 st. 1, 149 st. 1 tač. a: a private practitioner can be a chosen family doctor of insured persons, under a contract with the Fund.

**The health insurance law (ZZO), to which čl. 8 st. 4 refers.** Čl. 17: the Fund pays the providers it has a contract with; the others charge the patient. Čl. 82 st. 1, 3: a personal share can be laid down, but 'lica starija od 65 godina' are exempt. Čl. 2 tač. 5 counts diagnostics as primary care. Čl. 22: the Fund sets
the services of the basic package, and until then a plan and program applies. Neither act is in `corpus/`, so whether the tests are covered is an `OpenTerm` and a hypothesis.

**The readings not taken**, which the text does not state:
* Čl. 146 st. 3 says which care is not covered, so čl. 8 st. 4 never meets it: `no_collision_if_not_covered`.
* Čl. 146 is meant only for a practice without a contract with the Fund: `no_collision_if_direct_payers_only`.
* Čl. 146 st. 3 says only that the patient's side and not the referring practice pays, whoever bears it in the end: `no_collision_if_practice_only_freed`.

**Priority.** One act, no clause between the two articles. The conditions cross: čl. 146 also covers the uninsured, čl. 8 all other care (that some other care is covered is the second hypothesis).
-/

namespace BihLaw.Findings.Bih4077

open BihLaw

/-- A health service given to a patient. Amounts in fening. -/
structure Service where
  /-- laboratory or other additional diagnostics that a private practice has done for its patient under a contract of čl. 146 st. 1 -/
  orderedByPractice : Bool
  /-- the ordering practitioner has a contract with the Fund (čl. 149 st. 1 tač. a) -/
  practiceHasFundContract : Bool
  /-- the provider of the service has a contract with the Fund (ZZO čl. 17) -/
  providerHasFundContract : Bool
  insured : Bool
  over65 : Bool
  /-- another group of čl. 8 st. 2 -/
  otherGroup : Bool
  cost : Nat
  /-- the personal share laid down under ZZO čl. 82 -/
  personalShare : Nat
  /-- ZZO čl. 82 st. 3 -/
  exempt : over65 = true → personalShare = 0

/-- What the patient bears of the cost; the Fund, or the practice, bears the rest. -/
structure Split where
  patient : Nat
  practice : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article }

/-- `Holds`: the service is one of those compulsory insurance covers. -/
def covered : OpenTerm Service :=
  { term := "obuhvaćena obaveznim zdravstvenim osiguranjem", source := src "čl. 8 st. 4"
    decidedBy := "the Health Insurance Fund, which sets the basic package with the Assembly's approval, or the plan and program of the Department until then (Zakon o zdravstvenom osiguranju čl. 22)"
    why := "the law leaves the list of covered services to these acts, which are not in the corpus" }

/-- Čl. 146 st. 3 (quoted above). Condition: diagnostics of st. 1, for any patient. Compliant: the patient bears the whole cost. -/
def patientPays : Norm Service Split :=
  { source := src "čl. 146 st. 3"
    scope := fun s => s.orderedByPractice = true
    deontic := .duty fun s c => c.patient = s.cost }

/-- Čl. 8 st. 4 (quoted above). Conditions: a person of st. 2, insured; care that compulsory insurance covers, from a provider the Fund pays. Compliant: the patient bears no more than the personal share. -/
def fundPays : Norm Service Split :=
  { source := src "čl. 8 st. 4"
    scope := fun s => (s.over65 = true ∨ s.otherGroup = true) ∧ s.insured = true ∧ s.providerHasFundContract = true ∧ covered.Holds s
    deontic := .duty fun s c => c.patient ≤ s.personalShare }

/-- A pensioner over 65, insured, has as family doctor a private practitioner under contract with the Fund. The doctor sends the pensioner for blood tests for 45 KM to the nearest health institution, with which the practice has a contract and the Fund too. -/
def witness : Service :=
  { orderedByPractice := true, practiceHasFundContract := true, providerHasFundContract := true, insured := true, over65 := true, otherGroup := false,
    cost := 4500, personalShare := 0, exempt := fun _ => rfl }

/-- The same person's treatment in hospital. -/
def hospital : Service := { witness with orderedByPractice := false }

/-- The same tests for an uninsured person. -/
def uninsured : Service := { witness with insured := false }

theorem collide (h : covered.Holds witness) : Collide patientPays fundPays witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, h⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : c.patient = 4500 := h₁
  have h₂ : c.patient ≤ 0 := h₂
  omega

/-- The witness is over 65 and insured, so covered care is paid from the insurance funds and no personal share is due (čl. 8 st. 4). The tests were ordered by a private practice, so the patient bears their cost (čl. 146 st. 3). Hypotheses: compulsory insurance covers the tests, and the person's hospital treatment. -/
theorem conflict (h : covered.Holds witness) (hh : covered.Holds hospital) : GenuineConflict patientPays fundPays :=
  ⟨witness, collide h, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := uninsured) rfl (fun k => Bool.noConfusion k.2.1))
    (not_moreSpecific_of (t := hospital) ⟨Or.inl rfl, rfl, rfl, hh⟩ (fun k => Bool.noConfusion k))
    (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)⟩

/-- Control: where insurance does not cover the service, nothing collides. -/
theorem no_collision_if_not_covered (s : Service) (h : ¬ covered.Holds s) : ¬ Collide patientPays fundPays s :=
  fun k => h k.2.1.1.2.2.2

/-- Control: were čl. 146 meant only for practices without a contract with the Fund, and čl. 8 st. 4 only for care ordered within the contracts, nothing would collide. -/
theorem no_collision_if_direct_payers_only (s : Service) :
    ¬ Collide { patientPays with scope := fun s => s.orderedByPractice = true ∧ s.practiceHasFundContract = false }
      { fundPays with scope := fun s => fundPays.scope s ∧ s.practiceHasFundContract = true } s :=
  fun k => Bool.noConfusion (k.1.1.2.symm.trans k.2.1.1.2)

/-- Control: were čl. 146 st. 3 only to free the referring practice from the cost, the Fund could pay and both would be met. -/
theorem no_collision_if_practice_only_freed (s : Service) :
    ¬ Collide { patientPays with deontic := .duty fun _ c => c.practice = 0 } fundPays s :=
  fun k => k.2.2 ⟨0, 0⟩ ⟨rfl, Nat.zero_le _⟩

end BihLaw.Findings.Bih4077
