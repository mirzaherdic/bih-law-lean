import BihLaw.Defeasible

/-!
# BIH-4215: a rosary of a juvenile in the correctional home: kept only with the head's approval (RS house rules čl. 9 st. 2, 3) vs a right to have and keep it (RS law on children and juveniles čl. 151 st. 1 tač. t)

Formalized in MH-3679.

* **Law** (13/10, 61/13, 68/20) čl. 151 st. 1 tač. t: 'право, ако жели, да учествује у вјерској служби и у вези с тим да посједује и задржи потребне вјерске књиге и предмете за вјероисповиједање'.
* **House rules** (31/12; read from the prison's site, paragraphs cited by position) čl. 9 st. 2 lists what a juvenile may have: 'ортопедска помагала, прибор за личну хигијену, одјећу, обућу, књиге, прибор за писање, спортску одјећу
  и патике, пиџаму, веш, чарапе и марамице, пар рукавица, чашу за воду, породичне фотографије, часовник и прстен'. St. 3: 'По одобрењу руководиоца Одјељења малољетник може код себе задржати и друге ствари.'
  That the list is closed is said in čl. 89 st. 1: 'није дозвољено да држе код себе друге предмете осим оних који су дозвољени чланом [the page lost the number] овог правилника или одобрењем руководиоца Одјељења'.

**The doubts.** *Must the head approve?* The text says 'може … по одобрењу' and gives no ground on which approval is due. If what the law gives counted as approved, nothing would collide (`no_conflict_if_approval_is_formality`).
*Does čl. 60 of the house rules give the right by itself?* It gives the satisfying of religious needs and the use of 'вјерску литературу', and names no objects; read as covering them it would be the same exception.
-/

namespace BihLaw.Findings.Bih4215

/-- A thing a juvenile in the home wants to have with them. Only things that are not dangerous in themselves ('погодни за самоповређивање, напад или бјекство', house rules čl. 9 st. 1) are considered: taking those away is another question. -/
structure Thing where
  /-- on the list of čl. 9 st. 2 -/
  listed : Bool
  /-- the head of the unit has approved it (čl. 9 st. 3) -/
  approved : Bool
  /-- an object the juvenile's religion uses in worship, which the juvenile needs for it ('потребне … предмете за вјероисповиједање') -/
  forWorship : Bool
  /-- the juvenile wishes to take part in worship ('ако жели') -/
  wishes : Bool

/-- Whether the juvenile keeps the thing. -/
abbrev Keeps := Bool

/-- The law (quoted above). Conditions: the juvenile wishes to take part in worship; the object is needed for it. Allowed: keeping it. -/
def worshipRight : Norm Thing Keeps :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
        gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article := "čl. 151 st. 1 tač. t" }
    scope := fun s => s.wishes = true ∧ s.forWorship = true
    deontic := .permission fun _ c => c = true }

/-- House rules čl. 9 st. 2, 3 (quoted above). Conditions: the thing is not on the list; the head has not approved it. Complying: the juvenile does not keep it. -/
def approvalNeeded : Norm Thing Keeps :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом"
        gazette := "Službeni glasnik Republike Srpske 31/12", article := "čl. 9 st. 2, 3" }
    scope := fun s => s.listed = false ∧ s.approved = false
    deontic := .duty fun _ c => c = false }

/-- A rosary used in prayer, which the head has not approved. -/
def rosary : Thing := { listed := false, approved := false, forWorship := true, wishes := true }

/-- A juvenile who takes part in worship keeps a rosary, and the head of the unit has not approved it. The law gives the right to have and keep it; a rosary is not on the list, so under the house rules it may not be kept. The house
rules rank below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict worshipRight approvalNeeded :=
  ⟨rosary, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    true, rfl, Bool.noConfusion⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior worshipRight approvalNeeded :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: religious books are on the list ('књиге'), so they do not collide; nor does an object the head has approved. -/
theorem no_collision_if_listed_or_approved (s : Thing) (h : s.listed = true ∨ s.approved = true) :
    ¬ Collide worshipRight approvalNeeded s := by
  intro hc
  have hs := hc.2.1.1
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans hs.1)
  | inr h => exact Bool.noConfusion (h.symm.trans hs.2)

/-- The house rules read so that an object the law lets the juvenile keep needs no further decision of the head. -/
def approvalFormality : Norm Thing Keeps :=
  { approvalNeeded with exceptions := [{ source := worshipRight.source, holds := worshipRight.scope }] }

/-- Control, the reading not taken: the approval is only a formality for what the law gives. -/
theorem no_conflict_if_approval_is_formality : ¬ GenuineConflict worshipRight approvalFormality :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.Mem.head _) h.1.1.1

end BihLaw.Findings.Bih4215
