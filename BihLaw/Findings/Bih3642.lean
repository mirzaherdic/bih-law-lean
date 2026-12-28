import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3642: killing in a provoked rage: one to ten years (čl. 164) vs at least ten years or long-term prison for a child (čl. 163 st. 2 tač. 6) or a family member abused before (čl. 218 st. 6)

Krivični zakon Brčko distrikta Bosne i Hercegovine (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2648.

The law: 'Ko drugog liši života na mah, doveden bez svoje krivnje u jaku razdraženost ili prepast njegovim napadom, zlostavljanjem ili teškim vrijeđanjem, kaznit će se kaznom zatvora od
jedne do deset godina.' (čl. 164). 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora kaznit će se: … ko liši života dijete ili žensko lice za koje zna da je trudno.'
(čl. 163 st. 2 tač. 6). 'Ko usmrti člana porodice kojeg je prethodno zlostavljao, kaznit će se kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora.' (čl. 218 st. 6).
'Dijete je lice koje nije navršilo 18 godina života.' (čl. 2 st. 13).

Modelling choices.
* Does the privileged form (provoked rage) prevail over the aggravated ones (the victim)? The act does not say. The privilege turns on the offender's state of mind and the victim's own attack,
  the aggravation on who the victim is; the conditions cross, so *lex specialis* does not order them.
* Not taken: čl. 164 as an unwritten exception to the others. A court may well read it so; then nothing collides (`no_collision_if_privileged_prevails`). The reverse reading also ends the
  collision (`no_collision_if_aggravated_prevails`). For injuries the act settles the point itself: čl. 169 st. 7 names the graver st. 2 and 3, and st. 8 the hatred of st. 4. For killings čl. 164
  names no paragraph. That can be read as a reason not to supply the exception, or as a sign that provocation always counts.
* 'Bez svoje krivnje' concerns this rage. That the offender ill-treated the victim before does not by itself make this attack the offender's fault; if it always did, čl. 164 and čl. 218 st. 6 would never meet
  (`no_collision_if_earlier_abuse_is_fault`). `conflict` rests on the child, where this doubt does not arise; the family member is `conflict_family`.
* Intent must cover that the victim is a child (čl. 35, 37). A mother who kills her child at birth has her own range (čl. 166), written as an exception.
* 'Najmanje deset godina' ends at 20 years (čl. 43 st. 1). Only a sentence of exactly ten years is in both ranges (`only_ten_years_fits`).
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti
  kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the sentence of `conflict` is above a ceiling.
* One offence described twice, or two (čl. 54 st. 1)? The act has no test. Read as one (`docs/method/conflicts.md`, "Two penalty bands for one act"): one intentional killing of one person.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3642

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Conduct: the sentence determined for the killing. -/
inductive Sentence where
  /-- 'Kazna zatvora', in months. -/
  | prison (months : Nat)
  /-- 'Kazna dugotrajnog zatvora', in whole years (čl. 43b tač. 4). -/
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora': ten to 20 years (čl. 43 st. 1: 'ni duža od 20 godina'), or 21 to 45 (čl. 43b tač. 1). -/
def atLeastTenOrLongTerm : Sentence → Prop
  | .prison m => 120 ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

/-- 'Kaznom zatvora od jedne do deset godina'. -/
def oneToTen : Sentence → Prop
  | .prison m => 12 ≤ m ∧ m ≤ 120
  | .longTerm _ => False

/-- A person intentionally kills another. -/
structure Case where
  /-- The victim is under 18 (čl. 2 st. 13), and the offender's intent covers it. -/
  child : Bool
  /-- The victim is a woman the offender knows to be pregnant. -/
  knownPregnant : Bool
  /-- A mother kills her child during or right after birth, while the disturbance caused by the birth lasts (čl. 166). -/
  atBirth : Bool
  /-- The victim is a member of the offender's family (čl. 2 st. 26). -/
  family : Bool
  /-- 'kojeg je prethodno zlostavljao' (čl. 218 st. 6). -/
  abusedBefore : Bool
  /-- 'na mah' (čl. 164). -/
  onTheSpot : Bool
  /-- 'doveden bez svoje krivnje u jaku razdraženost ili prepast njegovim napadom, zlostavljanjem ili teškim vrijeđanjem' (čl. 164). -/
  provoked : Bool

/-- čl. 163 st. 2 tač. 6, quoted above. Condition encoded: the victim is a child or a woman known to be pregnant; čl. 166 is an exception. The court may impose any sentence of the range. -/
def childKilling : Norm Case Sentence :=
  { source := kzSource "čl. 163 st. 2 tač. 6"
    scope := fun s => s.child = true ∨ s.knownPregnant = true
    exceptions := [{ source := kzSource "čl. 166", holds := fun s => s.atBirth = true }]
    deontic := .permission fun _ => atLeastTenOrLongTerm }

/-- čl. 218 st. 6, quoted above. Conditions encoded: the victim is a family member whom the offender ill-treated before. The court may impose any sentence of the range. -/
def abusedFamilyKilling : Norm Case Sentence :=
  { source := kzSource "čl. 218 st. 6"
    scope := fun s => s.family = true ∧ s.abusedBefore = true
    deontic := .permission fun _ => atLeastTenOrLongTerm }

/-- čl. 164, quoted above. Conditions encoded: a killing on the spur of the moment in a provoked rage or fright. The court must stay within the range. -/
def provokedKilling : Norm Case Sentence :=
  { source := kzSource "čl. 164"
    scope := fun s => s.onTheSpot = true ∧ s.provoked = true
    deontic := .duty fun _ => oneToTen }

/-- Witness: a man whom a neighbour's son of 17 attacks with a knife kills him in a sudden rage, knowing his age. -/
def witness : Case :=
  { child := true, knownPregnant := false, atBirth := false, family := false, abusedBefore := false, onTheSpot := true, provoked := true }

/-- A man who used to beat his adult brother is attacked by him, this time without fault, and kills him in a sudden rage. -/
def brother : Case := { witness with child := false, family := true, abusedBefore := true }

/-- The attacker was an adult stranger: čl. 164 only. -/
def adultStranger : Case := { witness with child := false }

/-- The youth is killed by plan, without provocation: čl. 163 st. 2 tač. 6 only. -/
def planned : Case := { witness with onTheSpot := false, provoked := false }

/-- The brother is killed by plan: čl. 218 st. 6 only. -/
def plannedBrother : Case := { brother with onTheSpot := false, provoked := false }

/-- The witness in words: a youth of 17 attacks a man with a knife without any fault of the man, who in a sudden rage kills him, knowing his age. The victim is a child, so čl. 163 st. 2 tač. 6
lets the court impose 15 years; the killing was provoked and done at once, so čl. 164 forbids more than ten. -/
theorem conflict : GenuineConflict childKilling provokedKilling :=
  ⟨witness,
    ⟨⟨Or.inl rfl, by simp [childKilling, witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 180, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := planned) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := adultStranger) ⟨rfl, rfl⟩
        (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same with čl. 218 st. 6: the victim is a brother whom the offender ill-treated before and who attacks this time without the offender's fault. -/
theorem conflict_family : GenuineConflict abusedFamilyKilling provokedKilling :=
  ⟨brother,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 180, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := plannedBrother) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := adultStranger) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The one sentence both ranges allow. -/
