import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0933: the period for a candidate's appeal against the Agency's notice of competition results: eight days (KS Zakon o državnoj službi čl. 38 st. 5) and the period of an appeal against a decision (FBiH Zakon o upravnom postupku čl. 220 st. 2, čl. 227 st. 1)

Kanton Sarajevo: Zakon o državnoj službi u Kantonu Sarajevo (ZDS; Službene novine Kantona Sarajevo 31/16, 45/19, 6/25, the
amendments applied in `corpus/`). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99,
61/22, in the unofficial consolidation in `corpus/`). Formalized in MH-891.

* ZDS čl. 38 st. 4: "Agencija objavljuje rezultate javnog konkursa na oglasnoj ploči i pisano obavještava sve kandidate o
  rezultatima koje su postigli."
* ZDS čl. 38 st. 5: "Obavještenje Agencije iz stava (4) ovog člana ima karakter zaključka u upravnom postupku na koji
  kandidati imaju pravo žalbe Odboru za žalbe u roku od osam dana od dana njegovog prijema."
* ZUP čl. 220 st. 1: "Protiv zaključka može se izjaviti posebna žalba samo kad je to ovim ili drugim zakonom izričito
  predviđeno."
* ZUP čl. 220 st. 2: "Žalba se izjavljuje u istom roku, na isti način i istom organu kao i žalba protiv rješenja."
* ZUP čl. 227 st. 1: "Žalba protiv rješenja se podnosi u roku od 15 dana, ako zakonom nije drugačije određeno."

**Both govern.** The ZDS itself gives the notice the character of a conclusion in the administrative procedure and expressly
provides the separate appeal, which is all ZUP čl. 220 asks. The ZUP binds the bodies of the Federation, the cantons and the
municipalities in administrative matters (čl. 1 st. 1).

**The conduct** is the length of the period, in days from the receipt of the notice, that the Appeals Board applies when it
decides whether the appeal is in time (ZUP čl. 236 st. 1).

**Why this is not the open question of BIH-0381, BIH-0396 and BIH-0857.** Those turn on whether a cantonal law is a 'zakon'
that may set another period for the appeal against a *decision* (čl. 227 st. 1). Here that is left open: a period set by
another law for the appeal against a decision in the matter is a field of the situation (`decisionPeriod`), and čl. 220 st. 2
follows it. Čl. 220 st. 2 asks that the period for the conclusion be *the same*. The ZDS sets no other period than 15 days
for a decision: čl. 28 st. 4 gives 15 days, and čl. 39 st. 11 (the decision on appointment) sets none, so čl. 227 st. 1
gives 15. The eight days are for the conclusion only, and čl. 220 st. 2 has no reservation for another law, while st. 1 and
st. 4 of the same article each have one ("ovim ili drugim zakonom").

**Priority.** Two legal orders. No clause of the ZDS gives way. The ZUP gives way on a question of procedure only to a
special *federal* law (čl. 2: "samo izuzetno, posebnim federalnim zakonom"), written as `yields`; a canton may add only rules
"sukladna ovom zakonu" (čl. 1 st. 2). So nothing settles the pair (`unsettled_of_order_ne`).

**Readings not taken.** (1) That the reservation of čl. 227 st. 1 carries over into čl. 220 st. 2, and covers a cantonal law
and a period set for conclusions alone; (2) that čl. 222 st. 2 leaves the period to the cantonal law. On either the ZUP gives
way (`settled_if_zup_yields_to_canton`). Čl. 222 st. 2 speaks of decisions ("prvostepenog rješenja") of cantonal bodies; the
notice is a conclusion of the Agency, a federal body (ZDS čl. 67 st. 1), and st. 3 and 4 show what is left to the law:
whether an appeal lies and which body decides it.
-/

namespace BihLaw.Findings.Bih0933

open BihLaw

/-- What is appealed. -/
inductive Measure where
  /-- the Agency's written notice to a candidate of the results of a public competition (ZDS čl. 38 st. 4) -/
  | resultsNotice
  /-- another conclusion; whether a law expressly provides a separate appeal against it (ZUP čl. 220 st. 1) -/
  | otherConclusion (separateAppeal : Bool)
  /-- a decision ("rješenje") -/
  | decision
  deriving DecidableEq

/-- An appeal the Appeals Board has to decide on. -/
structure Case where
  measure : Measure
  /-- the period, in days, that a law other than the ZUP sets for the appeal against a *decision* in the matter, if one does
  (ZUP čl. 227 st. 1: "ako zakonom nije drugačije određeno") -/
  decisionPeriod : Option Nat

