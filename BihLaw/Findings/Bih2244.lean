import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2244: a company's responsible person does not obey a final judgment to reinstate a worker and seriously breaches the worker's rights: three months to three years (čl. 284) vs one to five years (čl. 351 st. 3). Rejected: čl. 284 is special

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1612.

The law: 'Službena ili odgovorna osoba u pravnoj osobi ili samostalni privrednik koji ne postupi po pravomoćnoj odluci kojom je odlučeno o vraćanju radnika na rad,
kaznit će se kaznom zatvora od tri mjeseca do tri godine.' (čl. 284). 'Odgovorna osoba u organu vlasti ili pravnoj osobi ili drugim institucijama u Federaciji koja ne postupi po
pravomoćnoj odluci suda u Federaciji, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 351 st. 1); 'Ako je krivičnim djelom iz st. 1. i 2. ovog člana prouzrokovana
teža povreda prava drugog ili značajna materijalna šteta, učinitelj će se kazniti kaznom zatvora od jedne do pet godina.' (st. 3).

Modelling choices.
* Situation: a responsible person in a legal person does not obey a final judgment of a court in the Federation: the common ground of the two articles. Čl. 284 also reaches
  a self-employed person and a final decision of another body. These are other facts, joined by 'ili' or outside čl. 351, and are compared apart (MH-1247); čl. 351 does not reach them,
  so nothing can collide there. On the common ground every case of čl. 284 is a case of čl. 351 st. 1: one kind of judgment.
* St. 3 of čl. 351 is no offence of its own: it grades 'krivično djelo iz st. 1.' by its consequence. So čl. 351 is one rule with a band that depends on the
  consequence, and čl. 284, strictly narrower than st. 1, displaces it whatever the consequence (as čl. 392 displaces čl. 383, BIH-2261). Čl. 284 has its own single band, for every
  refusal to reinstate; how hard it hits the worker weighs within it (čl. 49).
* Not taken: st. 3 compared alone, as if it did not build on st. 1. Then the conditions would cross, if a refusal to reinstate is not always a serious breach: `conflict_if_st3_alone`.
* 'Teža povreda prava drugog' is an open term: the court decides whether the breach is serious. It judges what the disobedience did to the other person (`Harm`). The rejection
  does not depend on it. The alternative 'značajna materijalna šteta' is not modelled; it would change nothing.
* The result, a milder ceiling for this judgment than for others, is a matter for the legislator, not a contradiction.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month, and the general maximum of 20 years; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person disobeys the same judgment and harms the same worker in the same right.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; specialis does, for čl. 284.
-/

namespace BihLaw.Findings.Bih2244

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- What the disobedience did to the person in whose favour the judgment is. -/
structure Harm where
  /-- Days the person was kept from their right after the judgment had to be obeyed. -/
  daysKeptOut : Nat
  /-- The pay for that time was paid. -/
  paid : Bool

/-- A responsible person in a legal person does not obey a final judgment of a court in the Federation. -/
structure Case where
  /-- The judgment orders the return of a worker to work (čl. 284). -/
  reinstatement : Bool
  harm : Harm

/-- 'Teža povreda prava drugog' (čl. 351 st. 3). -/
def serious : OpenTerm Harm :=
  { term := "teža povreda prava drugog"
    source := kzSource "čl. 351 st. 3"
    decidedBy := "the court that tries the offence"
    why := "the law gives no measure of a serious breach" }

/-- The band of čl. 351 by the consequence: st. 3 (one to five years), st. 1 (a fine or up to three years). -/
def band351 (x : Harm) (p : Punishment) : Prop :=
  (serious.Holds x ∧ prisonFromTo 12 60 p) ∨ (¬ serious.Holds x ∧ fineOrPrisonTo 36 p)

/-- Čl. 351 st. 1 and 3, quoted above. Every situation of the type is a case of st. 1. The court may impose what the band for the consequence allows. -/
def disobedience : Norm Case Punishment :=
  { source := kzSource "čl. 351 st. 1, 3"
    scope := fun _ => True
    deontic := .permission fun s p => band351 s.harm p }

/-- Čl. 284, quoted above. The court must stay within three months to three years. -/
def noReinstatement : Norm Case Punishment :=
  { source := kzSource "čl. 284"
    scope := fun s => s.reinstatement = true
    deontic := .duty fun _ p => prisonFromTo 3 36 p }

/-- Three years out of work without pay. -/
def years : Harm := { daysKeptOut := 1095, paid := false }

/-- Five days late, with full pay. -/
def days : Harm := { daysKeptOut := 5, paid := true }

/-- Witness: a director ignores a judgment to reinstate a worker for three years. -/
def witness : Case := { reinstatement := true, harm := years }

/-- The worker returns five days late with full pay: a refusal that need not be a serious breach. -/
def shortDelay : Case := { reinstatement := true, harm := days }

/-- A judgment on another right, disobeyed as long: čl. 351 only. -/
def otherJudgment : Case := { reinstatement := false, harm := years }

/-- The bands do collide for the witness if the breach is serious: four years are allowed by čl. 351 st. 3 and above the ceiling of čl. 284. -/
theorem collide (h : Determined [serious] years) : Collide disobedience noReinstatement witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    .prison 48, ⟨.inl ⟨h serious (List.mem_singleton.2 rfl), by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- A judgment to reinstate is one kind of judgment: čl. 284 is the special rule and prevails, whatever the consequence. -/
theorem settled : Settled noReinstatement disobedience :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, otherJudgment, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict disobedience noReinstatement :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The reading not taken -/

/-- Čl. 351 st. 3 as a rule of its own, apart from the offence it grades. -/
def serious3Alone : Norm Case Punishment :=
  { source := kzSource "čl. 351 st. 3"
    scope := fun s => serious.Holds s.harm
    deontic := .permission fun _ p => prisonFromTo 12 60 p }

/-- Then the conditions would cross, if the court finds the breach serious after three years and not after five days with full pay, and nothing would order the bands. -/
theorem conflict_if_st3_alone (h : Determined [serious] years) (hd : ¬ serious.Holds days) : GenuineConflict serious3Alone noReinstatement :=
  have hy : serious.Holds years := h serious (List.mem_singleton.2 rfl)
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl hy, Norm.applies_of_no_exceptions rfl rfl,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := otherJudgment) hy (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := shortDelay) rfl hd)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 351. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 351, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := disobedience.source
    scope := disobedience.scope
    deontic := .permission fun s f => f.first = true ∧ band351 s.harm f.punishment }

/-- The band of čl. 284, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := noReinstatement.source
    scope := noReinstatement.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 3 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2244
