import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0964, cross-check (MH-1198)

Second formalization, written without reading `BihLaw.Findings.Bih0964` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1198 and the text in
`corpus/canton-10/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji/`
(1/14 with 5/16, 1/22 and 10/22 applied) and `corpus/fbih/zakon-o-upravnom-postupku/`.

**The text.** čl. 66 st. 1 tač. b: employment ends "kada navrši 65 godina života bez obzira na godine mirovinskog
staža, odnosno kada navrši 40 godina mirovinskog staža bez obzira na godine života- na dan dostave pravomoćnog
rješenja o prestanku radnog odnosa zbog ispunjenja navedenih uvjeta". čl. 67 st. 1: the head of the body issues the
decision, after the Agency's opinion. čl. 67 st. 2: the servant may appeal within 15 days; "Žalba odlaže izvršenje
rješenja izuzev slučajeva prestanka radnog odnosa iz članka 66. stavak (1) točka b) ovog Zakona."

**When a decision is 'pravomoćno'.** ZUP čl. 13: "Rješenje protiv koga se ne može izjaviti žalba niti pokrenuti
upravni spor (pravomoćno rješenje)". A decision under appeal is therefore not yet 'pravomoćno', and the law itself
keeps the word apart from 'konačno' (čl. 66 st. 1 tač. f, čl. 67 st. 3).

**When it is executed.** ZUP čl. 267 st. 2 tač. 3: a first-instance decision becomes executable "dostavom stranci, ako
žalba ne odgađa izvršenje"; st. 4 adds the period the decision leaves, or 15 days. What the decision orders is the end
of the employment, so executing it despite the appeal means that the employment ends by then. The period is a field
(`complianceDays`), so the result does not rest on how st. 4 is read for such a decision.

**Same scope.** Under ZUP čl. 267 st. 2 tač. 3 the decision is executable from delivery because of the kind of case,
whether or not an appeal is then filed; so čl. 67 st. 2 governs every decision under tač. b, as čl. 66 does, and is
not a narrower rule for those who appeal. It is worded as an exception to the suspensive effect, not to the day set in
čl. 66, and neither article gives way to the other. Without an appeal the two days may also differ
(`collide_iff`); the claim's case is the one with an appeal.

**Other provisions checked.** čl. 28 st. 5 (an appeal suspends unless this law says otherwise) leaves the point to
čl. 67. Zakon o upravnim sporovima (FBiH 9/05) čl. 17: a lawsuit does not prevent execution, but the body or the court
may postpone it on request: an exception to the second norm. čl. 1 st. 2 and čl. 112: municipal servants are covered
unless a special law says otherwise; employees ('namještenici', čl. 98) are outside the claim.
-/

namespace BihLaw.Findings.Bih0964CrossCheck

open BihLaw BihLaw.Patterns

/-- One civil servant and the decision ending their employment. Days are counted from one common day 0. -/
structure Situation where
  /-- "državni službenik" in a body of the civil service the law covers (čl. 1, čl. 112) -/
  civilServantUnderThisLaw : Bool
  /-- "65 godina života" -/
  ageYears : Nat
  /-- "40 godina mirovinskog staža" -/
  pensionServiceYears : Nat
  /-- čl. 67 st. 1: the head issued the decision, for tač. b, after the Agency's opinion -/
  decisionIssuedForTacB : Bool
  /-- day the first-instance decision was delivered to the servant -/
  firstDelivery : Nat
  /-- days left for compliance after delivery (ZUP čl. 267 st. 4) -/
  complianceDays : Nat
  /-- day the decision on the appeal was delivered, when an appeal was filed in time -/
  appealDecisionDelivery : Option Nat
  /-- day the 'pravomoćno' decision was delivered -/
  finalDelivery : Nat
  /-- execution was postponed on request (Zakon o upravnim sporovima čl. 17 st. 2 to 4) -/
  executionPostponed : Bool
  deriving DecidableEq, Repr

/-- The day the employment ends. -/
abbrev Conduct := Nat

def act : String :=
  "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := act
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article }

/-- The case of čl. 66 st. 1 tač. b with the decision of čl. 67 st. 1: 65 years of age ("bez obzira na godine
mirovinskog staža") or 40 years of pensionable service ("bez obzira na godine života"). -/
def TacB (s : Situation) : Prop :=
  s.civilServantUnderThisLaw = true ∧ (65 ≤ s.ageYears ∨ 40 ≤ s.pensionServiceYears) ∧
    s.decisionIssuedForTacB = true

/-- The last day by which a decision whose execution the appeal does not delay is executed. -/
def executableDay (s : Situation) : Nat := s.firstDelivery + s.complianceDays

/-- čl. 66 st. 1 tač. b: the employment ends "na dan dostave pravomoćnog rješenja". -/
def endsWhenFinal : Norm Situation Conduct :=
  { source := src "čl. 66 st. 1 tač. b"
    enacted := 20140121
    scope := TacB
    deontic := .duty fun s c => c = s.finalDelivery }

/-- The power to postpone execution in an administrative dispute. -/
def postponement : Exception Situation :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima"
        gazette := "Službene novine Federacije BiH 9/05", article := "čl. 17 st. 2, 3 i 4" }
    holds := fun s => s.executionPostponed = true }

