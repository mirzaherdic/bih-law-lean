import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3533: killing a pregnant woman in a provoked rage: two to twelve years (čl. 126) vs at least ten years or life imprisonment (čl. 125 st. 1 tač. 7)

Krivični zakonik Republike Srpske (64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, composed in corpus/rs/krivicni-zakonik-republike-srpske).
Formalized in MH-2473.

The law: 'Ko drugog liši života na mah doveden bez svoje krivice u jaku razdraženost napadom, teškim zlostavljanjem ili teškim vrijeđanjem od strane ubijenog, kazniće se kaznom zatvora
od dvije do dvanaest godina.' (čl. 126). 'Kaznom zatvora najmanje deset godina ili kaznom doživotnog zatvora kazniće se: … 7) ko liši života dijete ili žensko lice za koje zna da je
trudna' (čl. 125 st. 1).

Modelling choices.
* Does the privileged form (provoked rage) prevail over the aggravated one (who the victim is)? The code does not say. The privilege turns on the offender's state and the victim's own
  attack, the aggravation on the victim; the conditions cross, so *lex specialis* does not order them. Čl. 126 is narrower than čl. 124 st. 1 (any killing) and prevails over that.
* Tač. 6 of the same list (two or more victims) says 'a ne radi se o ubistvu na mah, ubistvu djeteta pri porođaju ili ubistvu učinjenom pod posebno olakšavajućim okolnostima'. The list
  thus writes the exception where it wants it, and tač. 7 is silent: taken here as a reason not to supply one. A court may draw the opposite conclusion, that tač. 6 only shows
  how the privileged forms always stand; then nothing collides (`no_collision_if_privileged_prevails`). This is the main doubt.
* The reverse unwritten exception would take the milder form from whoever is attacked by a pregnant woman (`no_collision_if_aggravated_prevails`).
* Čl. 127 (a mother who kills her child at birth) lies wholly inside tač. 7 and is the special rule: an exception of tač. 7. The witness is no such case.
* One killing of one person is one offence, so čl. 56 st. 1 has nothing to join. Were they two, nothing would collide: `no_collision_if_two`.
* 'Najmanje deset godina' ends at thirty years (čl. 46 st. 1). Sentences of ten to twelve years are in both bands (`overlap`).
* A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 52 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti
  kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3533

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Conduct: the sentence determined for the killing. -/
inductive Sentence where
  /-- 'Kazna zatvora', in months. -/
  | prison (months : Nat)
  /-- 'Kazna doživotnog zatvora'. -/
  | life
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora najmanje deset godina ili kaznom doživotnog zatvora': ten to thirty years (čl. 46 st. 1), or life. -/
def atLeastTenOrLife : Sentence → Prop
  | .prison m => 120 ≤ m ∧ m ≤ 360
  | .life => True

/-- 'Kaznom zatvora od dvije do dvanaest godina'. -/
def twoToTwelve : Sentence → Prop
  | .prison m => 24 ≤ m ∧ m ≤ 144
  | .life => False

/-- A person intentionally kills one other person. -/
structure Case where
  /-- The victim is a child: under eighteen (čl. 123 st. 1 tač. 7). -/
  child : Bool
  /-- The victim is a pregnant woman. -/
  pregnant : Bool
  /-- The offender knows that she is pregnant. -/
  knows : Bool
  /-- Done on the spur of the moment ('na mah'). -/
  onTheSpot : Bool
  /-- In strong irritation ('jaku razdraženost'). -/
  enraged : Bool
  /-- Brought about by the victim's attack, grave ill-treatment or grave insult. -/
  byVictim : Bool
  /-- The offender is to blame for being brought into that state. -/
  ownFault : Bool
  /-- A mother kills her child during or right after birth, under the influence of the state it caused (čl. 127). -/
  atBirth : Bool
  deriving Repr

