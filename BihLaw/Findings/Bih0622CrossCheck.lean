import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0622, cross-check (MH-717)

Second formalization, written without reading `BihLaw.Findings.Bih0622` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-717 and the text in `corpus/fbih/zakon-o-sumama/`
(Zakon o šumama, Službene novine Federacije BiH 20/02, 29/03, 37/04; the text as published with 29/03 and 37/04
applied by the project, not an official consolidation; neither amendment touches čl. 67).

**The text**, čl. 67 (chapter 9, "Nadzor nad sprovođenjem ovog zakona"):

* st. 1: a forestry inspector who finds a regulation not or wrongly applied "donijet će rješenje kojim će
  naložiti otklanjanje utvrđenih nepravilnosti".
* st. 2: "Protiv rješenja federalnog šumarskog inspektora i federalnog graničnog šumarskog inspektora može se
  izjaviti žalba federalnom ministru u roku od osam dana od dana prijema rješenja."
* st. 3: "Rješenje o žalbi iz stava 2. ovog člana je konačno i protiv njega nije dopuštena žalba, ali se može
  pokrenuti upravni spor kod Vrhovnog suda Federacije Bosne i Hercegovine."
* st. 4: "Žalba na rješenje iz stava 3. ovog člana ne odlaže izvršenje rješenja."
* st. 5: "Protiv rješenja kantonalnog šumarskog inspektora može se izjaviti žalba Federalnom ministarstvu u roku
  od osam dana od dana prijema rješenja."
* st. 6: "Žalba na rješenje iz stava 5. ovog člana ne odlaže izvršenje rješenja."
* st. 7: the inspector and the appeal body may stay execution on the appellant's showing of danger to life or
  health or considerable damage.

**The dead rule.** st. 4's condition: an appeal ('žalba') against the decision 'iz stava 3.', the one rješenje
st. 3 speaks of, the federal minister's decision on the appeal of st. 2. The situation is the decision an appeal
is lodged against (`Decision`: the federal inspectors' decisions of st. 1–2, the decision on their appeal of st.
3, the cantonal inspector's decision of st. 1 and 5, the Federal Ministry's decision on that appeal, and any other
decision outside čl. 67). Whether the law gives an appeal against each is the article's own words
(`Decision.appealAllowed`): st. 2 and st. 5 give one ('može se izjaviti žalba'), st. 3 refuses one against its
decision ('protiv njega nije dopuštena žalba'). So the condition needs the decision of st. 3 and an appeal the law
allows against it, and no situation has both (`defect`).

**Readings.**

* *'Žalba' is the remedy the law gives*, as the article uses the word: st. 2 and 5 grant it, st. 3 says there is
  none ('nije dopuštena žalba') and points to the administrative dispute instead. A paper called an appeal and
  filed anyway against a final decision is not a 'žalba na rješenje' with legal effect: it would be dismissed
  as not allowed, and the decision of st. 3 is final ('konačno') and enforceable without st. 4. On the other
  reading, a filed paper whatever its admissibility (`St4Literal`, `literal_live`), the condition is met and the
  rule is not dead but empty of effect; this module does not take it, and the claim does not either ("there is no
  appeal against the decision of st. 3").
* *The administrative dispute is no 'žalba'.* st. 3 itself sets the two apart ('nije dopuštena žalba, ali se
  može pokrenuti upravni spor'), so st. 4 cannot be read as about the suit.
* *What was meant.* st. 5 and 6 pair a decision open to appeal with the rule that the appeal does not stay
  execution; st. 4 read 'iz stava 2.' would do the same for the federal inspectors (`repaired_live`). The defect
  does not rest on this.
* *Unclear whether 'iz stava 3.' could be another decision.* St. 3 names one rješenje, the decision on the appeal
  of st. 2; nothing else in it is a decision.
-/

namespace BihLaw.Findings.Bih0622CrossCheck

open BihLaw

/-- The decision an appeal is lodged against. -/
inductive Decision where
  /-- st. 1–2: a decision of the federal forestry inspector or the federal border forestry inspector -/
  | federalInspector
  /-- st. 3: "Rješenje o žalbi iz stava 2. ovog člana", the federal minister's decision on that appeal -/
  | onFederalAppeal
  /-- st. 1 and 5: a decision of the cantonal forestry inspector -/
  | cantonalInspector
  /-- the Federal Ministry's decision on the appeal of st. 5 (čl. 67 says nothing more of it) -/
  | onCantonalAppeal
  /-- any decision outside čl. 67 -/
  | other
  deriving DecidableEq, Repr

/-- The paragraph of čl. 67 whose decision it is, as the article refers to them ('rješenje iz stava N.'). -/
def Decision.paragraph : Decision → Option Nat
  | .federalInspector => some 2
  | .onFederalAppeal => some 3
  | .cantonalInspector => some 5
  | .onCantonalAppeal => none
  | .other => none

/-- Whether čl. 67 gives an appeal against the decision: st. 2 ('može se izjaviti žalba federalnom ministru'),
st. 3 ('protiv njega nije dopuštena žalba'), st. 5 ('može se izjaviti žalba Federalnom ministarstvu'). Decisions
the article says nothing of are left open (`true`); they play no part. -/
def Decision.appealAllowed : Decision → Bool
  | .federalInspector => true
  | .onFederalAppeal => false
  | .cantonalInspector => true
  | .onCantonalAppeal => true
  | .other => true

/-- What st. 4 says of the appeal: the decision appealed against may be executed meanwhile. -/
structure Execution where
  executedPendingAppeal : Bool

def zs (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o šumama",
    gazette := "Službene novine Federacije BiH 20/02, 29/03, 37/04", article }

/-- čl. 67 st. 4: "Žalba na rješenje iz stava 3. ovog člana ne odlaže izvršenje rješenja." Conditions: an
appeal the law gives ('žalba'), against the decision of st. 3. -/
def st4 : Norm Decision Execution :=
  { source := zs "čl. 67 st. 4"
    scope := fun d => d.paragraph = some 3 ∧ d.appealAllowed = true
    deontic := .permission fun _ e => e.executedPendingAppeal = true }

/-- The decision of st. 3 is the decision on the appeal of st. 2, and st. 3 allows no appeal against it: no
situation meets st. 4's condition. -/
theorem defect : DeadRule st4 := by
  intro d ⟨hp, ha⟩
  cases d <;> simp [Decision.paragraph, Decision.appealAllowed] at hp ha

/-- The other reading of 'žalba' (any paper so called, filed whether allowed or not): the condition is the
decision of st. 3 alone. Not the reading taken. -/
def St4Literal : Norm Decision Execution :=
  { st4 with scope := fun d => d.paragraph = some 3 }

theorem literal_live : ¬ DeadRule St4Literal :=
  not_deadRule_of_scope (s := Decision.onFederalAppeal) rfl

/-- The repaired st. 4, citing st. 2 (the federal inspectors' decisions, open to appeal), as st. 6 cites st. 5. -/
def repaired : Norm Decision Execution :=
  { st4 with scope := fun d => d.paragraph = some 2 ∧ d.appealAllowed = true }

theorem repaired_live : ¬ DeadRule repaired :=
  not_deadRule_of_scope (s := Decision.federalInspector) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0622CrossCheck
