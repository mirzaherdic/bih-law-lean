import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3634: ill-treatment of a child by a parent that harms its psychological integrity: three months to three years (Brčko Krivični zakon čl. 216 st. 2) vs six months to five years as psychological violence (čl. 178a st. 2)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2645.

Modelling choices.
* 'Zlostavi' (čl. 216) and 'zlostavlja' (čl. 178a) are read as the same act. Čl. 178a adds that it harms the victim's psychological
  integrity ('i time naruši njegov psihički integritet'), and names a second way of acting: degrading treatment.
* 'Roditelj, usvojilac, staralac ili drugo lice' (čl. 216 st. 2): the words before 'drugo lice', the title on neglect and st. 1 with its
  'dužnosti zbrinjavanja ili odgoja' point to a person with care of the child; that is the reading of `conflict`. If 'drugo lice' is anyone,
  the conditions still cross (`conflict_if_anyone`): čl. 178a also covers degrading conduct short of ill-treatment.
* The weak point. If 'drugo lice' is anyone and only the ill-treatment is compared, čl. 178a st. 2 has one condition more and prevails
  (`settled_if_anyone_and_ill_treatment_alone`). With the narrow reading that comparison still crosses (`conflict_ill_treatment_alone`).
* One offence described twice: the same tormenting of the same child. The harm to the mind is what čl. 178a adds to it; the reading of two
  offences is `no_collision_if_two`.
* A grievous harm to health (čl. 216 st. 3) is not met by the witness. Where the offender is of the child's family, čl. 218 st. 4 may punish
  the act too (BIH-3632); no words take the case out of čl. 216 or 178a for that. The guardian of a ward in a home (`guardian`) is no family
  member under čl. 2 st. 26 and shows the same conflict without it.
* A range is read as a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not
  collide. 'Do …' starts at 30 days (čl. 43 st. 1), written as one month.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence of `conflict` is above a ceiling.
* Priority: one act, so *posterior* does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3634

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Conduct: the punishment the court fixes for the one act; prison in months (čl. 43 st. 2). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- Who acts. -/
inductive Carer where
  | parent
  | adopter
  | guardian
  /-- another person who has care of the child -/
  | otherCarer
  /-- a person with no care of the child -/
  | stranger
  deriving DecidableEq, Repr

/-- Readings of 'ili drugo lice' (čl. 216 st. 2). -/
inductive Reading where
  /-- another person with care of the child (taken) -/
  | withCare
  | anyone
  deriving DecidableEq, Repr

/-- 'Roditelj, usvojilac, staralac ili drugo lice', on each reading. -/
def Carer.named (r : Reading) (c : Carer) : Prop := r = .anyone ∨ c ≠ .stranger

/-- One person's intended treatment of another. -/
structure Case where
  carer : Carer
  /-- The victim is under 18 (čl. 2 st. 13). -/
  child : Bool
  /-- They ill-treat the victim ('zlostavi', 'zlostavlja'). -/
  illTreats : Bool
  /-- They treat the victim in a way that offends human dignity (čl. 178a st. 1). -/
  degrades : Bool
  /-- The victim's psychological integrity is harmed by it (čl. 178a st. 1). -/
  harm : Bool
  /-- They force the victim to unsuitable or excessive work or to beg, or lead them for gain to conduct harmful to their development
  (čl. 216 st. 2). -/
  exploits : Bool

/-- Čl. 178a st. 2 with st. 1: "Ko zlostavlja drugog ili prema njemu postupa na način kojim se vrijeđa ljudsko dostojanstvo i time naruši
njegov psihički integritet …" and "Ako je djelo iz stava 1 ovog člana učinjeno prema djetetu, učinilac će se kazniti kaznom zatvora od šest
mjeseci do pet godina." Conditions encoded: ill-treatment or degrading treatment; harm to the psychological integrity; a child. The court may
impose any sentence of the range. -/
def psychological : Norm Case Punishment :=
  { source := kzSource "čl. 178a st. 1, st. 2"
    scope := fun s => (s.illTreats = true ∨ s.degrades = true) ∧ s.harm = true ∧ s.child = true
    deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 6 ≤ m ∧ m ≤ 60 }

/-- Čl. 216 st. 2: "Kaznom iz stava 1 ovoga člana kaznit će se roditelj, usvojilac, staralac ili drugo lice koje zlostavi dijete, prisili ga
na rad koji ne odgovara njegovoj životnoj dobi, ili na pretjerani rad, ili na prosjačenje, ili ga iz koristoljublja navodi na ponašanje koje
je štetno za njegov razvoj." St. 1: "… kaznom zatvora od tri mjeseca do tri godine." Conditions encoded: a named person; a child;
ill-treatment or one of the other acts. The court must stay within the range. -/
def illTreatment (r : Reading) : Norm Case Punishment :=
  { source := kzSource "čl. 216 st. 1, st. 2"
    scope := fun s => s.carer.named r ∧ s.child = true ∧ (s.illTreats = true ∨ s.exploits = true)
    deontic := .duty fun _ c => match c with
      | .fine => False
      | .prison m => 3 ≤ m ∧ m ≤ 36 }

