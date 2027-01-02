import BihLaw.Defeasible

/-!
# BIH-4193: no amnesty for a prisoner who on leave 'committed a new offence for which the indictment was confirmed' (RS Zakon o amnestiji čl. 5 st. 1 tač. 4) vs nobody may be considered guilty before a final judgment (Ustav Republike Srpske čl. 20 st. 2)

Examined in MH-3674: **no conflict**. The court can honour both norms on either natural reading of tač. 4. This is an inference, no clause.

**The amnesty law** (61/18) čl. 5 st. 1 tač. 4: no right to amnesty have persons 'која су за вријеме издржавања казне затвора користила погодности ван казнено-поправне установе … и која су за то вријеме учинила ново кривично дјело за које је
потврђена оптужница'. Čl. 7: the court decides on the amnesty by a ruling.

**The Constitution** čl. 20 st. 2: 'Niko ne može biti smatran krivim za krivično djelo dok to ne bude utvrđeno pravosnažnom sudskom odlukom.' So also Zakon o krivičnom postupku čl. 3 st. 1.

**Readings of tač. 4** (`Reading`)
* `.indictment`: what has to be shown is the confirmed indictment; 'учинила' only says to which offence and time it refers. The relative clause names the stage the case must have reached, and it would be idle if the court had to establish the offence. Then
  the court refuses the amnesty because of the indictment and says nothing on guilt.
* `.finalJudgment`: the offence and the indictment are two conditions, and an offence is established only by a final judgment. Then tač. 4 does not apply before it.
* `.ownFinding`: the court that decides on the amnesty must itself find, before any judgment, that the person committed the offence. Only here the two collide (`conflict_if_own_finding`). Nothing in tač. 4 asks for such a finding.

**Case law read.** European Court of Human Rights, on Convention čl. 6 st. 2, which has the same content:
* El Kaada v. Germany (2130/10, 12 November 2015), §§ 54, 61 to 63: a clear declaration before a final conviction that a person has committed an offence breaches the presumption, a statement of suspicion does not. There the law let the court revoke a
  suspended sentence only if the person 'commits a criminal offence', so a finding of suspicion was not enough. Tač. 4 differs on this very point: it is content with the indictment.
* Béres and Others v. Hungary (59588/12 and others, 17 January 2017), §§ 29 to 34: the word 'committed' in an amnesty law did not by itself declare anyone guilty.
-/

namespace BihLaw.Findings.Bih4193

open BihLaw

/-- A prisoner who used leave outside the prison, and a new offence said to fall in that time; the prisoner asks for the amnesty. -/
structure Case where
  indictmentConfirmed : Bool
  finalJudgment : Bool
  deriving Repr

/-- The ruling of the court. -/
structure Ruling where
  amnesty : Bool
  /-- the ruling says, or its reasons suppose, that the prisoner is guilty of the new offence -/
  holdsGuilty : Bool
  deriving Repr, DecidableEq

inductive Reading where
  | indictment
  | finalJudgment
  | ownFinding
  deriving Repr, DecidableEq

/-- Čl. 5 st. 1 tač. 4 (quoted above). Compliant: no amnesty; on `.ownFinding` also the finding that the offence was committed. -/
def noAmnesty (r : Reading) : Norm Case Ruling :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o amnestiji", gazette := "Službeni glasnik Republike Srpske 61/18", article := "čl. 5 st. 1 tač. 4" }
    enacted := 20180714
    scope := fun s => s.indictmentConfirmed = true ∧ (r = .finalJudgment → s.finalJudgment = true)
    deontic := .duty fun _ c => c.amnesty = false ∧ (r = .ownFinding → c.holdsGuilty = true) }

/-- Ustav čl. 20 st. 2 (quoted above). Condition: no final judgment. Compliant: the person is not held guilty. -/
def innocence : Norm Case Ruling :=
  { source := { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
                gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11"
                article := "čl. 20 st. 2" }
    scope := fun s => s.finalJudgment = false
    deontic := .duty fun _ c => c.holdsGuilty = false }

/-- On both natural readings no case collides: the court refuses because of the indictment without a word on guilt, or the exclusion waits for the final judgment. -/
theorem not_genuine (r : Reading) (hr : r ≠ .ownFinding) : ¬ GenuineConflict (noAmnesty r) innocence :=
  fun ⟨_, h, _⟩ => h.2.2 ⟨false, false⟩ ⟨⟨rfl, fun h => absurd h hr⟩, rfl⟩

/-- On the second reading the two never even govern one case. -/
theorem no_common_case_if_final_judgment (s : Case) : ¬ ((noAmnesty .finalJudgment).applies s ∧ innocence.applies s) :=
  fun ⟨h, h'⟩ => Bool.noConfusion ((h.1.2 rfl).symm.trans h'.1)

/-- Control, the reading not taken: if the court had to find, before any judgment, that the offence was committed, the two would collide. -/
theorem conflict_if_own_finding : GenuineConflict (noAmnesty .ownFinding) innocence :=
  ⟨⟨true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Reading.noConfusion h⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ hc => Bool.noConfusion ((hc.1.2 rfl).symm.trans hc.2)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4193
