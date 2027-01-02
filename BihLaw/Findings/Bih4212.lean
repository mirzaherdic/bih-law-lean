import BihLaw.Defeasible

/-!
# BIH-4212: twenty days of additional absence in summer for group A (RS house rules of the correctional home 31/12 čl. 109 st. 2 tač. д), and up to 15 days (RS law on children and juveniles in criminal proceedings čl. 152 st. 1 tač. д)

Formalized in MH-3678.

* **House rules** čl. 109 st. 2: to juveniles of group A 'могу се одобрити … д) коришћење додатног одсуства у трајању од најдуже 30 дана у кругу породице за вријеме трајања школског распуста или годишњег одмора, и то најдуже 20
  дана у љетном периоду по завршетку школске године, и најдуже десет дана у зимском периоду … Ова врста додатног одсуства може бити подијељена у више дијелова.'
* **House rules** čl. 104 st. 1 tač. д: 'додатна одсуства из Одјељења до 15 дана'.
* **Law** čl. 152 st. 1: 'Малољетнику који се добро влада и залаже на раду руководилац установе васпитно-поправног дома може додијелити слиједеће погодности: … д) додатна одсуства из установе васпитно-поправног дома до 15 дана.'

**Readings**, each a parameter with a control for the other side:
* `Limit`: the 15 days are the most for all additional absence of the break, or for each absence by itself ('додатна одсуства', plural). The conflict is proved on both, since čl. 109 lets the 20 days be split and does not
  ask for it; on the second a split meets both (`split_meets_law_per_absence`).
* `Name`: the absence of čl. 109 is the additional absence of tač. д (taken: the same name), or another benefit 'у складу с посебним правилником' (law čl. 152 st. 3) or the annual leave of čl. 151 st. 1 tač. о (18 to 30 days) under
  another name. On the second nothing collides (`no_collision_if_other_benefit`).
* `Clause`: house rules čl. 102 st. 2 ('Малољетници могу користити погодности у складу са Законом') repeats the order of ranks (taken: čl. 109 itself names the 20 days), or it cuts them to what the law allows
  (`no_collision_if_within_law`).
Within the house rules čl. 109 is the narrower rule beside čl. 104 and prevails (`settled_within_rules`), so the finding is about the law only.
-/

namespace BihLaw.Findings.Bih4212

open BihLaw

inductive Group where
  | p | a | b | c | d
  deriving Repr, DecidableEq

inductive Season where
  | summerBreak
  | winterBreak
  | other
  deriving Repr, DecidableEq

/-- A juvenile in the correctional home to whom absence is being granted. -/
structure Juvenile where
  /-- The classification group (house rules čl. 100). -/
  group : Group
  season : Season
  /-- 'који се добро влада и залаже на раду' (law čl. 152 st. 1). -/
  behavesAndWorks : Bool
  deriving Repr

/-- The additional absence granted for the season. -/
structure Absence where
  /-- all days together -/
  total : Nat
  /-- the longest single absence -/
  longest : Nat
  deriving Repr

inductive Limit where
  | allTogether
  | eachAbsence
  deriving Repr, DecidableEq

inductive Name where
  | additionalAbsence
  | otherBenefit
  deriving Repr, DecidableEq

inductive Clause where
  | repeatsHierarchy
  | boundsRule
  deriving Repr, DecidableEq

/-- The house rules of the correctional home (a bylaw). Read from the page of the prison in Banja Luka, not from the gazette page; paragraphs are counted by position. -/
def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом",
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The law on children and juveniles in criminal proceedings, 13/10 with 61/13 and 68/20 applied in this project. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- At most 15 days, counted as `l` says. -/
def Within15 (l : Limit) (c : Absence) : Prop :=
  match l with
  | .allTogether => c.total ≤ 15
  | .eachAbsence => c.longest ≤ 15

/-- Law čl. 152 st. 1 tač. д (quoted above). Conditions encoded: a juvenile who behaves well and works hard is granted additional absence, and the absence is of that kind. Complying: no more than 15 days. -/
def upTo15 (n : Name) (l : Limit) : Norm Juvenile Absence :=
  { source := law "čl. 152 st. 1"
    scope := fun s => s.behavesAndWorks = true ∧ n = .additionalAbsence
    deontic := .duty fun _ c => Within15 l c }

/-- House rules čl. 109 st. 2 tač. д, the summer limit (quoted above). Conditions encoded: group A; the summer break after the school year. Allowed: up to 20 days, in one piece or in several. -/
def summer20 (cl : Clause) (l : Limit) : Norm Juvenile Absence :=
  { source := rules "čl. 109 st. 2"
    scope := fun s => s.group = .a ∧ s.season = .summerBreak
    deontic := .permission fun _ c => c.longest ≤ c.total ∧ c.total ≤ 20 ∧ (cl = .boundsRule → Within15 l c) }

/-- House rules čl. 104 st. 1 tač. д: additional absence up to 15 days, for every group. -/
def rules15 (l : Limit) : Norm Juvenile Absence :=
  { source := rules "čl. 104 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => Within15 l c }

/-- A juvenile of group A, who behaves well and works hard, is given twenty days at home in one piece after the school year. The house rules allow it; the law's additional absence ends at 15 days, whether these are counted for
all absences or for each. The house rules rank below the law, so no reconciling rule decides. -/
theorem conflict (l : Limit) : GenuineConflict (summer20 .repeatsHierarchy l) (upTo15 .additionalAbsence l) := by
  refine ⟨⟨.a, .summerBreak, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨20, 20⟩, ⟨by decide, by decide, fun h => Clause.noConfusion h⟩, ?_⟩, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩
  cases l
  · exact fun h => absurd (show 20 ≤ 15 from h) (by decide)
  · exact fun h => absurd (show 20 ≤ 15 from h) (by decide)

/-- The law is the norm to apply. -/
theorem law_prevails (l : Limit) : PrevailsBy .superior (upTo15 .additionalAbsence l) (summer20 .repeatsHierarchy l) :=
  ⟨.inl ⟨rfl, show Rank.Above .law .bylaw by decide⟩, id⟩

/-- Control: counted for each absence, twenty days split into fifteen and five meet both. -/
theorem split_meets_law_per_absence : Within15 .eachAbsence ⟨20, 15⟩ ∧ ¬ Within15 .allTogether ⟨20, 15⟩ :=
  ⟨Nat.le_refl 15, fun h => absurd (show 20 ≤ 15 from h) (by decide)⟩

/-- Control: if the absence of čl. 109 is another benefit or annual leave, the law's 15 days do not reach it. -/
theorem no_collision_if_other_benefit (cl : Clause) (l : Limit) (s : Juvenile) : ¬ Collide (summer20 cl l) (upTo15 .otherBenefit l) s :=
  fun hc => Name.noConfusion hc.2.1.1.2

/-- Control: if čl. 102 st. 2 cuts the absence to what the law allows, nothing collides. -/
theorem no_collision_if_within_law (n : Name) (l : Limit) (s : Juvenile) : ¬ Collide (summer20 .boundsRule l) (upTo15 n l) s :=
  fun ⟨_, _, _, hp, hn⟩ => hn (hp.2.2 rfl)

/-- Within the house rules čl. 109 is strictly narrower than čl. 104 and prevails. -/
theorem settled_within_rules (cl : Clause) (l : Limit) : Settled (summer20 cl l) (rules15 l) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.b, .summerBreak, true⟩, trivial, fun h => Group.noConfusion h.1⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

end BihLaw.Findings.Bih4212
