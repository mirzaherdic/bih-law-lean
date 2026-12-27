import BihLaw.Defeasible

/-!
# BIH-3915: does an executive director who is not the general director represent the joint-stock company when its acts are silent?

Republika Srpska, Закон о привредним друштвима, Službeni glasnik Republike Srpske 127/08 to 45/25. Formalized in MH-2602.

* čl. 313 st. 2 (as written by 100/11 čl. 34): 'Извршни директори воде послове друштва и законски су заступници друштва, осим ако је оснивачким актом или статутом одређено да
  само поједини извршни директори заступају друштво.'
* čl. 314 st. 5 (127/08): 'Акционарско друштво поред генералног директора могу заступати и други чланови управног одбора, односно извршног одбора ако је тако одређено
  оснивачким актом друштва.'
* čl. 313 st. 5: with more than two executive directors 'формира се извршни одбор'; čl. 314 st. 2: its president is the general director.
* čl. 314 st. 4: the general director represents the company 'без посебне пуномоћи'. St. 6 calls the persons 'из ст. 4. и 5.' those who represent it, and does not name čl. 313.
* čl. 180: the founding act need not say who represents the company, so silence is lawful.

**Reading.** 'Могу заступати … ако је тако одређено' is read as a condition: without the provision in the founding act the others may not represent. Were it only one more way to
become a representative, nothing would collide (`no_collision_if_enabling_only`), but then the condition would do nothing for an executive director.

**Priority.** One act, so *posterior* orders nothing. The conditions cross: čl. 313 st. 2 covers executive directors, the general director included; čl. 314 st. 5 covers members of the
two boards, the non-executive members of the board of directors included, and not the general director. Neither has a clause on priority.
-/

namespace BihLaw.Findings.Bih3915

open BihLaw

/-- A person in a joint-stock company, and what the company's acts say about representation. -/
structure Person where
  /-- 'извршни директор' (čl. 313) -/
  executiveDirector : Bool
  /-- 'генерални директор' (čl. 313 st. 3, čl. 314) -/
  generalDirector : Bool
  /-- member of the 'управни одбор' -/
  onBoardOfDirectors : Bool
  /-- member of the 'извршни одбор' -/
  onExecutiveBoard : Bool
  /-- the founding act or the statute provides that only some executive directors represent the company, and this person is not one of them -/
  limitedToOthers : Bool
  /-- the founding act provides that this member represents the company (čl. 314 st. 5) -/
  foundingActProvides : Bool
  deriving Repr

inductive Conduct where
  | represents
  | doesNotRepresent
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

/-- The words of čl. 313 st. 2 from 'осим ако'. -/
def onlySome : Exception Person :=
  { source := lawSource "čl. 313 st. 2", holds := fun p => p.limitedToOthers = true }

/-- čl. 313 st. 2 (quoted above): every executive director is a legal representative and so may represent the company. -/
def everyExecutiveDirector : Norm Person Conduct :=
  { source := lawSource "čl. 313 st. 2"
    enacted := 20090108
    scope := fun p => p.executiveDirector = true
    exceptions := [onlySome]
    deontic := .permission fun _ _ => True }

/-- čl. 314 st. 5 (quoted above): a member of the board of directors or of the executive board, other than the general director, represents the company only if the founding act
so provides. The condition is what the paragraph asks, so it stands in the content and not in the scope. -/
def othersOnlyIfProvided : Norm Person Conduct :=
  { source := lawSource "čl. 314 st. 5"
    enacted := 20090108
    scope := fun p => p.generalDirector = false ∧ (p.onBoardOfDirectors = true ∨ p.onExecutiveBoard = true)
    deontic := .duty fun p c => c = .represents → p.foundingActProvides = true }

/-- A company has three executive directors and so an executive board (čl. 313 st. 5). Its founding act and statute say nothing on representation. This is one of the two who are not
the general director; the person is no member of the board of directors (čl. 313 st. 4 allows that). -/
def witness : Person :=
  { executiveDirector := true, generalDirector := false, onBoardOfDirectors := false, onExecutiveBoard := true,
    limitedToOthers := false, foundingActProvides := false }

theorem permission_applies : everyExecutiveDirector.applies witness := by
  refine ⟨rfl, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.false_ne_true h
  | tail _ h => cases h

/-- The general director falls under čl. 313 st. 2 only, a non-executive member of the board of directors under čl. 314 st. 5 only. -/
theorem unsettled : ¬ Settled everyExecutiveDirector othersOnlyIfProvided ∧ ¬ Settled othersOnlyIfProvided everyExecutiveDirector :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with generalDirector := true }) rfl (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := { witness with executiveDirector := false, onBoardOfDirectors := true, onExecutiveBoard := false }) ⟨rfl, Or.inl rfl⟩
      (fun h => Bool.noConfusion h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **The conflict.** The second executive director signs a contract for the company. By čl. 313 st. 2 the director is a legal representative, since no act of the company limits
representation to some of them. By čl. 314 st. 5 a member of the executive board who is not the general director represents it only if the founding act so provides, and it is silent. -/
theorem conflict : GenuineConflict everyExecutiveDirector othersOnlyIfProvided :=
  ⟨witness, ⟨permission_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, .represents, trivial,
    fun h => Bool.false_ne_true (h rfl)⟩, unsettled⟩

/-! ## Controls -/

/-- čl. 314 st. 5 read as one more way to become a representative. -/
def enablingOnly : Norm Person Conduct :=
  { othersOnlyIfProvided with deontic := .permission fun p c => c = .represents → p.foundingActProvides = true }

theorem no_collision_if_enabling_only (p : Person) : ¬ Collide everyExecutiveDirector enablingOnly p :=
  fun ⟨_, _, h⟩ => h

/-- When the founding act names the member, nothing collides. -/
theorem no_collision_if_provided (p : Person) (h : p.foundingActProvides = true) : ¬ Collide everyExecutiveDirector othersOnlyIfProvided p :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- When the acts limit representation to other executive directors, čl. 313 st. 2 gives this one nothing. -/
theorem no_collision_if_limited (p : Person) (h : p.limitedToOthers = true) : ¬ Collide everyExecutiveDirector othersOnlyIfProvided p :=
  not_collide_of_defeated_left ⟨onlySome, List.Mem.head _, h⟩

end BihLaw.Findings.Bih3915
