import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3493: seriously threatening a judge with an attack and so hindering them in their duty: one to eight years (čl. 339 st. 1) vs one to five years (čl. 339 st. 2)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2470.

The law: 'Ko napadne ili ozbiljno prijeti da će napasti sudiju ili javnog tužioca u vezi sa vršenjem sudijske ili tužilačke dužnosti, kazniće se kaznom zatvora od jedne do osam godina.' (čl. 339 st. 1). 'Ko
primjenom sile, prijetnjom upotrebe sile ili na drugi način ometa ili spriječi sudiju ili javnog tužioca u vršenju sudijske ili tužilačke dužnosti, kazniće se kaznom zatvora od jedne do pet godina.' (st. 2).

Modelling choices.
* 'Ozbiljno prijeti' is an open term. A threat to attack a person is a threat to use force against them, so the same words meet st. 2 when they hinder the judge.
* The conditions cross: st. 1 asks for no hindering; st. 2 for no attack on the judge, since the force or threat can be aimed at others, and 'na drugi način' covers hindering without either. 'Ili na drugi način' makes the
  acts before it ways of the last one, so st. 2 is one class, compared whole. If only threats against the judge were compared, st. 2 would be the narrower and prevail, with its lower ceiling
  (`settled_if_only_attack_or_threat`): whoever stops the court by the threat would be punished more mildly than one who fails. That is no ground to supply the priority; nor is there one for the graver
  paragraph (`no_collision_if_graver_takes`).
* One offence or two? Two would need each description to take in a harm the other leaves out. St. 2 adds the hindered duty. The threatened person is not left out of it: it names the threat of force. Both stand in one article under
  one heading, both tie the act to the judge's duty, and st. 3 and 4 grade 'djela iz st. 1. i 2.' together. So it is read as one offence described twice. If two, `no_collision_if_two`; that is the main objection.
* The graver forms of st. 3 and 4 (grievous injury, threat of murder, weapon, group, death) are left out of the situation for both norms alike.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it. One act, so čl. 57 st. 5 (a continued offence, half
  above the ceiling) does not reach it.
-/

namespace BihLaw.Findings.Bih3493

/-- Conduct: the main punishment determined for the act; prison in months. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prisonBand (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Someone acts against a judge or public prosecutor in connection with their duty, without the grounds of st. 3 and 4. -/
structure Case where
  /-- They attack the judge (st. 1 'napadne'). -/
  attacks : Bool
  /-- They threaten to attack the judge (st. 1). -/
  threatensAttack : Bool
  /-- The judge is hindered or prevented in the performance of the duty by the act, in any way (st. 2). -/
  hindered : Bool

/-- 'Ozbiljno prijeti' (st. 1). -/
def serious : OpenTerm Case :=
  { term := "ozbiljno prijeti", source := kzSource "čl. 339 st. 1", decidedBy := "the court trying the case"
    why := "the code does not say when a threat is serious" }

/-- St. 1: the court may impose one to eight years. -/
def attack : Norm Case Punishment :=
  { source := kzSource "čl. 339 st. 1"
    scope := fun s => s.attacks = true ∨ (s.threatensAttack = true ∧ serious.Holds s)
    deontic := .permission fun _ p => prisonBand 12 96 p }

/-- St. 2, by force, a threat of force 'ili na drugi način': the court must stay within one to five years. -/
def hindering : Norm Case Punishment :=
  { source := kzSource "čl. 339 st. 2"
    scope := fun s => s.hindered = true
    deontic := .duty fun _ p => prisonBand 12 60 p }

/-- Witness: a party threatens in the courtroom to beat the judge, and the hearing has to be broken off. -/
def witness : Case := { attacks := false, threatensAttack := true, hindered := true }

/-- A person attacks a judge over a past judgment; no work is hindered: st. 1 only. -/
def pastJudgment : Case := { attacks := true, threatensAttack := false, hindered := false }

/-- A person locks the courtroom so that the judge cannot hold the hearing: st. 2 only. -/
def lockedRoom : Case := { attacks := false, threatensAttack := false, hindered := true }

theorem not_narrower : ¬ MoreSpecific attack hindering ∧ ¬ MoreSpecific hindering attack :=
  ⟨not_moreSpecific_of (t := pastJudgment) (Or.inl rfl) (fun h => Bool.noConfusion h),
    not_moreSpecific_of (t := lockedRoom) rfl (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.1))⟩

/-- The witness in words: a party threatens in the courtroom to beat the judge because of how the hearing is led, and it has to be broken off. If the court finds the threat serious, it is a threat of attack (st. 1), and by a
threat of force the judge is hindered in the duty (st. 2). Seven years are within the band of st. 1 and above the ceiling of st. 2, five years. -/
theorem conflict (h : Determined [serious] witness) : GenuineConflict attack hindering :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, h _ (by simp)⟩), Norm.applies_of_no_exceptions rfl rfl,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same if the judge is attacked and not only threatened; then no open term is needed. -/
theorem conflict_attack : GenuineConflict attack hindering :=
  ⟨{ witness with attacks := true },
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl rfl,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2 (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- St. 2 looked at only for attacks and serious threats of attack on the judge. -/
def hinderingByAttack : Norm Case Punishment :=
  { hindering with scope := fun s => attack.scope s ∧ s.hindered = true }

/-- Then st. 2 would be the special rule, with the lower ceiling. -/
theorem settled_if_only_attack_or_threat : Settled hinderingByAttack attack :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, pastJudgment, Or.inl rfl, fun h => Bool.noConfusion h.2⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 if the graver paragraph took every case it describes. -/
def hinderingIfGraverTakes : Norm Case Punishment :=
  { hindering with exceptions := [{ source := kzSource "čl. 339 st. 1", holds := attack.scope }] }

theorem no_collision_if_graver_takes (s : Case) : ¬ Collide attack hinderingIfGraverTakes s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 339 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 339 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := attack.source, scope := attack.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonBand 12 96 f.punishment }

/-- The band of čl. 339 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := hindering.source, scope := hindering.scope
    deontic := .duty fun _ f => f.first = false → prisonBand 12 60 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3493
