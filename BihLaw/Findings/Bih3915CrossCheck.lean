import BihLaw.Defeasible

/-!
# BIH-3915, blind cross-check (MH-2608)

Independent second formalization, from the claim and the corpus text only
(`corpus/rs/zakon-o-privrednim-drustvima/`): may an executive director other than the general director represent a
joint-stock company whose founding act says nothing on it?

**The texts** (Закон о привредним друштвима):

* čl. 313 st. 2, as 100/11 čl. 34 rewrote it: "Извршни директори воде послове друштва и законски су заступници друштва,
  осим ако је оснивачким актом или статутом одређено да само поједини извршни директори заступају друштво."
* čl. 313 st. 3: "Ако акционарско друштво има више извршних директора, управни одбор између једног од њих именује
  генералног директора."; st. 5: "У акционарском друштву које има више од два извршна директора формира се извршни
  одбор."; st. 10: "Одредбе Закона које се односе на извршни одбор сходно се примјењују на извршне директоре."
* čl. 314 st. 4: "Генерални директор заступа акционарско друштво након уписа у регистар пословних субјеката, без посебне
  пуномоћи."; st. 5, not touched by 100/11: "Акционарско друштво поред генералног директора могу заступати и други чланови
  управног одбора, односно извршног одбора ако је тако одређено оснивачким актом друштва."

The founding act may be silent: čl. 180 st. 1 does not list the representatives among its contents.

**Reading.** St. 5 names a condition ("ако је тако одређено оснивачким актом"), so without it the other members may not
represent the company. Read as a mere reminder that the founding act may say so, it would forbid nothing
(`no_conflict_if_no_ban`).
-/

namespace BihLaw.Findings.Bih3915CrossCheck

/-- The person who would represent the company. -/
inductive Office where
  | generalDirector
  /-- an executive director who is not the general director -/
  | otherExecutive
  /-- a member of the managing board who is no executive director -/
  | boardMember
  deriving DecidableEq

structure Situation where
  office : Office
  /-- the number of executive directors (čl. 313 st. 1) -/
  executives : Nat
  /-- the founding act or the statute lets only certain executive directors represent, this person not among them (čl. 313 st. 2) -/
  reservedToOthers : Bool
  /-- the founding act provides that this person represents beside the general director (čl. 314 st. 5) -/
  grantedByFoundingAct : Bool

inductive Conduct where
  /-- the person acts for the company as its representative by virtue of the office -/
  | represents
  | abstains
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима"
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

/-- čl. 313 st. 2: every executive director is a representative by law, unless the founding act or the statute reserves
representation to certain ones. The general director is one of the executive directors (st. 3). -/
def executivesRepresent : Norm Situation Conduct where
  source := src "čl. 313 st. 2"
  enacted := 20090108
  scope s := (s.office = .generalDirector ∨ s.office = .otherExecutive) ∧ 1 ≤ s.executives ∧ s.reservedToOthers = false
  deontic := .permission fun _ c => c = .represents

/-- čl. 314 st. 5: beside the general director, other members of the managing or executive board may represent only if the
founding act so provides. A general director beside others exists where there are several executive directors (čl. 313
st. 3); `boardFrom` is the number from which the executive directors count as an executive board: 3 by st. 5, 2 if st. 10
extends the rules on the board to directors who form none. -/
def othersOnlyIfGrantedFrom (boardFrom : Nat) : Norm Situation Conduct where
  source := src "čl. 314 st. 5"
  enacted := 20090108
  scope s := 2 ≤ s.executives ∧
    ((s.office = .otherExecutive ∧ boardFrom ≤ s.executives) ∨ s.office = .boardMember)
  deontic := .duty fun s c => c = .represents → s.grantedByFoundingAct = true

/-- čl. 314 st. 5 on its own words: members of an executive board, which three or more executive directors form. -/
def othersOnlyIfGranted : Norm Situation Conduct := othersOnlyIfGrantedFrom 3

/-- The conditions cross: a sole executive director falls under čl. 313 st. 2 alone, a member of the managing board who is no
executive director under čl. 314 st. 5 alone. -/
theorem unsettled (n : Nat) : ¬ Settled executivesRepresent (othersOnlyIfGrantedFrom n) ∧
    ¬ Settled (othersOnlyIfGrantedFrom n) executivesRepresent := by
  refine unsettled_within_act_of_incomparable (a := executivesRepresent) (b := othersOnlyIfGrantedFrom n) rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · exact not_moreSpecific_of (t := ⟨.generalDirector, 1, false, false⟩)
      (by simp [executivesRepresent]) (by simp [othersOnlyIfGrantedFrom])
  · exact not_moreSpecific_of (t := ⟨.boardMember, 3, false, false⟩)
      (by simp [othersOnlyIfGrantedFrom]) (by simp [executivesRepresent])

/-- Wherever both govern and the founding act grants nothing, they collide. -/
theorem conflictAt {n : Nat} {s : Situation} (ha : executivesRepresent.scope s) (hb : (othersOnlyIfGrantedFrom n).scope s)
    (hg : s.grantedByFoundingAct = false) : GenuineConflictAt executivesRepresent (othersOnlyIfGrantedFrom n) s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, .represents, rfl, ?_⟩, unsettled n⟩
  intro h
  have := h rfl
  rw [hg] at this
  cases this

/-- Three executive directors, hence an executive board; neither the founding act nor the statute says who represents. The
second executive director signs a contract for the company: a representative by law under čl. 313 st. 2, not one under
čl. 314 st. 5. -/
def witness : Situation := ⟨.otherExecutive, 3, false, false⟩

theorem conflict : GenuineConflict executivesRepresent othersOnlyIfGranted :=
  ⟨witness, conflictAt (by simp [executivesRepresent, witness]) (by simp [othersOnlyIfGrantedFrom, witness]) rfl⟩

/-- With two executive directors the same, if čl. 313 st. 10 carries čl. 314 st. 5 over to them. -/
theorem conflict_with_two : GenuineConflict executivesRepresent (othersOnlyIfGrantedFrom 2) :=
  ⟨⟨.otherExecutive, 2, false, false⟩,
    conflictAt (by simp [executivesRepresent]) (by simp [othersOnlyIfGrantedFrom]) rfl⟩

/-- Control: where the founding act grants the representation, nothing collides. -/
theorem no_conflict_if_granted {s : Situation} (hg : s.grantedByFoundingAct = true) :
    ¬ GenuineConflictAt executivesRepresent othersOnlyIfGranted s :=
  fun ⟨⟨_, _, _, _, h⟩, _⟩ => h fun _ => hg

/-- Control: where the founding act or the statute reserves the representation to others, čl. 313 st. 2 gives this person
nothing. -/
theorem no_conflict_if_reserved {s : Situation} (hr : s.reservedToOthers = true) :
    ¬ GenuineConflictAt executivesRepresent othersOnlyIfGranted s := by
  intro ⟨⟨ha, _⟩, _⟩
  have := ha.1.2.2
  rw [hr] at this
  cases this

/-- The reading not taken: čl. 314 st. 5 only enables the founding act and forbids nothing. -/
def enablingOnly : Norm Situation Conduct :=
  { othersOnlyIfGranted with deontic := .permission fun s c => c = .represents ∧ s.grantedByFoundingAct = true }

theorem no_conflict_if_no_ban : ¬ GenuineConflict executivesRepresent enablingOnly :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h

end BihLaw.Findings.Bih3915CrossCheck
