import BihLaw.Defeasible

/-!
# BIH-3964 (rejected): child fully adopted by a stepparent: inheritance rights with the blood relatives end (RS Zakon o nasljeđivanju čl. 4 st. 2) vs all mutual rights with them stay (RS Porodični zakon čl. 185 st. 2)

Formalized in MH-2713 from the corpus text of the Zakon o nasljeđivanju (1/09; čl. 4 never amended) and of the Porodični zakon (17/23; čl. 185 never amended).

Modelling choices.
* **The conditions cross.** Čl. 4 st. 2 speaks of every full adoption, but only of inheritance rights. The exception of čl. 185 st. 2 ('osim kada dijete usvoji maćeha ili očuh …')
  speaks only of an adoption by a stepparent, but of all mutual rights and duties. Neither is narrower, and the later law of the same legal order and rank prevails (`settled`).
* **'Osim kada' as a mere exemption**: if čl. 185 st. 2 only keeps its own rule from the stepparent's case and orders nothing there, nothing collides
  (`no_collision_if_only_exempt`); čl. 4 st. 2 would then apply.
* **The reading not taken**: čl. 185 st. 2 as one rule for every full adoption and every right. Then čl. 4 st. 2 is the special rule and the earlier one, and the conflict is genuine
  (`genuine_if_one_rule`). The stepparent's case is written as a condition ('osim kada'), so it is compared as one.
-/

namespace BihLaw.Findings.Bih3964

/-- Who fully adopts the child (Porodični zakon čl. 181). -/
inductive Adopter where
  /-- 'maćeha ili očuh, odnosno vanbračni partner roditelja djeteta koje se usvaja'. -/
  | stepparent
  /-- Spouses or partners together. -/
  | others
  deriving DecidableEq, Repr

/-- The kind of mutual right between the child and a blood relative. -/
inductive Right where
  | inheritance
  | other
  deriving DecidableEq, Repr

/-- A full adoption ('potpuno usvojenje'), a blood relative of the child, and a mutual right between the two. -/
structure Case where
  adopter : Adopter
  right : Right
  deriving Repr

/-- What the court holds about that right. -/
inductive Holding where
  | ended
  | kept
  deriving DecidableEq, Repr

/-- Zakon o nasljeđivanju čl. 4 st. 2: 'U slučaju potpunog usvojenja prestaju međusobna nasljedna prava usvojenika i njegovih potomaka sa njegovim srodnicima po krvi.'
Condition: the right is one of inheritance. In force 13. 1. 2009 (čl. 173: the eighth day after 5. 1. 2009). -/
def inheritanceEnds : Norm Case Holding :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o nasljeđivanju"
                gazette := "Službeni glasnik Republike Srpske 1/09, 55/09 (Ispravka), 91/16, 28/19 (odluka Ustavnog suda), 82/19"
                article := "čl. 4 st. 2" }
    enacted := 20090113
    scope := fun s => s.right = .inheritance
    deontic := .duty fun _ h => h = .ended }

/-- Porodični zakon čl. 185 st. 2: 'Potpunim usvojenjem prestaju sva međusobna prava i dužnosti između usvojenika i njegovih krvnih srodnika, osim kada dijete usvoji maćeha ili očuh,
odnosno vanbračni partner roditelja djeteta koje se usvaja.' Its exception, read as an order that the rights stay. Condition: a stepparent adopts. In force 1. 9. 2023 (čl. 349). -/
def rightsStay : Norm Case Holding :=
  { source := { jurisdiction := .rs, rank := .law, act := "Porodični zakon"
                gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25"
                article := "čl. 185 st. 2" }
    enacted := 20230901
    scope := fun s => s.adopter = .stepparent
    deontic := .duty fun _ h => h = .kept }

/-- A stepfather fully adopts his wife's child; the mother dies and the court decides whether the child inherits from her. -/
def mother : Case := { adopter := .stepparent, right := .inheritance }

/-- The two rules collide on the mother's estate. -/
theorem collide : Collide rightsStay inheritanceEnds mother :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h, h'⟩ => Holding.noConfusion ((h : _ = Holding.kept).symm.trans h')⟩

/-- The conditions cross: an adoption by two strangers; a stepparent's adoption and a right other than inheritance. -/
theorem conditions_cross : ¬ MoreSpecific inheritanceEnds rightsStay ∧ ¬ MoreSpecific rightsStay inheritanceEnds :=
  ⟨not_moreSpecific_of (t := { mother with adopter := .others }) rfl (fun h => Adopter.noConfusion h),
    not_moreSpecific_of (t := { mother with right := .other }) rfl (fun h => Right.noConfusion h)⟩

/-- *Lex posterior*: the family law prevails, and the child inherits. -/
theorem settled : Settled rightsStay inheritanceEnds := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict rightsStay inheritanceEnds :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Other readings -/

/-- Čl. 185 st. 2 as ending the rights where no stepparent adopts, and silent where one does. -/
def onlyExempt : Norm Case Holding :=
  { rightsStay with
    scope := fun s => s.adopter = .others
    deontic := .duty fun _ h => h = .ended }

/-- Then nothing collides. -/
theorem no_collision_if_only_exempt (s : Case) : ¬ Collide onlyExempt inheritanceEnds s :=
  fun h => h.2.2 .ended ⟨rfl, rfl⟩

/-- Čl. 185 st. 2 as one rule for every full adoption: the rights stay if and only if a stepparent adopts. -/
def oneRule : Norm Case Holding :=
  { rightsStay with
    scope := fun _ => True
    deontic := .duty fun s h => h = .kept ↔ s.adopter = .stepparent }

/-- Then the narrower rule is the earlier one, and the conflict is genuine. -/
theorem genuine_if_one_rule : GenuineConflict oneRule inheritanceEnds :=
  ⟨mother,
   ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h, h'⟩ => Holding.noConfusion (((h : _ = Holding.kept ↔ _).2 rfl).symm.trans h')⟩,
   (unsettled_specialis_posterior (a := inheritanceEnds) (b := oneRule)
     ⟨rfl, rfl, fun _ _ => trivial, { mother with right := .other }, trivial, fun h => Right.noConfusion h⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩).symm⟩

end BihLaw.Findings.Bih3964
