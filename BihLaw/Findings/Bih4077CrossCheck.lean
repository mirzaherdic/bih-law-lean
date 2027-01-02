import BihLaw.Defeasible

/-!
# BIH-4077, cross-check (MH-3971): who pays for diagnostics a private practice arranges for an insured child or person over 65

Written from the articles, before the first module was opened. Brčko Zakon o zdravstvenoj zaštiti:
* čl. 146 st. 1: a private practice may secure 'laboratorijsku i drugu dodatnu dijagnostiku koja je potrebna za postavljanje dijagnoze za svog pacijenta, isključivo iz
  medicine, odnosno stomatologije, zaključivanjem ugovora s najbližom zdravstvenom ustanovom, odnosno privatnom praksom'. St. 3: 'Troškove pružanja zdravstvenih usluga iz
  stava 1 ovog člana snosi pacijent.'
* čl. 8 st. 4: 'Zdravstvena zaštita lica iz stava 2 ovog člana, koja je obuhvaćena obaveznim zdravstvenim osiguranjem, osigurava se iz sredstava obaveznog zdravstvenog
  osiguranja u skladu sa Zakonom o zdravstvenom osiguranju.' St. 2 tač. a: children to 15, pupils and students to 27 at most; c: persons over 65; and other groups.

**'U skladu sa Zakonom o zdravstvenom osiguranju'** brings in that law's own conditions (19/20, 14/24), all written into čl. 8 here (`Covered`): the service is in the basic
package (čl. 21, 22), the provider has a contract with the Fund (čl. 17, 27, 30), and there is a referral of the family doctor for a specialist's service (čl. 83 st. 5, 87
st. 3). Where one is missing the patient pays under that law too, and nothing collides (`no_collision_if_not_covered`). Without these conditions most of the collision would
be invented. The case remains: private practices may have a contract with the Fund (čl. 27; health law čl. 149 st. 1 tač. a) and may be chosen family doctors (čl. 144).

**Personal participation** (insurance law čl. 10, 82) does not help: persons over 65 pay none (čl. 82 st. 3), so for them the Fund bears the whole price.

**Priority.** One act. Čl. 146 covers also patients outside the groups or not insured, čl. 8 also care outside private practices: the conditions cross, and no clause orders
them. Two other readings, each a control: čl. 146 only for what the insurance does not cover (`no_conflict_if_outside_insurance`), and čl. 146 compared for insured
members of the groups alone, where it would be the special rule (`settled_if_groups_alone`). For neither has the act a word: čl. 146 st. 3 says 'pacijent', and čl. 2 tač. h
defines him as 'osigurano ili neosigurano'.
-/

namespace BihLaw.Findings.Bih4077CrossCheck

structure Service where
  /-- Diagnostics needed for a diagnosis, in medicine or dentistry, for the practice's own patient. -/
  diagnostics : Bool
  /-- Secured by a private practice under its contract with the nearest institution or practice (čl. 146 st. 1). -/
  practiceContract : Bool
  /-- Completed years of life. -/
  age : Nat
  /-- In regular schooling. -/
  inSchool : Bool
  /-- In another group of čl. 8 st. 2. -/
  otherGroup : Bool
  /-- Covered by compulsory health insurance. -/
  insured : Bool
  /-- The service is in the basic package. -/
  inPackage : Bool
  /-- The Fund has a contract with the providers. -/
  fundContract : Bool
  /-- The family doctor's referral, where the insurance law asks for one. -/
  referral : Bool

inductive Payer where
  | patient
  | insurance
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article := article }

/-- Čl. 8 st. 2: children to 15, those in school to 27, persons over 65, the other groups. -/
def Group (s : Service) : Prop := s.age < 15 ∨ (s.inSchool = true ∧ s.age < 27) ∨ 65 < s.age ∨ s.otherGroup = true

/-- 'U skladu sa Zakonom o zdravstvenom osiguranju': what that law asks for payment by the Fund. -/
def Covered (s : Service) : Prop := s.insured = true ∧ s.inPackage = true ∧ s.fundContract = true ∧ s.referral = true

/-- Čl. 146 st. 1, 3: the patient bears the costs. -/
def patientPays : Norm Service Payer :=
  { source := src "čl. 146 st. 3, st. 1"
    enacted := 20111111
    scope := fun s => s.diagnostics = true ∧ s.practiceContract = true
    deontic := .duty fun _ c => c = .patient }

