import BihLaw.Defeasible

/-!
# BIH-3533, cross-check (MH-2560)

Second formalization, written without reading `BihLaw.Findings.Bih3533` or the finding's explanation
(`docs/method/cross-check.md`). Krivični zakonik Republike Srpske:

* čl. 126: "Ko drugog liši života na mah doveden bez svoje krivice u jaku razdraženost napadom, teškim zlostavljanjem ili
  teškim vrijeđanjem od strane ubijenog, kazniće se kaznom zatvora od dvije do dvanaest godina."
* čl. 125 st. 1: "Kaznom zatvora najmanje deset godina ili kaznom doživotnog zatvora kazniće se: … 7) ko liši života
  dijete ili žensko lice za koje zna da je trudna".
* čl. 125 st. 1 tač. 6 (two or more victims) says "a ne radi se o ubistvu na mah, ubistvu djeteta pri porođaju ili …"; tač. 7
  has no such words, so the text itself does not take a killing in rage out of tač. 7.
* čl. 52 st. 1: the court sets the sentence "u granicama koje su zakonom propisane za to krivično djelo"; čl. 46 st. 1: prison
  is at most thirty years; čl. 53, 54: below the prescribed minimum only on grounds of mitigation (to seven years here).

**Reading.** That the milder offence absorbs the graver one when rage and pregnancy meet is a doctrine, not a clause of the
code; the two articles' conditions cross (neither is narrower), so *lex specialis* does not decide. Rage and provocation are
facts the court finds; the witness is provoked by an attack, which needs no measure of gravity.
-/

namespace BihLaw.Findings.Bih3533CrossCheck

open BihLaw

/-- An intentional killing of one other person. -/
structure Killing where
  /-- the victim is under eighteen (čl. 123 st. 1 tač. 7) -/
  victimChild : Bool
  /-- the victim is a pregnant woman -/
  victimPregnant : Bool
  /-- the killer knows she is pregnant -/
  knowsPregnant : Bool
  /-- done "na mah", in "jaka razdraženost" -/
  inRage : Bool
  /-- the killer was brought to it "bez svoje krivice" -/
  withoutOwnFault : Bool
  /-- by an attack, grave abuse or grave insult from the person killed -/
  provokedByVictim : Bool
  /-- a mother killing her child during or right after birth, under its influence (čl. 127) -/
  atBirth : Bool
  /-- a ground of čl. 53 on which the court goes below the prescribed minimum -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The sentence, prison in months or life. -/
inductive Sentence where
  | prison (months : Nat)
  | life
  deriving Repr, DecidableEq

def code (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- čl. 126 with čl. 52 st. 1: the court may impose any sentence from two to twelve years. -/
def rage : Norm Killing Sentence where
  source := code "čl. 126"
  scope s := s.inRage = true ∧ s.withoutOwnFault = true ∧ s.provokedByVictim = true
  deontic := .permission fun _ c => ∃ m, c = .prison m ∧ 24 ≤ m ∧ m ≤ 144

/-- čl. 125 st. 1 tač. 7: at least ten years (at most thirty, čl. 46 st. 1) or life. čl. 127 and čl. 53, 54 are kept as
exceptions. -/
def aggravated : Norm Killing Sentence where
  source := code "čl. 125 st. 1 tač. 7"
  scope s := s.victimChild = true ∨ (s.victimPregnant = true ∧ s.knowsPregnant = true)
  exceptions := [{ source := code "čl. 127", holds := fun s => s.atBirth = true },
    { source := code "čl. 53, 54", holds := fun s => s.mitigated = true }]
  deontic := .duty fun _ c => c = .life ∨ ∃ m, c = .prison m ∧ 120 ≤ m ∧ m ≤ 360

/-- A man attacked by a woman he knows to be pregnant kills her at once in the strong rage the attack caused, without fault
of his own; no ground of mitigation. -/
def witness : Killing :=
  { victimChild := false, victimPregnant := true, knowsPregnant := true, inRage := true, withoutOwnFault := true,
    provokedByVictim := true, atBirth := false, mitigated := false }

theorem unsettled : ¬ Settled rage aggravated ∧ ¬ Settled aggravated rage :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with victimPregnant := false }) (by simp [rage, witness])
      (by simp [aggravated, witness]))
    (not_moreSpecific_of (t := { witness with inRage := false }) (by simp [aggravated, witness]) (by simp [rage, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both articles cover the witness. Five years is within čl. 126 and below the ten years čl. 125 requires. -/
theorem conflict : GenuineConflict rage aggravated :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [rage, witness]),
      ⟨by simp [aggravated, witness], by simp [aggravated, witness]⟩,
      .prison 60, ⟨60, rfl, by decide, by decide⟩, by
        intro h
        rcases h with h | ⟨m, hm, hmin, _⟩
        · cases h
        · cases hm; omega⟩,
    unsettled⟩

end BihLaw.Findings.Bih3533CrossCheck