/-- Čl. 178a st. 2 as a duty. -/
def mustPsychological : Norm Case Punishment :=
  { psychological with deontic := .duty fun _ c => match c with
      | .fine => False
      | .prison m => 6 ≤ m ∧ m ≤ 60 }

/-- Čl. 216 st. 2 as a permission. -/
def mayIllTreat (r : Reading) : Norm Case Punishment :=
  { illTreatment r with deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 3 ≤ m ∧ m ≤ 36 }

/-- Witness: a mother torments her daughter of nine for months until the child is mentally unwell. -/
def witness : Case :=
  { carer := .parent, child := true, illTreats := true, degrades := true, harm := true, exploits := false }

/-- The child bears it without harm to its psychological integrity: čl. 216 st. 2 only. -/
def noHarm : Case := { witness with harm := false }

/-- A neighbour keeps humiliating the child, short of ill-treatment, and harms it: čl. 178a st. 2 only, on both readings. -/
def strangerDegrades : Case := { witness with carer := .stranger, illTreats := false }

/-- The conflict on each reading of 'drugo lice'. -/
theorem conflict_on_each_reading (r : Reading) : GenuineConflict psychological (illTreatment r) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
      Norm.applies_of_no_exceptions rfl (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
      .prison 48, by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm], by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := strangerDegrades) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]))
      (not_moreSpecific_of (t := noHarm) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The witness in words: a mother torments her daughter of nine for months until the child is mentally unwell. That is ill-treatment of a
child that harms its psychological integrity (čl. 178a st. 2), for which the court may impose four years, and ill-treatment of a child by a
parent (čl. 216 st. 2), for which it may not go above three. -/
theorem conflict : GenuineConflict psychological (illTreatment .withCare) := conflict_on_each_reading .withCare

theorem conflict_if_anyone : GenuineConflict psychological (illTreatment .anyone) := conflict_on_each_reading .anyone

/-- The other direction: čl. 216 st. 2 allows four months, čl. 178a st. 2 starts at six. Supposes no mitigating circumstances. -/
theorem conflict_reverse : GenuineConflict (mayIllTreat .withCare) mustPsychological :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
      Norm.applies_of_no_exceptions rfl (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
      .prison 4, by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm], by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noHarm) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]))
      (not_moreSpecific_of (t := strangerDegrades) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]) (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A guardian torments a ward who lives in a home: both norms collide there too, and the guardian is no family member (čl. 2 st. 26). -/
theorem collide_guardian (r : Reading) : Collide psychological (illTreatment r) { witness with carer := .guardian } :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
    Norm.applies_of_no_exceptions rfl (by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
    .prison 48, by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm], by simp [psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]⟩

/-! ## The ill-treatment compared alone -/

/-- Čl. 178a st. 2, only 'zlostavlja'. -/
def psychologicalByIllTreatment : Norm Case Punishment :=
  { psychological with scope := fun s => s.illTreats = true ∧ s.harm = true ∧ s.child = true }

/-- Čl. 216 st. 2, only 'zlostavi dijete'. -/
def illTreatmentAlone (r : Reading) : Norm Case Punishment :=
  { illTreatment r with scope := fun s => s.carer.named r ∧ s.child = true ∧ s.illTreats = true }

/-- On the narrow reading of 'drugo lice' the conditions cross here too: a stranger, and a child without harm. -/
theorem conflict_ill_treatment_alone : GenuineConflict psychologicalByIllTreatment (illTreatmentAlone .withCare) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
      Norm.applies_of_no_exceptions rfl (by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]),
      .prison 48, by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm], by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with carer := .stranger }) (by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]) (by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]))
      (not_moreSpecific_of (t := noHarm) (by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]) (by simp [psychologicalByIllTreatment, illTreatmentAlone, psychological, illTreatment, mustPsychological, mayIllTreat, Carer.named, witness, strangerDegrades, noHarm]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Not taken: with 'drugo lice' as anyone and only the ill-treatment compared, čl. 178a st. 2 is the narrower rule and prevails. -/
theorem settled_if_anyone_and_ill_treatment_alone :
    Settled psychologicalByIllTreatment (illTreatmentAlone .anyone) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl rfl, h.2.2, h.1⟩, noHarm, ⟨Or.inl rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true psychological) (ifTwo false (illTreatment .withCare)) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3634