/-- Čl. 8 st. 4, 2: the insurance funds pay for the care of insured members of the groups. -/
def insurancePays : Norm Service Payer :=
  { source := src "čl. 8 st. 4, st. 2"
    enacted := 20111111
    scope := fun s => Group s ∧ Covered s
    deontic := .duty fun _ c => c = .insurance }

/-- An insured pensioner of 70, whose chosen family doctor in private practice refers them for a blood test to the nearest laboratory under the practice's contract; the
Fund has contracts with both and the test is in the basic package. -/
def witness : Service :=
  { diagnostics := true, practiceContract := true, age := 70, inSchool := false, otherGroup := false, insured := true, inPackage := true, fundContract := true, referral := true }

theorem witness_group : Group witness := Or.inr (Or.inr (Or.inl (by decide)))

theorem collide : Collide patientPays insurancePays witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨witness_group, rfl, rfl, rfl, rfl⟩,
    fun _ h => Payer.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness: the test is diagnostics the practice secured by contract, so the patient pays; the patient is over 65 and insured and every condition of the insurance law is
met, so the insurance funds pay. An uninsured patient falls only under the first, hospital care of a pensioner only under the second. -/
theorem conflict : GenuineConflict patientPays insurancePays :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with insured := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := { witness with practiceContract := false }) ⟨witness_group, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The claim's other case: an insured child of ten. -/
theorem collide_child : Collide patientPays insurancePays { witness with age := 10 } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl (by decide : 10 < 15), rfl, rfl, rfl, rfl⟩,
    fun _ h => Payer.noConfusion (h.1.symm.trans h.2)⟩

/-! ## Controls -/

/-- Where the insurance law's own conditions are not met, nothing collides. -/
theorem no_collision_if_not_covered (s : Service) (h : ¬ Covered s) : ¬ Collide patientPays insurancePays s :=
  fun hc => h hc.2.1.1.2

/-- Čl. 146 st. 3 only for what the insurance does not pay. -/
def patientPaysRest : Norm Service Payer :=
  { patientPays with exceptions := [{ source := src "čl. 8 st. 4", holds := fun s => Group s ∧ Covered s }] }

theorem no_conflict_if_outside_insurance : ¬ GenuineConflict patientPaysRest insurancePays :=
  fun ⟨_, hc, _⟩ => hc.1.2 _ (List.mem_singleton.mpr rfl) hc.2.1.1

/-- Čl. 146 st. 3 compared for insured members of the groups alone. -/
def patientPaysGroups : Norm Service Payer :=
  { patientPays with scope := fun s => (s.diagnostics = true ∧ s.practiceContract = true) ∧ Group s ∧ Covered s }

theorem settled_if_groups_alone : Settled patientPaysGroups insurancePays :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with practiceContract := false }, ⟨witness_group, rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Added after the comparison with the first module

Everything above is as committed before it. The first module writes coverage as an `OpenTerm`, and rightly: the acts that list the covered services (insurance law čl. 22)
are not in `corpus/`, and the field `inPackage` above only assumes the answer. Here the same norm with the open term in the place of that field. -/

/-- Whether the service is one compulsory insurance covers. -/
def coveredTerm : OpenTerm Service :=
  { term := "obuhvaćena obaveznim zdravstvenim osiguranjem", source := src "čl. 8 st. 4"
    decidedBy := "the Health Insurance Fund with the Assembly's approval, or the plan and program of the Department until then (Zakon o zdravstvenom osiguranju čl. 22)"
    why := "the law leaves the list of covered services to these acts, which are not in the corpus" }

/-- Čl. 8 st. 4 with the open term. -/
def insurancePaysOpen : Norm Service Payer :=
  { insurancePays with scope := fun s => Group s ∧ s.insured = true ∧ coveredTerm.Holds s ∧ s.fundContract = true ∧ s.referral = true }

/-- The conflict, if compulsory insurance covers the test and the same test done without the practice's contract. -/
theorem conflict_open (h : coveredTerm.Holds witness) (h' : coveredTerm.Holds { witness with practiceContract := false }) :
    GenuineConflict patientPays insurancePaysOpen :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨witness_group, rfl, h, rfl, rfl⟩,
      fun _ k => Payer.noConfusion (k.1.symm.trans k.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with insured := false }) ⟨rfl, rfl⟩ (fun k => Bool.noConfusion k.2.1))
      (not_moreSpecific_of (t := { witness with practiceContract := false }) ⟨witness_group, rfl, h', rfl, rfl⟩ (fun k => Bool.noConfusion k.2))
      (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)⟩

end BihLaw.Findings.Bih4077CrossCheck