/-- čl. 67 st. 2: "Žalba odlaže izvršenje rješenja izuzev slučajeva prestanka radnog odnosa iz članka 66. stavak (1)
točka b)", with ZUP čl. 267 st. 2 tač. 3 and st. 4: the employment ends from delivery on, and at the latest when the
period for compliance is over. -/
def endsDespiteAppeal : Norm Situation Conduct :=
  { source := src "čl. 67 st. 2"
    enacted := 20140121
    scope := TacB
    exceptions := [postponement]
    deontic := .duty fun s c => s.firstDelivery ≤ c ∧ c ≤ executableDay s }

theorem unsettled :
    ¬ Settled endsWhenFinal endsDespiteAppeal ∧ ¬ Settled endsDespiteAppeal endsWhenFinal :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Without a postponement, the two collide in a case of tač. b exactly when the final decision is delivered outside
the days in which the first one is executed. -/
theorem collide_iff (s : Situation) (hs : TacB s) (hp : s.executionPostponed = false) :
    Collide endsWhenFinal endsDespiteAppeal s ↔
      ¬ (s.firstDelivery ≤ s.finalDelivery ∧ s.finalDelivery ≤ executableDay s) := by
  constructor
  · intro h hd
    exact h.2.2 s.finalDelivery ⟨rfl, hd⟩
  · intro h
    refine ⟨Norm.applies_of_no_exceptions rfl hs, ⟨hs, ?_⟩, ?_⟩
    · intro e he hh
      cases List.mem_singleton.mp he
      exact Bool.false_ne_true (hp.symm.trans hh)
    · intro c hc
      have he : c = s.finalDelivery := hc.1
      subst he
      exact h hc.2

/-- The claim's class of cases: whenever an appeal is decided after the first decision became executable, and the
decision becomes 'pravomoćno' no earlier than that (ZUP čl. 13), the two articles collide. -/
theorem collide_of_appeal (s : Situation) (hs : TacB s) (hp : s.executionPostponed = false) {d : Nat}
    (_ : s.appealDecisionDelivery = some d) (hd : executableDay s < d) (hf : d ≤ s.finalDelivery) :
    GenuineConflictAt endsWhenFinal endsDespiteAppeal s :=
  ⟨(collide_iff s hs hp).2 (fun h => Nat.not_le.mpr (Nat.lt_of_lt_of_le hd hf) h.2), unsettled⟩

/-- A civil servant aged 65 with 30 years of service gets the decision on day 0 and appeals within 15 days; the
Appeals Board's refusal is delivered on day 60, and the decision that can no longer be challenged on day 95. -/
def witness : Situation :=
  { civilServantUnderThisLaw := true, ageYears := 65, pensionServiceYears := 30, decisionIssuedForTacB := true
    firstDelivery := 0, complianceDays := 15, appealDecisionDelivery := some 60, finalDelivery := 95
    executionPostponed := false }

/-- In the witness čl. 66 st. 1 tač. b keeps the servant employed until day 95, when the 'pravomoćno' decision is
delivered; čl. 67 st. 2 has the first decision executed despite the appeal, so the employment ends by day 15 even with
the longest period of ZUP čl. 267 st. 4. No day meets both; one law, the same cases, no clause on priority. -/
theorem conflict : GenuineConflict endsWhenFinal endsDespiteAppeal :=
  ⟨witness, collide_of_appeal witness ⟨rfl, Or.inl (by decide), rfl⟩ rfl rfl (by decide) (by decide)⟩

/-- The same for 40 years of service at any age. -/
theorem conflict_by_service :
    GenuineConflictAt endsWhenFinal endsDespiteAppeal
      { witness with ageYears := 60, pensionServiceYears := 40 } :=
  collide_of_appeal _ ⟨rfl, Or.inr (by decide), rfl⟩ rfl rfl (by decide) (by decide)

/-- Control: where execution was postponed, čl. 67 st. 2 no longer demands the earlier day. -/
theorem no_collide_if_postponed (s : Situation) (h : s.executionPostponed = true) :
    ¬ Collide endsWhenFinal endsDespiteAppeal s :=
  not_collide_of_defeated_right ⟨postponement, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0964CrossCheck
