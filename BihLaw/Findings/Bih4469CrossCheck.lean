import BihLaw.Defeasible

/-!
# BIH-4469, cross-check (MH-3970)

Second formalization, written from the claim and the two laws in `corpus/` without reading `BihLaw.Findings.Bih4469` or the finding's
explanation (`docs/method/cross-check.md`).

* Both laws give permanent cash support under the same three conditions (čl. 22 st. 1 of each), and both define the first one, unfit for or
  prevented from working, in čl. 23 by a list of seven persons. The lists differ only in item 5: in regular schooling up to 27 (federal), up to
  19 (cantonal).
* The cantonal čl. 22 gives the right "pod slijedećim uvjetima": who does not meet them has no right and the centre refuses.
* 'Dijete' in federal item 5: čl. 6 st. 1 says up to 18, st. 2 up to 27 for child allowance and for scholarships only. Item 5 sets its own age
  for this purpose; with a limit of 18 the words "a ako je na redovnom školovanju do navršene 27 godine života" would reach nobody over 18.
  An inference: `no_collision_if_child_means_under_18`.
* Federal čl. 19 st. 2 leaves to the canton the conditions "ukoliko to nije uređeno ovim zakonom"; federal čl. 22 and 23 lay these down. What
  čl. 27 leaves to it is the amount and the income counted. The other reading: `settled_if_conditions_delegated`.
* Cantonal čl. 29 takes the right from whoever can maintain themselves, refuses to ask for maintenance or can have it otherwise; all of this is
  granted to the canton in both scopes (`otherMeans`), so the collision does not depend on it.
* Two legal orders: `enacted` is left out. Conduct: whether the support is granted.
-/

namespace BihLaw.Findings.Bih4469CrossCheck

open BihLaw

/-- A person who asks for permanent cash support. -/
structure Applicant where
  /-- completed years of age; 'do navršene n. godine' is `age < n` -/
  age : Nat
  /-- in regular schooling ('na redovnom školovanju') -/
  regularSchooling : Bool
  /-- one of the persons of čl. 23 items 1 to 4, 6 and 7, worded alike in both laws -/
  otherItem : Bool
  /-- enough income to live on (čl. 22 st. 1 item 2 of both) -/
  enoughIncome : Bool
  /-- a family member obliged by law to maintain them and able to (item 3 of both) -/
  ableRelative : Bool
  /-- can maintain themselves or have maintenance otherwise, or will not ask for it (cantonal čl. 29) -/
  otherMeans : Bool
  /-- has or can have the same right under other rules (federal čl. 7 st. 2, cantonal čl. 8 st. 1) -/
  sameRightElsewhere : Bool
  /-- citizen of BiH (federal čl. 7 st. 4, cantonal čl. 7 st. 1) -/
  citizen : Bool
  /-- permanently settled in the canton (cantonal čl. 7 st. 1, 22 st. 2; federal čl. 22 st. 2) -/
  resident : Bool
  /-- finally convicted of an offence named in federal čl. 7 st. 1 -/
  barredByConviction : Bool

/-- FBiH Zakon o osnovama socijalne zaštite. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- Zakon o socijalnoj zaštiti of West Herzegovina Canton. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
    article := article }

/-- Čl. 23 of either law with the age limit `n` of its item 5: "dijete do navršene 15. godine života, a ako je na redovnom školovanju do
navršene n. godine života", or one of the other items. -/
def Prevented (n : Nat) (a : Applicant) : Prop :=
  a.age < 15 ∨ (a.regularSchooling = true ∧ a.age < n) ∨ a.otherItem = true

/-- What both laws ask beside čl. 23, the cantonal bars of čl. 29 included. -/
def InNeed (a : Applicant) : Prop :=
  a.enoughIncome = false ∧ a.ableRelative = false ∧ a.otherMeans = false ∧ a.citizen = true ∧ a.resident = true

/-- Federal čl. 22 st. 1: "Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima: 1) da su nesposobni
za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje, 3) da nemaju članova porodice koji su po
zakonu obavezni da ih izdržavaju …", with čl. 23 item 5 (27 years). Exceptions: čl. 7 st. 1, 2. -/
def right : Norm Applicant Bool :=
  { source := federal "čl. 22 st. 1, čl. 23 tač. 5"
    scope := fun a => Prevented 27 a ∧ InNeed a
    exceptions := [⟨federal "čl. 7 st. 1", fun a => a.barredByConviction = true⟩,
      ⟨federal "čl. 7 st. 2", fun a => a.sameRightElsewhere = true⟩]
    deontic := .permission fun _ granted => granted = true }

