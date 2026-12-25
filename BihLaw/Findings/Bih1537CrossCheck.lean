import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1537, cross-check (MH-1418)

Second formalization, written without reading `BihLaw.Findings.Bih1537` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1418 and the articles in `corpus/`.

**The federal rule.** Zakon o zdravstvenom osiguranju, čl. 43 st. 1: "Naknada plaće u slučajevima iz člana 42. ovog
zakona pripada osiguraniku od prvog dana privremene spriječenosti za rad i dok ta spriječenost traje." čl. 60 st. 2:
"Osiguranik ima pravo na naknadu plaće na teret sredstava kantonalnog zavoda osiguranja … do navršenih 14 mjeseci
neprekidnog trajanja privremene spriječenosti za rad."

**The cantonal rule.** Zakon o plaćama i naknadama korisnika Proračuna ŽZH, čl. 13 st. 2: "Naknada plaće za bolovanje
preko 42 dana iz stavka (1) ovoga članka ostvaruje se po propisu Federacije kojim se uređuje naknada za ovo bolovanje, a
najduže šest mjeseci odnosno do kraja mandata."

**The reference to the federal rule is no yielding clause.** St. 2 sends the compensation to the federal rule and then
('a najduže') sets its own longest duration. Read as leaving the duration to the federal rule too, those words would say
nothing. čl. 31 st. 2 of the same law, for civil servants, has the same reference without a maximum.

**Two doubts of the text, kept as parameters.** (1) 'šest mjeseci odnosno do kraja mandata': for a person with a term of
office, either whichever ends first or the end of the term alone. (2) The six months run from the start of the leave or
from its 43rd day. The conflict is proved on all four readings: the witness is a defence counsel, appointed "bez
ograničenja mandata" (Zakon o Županijskom zavodu za pravnu pomoć, čl. 13 st. 2), more than six months past both days.
-/

namespace BihLaw.Findings.Bih1537CrossCheck

open BihLaw

/-- The persons of čl. 13 st. 1 of the pay law. -/
inductive Office where
  /-- "izabrani dužnosnici" -/
  | elected
  /-- "nositelji izvršnih funkcija": the premier and the ministers -/
  | executive
  /-- "savjetnici" -/
  | adviser
  /-- "pravobranitelj i zamjenik pravobranitelja" -/
  | attorney
  /-- "ravnatelj Županijskog zavoda za pravnu pomoć" -/
  | legalAidDirector
  /-- "branitelj Županijskog zavoda za pravnu pomoć" -/
  | legalAidCounsel
  /-- anybody else -/
  | other
  deriving DecidableEq

/-- Why the person is absent: the cases of čl. 42 st. 1 of the federal law. -/
inductive Cause where
  /-- tač. 1 and 2: own illness or injury, treatment or examination -/
  | illnessOrInjury
  /-- tač. 3 to 5: isolation, accompanying or nursing another person -/
  | isolationOrCare
  deriving DecidableEq

/-- One day of a person's absence from work. -/
structure Situation where
  office : Office
  /-- receives a salary for the office (čl. 19 tač. 3 'ako za taj rad primaju plaću'; not one of the 'neprofesionalci'
  of čl. 13 st. 1) -/
  salaried : Bool
  /-- "u radnom odnosu" (čl. 19 tač. 1; čl. 11 st. 1 of the pay law for officials and advisers) -/
  employed : Bool
  cause : Cause
  /-- "povreda na radu" -/
  injuryAtWork : Bool
  /-- a temporary incapacity found by the chosen doctor or the commission lasts on this day (čl. 43 st. 2, čl. 55) -/
  incapacitated : Bool
  /-- pay or compensation would be due for the day under the labour rules (čl. 42 st. 2 and 3) -/
  payableDay : Bool
  /-- one of the grounds of čl. 45 st. 1 holds -/
  forfeited : Bool
  /-- the leave has passed its 42nd day -/
  past42Days : Bool
  /-- completed months of the uninterrupted leave -/
  monthsOfLeave : Nat
  /-- completed months since the 42nd day of the leave -/
  monthsPast42 : Nat
  /-- appointed or elected for a limited term -/
  hasMandate : Bool
  mandateEnded : Bool
  /-- the claim was started before the pay law entered into force (its čl. 58) -/
  startedBefore : Bool

/-- What the payer does for the day: recognizes and pays the compensation, or not. -/
structure Conduct where
  compensated : Bool

/-- Zakon o zdravstvenom osiguranju of the Federation. -/
def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22"
    article := article }

/-- The ŽZH pay law. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/26"
    article := article }

