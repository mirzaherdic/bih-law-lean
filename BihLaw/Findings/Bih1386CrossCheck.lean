import BihLaw.Defeasible

/-!
# BIH-1386, cross-check (MH-1325)

Second formalization, written without reading `BihLaw.Findings.Bih1386` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1325 and the texts in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(the cantonal law, ŽP) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 48: "Državnom službeniku prestaje radni odnos … u sljedećim slučajevima: … h) ako je pravomoćno osuđen na izdržavanje kazne zatvora u
trajanju dužem od šest mjeseca - danom stupanja na izdržavanje kazne" ('mjeseca' as printed). Čl. 72 applies the provisions on "prestanak radnog odnosa" and on "dužnosti i prava" to
employees, "ako ovim Zakonom nije drugačije propisano"; chapter III has no other rule on prison. The article lists the cases, and čl. 18 tač. a gives the right "na stalni
radni odnos do stjecanja uvjeta za mirovinu, osim ako ovim Zakonom nije drugačije utvrđeno": without a ground in this law employment does not end.

**The federal law.** Čl. 70 st. 1 tač. 9 (as 103/21 wrote it): "ako je osuđen za krivično djelo i zbog izdržavanja kazne zatvora mora biti odsutan sa rada duže od tri
mjeseca - na dan stupanja na izvršenje kazne zatvora".

**Condition.** The laws differ for a sentence of at most six months that keeps the employee from work for more than three, when no other cantonal ground holds
(`no_clash_over_six_months`: above six months both end the employment). The cantonal law measures the sentence, the federal law the absence.

**Priority.** Two legal orders. Neither law gives way to the other in this matter: FBiH čl. 79 orders the cantons to repeal their own laws on
the employment of employees, and the ŽP law has no clause on federal law. So no reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1386CrossCheck

open BihLaw

/-- The body of the civil service in which the person works. -/
inductive Body where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- An employee convicted by a court. Durations in months. -/
structure Situation where
  body : Body
  /-- the body is one of Županija Posavska or of a municipality in it -/
  inPosavina : Bool
  /-- appointed by a decision to an employee's post -/
  appointedEmployee : Bool
  /-- does supplementary tasks of the basic activity or auxiliary tasks (ŽP čl. 1 st. 4, FBiH čl. 3 and 6) -/
  auxiliaryTasks : Bool
  /-- convicted of a criminal offence -/
  convicted : Bool
  /-- the conviction is final (pravomoćno) -/
  finalConviction : Bool
  /-- the length of the prison sentence -/
  sentenceMonths : Nat
  /-- how long the employee must be absent from work to serve it -/
  absenceMonths : Nat
  /-- the day on which the employee begins to serve the sentence has come -/
  servingBegins : Bool
  /-- another ground of the cantonal law holds: čl. 48 tač. a to g and i to l (with čl. 72), an unsatisfactory trial (čl. 68 st. 4), the exam not
  passed (čl. 69 st. 4), redundancy (čl. 41) -/
  otherCantonalGround : Bool
  day : Nat
  deriving DecidableEq, Repr

/-- The conduct: `true` when the employment ends on that day, `false` when it continues. -/
abbrev Ended := Bool

/-- ŽP čl. 1 st. 1, 2 and 4: "tijela državne službe" are "županijska i općinska tijela uprave" of the canton; an employee is "osoba postavljena
rješenjem na radno mjesto namještenika …, koja obavlja dopunske i pomoćne poslove". -/
def Situation.CantonalEmployee (s : Situation) : Prop :=
  s.inPosavina = true ∧ (s.body = .cantonal ∨ s.body = .municipal) ∧ s.appointedEmployee = true ∧ s.auxiliaryTasks = true

/-- FBiH čl. 1 and 3: the administrative bodies "Federacije …, kantona, grada i općina", so every value of `Body`; employees are those who do
the tasks of the list of čl. 6 (supplementary and auxiliary tasks). -/
def Situation.FederalLawEmployee (s : Situation) : Prop :=
  s.auxiliaryTasks = true

/-- ŽP čl. 48 tač. h. -/
def Situation.CantonalPrisonGround (s : Situation) : Prop :=
  s.finalConviction = true ∧ 6 < s.sentenceMonths ∧ s.servingBegins = true

/-- ŽP čl. 48 (tač. h) with čl. 18 tač. a and 72: employment ends in the cases of the law and in no other. -/
def endsOverSixMonths : Norm Situation Ended where
  source :=
    { jurisdiction := .canton "Posavski", rank := .law
      act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
      gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
      article := "čl. 48 tač. h" }
  enacted := 20131128
  scope s := s.CantonalEmployee ∧ 20131128 ≤ s.day
  deontic := .duty fun s c => c = true ↔ s.CantonalPrisonGround ∨ s.otherCantonalGround = true

/-- FBiH čl. 70 st. 1 tač. 9: convicted, and absent for more than three months to serve the sentence, employment ends when serving begins. -/
def endsOverThreeMonths : Norm Situation Ended where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 70 st. 1 tač. 9" }
  enacted := 20211230
  scope s := s.FederalLawEmployee ∧ s.convicted = true ∧ 3 < s.absenceMonths ∧ s.servingBegins = true ∧ 20211230 ≤ s.day
  deontic := .duty fun _ c => c = true

/-- Every employee of Posavina who begins to serve at most six months, absent for more than three, without another cantonal ground, is a case. -/
theorem conflict_at (s : Situation) (h : s.CantonalEmployee) (hf : endsOverThreeMonths.scope s) (hm : s.sentenceMonths ≤ 6)
    (ho : s.otherCantonalGround = false) : GenuineConflictAt endsOverSixMonths endsOverThreeMonths s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨h, Nat.le_trans (by decide) hf.2.2.2.2⟩, Norm.applies_of_no_exceptions rfl hf, ?_⟩,
    unsettled_of_order_ne (by simp [endsOverSixMonths, endsOverThreeMonths]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1 : c = true ↔ s.CantonalPrisonGround ∨ s.otherCantonalGround = true := h1
  rcases h1.1 h2 with h | h
  · exact Nat.not_lt.2 hm h.2.1
  · rw [ho] at h
    cases h

/-- Where the cantonal ground holds, both laws end the employment: no clash. -/
theorem no_clash_over_six_months (s : Situation) (h : s.CantonalPrisonGround) :
    ¬ Deontic.Clash endsOverSixMonths.deontic endsOverThreeMonths.deontic s := by
  intro hc
  exact hc true ⟨⟨fun _ => Or.inl h, fun _ => rfl⟩, rfl⟩

/-- An employee of a cantonal ministry in Posavina, finally sentenced to five months of prison, who begins to serve them. -/
def witness : Situation :=
  { body := .cantonal, inPosavina := true, appointedEmployee := true, auxiliaryTasks := true, convicted := true, finalConviction := true,
    sentenceMonths := 5, absenceMonths := 5, servingBegins := true, otherCantonalGround := false, day := 20260101 }

/-- The federal law ends the witness's employment on the day serving begins (absence over three months); under the cantonal law it continues, for the
sentence is not over six months and no other case holds. -/
theorem conflict : GenuineConflict endsOverSixMonths endsOverThreeMonths :=
  ⟨witness, conflict_at witness (by simp [Situation.CantonalEmployee, witness])
    (by simp [endsOverThreeMonths, Situation.FederalLawEmployee, witness]) (by decide) rfl⟩

end BihLaw.Findings.Bih1386CrossCheck
