import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih3548

/-!
# BIH-3549: an interim measure of the Constitutional Court of BiH ordered by its president alone (Pravila čl. 64 st. 2 vs Ustav BiH čl. VI st. 2 tač. a)

Formalized in MH-2437, decided alike with BIH-3548 (the Small Chamber), whose sources and `quorate` it uses.

* Pravila čl. 64 st. 1: 'Ustavni sud može, na vlastitu inicijativu ili na zahtjev podnositelja zahtjeva ili apelanta, odrediti svaku privremenu mjeru za
  koju smatra da je treba donijeti u interesu stranaka ili pravilnog vođenja postupka.' St. 2: 'Izuzetno, predsjednik Ustavnog suda može, u nemogućnosti
  sazivanja sjednice, odrediti privremenu mjeru iz stava (1) ovog člana.' St. 5: a participant may ask only after asking, as the law allows, that the
  enforcement be put off.
* Ustav BiH čl. VI st. 2 tač. a: 'Većina svih članova suda sačinjava kvorum.'

Text: the Rules from the consolidated text 94/14 with 47/23 and 41/24 applied by the project; the Constitution from the Constitutional Court's Bosnian
text, a translation (the English original is not in the corpus).

**Whom the quorum binds** (`Reading`).
* `everyDecision`, taken for the reasons given in BIH-3548. The Rules make the president's measure a decision of the Court like the others: 'Odluka o mjeri
  iz st. (1) i (2) ovog člana' (čl. 64 st. 3), one of the 'Odluke Ustavnog suda' (čl. 57 st. 2 tač. e), binding until the final decision (čl. 64 st. 4); no
  provision has the Court confirm it.
* `sessionsOnly`: the quorum counts who is present at a session, and this order is made because there is none. Nothing then collides
  (`no_collision_if_sessions_only`). This doubt is the president's case only, so the finding is weaker than BIH-3548.
The reading that keeps the quorum for the full Court (BIH-3548) removes this finding too.
-/

namespace BihLaw.Findings.Bih3549

open Bih3548 (rules constitution quorate quorate_iff)

/-- An occasion for an interim measure. -/
structure Occasion where
  sessionPossible : Bool
  /-- The president holds the measure to be in the interest of the parties or of the proceedings. The article makes that opinion itself the condition
  ('za koju smatra'), so it is a fact here and no open term. -/
  heldNeeded : Bool
  /-- On a participant's request (st. 5), otherwise on the Court's own initiative. -/
  onRequest : Bool
  /-- The participant had asked for the enforcement to be put off, as the law allows (st. 5). -/
  stayAskedBefore : Bool
  deriving Repr, DecidableEq

/-- How the order is made. -/
structure Order where
  judges : Nat
  inSession : Bool
  deriving Repr, DecidableEq

/-- Pravila čl. 64 st. 2 with st. 1 and 5 (quoted above). Conditions encoded: no session can be called; the measure is held needed; a request meets
st. 5. Allowed: the president orders it alone, without a session. -/
def presidentAlone : Norm Occasion Order :=
  { source := rules "čl. 64 st. 2"
    scope := fun o => o.sessionPossible = false ∧ o.heldNeeded = true ∧ (o.onRequest = true → o.stayAskedBefore = true)
    deontic := .permission fun _ c => c.judges = 1 ∧ c.inSession = false }

inductive Reading where
  | everyDecision
  | sessionsOnly
  deriving Repr, DecidableEq

/-- Ustav BiH čl. VI st. 2 tač. a (quoted above). No conditions. Compliant: a majority of all nine takes part. -/
def quorum (r : Reading) : Norm Occasion Order :=
  { source := constitution "čl. VI st. 2 tač. a"
    scope := fun _ => True
    deontic := .duty fun _ c => match r with
      | .everyDecision => quorate c.judges
      | .sessionsOnly => c.inSession = true → quorate c.judges }

/-- During the holidays an appellant, whose request to the ordinary court to put off an eviction was refused, asks the Constitutional Court to stop it; no
session can be called. -/
def holidays : Occasion := { sessionPossible := false, heldNeeded := true, onRequest := true, stayAskedBefore := true }

/-- The president stops the eviction alone: allowed by čl. 64 st. 2, below the quorum of the Constitution. -/
theorem conflict : GenuineConflict presidentAlone (quorum .everyDecision) :=
  ⟨holidays, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    { judges := 1, inSession := false }, ⟨rfl, rfl⟩, fun h => absurd ((quorate_iff 1).1 h) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

theorem constitution_superior (r : Reading) : PrevailsBy .superior (quorum r) presidentAlone :=
  ⟨.inl ⟨rfl, by cases r <;> decide⟩, fun h => h⟩

/-- Control: were the quorum a rule on sessions only, an order made without one would not meet it. -/
theorem no_collision_if_sessions_only (o : Occasion) : ¬ Collide presidentAlone (quorum .sessionsOnly) o := by
  rintro ⟨_, _, c, ⟨_, hc⟩, hn⟩
  exact hn fun h => absurd (hc.symm.trans h) (by decide)

end BihLaw.Findings.Bih3549
