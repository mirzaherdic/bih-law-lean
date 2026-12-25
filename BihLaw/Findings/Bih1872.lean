import BihLaw.Defeasible

/-!
# BIH-1872 (rejected): an institution in Zapadnohercegovački kanton that starts work without a final decision that the conditions are met

Zakon o ustanovama (Narodne novine Županije Zapadnohercegovačke 7/98, 21/12, 2/21; the amendments applied in the corpus, no official consolidated text):
* čl. 30, as 2/21 rewrote it: 'Ustanova može početi obavljati određenu djelatnost tek nakon što je upisana u sudski registar i nakon što ispuni sve uvjete
  za obavljanje odnosne djelatnosti propisane posebnim zakonom i drugim propisom.'
* čl. 68 st. 1 item 4: an institution is fined 'ako obavlja djelatnost prije upisa u sudski registar ili prije pribavljanja konačnog rješenja kojim se
  utvrđuje da su ispunjeni tehnički, zdravstveni, ekološki i drugi uvjeti propisani za obavljanje te djelatnosti (članak 30.)'.

Two readings of item 4:
* `literal`: every start without a final decision is an offence, also where no regulation provides for such a decision. A genuine conflict with čl. 30
  (`genuine_if_literal`).
* `breachOfArt30`: the bracket names the provision breached; every item of čl. 68 st. 1 names one ('članak 9. stavak 5.', 'članak 23.', …). Item 4 then
  punishes a start before entry in the register, or before the decision where a special law or other regulation makes it a condition. **Adopted**, as in
  BIH-0166. Such a decision is one of the 'uvjete … propisane posebnim zakonom i drugim propisom' of čl. 30, so nothing collides (`not_genuine`).

Why this reading:
* The words on the decision keep an effect (`still_punishes_missing_decision`): the canton's Zakon o zdravstvenoj zaštiti čl. 52 st. 6 lets a health institution
  start only 'nakon konačnosti rješenja o ispunjavanju propisanih uvjeta', and its Zakon o predškolskom odgoju i naobrazbi čl. 9 and 10 ask for a ruling too.
* Since 2/21 čl. 30 asks for no decision of its own and names no body that would give one. Read literally, item 4 would punish an institution without end
  for lacking a decision that no regulation provides for in its activity.
It is an interpretation, not a proof. Against it: item 4 describes the offence in its own words, and 2/21 left the words on the decision although it touched the item
(čl. 8 st. 2 took 'ustanova' out after 'registar').

If čl. 30 only forbids an earlier start and gives no permission ('tek nakon'), nothing collides on either reading (`no_collision_if_prohibition`).
-/

namespace BihLaw.Findings.Bih1872

/-- An institution about to start an activity. Left out for both provisions alike: activities whose own law provides otherwise on the offences
(čl. 68 st. 1, opening words). -/
structure Institution where
  /-- Entered in the court register. -/
  registered : Bool
  /-- Meets every prescribed condition of fact (premises, staff, equipment, health, environment). -/
  meetsConditions : Bool
  /-- A special law or other regulation makes a final decision that the conditions are met a condition of starting. -/
  decisionPrescribed : Bool
  /-- It has such a final decision. -/
  hasDecision : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | start
  | wait
  deriving DecidableEq, Repr

inductive Reading where
  | literal
  | breachOfArt30
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o ustanovama"
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98, 21/12, 2/21", article }

/-- What čl. 30 asks before the start: entry in the register and all conditions of special laws and other regulations, a prescribed decision among them. -/
def art30Met (s : Institution) : Prop :=
  s.registered = true ∧ s.meetsConditions = true ∧ (s.decisionPrescribed = true → s.hasDecision = true)

/-- Čl. 30 (quoted above), read as a permission. Conditions encoded: every institution; allowed: to start once `art30Met`. In force since 20. 2. 2021
(2/21 čl. 11). -/
def mayStart : Norm Institution Conduct :=
  { source := lawSource "čl. 30"
    enacted := 20210220
    scope := fun _ => True
    deontic := .permission fun s c => c = .start ∧ art30Met s }

/-- Whether item 4 lets the institution start, on each reading of the words on the decision. -/
def notPunished : Reading → Institution → Prop
  | .literal, s => s.registered = true ∧ s.hasDecision = true
  | .breachOfArt30, s => s.registered = true ∧ (s.decisionPrescribed = true → s.hasDecision = true)

/-- Čl. 68 st. 1 item 4 (quoted above). Conditions encoded: every institution. Compliant: no start that the item punishes. The words are those of 7/98,
in force since 24. 6. 1998 (čl. 76). -/
def finedStart (r : Reading) : Norm Institution Conduct :=
  { source := lawSource "čl. 68 st. 1 tač. 4"
    enacted := 19980624
    scope := fun _ => True
    deontic := .duty fun s c => c = .start → notPunished r s }

/-- **BIH-1872 is no conflict** on the adopted reading: whatever start čl. 30 allows, item 4 leaves unpunished. -/
theorem not_genuine : ¬ GenuineConflict mayStart (finedStart .breachOfArt30) := by
  intro ⟨_, ⟨_, _, _, ha, hn⟩, _⟩
  exact hn fun _ => ⟨ha.2.1, ha.2.2.2⟩

/-- On the adopted reading item 4 still punishes the lack of a decision: here an institution that is registered and meets every condition of fact, in an
activity whose law asks for the decision. Čl. 30 does not allow that start either. -/
theorem still_punishes_missing_decision :
    ¬ notPunished .breachOfArt30 ⟨true, true, true, false⟩ ∧ ¬ art30Met ⟨true, true, true, false⟩ :=
  ⟨fun h => Bool.noConfusion (h.2 rfl), fun h => Bool.noConfusion (h.2.2 rfl)⟩

/-- Reading not followed: the literal one. Witness: a registered institution that meets every condition, in an activity for which no regulation provides
for a decision. -/
theorem genuine_if_literal : GenuineConflict mayStart (finedStart .literal) :=
  ⟨⟨true, true, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, .start,
      ⟨rfl, rfl, rfl, fun h => Bool.noConfusion h⟩, fun h => Bool.noConfusion (h rfl).2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 30 read as a prohibition of an earlier start only. -/
def mayNotStartEarlier : Norm Institution Conduct :=
  { mayStart with deontic := .duty fun s c => c = .start → art30Met s }

/-- Then nothing collides on either reading of item 4: an institution that waits meets both. -/
theorem no_collision_if_prohibition (r : Reading) (s : Institution) : ¬ Collide mayNotStartEarlier (finedStart r) s :=
  fun h => h.2.2 .wait ⟨fun hc => Conduct.noConfusion hc, fun hc => Conduct.noConfusion hc⟩

end BihLaw.Findings.Bih1872