/-- Cantonal čl. 22 st. 1: "Pravo na stalnu novčanu i drugu materijalnu potporu imaju osobe i obitelji, pod slijedećim uvjetima: 1) da su
nesposobne za rad, odnosno spriječene u ostvarivanju prava na rad …", with čl. 23 st. 1 item 5 (19 years). It governs every request of a
citizen settled in the canton; granted only if the conditions are met. -/
def limit : Norm Applicant Bool :=
  { source := cantonal "čl. 22 st. 1, čl. 23 st. 1 tač. 5"
    scope := fun a => a.citizen = true ∧ a.resident = true
    deontic := .duty fun a granted => granted = true →
      Prevented 19 a ∧ InNeed a ∧ a.sameRightElsewhere = false }

/-- A full-time student of 22, healthy, without income, relatives able to maintain them or another source. -/
def witness : Applicant := ⟨22, true, false, false, false, false, false, true, true, false⟩

theorem collide : Collide right limit witness := by
  refine ⟨⟨⟨Or.inr (Or.inl ⟨rfl, by decide⟩), rfl, rfl, rfl, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, true, rfl, ?_⟩
  · intro e he h
    rcases List.mem_cons.1 he with rfl | he
    · exact nomatch h
    · cases List.mem_singleton.1 he
      exact nomatch h
  · intro h
    rcases (h rfl).1 with h | ⟨_, h⟩ | h
    · exact absurd h (by decide : ¬ (22 : Nat) < 15)
    · exact absurd h (by decide : ¬ (22 : Nat) < 19)
    · exact nomatch h

/-- The student of 22 is prevented from working under the federal law (up to 27) and has the support; under the cantonal law only up to 19,
so the centre may not grant it. All other conditions are met under both. Neither law gives way. -/
theorem conflict : GenuineConflict right limit :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Up to 19 nothing collides: the difference in age is the whole conflict. -/
theorem no_collision_under_19 (a : Applicant) (h : a.age < 19) : ¬ Collide right limit a := by
  intro ⟨hr, _, _, _, hn⟩
  refine hn fun _ => ⟨?_, hr.1.2, ?_⟩
  · rcases hr.1.1 with h15 | ⟨hs, _⟩ | ho
    · exact Or.inl h15
    · exact Or.inr (Or.inl ⟨hs, h⟩)
    · exact Or.inr (Or.inr ho)
  · cases hs : a.sameRightElsewhere with
    | false => rfl
    | true => exact absurd hs (hr.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)))

/-- The federal right if 'dijete' in item 5 kept the limit of 18 years of čl. 6 st. 1. -/
def rightUnder18 : Norm Applicant Bool :=
  { right with scope := fun a => (a.age < 15 ∨ (a.regularSchooling = true ∧ a.age < 27 ∧ a.age < 18) ∨ a.otherItem = true) ∧ InNeed a }

theorem no_collision_if_child_means_under_18 (a : Applicant) : ¬ Collide rightUnder18 limit a := by
  intro ⟨hr, _, _, _, hn⟩
  refine hn fun _ => ⟨?_, hr.1.2, ?_⟩
  · rcases hr.1.1 with h15 | ⟨hs, _, h18⟩ | ho
    · exact Or.inl h15
    · exact Or.inr (Or.inl ⟨hs, by omega⟩)
    · exact Or.inr (Or.inr ho)
  · cases hs : a.sameRightElsewhere with
    | false => rfl
    | true => exact absurd hs (hr.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)))

/-- The federal right if čl. 19 st. 2 let the canton lay down other conditions. -/
def rightDelegating : Norm Applicant Bool :=
  { right with yields := fun src => src = limit.source }

theorem settled_if_conditions_delegated : Settled limit rightDelegating := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zapadnohercegovački" from hp.1)
  | posterior => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zapadnohercegovački" from hp.1)
  | superior =>
    rcases hp.1 with ⟨ho, _⟩ | ⟨hs, _⟩ | ho
    · exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zapadnohercegovački" from ho)
    · exact nomatch hs
    · exact ho
  | express =>
    rcases hp with hy | ho
    · exact hy
    · exact ho.1

end BihLaw.Findings.Bih4469CrossCheck
