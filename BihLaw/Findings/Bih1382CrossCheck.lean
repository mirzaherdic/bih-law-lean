import BihLaw.Defeasible

/-!
# BIH-1382, cross-check (MH-1325)

Second formalization, written without reading `BihLaw.Findings.Bih1382` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1325 and the texts in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(the cantonal law, ŽP) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 56 st. 3 tač. a (as 6/17 wrote the article): "državnom službeniku koji je suspendiran isplaćuje se plaća u iznosu od 85% od
posljednje isplaćene plaće". The suspension is that of st. 1 ("Ako se pokrene kazneni postupak", the person in detention: a duty to suspend) and st. 2 (the head may
suspend: a) an offence punishable by at least five years; b) serious reasons pointing to the offence; c) an offence in office). St. 4: after a final
acquittal and return to work, the difference to the full pay is paid. Čl. 72 applies to employees the provisions on "plaće i naknade i druga primanja",
"stegovnu odgovornost" and "kazneni postupak", "ako ovim Zakonom nije drugačije propisano"; chapter III has no other rule on suspension. Čl. 56 is about
suspension because of criminal proceedings and the pay in it, so it is among those provisions, though čl. 72 does not name 'preventivna suspenzija'.

**The federal law.** Čl. 67 st. 1 tač. 1: "namještenik koji je suspendovan prima puni iznos svoje plaće", in the suspension of čl. 65 (duty: an offence in office,
or detention) and 66 (power: an offence punishable by at least five years; caught in the act of such an offence; evidence pointing to the offence), when the criminal proceedings
are those of čl. 64 st. 1 (on the facts foreseen for disciplinary responsibility in čl. 53).

**The pay law.** Čl. 69 of the federal pay law 45/10 ended the application of the federal law's provisions "koje se odnose na plaće i naknade namještenika", naming no
article. Čl. 67 is in chapter VIII, on disciplinary responsibility, and sets a right in suspension, not the pay or an allowance of chapter VI; 45/10 has no rule on the
pay of a suspended employee. It is read as still in force.

**Condition.** 85 % is of the last pay paid, the full amount of the employee's own pay. The two differ unless 85 % of the last pay happens to be the full pay
(`conflict_at` assumes only that they differ). The conduct is what is paid for a month while the suspension lasts; the later payment of st. 4 does not change it.

**Priority.** Two legal orders. Neither law gives way to the other in this matter: FBiH čl. 79 orders the cantons to repeal their own laws on
the employment of employees, and the ŽP law has no clause on federal law. So no reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1382CrossCheck

open BihLaw

/-- The body of the civil service in which the person works. -/
inductive Body where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- An employee during a preventive suspension. Amounts in fening. -/
structure Situation where
  body : Body
  /-- the body is one of Županija Posavska or of a municipality in it -/
  inPosavina : Bool
  /-- appointed by a decision to an employee's post -/
  appointedEmployee : Bool
  /-- does supplementary tasks of the basic activity or auxiliary tasks (ŽP čl. 1 st. 4, FBiH čl. 3 and 6) -/
  auxiliaryTasks : Bool
  /-- suspended by a decision of the head of the body -/
  suspended : Bool
  /-- criminal proceedings have been started against the employee -/
  criminalProceedings : Bool
  /-- on the same facts as foreseen for disciplinary responsibility (FBiH čl. 64 st. 1) -/
  sameFactsAsDiscipline : Bool
  inDetention : Bool
  offenceInOffice : Bool
  /-- a prison sentence of at least five years can be pronounced for the offence -/
  fiveYearOffence : Bool
  /-- caught committing an offence so punishable (FBiH čl. 66 tač. 2) -/
  caughtInTheAct : Bool
  /-- evidence, or serious reasons, pointing to the offence (FBiH čl. 66 tač. 3, ŽP čl. 56 st. 2 tač. b) -/
  evidence : Bool
  /-- the last pay paid before the suspension -/
  lastPay : Nat
  /-- the full pay of the employee for the month -/
  fullPay : Nat
  /-- the month's first day, `YYYYMMDD` -/
  day : Nat
  deriving DecidableEq, Repr

