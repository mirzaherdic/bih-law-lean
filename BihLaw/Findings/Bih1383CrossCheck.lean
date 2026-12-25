import BihLaw.Defeasible

/-!
# BIH-1383, cross-check (MH-1325)

Second formalization, written without reading `BihLaw.Findings.Bih1383` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1325 and the texts in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(the cantonal law, ŽP) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 48: "Državnom službeniku prestaje radni odnos … u sljedećim slučajevima: … b) kada navrši 65 godina života, odnosno navrši 40 godina
mirovinskog staža bez obzira na godine života". Čl. 72 applies the provisions on "prestanak radnog odnosa" to employees, "ako ovim Zakonom nije drugačije propisano";
chapter III has no other rule on age.

**The federal law.** Čl. 70 st. 1 tač. 4 (as 103/21 wrote it): "kada navrši 65 godina života i najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina
penzijskog staža ili kada navrši 40 godina staža osiguranja bez obzira na godine života". Both service periods go with the age of 65; one of them is enough.
The article opens "Namješteniku prestaje radni odnos … u sljedećim slučajevima i to": a list of the cases, so without one of them (or a ground of another article
of the law) employment does not end.
FBiH čl. 2 leaves the general labour law only the questions this law does not regulate; the end of employment it does.

**Condition.** The laws differ for one who turns 65 with less than 15 years of insurance and less than 20 of pensionable service, and for whom no other federal ground
holds (`no_clash_with_service`: with the service, both end the employment).

**Priority.** Two legal orders. Neither law gives way to the other in this matter: FBiH čl. 79 orders the cantons to repeal their own laws on
the employment of employees, and the ŽP law has no clause on federal law. So no reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1383CrossCheck

open BihLaw

/-- The body of the civil service in which the person works. -/
inductive Body where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- An employee on a given day. -/
structure Situation where
  body : Body
  /-- the body is one of Županija Posavska or of a municipality in it -/
  inPosavina : Bool
  /-- appointed by a decision to an employee's post -/
  appointedEmployee : Bool
  /-- does supplementary tasks of the basic activity or auxiliary tasks (ŽP čl. 1 st. 4, FBiH čl. 3 and 6) -/
  auxiliaryTasks : Bool
  /-- years of age completed -/
  age : Nat
  /-- years of insurance (staž osiguranja) completed -/
  insuranceYears : Nat
  /-- years of pensionable service (penzijski / mirovinski staž) completed -/
  pensionServiceYears : Nat
  /-- another ground of the federal law holds: agreement, resignation, the end of a fixed term, loss of citizenship, a foreign citizenship, an
  unsatisfactory trial, two negative appraisals, prison, a disciplinary penalty, incapacity, false documents (čl. 70 st. 1 tač. 1 to 3 and 5 to 12), the
  exam not passed (čl. 32 st. 3), no post after traineeship (čl. 38), redundancy (čl. 39 st. 3 tač. 4) -/
  otherFederalGround : Bool
  day : Nat
  deriving DecidableEq, Repr

/-- The conduct: `true` when the head of the body ends the employment, `false` when it continues. -/
abbrev Ended := Bool

/-- ŽP čl. 1 st. 1, 2 and 4: "tijela državne službe" are "županijska i općinska tijela uprave" of the canton; an employee is "osoba postavljena
rješenjem na radno mjesto namještenika …, koja obavlja dopunske i pomoćne poslove". -/
def Situation.CantonalEmployee (s : Situation) : Prop :=
  s.inPosavina = true ∧ (s.body = .cantonal ∨ s.body = .municipal) ∧ s.appointedEmployee = true ∧ s.auxiliaryTasks = true

/-- FBiH čl. 1 and 3: the administrative bodies "Federacije …, kantona, grada i općina", so every value of `Body`; employees are those who do
the tasks of the list of čl. 6 (supplementary and auxiliary tasks). -/
def Situation.FederalLawEmployee (s : Situation) : Prop :=
  s.auxiliaryTasks = true

/-- FBiH čl. 70 st. 1 tač. 4. -/
def Situation.FederalAgeOrService (s : Situation) : Prop :=
  (65 ≤ s.age ∧ (15 ≤ s.insuranceYears ∨ 20 ≤ s.pensionServiceYears)) ∨ 40 ≤ s.insuranceYears

/-- ŽP čl. 48 tač. b with čl. 72: at 65, or with 40 years of pensionable service, employment ends. -/
def endsAt65 : Norm Situation Ended where
  source :=
    { jurisdiction := .canton "Posavski", rank := .law
      act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
      gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
      article := "čl. 48 tač. b" }
  enacted := 20131128
  scope s := s.CantonalEmployee ∧ (65 ≤ s.age ∨ 40 ≤ s.pensionServiceYears) ∧ 20131128 ≤ s.day
  deontic := .duty fun _ c => c = true

/-- FBiH čl. 70 st. 1 with tač. 4: employment ends in the cases of the law and in no other. -/
def endsWithService : Norm Situation Ended where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 70 st. 1 tač. 4" }
  enacted := 20211230
  scope s := s.FederalLawEmployee ∧ 20211230 ≤ s.day
  deontic := .duty fun s c => c = true ↔ s.FederalAgeOrService ∨ s.otherFederalGround = true

/-- Every employee of Posavina of at least 65 without the service, and without another federal ground, is a case. -/
theorem conflict_at (s : Situation) (h : s.CantonalEmployee) (ha : 65 ≤ s.age) (hi : s.insuranceYears < 15)
    (hp : s.pensionServiceYears < 20) (ho : s.otherFederalGround = false) (hd : 20211230 ≤ s.day) :
    GenuineConflictAt endsAt65 endsWithService s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨h, Or.inl ha, Nat.le_trans (by decide) hd⟩,
    Norm.applies_of_no_exceptions rfl ⟨h.2.2.2, hd⟩, ?_⟩,
    unsettled_of_order_ne (by simp [endsAt65, endsWithService]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h2 : c = true ↔ s.FederalAgeOrService ∨ s.otherFederalGround = true := h2
  rcases h2.1 h1 with h | h
  · unfold Situation.FederalAgeOrService at h
    omega
  · rw [ho] at h
    cases h

/-- With the federal service both laws end the employment: no clash. -/
theorem no_clash_with_service (s : Situation) (h : s.FederalAgeOrService) :
    ¬ Deontic.Clash endsAt65.deontic endsWithService.deontic s := by
  intro hc
  exact hc true ⟨rfl, ⟨fun _ => Or.inl h, fun _ => rfl⟩⟩

/-- An employee of a cantonal ministry in Posavina who turns 65 with 10 years of insurance and of pensionable service. -/
def witness : Situation :=
  { body := .cantonal, inPosavina := true, appointedEmployee := true, auxiliaryTasks := true, age := 65, insuranceYears := 10,
    pensionServiceYears := 10, otherFederalGround := false, day := 20260101 }

/-- The cantonal law ends the witness's employment on reaching 65; under the federal law it continues, for no case of its list holds. -/
theorem conflict : GenuineConflict endsAt65 endsWithService :=
  ⟨witness, conflict_at witness (by simp [Situation.CantonalEmployee, witness]) (by decide) (by decide) (by decide) rfl (by decide)⟩

end BihLaw.Findings.Bih1383CrossCheck