/-- A conclusion: by ZDS čl. 38 st. 5 the notice has that character. -/
def Measure.isConclusion : Measure → Prop
  | .resultsNotice => True
  | .otherConclusion _ => True
  | .decision => False

/-- A law expressly provides a separate appeal: for the notice, ZDS čl. 38 st. 5. -/
def Measure.separatelyAppealable : Measure → Prop
  | .resultsNotice => True
  | .otherConclusion b => b = true
  | .decision => False

/-- How the Board measures the period. -/
structure Timing where
  /-- length of the appeal period in days from the receipt of the measure -/
  period : Nat

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o državnoj službi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZDS čl. 38 st. 5 (quoted above). Condition encoded: the appeal is against the Agency's notice of results. Compliant: a
period of eight days. -/
def eightDays : Norm Case Timing :=
  { source := cantonSrc "čl. 38 st. 5",
    enacted := 20250221,
    scope := fun k => k.measure = .resultsNotice,
    deontic := .duty fun _ t => t.period = 8 }

/-- ZUP čl. 220 st. 2 with st. 1 and čl. 227 st. 1 (quoted above). Conditions encoded: a conclusion, against which a law
expressly provides a separate appeal. Gives way to a special federal law (čl. 2). Compliant: the period of an appeal against
a decision, 15 days unless a law sets another for decisions. -/
def samePeriod : Norm Case Timing :=
  { source := zupSrc "čl. 220 st. 2",
    scope := fun k => k.measure.isConclusion ∧ k.measure.separatelyAppealable,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun k t => t.period = k.decisionPeriod.getD 15 }

/-- A candidate's appeal against the notice; no law sets another period than 15 days for decisions in the matter. -/
def witness : Case := { measure := .resultsNotice, decisionPeriod := none }

/-- The norms collide on every notice of results, unless a law sets eight days for the appeal against decisions too. -/
theorem collide_of (k : Case) (hm : k.measure = .resultsNotice) (hp : k.decisionPeriod.getD 15 ≠ 8) :
    Collide eightDays samePeriod k := by
  refine ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show k.measure.isConclusion ∧ k.measure.separatelyAppealable
    rw [hm]
    exact ⟨trivial, trivial⟩
  · intro t ⟨h1, h2⟩
    have h1' : t.period = 8 := h1
    have h2' : t.period = k.decisionPeriod.getD 15 := h2
    exact hp (h2'.symm.trans h1')

theorem unsettled : ¬ Settled eightDays samePeriod ∧ ¬ Settled samePeriod eightDays :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- The witness in words: a candidate in a public competition for a civil service post in Kanton Sarajevo receives the
Agency's written notice of the results and appeals to the Appeals Board. ZDS čl. 38 st. 5 gives eight days. The same paragraph
makes the notice a conclusion with a separate appeal, for which ZUP čl. 220 st. 2 requires the period of an appeal against a
decision, 15 days. The Board applies one period. Two legal orders; the cantonal norm does not give way, and the ZUP gives way
only to a special federal law. -/
theorem conflict : GenuineConflict eightDays samePeriod :=
  ⟨witness, collide_of witness rfl (by decide), unsettled⟩

/-- An appeal lodged on `day` after the receipt is in time. -/
def inTime (t : Timing) (day : Nat) : Prop := day ≤ t.period

/-- What hangs on it: an appeal on the tenth day is late under the ZDS and in time under the ZUP. -/
theorem tenth_day (t1 t2 : Timing) (h1 : t1.period = 8) (h2 : t2.period = witness.decisionPeriod.getD 15) :
    ¬ inTime t1 10 ∧ inTime t2 10 := by
  have h2' : t2.period = 15 := h2
  unfold inTime
  omega

/-- Control: had a law set eight days for decisions in the matter too, one period would honour both norms. -/
theorem apart_if_decisions_have_eight (k : Case) (h : k.decisionPeriod = some 8) :
    ¬ Collide eightDays samePeriod k := by
  intro ⟨_, _, hc⟩
  refine hc { period := 8 } ⟨rfl, ?_⟩
  show 8 = k.decisionPeriod.getD 15
  rw [h]
  rfl

/-- The readings not taken: the ZUP leaves the period for this appeal to a cantonal law. -/
def samePeriodYielding : Norm Case Timing :=
  { samePeriod with yields := fun src => src.jurisdiction = .canton "Sarajevo" ∧ src.rank = .law }

/-- On those readings the cantonal law is applied and the collision is no defect. -/
theorem settled_if_zup_yields_to_canton : Settled eightDays samePeriodYielding := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  have hne : ¬ SameOrder samePeriodYielding eightDays := fun h => Jurisdiction.noConfusion h
  intro β hp
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hne h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih0933