/-- čl. 125 st. 1 tač. 7, quoted above. Conditions: the victim is a child, or a woman whom the offender knows to be pregnant. Exception: čl. 127. The court may impose any sentence of the band. -/
def aggravated : Norm Case Sentence :=
  { source := kzSource "čl. 125 st. 1 tač. 7"
    scope := fun s => s.child = true ∨ (s.pregnant = true ∧ s.knows = true)
    exceptions := [{ source := kzSource "čl. 127", holds := fun s => s.atBirth = true }]
    deontic := .permission fun _ => atLeastTenOrLife }

/-- čl. 126, quoted above. Conditions: on the spur of the moment, in strong irritation, caused by the victim, without the offender's fault. The court must stay within the band. -/
def provokedKilling : Norm Case Sentence :=
  { source := kzSource "čl. 126"
    scope := fun s => s.onTheSpot = true ∧ s.enraged = true ∧ s.byVictim = true ∧ s.ownFault = false
    deontic := .duty fun _ => twoToTwelve }

/-- Witness: a pregnant neighbour attacks a man with a knife; in the rage this causes he kills her, knowing that she is pregnant. -/
def witness : Case :=
  { child := false, pregnant := true, knows := true, onTheSpot := true, enraged := true, byVictim := true, ownFault := false, atBirth := false }

/-- He kills her by plan: tač. 7 only. -/
def planned : Case := { witness with onTheSpot := false, enraged := false, byVictim := false }

/-- The attacker was not pregnant: čl. 126 only. -/
def ordinaryAttacker : Case := { witness with pregnant := false, knows := false }

theorem aggravated_applies : aggravated.applies witness :=
  ⟨Or.inr ⟨rfl, rfl⟩, by
    intro e he h
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h⟩

theorem unsettled : ¬ Settled aggravated provokedKilling ∧ ¬ Settled provokedKilling aggravated :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := planned) (Or.inr ⟨rfl, rfl⟩) (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := ordinaryAttacker) ⟨rfl, rfl, rfl, rfl⟩ (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.1)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a pregnant neighbour attacks a man with a knife through no fault of his, and in a sudden rage he kills her, knowing that she is pregnant. Tač. 7 lets the court impose
fifteen years; the killing was provoked and done at once, so čl. 126 forbids more than twelve. -/
theorem conflict : GenuineConflict aggravated provokedKilling :=
  ⟨witness,
    ⟨aggravated_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, .prison 180, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- The bands differ at the lower end too: five years is in the band of čl. 126 and not in that of tač. 7. -/
theorem five_years_only_provoked : twoToTwelve (.prison 60) ∧ ¬ atLeastTenOrLife (.prison 60) :=
  ⟨⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The sentences in both bands: ten to twelve years. -/
theorem overlap (c : Sentence) : (atLeastTenOrLife c ∧ twoToTwelve c) ↔ ∃ m, c = .prison m ∧ 120 ≤ m ∧ m ≤ 144 := by
  cases c with
  | life => exact ⟨fun h => h.2.elim, fun ⟨_, h, _⟩ => Sentence.noConfusion h⟩
  | prison m =>
    constructor
    · intro h; exact ⟨m, rfl, h.1.1, h.2.2⟩
    · intro ⟨n, h, h1, h2⟩
      cases h
      exact ⟨⟨h1, by omega⟩, ⟨by omega, h2⟩⟩

/-! ## The two ways to order them that the text does not state -/

/-- Tač. 7 with the exception that tač. 6 writes out and tač. 7 does not. -/
def aggravatedUnlessProvoked : Norm Case Sentence :=
  { aggravated with exceptions := [{ source := kzSource "čl. 126", holds := provokedKilling.scope }] }

theorem no_collision_if_privileged_prevails (s : Case) : ¬ Collide aggravatedUnlessProvoked provokedKilling s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- čl. 126 with an unwritten exception for the victims of tač. 7. -/
def provokedUnlessProtected : Norm Case Sentence :=
  { provokedKilling with exceptions := [{ source := kzSource "čl. 125 st. 1 tač. 7", holds := aggravated.scope }] }

theorem no_collision_if_aggravated_prevails (s : Case) : ¬ Collide aggravated provokedUnlessProtected s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Sentence) : Norm Case (Bool × Sentence) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true aggravated) (ifTwo false provokedKilling) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3533