/-- ŽP čl. 1 st. 1, 2 and 4: "tijela državne službe" are "županijska i općinska tijela uprave" of the canton; an employee is "osoba postavljena
rješenjem na radno mjesto namještenika …, koja obavlja dopunske i pomoćne poslove". -/
def Situation.CantonalEmployee (s : Situation) : Prop :=
  s.inPosavina = true ∧ (s.body = .cantonal ∨ s.body = .municipal) ∧ s.appointedEmployee = true ∧ s.auxiliaryTasks = true

/-- FBiH čl. 1 and 3: the administrative bodies "Federacije …, kantona, grada i općina", so every value of `Body`; employees are those who do
the tasks of the list of čl. 6 (supplementary and auxiliary tasks). -/
def Situation.FederalLawEmployee (s : Situation) : Prop :=
  s.auxiliaryTasks = true

/-- ŽP čl. 56 st. 3 tač. a, applied to employees by čl. 72: in the suspension of st. 1 and 2, 85 % of the last pay paid. -/
def eightyFivePercent : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "Posavski", rank := .law
      act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
      gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
      article := "čl. 56 st. 3" }
  enacted := 20170726
  scope s := s.CantonalEmployee ∧ s.suspended = true ∧ s.criminalProceedings = true ∧
    (s.inDetention = true ∨ s.fiveYearOffence = true ∨ s.evidence = true ∨ s.offenceInOffice = true) ∧ 20170726 ≤ s.day
  deontic := .duty fun s c => c * 100 = s.lastPay * 85

/-- FBiH čl. 67 st. 1 tač. 1: in the suspension of čl. 65 and 66, the full amount of the pay. -/
def fullAmount : Norm Situation Nat where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 67 st. 1 tač. 1" }
  enacted := 20050816
  scope s := s.FederalLawEmployee ∧ s.suspended = true ∧ s.criminalProceedings = true ∧ s.sameFactsAsDiscipline = true ∧
    (s.offenceInOffice = true ∨ s.inDetention = true ∨ s.fiveYearOffence = true ∨ s.caughtInTheAct = true ∨ s.evidence = true)
  deontic := .duty fun s c => c = s.fullPay

/-- Every suspended employee of Posavina in criminal proceedings on such facts is a case, unless 85 % of the last pay is the full pay. -/
theorem conflict_at (s : Situation) (h : eightyFivePercent.scope s) (hf : s.sameFactsAsDiscipline = true)
    (hd : s.fullPay * 100 ≠ s.lastPay * 85) : GenuineConflictAt eightyFivePercent fullAmount s := by
  obtain ⟨he, hsus, hcp, hg, hday⟩ := h
  have hg' : s.offenceInOffice = true ∨ s.inDetention = true ∨ s.fiveYearOffence = true ∨ s.caughtInTheAct = true ∨ s.evidence = true := by
    rcases hg with h | h | h | h <;> simp [h]
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨he, hsus, hcp, hg, hday⟩,
    Norm.applies_of_no_exceptions rfl ⟨he.2.2.2, hsus, hcp, hf, hg'⟩, ?_⟩,
    unsettled_of_order_ne (by simp [eightyFivePercent, fullAmount]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1 : c * 100 = s.lastPay * 85 := h1
  have h2 : c = s.fullPay := h2
  rw [h2] at h1
  exact hd h1

/-- An employee of a cantonal ministry in Posavina, in detention in criminal proceedings for an offence in office, whose last pay and full pay are 1000 KM. -/
def witness : Situation :=
  { body := .cantonal, inPosavina := true, appointedEmployee := true, auxiliaryTasks := true, suspended := true, criminalProceedings := true,
    sameFactsAsDiscipline := true, inDetention := true, offenceInOffice := true, fiveYearOffence := false, caughtInTheAct := false,
    evidence := true, lastPay := 100000, fullPay := 100000, day := 20260101 }

/-- Both laws order the witness's suspension (ŽP čl. 56 st. 1; FBiH čl. 65 tač. 1 and 2). For the month the one pays 850 KM, the other 1000 KM. -/
theorem conflict : GenuineConflict eightyFivePercent fullAmount :=
  ⟨witness, conflict_at witness (by simp [eightyFivePercent, Situation.CantonalEmployee, witness]) rfl (by decide)⟩

end BihLaw.Findings.Bih1382CrossCheck
