import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2233: killing a family member in a provoked rage: one to ten years (čl. 167) vs at least ten years or long-term prison (čl. 166 st. 2 tač. f)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1618.

The law: 'Ko drugoga usmrti namah, doveden bez svoje krivnje u jaku razdraženost ili prepast njegovim napadom, zlostavljanjem ili teškim vrijeđanjem, kaznit će se kaznom zatvora od
jedne do deset godina.' (čl. 167). 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora kaznit će se: … f) ko usmrti člana porodice ili blisku osobu;' (čl. 166 st. 2).

Modelling choices.
* Common question of BIH-2232 and BIH-2233 (MH-1618): does the privileged form (provoked rage) prevail over the aggravated one (a family member)? The act does not say. The privilege
  turns on the offender's state of mind and the victim's own attack, the aggravation on the tie between them; the conditions cross, so *lex specialis* does not order them.
* Čl. 167 is narrower than čl. 166 st. 1 (any killing) and prevails over it. Against st. 2 tač. f, which picks out killings by the victim, it is not.
* Not taken: čl. 167 as an unwritten exception to čl. 166 st. 2. A court may well read it so, as the milder form made for the very state the offender was in; then nothing collides
  (`no_collision_if_privileged_prevails`). The reverse would take the milder form from whoever is attacked at home (`no_collision_if_aggravated_prevails`).
* One killing of one person is one offence: čl. 54 has nothing to join. Were they two, nothing would collide: `no_collision_if_two`.
* 'Najmanje deset godina' ends at 20 years (čl. 43 st. 1). Only a sentence of exactly ten years is in both ranges (`only_ten_years_fits`).
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih2233

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Conduct: the sentence determined for the killing. -/
inductive Sentence where
  /-- 'Kazna zatvora', in months. -/
  | prison (months : Nat)
  /-- 'Kazna dugotrajnog zatvora', in whole years (čl. 43b st. 4). -/
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora': ten to 20 years (čl. 43 st. 1: 'ni duža od 20 godina'), or 21 to 45 (čl. 43b st. 1). -/
def atLeastTenOrLongTerm : Sentence → Prop
  | .prison m => 120 ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

/-- A person intentionally kills another. -/
structure Case where
  /-- The victim is a family member or close person (čl. 2 st. 15, 16). -/
  close : Bool
  /-- Done on the spur of the moment ('namah'). -/
  onTheSpot : Bool
  /-- In strong irritation or fright, brought about without the offender's fault by the victim's attack, ill-treatment or grave insult (čl. 167). -/
  provoked : Bool

/-- čl. 166 st. 2 tač. f, quoted above. Condition encoded: the victim is a family member or close person. The court may impose any sentence of the range. -/
def aggravated : Norm Case Sentence :=
  { source := kzSource "čl. 166 st. 2 tač. f"
    scope := fun s => s.close = true
    deontic := .permission fun _ => atLeastTenOrLongTerm }

/-- 'Kaznom zatvora od jedne do deset godina'. -/
def oneToTen : Sentence → Prop
  | .prison m => 12 ≤ m ∧ m ≤ 120
  | .longTerm _ => False

/-- čl. 167, quoted above. Conditions encoded: a killing on the spur of the moment in a provoked rage or fright. The court must stay within the range. -/
def provokedKilling : Norm Case Sentence :=
  { source := kzSource "čl. 167"
    scope := fun s => s.onTheSpot = true ∧ s.provoked = true
    deontic := .duty fun _ => oneToTen }

/-- Witness: a woman whom her husband has just attacked kills him in a sudden rage. -/
def witness : Case := { close := true, onTheSpot := true, provoked := true }

/-- She does so months later, by plan: čl. 166 st. 2 tač. f only. -/
def planned : Case := { close := true, onTheSpot := false, provoked := false }

/-- The attacker was a stranger: čl. 167 only. -/
def strangerAttacker : Case := { witness with close := false }

/-- The witness in words: the husband attacks his wife, and in a sudden rage she kills him. The victim is a family member, so čl. 166 st. 2 tač. f lets the court impose 15 years; the
killing was provoked and done at once, so čl. 167 forbids more than ten. -/
theorem conflict : GenuineConflict aggravated provokedKilling :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 180, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := planned) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := strangerAttacker) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The one sentence both articles allow. -/
theorem only_ten_years_fits (c : Sentence) (h : atLeastTenOrLongTerm c) (h' : oneToTen c) : c = .prison 120 := by
  cases c with
  | prison m => exact congrArg Sentence.prison (Nat.le_antisymm h'.2 h.1)
  | longTerm _ => exact h'.elim

/-! ## The two ways to order them that the text does not state -/

/-- čl. 166 st. 2 tač. f with an unwritten exception for provoked killings. -/
def aggravatedUnlessProvoked : Norm Case Sentence :=
  { aggravated with
    exceptions := [{ source := kzSource "čl. 167", holds := fun s => s.onTheSpot = true ∧ s.provoked = true }] }

theorem no_collision_if_privileged_prevails (s : Case) : ¬ GenuineConflictAt aggravatedUnlessProvoked provokedKilling s := by
  intro hg
  exact not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, hg.1.2.1.1⟩) hg

/-- čl. 167 with an unwritten exception for family members and close persons. -/
def provokedUnlessClose : Norm Case Sentence :=
  { provokedKilling with
    exceptions := [{ source := kzSource "čl. 166 st. 2 tač. f", holds := fun s => s.close = true }] }

theorem no_collision_if_aggravated_prevails (s : Case) : ¬ GenuineConflictAt aggravated provokedUnlessClose s := by
  intro hg
  exact not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, hg.1.1.1⟩) hg

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Sentence) : Norm Case (Bool × Sentence) :=
  { source := n.source
    scope := n.scope
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true aggravated) (ifTwo false provokedKilling) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2233