/-- čl. 43 st. 1 with čl. 60 st. 2. Conditions: an insured person of čl. 19 tač. 1 ("u radnom odnosu") or tač. 3
("izabrana ili imenovana na stalne dužnosti … ako za taj rad primaju plaću"), whom čl. 42 st. 1 gives the compensation;
an incapacity that lasts; a day of čl. 42 st. 2 and 3; fewer than 14 completed months of uninterrupted leave (čl. 60
st. 2). Exceptions: the grounds of čl. 45, and the end of the employment or office (čl. 44: at most 30 days more, or 12
months after an injury at work; left out whole, which only narrows the duty). -/
def federalDuty : Norm Situation Conduct :=
  { source := federalSource "čl. 43 st. 1, čl. 60 st. 2"
    enacted := 19980102
    scope := fun s =>
      (s.employed = true ∨ (s.office ≠ .other ∧ s.salaried = true)) ∧
        s.incapacitated = true ∧ s.payableDay = true ∧ s.monthsOfLeave < 14
    exceptions :=
      [ { source := federalSource "čl. 45", holds := fun s => s.forfeited = true },
        { source := federalSource "čl. 44", holds := fun s => s.mandateEnded = true } ]
    deontic := .duty fun _ c => c.compensated = true }

/-- What 'najduže šest mjeseci odnosno do kraja mandata' means for a person with a term. -/
inductive MandateReading where
  /-- six months, or the end of the term if it comes first -/
  | whicheverFirst
  /-- the end of the term for those who have one, six months for the others -/
  | mandateInstead

/-- From when the six months run. -/
inductive CountReading where
  | fromStart
  | fromDay43

/-- Six months have passed. -/
def sixMonthsPassed : CountReading → Situation → Prop
  | .fromStart, s => 6 ≤ s.monthsOfLeave
  | .fromDay43, s => 6 ≤ s.monthsPast42

/-- The longest duration of čl. 13 st. 2 has run out. -/
def maximumReached : MandateReading → CountReading → Situation → Prop
  | .whicheverFirst, k, s => sixMonthsPassed k s ∨ (s.hasMandate = true ∧ s.mandateEnded = true)
  | .mandateInstead, k, s =>
      (s.hasMandate = false ∧ sixMonthsPassed k s) ∨ (s.hasMandate = true ∧ s.mandateEnded = true)

/-- čl. 13 st. 2: past the maximum the compensation is not given. Conditions: a person of st. 1 (with a salary; for
elected officials and advisers also "u radnom odnosu", čl. 11 st. 1); "bolest ili ozljeda"; a leave "preko 42 dana"; the
maximum reached. Exceptions: st. 3 (injury at work: the full compensation, with no maximum) and čl. 58 (procedures started
before the law). -/
def cantonalMaximum (m : MandateReading) (k : CountReading) : Norm Situation Conduct :=
  { source := cantonSource "čl. 13 st. 2"
    enacted := 20260618
    scope := fun s =>
      s.office ≠ .other ∧ s.salaried = true ∧
        ((s.office = .elected ∨ s.office = .executive ∨ s.office = .adviser) → s.employed = true) ∧
        s.cause = .illnessOrInjury ∧ s.past42Days = true ∧ maximumReached m k s
    exceptions :=
      [ { source := cantonSource "čl. 13 st. 3", holds := fun s => s.injuryAtWork = true },
        { source := cantonSource "čl. 58", holds := fun s => s.startedBefore = true } ]
    deontic := .duty fun _ c => c.compensated = false }

/-- A defence counsel of the legal aid institute, without a term, ill (not from work) for nine months without a break,
seven of them past the 42nd day; the incapacity lasts, no ground of čl. 45 holds. -/
def witness : Situation :=
  { office := .legalAidCounsel, salaried := true, employed := true, cause := .illnessOrInjury
    injuryAtWork := false, incapacitated := true, payableDay := true, forfeited := false
    past42Days := true, monthsOfLeave := 9, monthsPast42 := 7
    hasMandate := false, mandateEnded := false, startedBefore := false }

theorem federal_applies : federalDuty.applies witness := by
  refine ⟨⟨Or.inl rfl, rfl, rfl, by decide⟩, ?_⟩
  intro e he
  simp [federalDuty] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem cantonal_applies (m : MandateReading) (k : CountReading) :
    (cantonalMaximum m k).applies witness := by
  refine ⟨⟨by decide, rfl, fun _ => rfl, rfl, rfl, ?_⟩, ?_⟩
  · cases m <;> cases k <;> simp [maximumReached, sixMonthsPassed, witness]
  · intro e he
    simp [cantonalMaximum] at he
    rcases he with rfl | rfl <;> simp [witness]

/-- On every reading of the maximum: in the tenth month of the counsel's illness the federal law gives the
compensation (the incapacity lasts, 14 months are not completed) and the cantonal law no longer does. The two laws are of
different legal orders and neither yields to the other. -/
theorem conflict_all (m : MandateReading) (k : CountReading) :
    GenuineConflict federalDuty (cantonalMaximum m k) := by
  refine ⟨witness, ⟨federal_applies, cantonal_applies m k, ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have h1' : c.compensated = true := h1
    have h2' : c.compensated = false := h2
    rw [h1'] at h2'
    cases h2'
  · exact unsettled_of_order_ne (by simp [federalDuty, cantonalMaximum, federalSource, cantonSource]) id id

/-- The conflict on the plainest reading. -/
theorem conflict : GenuineConflict federalDuty (cantonalMaximum .whicheverFirst .fromDay43) :=
  conflict_all _ _

end BihLaw.Findings.Bih1537CrossCheck
