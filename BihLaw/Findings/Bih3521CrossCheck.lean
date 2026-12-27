import BihLaw.Defeasible

/-!
# BIH-3521, cross-check (MH-2524)

Second formalization, made from the claim and the articles alone.

RS: which district court decides an administrative dispute over a first-instance ruling made by an organizational unit of a body
whose seat is in the area of another district court. Zakon o upravnim sporovima čl. 5: the court at the seat of the unit. Zakon o
sudovima čl. 31 st. 1 tač. g: the court at the seat of the first-instance administrative body, in all administrative disputes.
-/

namespace BihLaw.Findings.Bih3521CrossCheck

/-- The district courts at work (Zakon o sudovima čl. 28; Zvornik starts later, čl. 99). -/
inductive District where
  | banjaLuka | bijeljina | doboj | trebinje | istocnoSarajevo | prijedor
  deriving DecidableEq, Repr

/-- An administrative dispute before a district court of RS. -/
structure Dispute where
  /-- The first-instance ruling was made by an organizational unit of the body. -/
  byUnit : Bool
  /-- The district in which the body has its seat. -/
  bodySeat : District
  /-- The district in which the unit has its seat (the body's own where no unit acted). -/
  unitSeat : District
  /-- A special law lays down another court for this kind of dispute. -/
  otherCourtBySpecialLaw : Bool

def disputesSource : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Zakon o upravnim sporovima"
    gazette := "Službeni glasnik Republike Srpske 109/05, 63/11"
    article := "čl. 5 st. 1" }

/-- Zakon o upravnim sporovima čl. 5: "Upravne sporove rješava okružni sud i to prema sjedištu prvostepenog organa, odnosno njegove
organizacione jedinice, ukoliko posebnim zakonom nije drugačije određeno." 'Odnosno' gives each case its seat: the body's where the
body ruled, the unit's where its unit did. This norm is the second case; its condition is that a unit made the ruling. The clause
'ukoliko posebnim zakonom …' is an exception for disputes to which a special law gives another court. The courts law is not read as
such a law: its rule is on all administrative disputes and so is the wider one, not a special one (see
`no_collision_if_courts_law_is_special` for the other reading). 109/05, published 8 December 2005, in force on the eighth day (čl. 69);
63/11 did not change the article. -/
def unitCourt : Norm Dispute District where
  source := disputesSource
  enacted := 20051216
  scope s := s.byUnit = true
  exceptions := [{ source := disputesSource, holds := fun s => s.otherCourtBySpecialLaw = true }]
  deontic := .duty fun s c => c = s.unitSeat

/-- Zakon o sudovima čl. 31 st. 1 tač. g: "Okružni sud nadležan je da u prvom stepenu sudi: … da odlučuje u svim upravnim sporovima i
to prema sjedištu prvostepenog upravnog organa". It covers all administrative disputes, names only the body's seat, and has no
clause for units or other laws. 37/12, published 27 April 2012, in force on the eighth day (čl. 102); 44/15 and 100/17 did not change
the point. -/
def bodyCourt : Norm Dispute District where
  source :=
    { jurisdiction := .rs
      rank := .law
      act := "Zakon o sudovima Republike Srpske"
      gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17"
      article := "čl. 31 st. 1 tač. g" }
  enacted := 20120505
  scope _ := True
  deontic := .duty fun s c => c = s.bodySeat

/-- A ruling of a unit in Trebinje of a republic body seated in Banja Luka; no special law on the court. -/
def branchRuling : Dispute :=
  { byUnit := true, bodySeat := .banjaLuka, unitSeat := .trebinje, otherCourtBySpecialLaw := false }

/-- A ruling of the body itself. -/
def bodyRuling : Dispute :=
  { byUnit := false, bodySeat := .banjaLuka, unitSeat := .banjaLuka, otherCourtBySpecialLaw := false }

theorem collide : Collide unitCourt bodyCourt branchRuling := by
  refine ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h => absurd h (by decide)
  · intro c ⟨h, g⟩
    exact absurd (h.symm.trans g) (by decide)

/-- In `branchRuling` čl. 5 sends the claim to the district court in Trebinje, čl. 31 to the one in Banja Luka. The rule for
units is the narrower one, the courts law the later one. -/
theorem conflict : GenuineConflict unitCourt bodyCourt :=
  ⟨branchRuling, collide,
    unsettled_specialis_posterior
      ⟨rfl, rfl, ⟨fun _ _ => trivial, bodyRuling, trivial, fun h => Bool.noConfusion (show false = true from h)⟩⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Control: nothing collides where the unit and the body have their seats in one district. -/
theorem no_collision_in_one_district {s : Dispute} (h : s.unitSeat = s.bodySeat) : ¬ Collide unitCourt bodyCourt s :=
  fun hc => hc.2.2 s.unitSeat ⟨rfl, h⟩

/-- Another reading, as a control: if the courts law is itself a 'posebni zakon' that lays down another court, čl. 5 gives way
wherever it applies, and nothing collides. -/
theorem no_collision_if_courts_law_is_special (s : Dispute) :
    ¬ Collide { unitCourt with exceptions := [{ source := bodyCourt.source, holds := bodyCourt.scope }] } bodyCourt s :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) trivial

/-- Another reading, as a control: 'prvostepeni upravni organ' of čl. 31 taken as whoever made the ruling, the unit included. -/
theorem no_collision_if_unit_is_the_body (s : Dispute) :
    ¬ Collide unitCourt
      { bodyCourt with deontic := .duty fun s c => c = if s.byUnit = true then s.unitSeat else s.bodySeat } s :=
  fun hc => hc.2.2 s.unitSeat ⟨rfl, (if_pos hc.1.1).symm⟩

/-- Čl. 5 read as one rule on the court in all administrative disputes, with two seats inside it. -/
def wholeArticle : Norm Dispute District :=
  { unitCourt with
    scope := fun _ => True
    deontic := .duty fun s c => c = if s.byUnit = true then s.unitSeat else s.bodySeat }

/-- Another reading, as a control: on `wholeArticle` neither law is the special one, and the later courts law prevails. So the
result turns on whether the case of the unit is a condition of the rule or a part of what it orders. -/
theorem settled_if_one_rule : Settled bodyCourt wholeArticle := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 trivial
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id fun h => h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih3521CrossCheck