theorem only_ten_years_fits (c : Sentence) (h : atLeastTenOrLongTerm c) (h' : oneToTen c) : c = .prison 120 := by
  cases c with
  | prison m => exact congrArg Sentence.prison (Nat.le_antisymm h'.2 h.1)
  | longTerm _ => exact h'.elim

/-! ## The readings the text does not state -/

/-- An aggravated norm with an unwritten exception for provoked killings. -/
def unlessProvoked (n : Norm Case Sentence) : Norm Case Sentence :=
  { n with exceptions := { source := kzSource "čl. 164", holds := fun s => s.onTheSpot = true ∧ s.provoked = true } :: n.exceptions }

/-- If the privileged form prevails, čl. 164 collides with neither provision (nor with any other so limited). -/
theorem no_collision_if_privileged_prevails (n : Norm Case Sentence) (s : Case) : ¬ Collide (unlessProvoked n) provokedKilling s :=
  fun h => h.1.2 _ (List.Mem.head _) h.2.1.1

/-- čl. 164 with an unwritten exception for the victims of an aggravated form. -/
def provokedUnless (n : Norm Case Sentence) : Norm Case Sentence :=
  { provokedKilling with exceptions := [{ source := n.source, holds := n.scope }] }

theorem no_collision_if_aggravated_prevails (n : Norm Case Sentence) (s : Case) : ¬ Collide n (provokedUnless n) s :=
  fun h => h.2.1.2 _ (List.Mem.head _) h.1.1

/-- čl. 164 if whoever ill-treated the victim before were always at fault for the rage. -/
def provokedWithoutEarlierAbuse : Norm Case Sentence :=
  { provokedKilling with scope := fun s => provokedKilling.scope s ∧ s.abusedBefore = false }

/-- On that reading nothing collides with čl. 218 st. 6. -/
theorem no_collision_if_earlier_abuse_is_fault (s : Case) : ¬ Collide abusedFamilyKilling provokedWithoutEarlierAbuse s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Sentence) : Norm Case (Bool × Sentence) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true childKilling) (ifTwo false provokedKilling) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3642
