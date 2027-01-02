import BihLaw.Defeasible

/-!
# BIH-4328, cross-check (MH-3951)

Second formalization, written from the claim and the two laws in `corpus/` without reading `BihLaw.Findings.Bih4328` or the finding's
explanation (`docs/method/cross-check.md`).

* Federal čl. 29 st. 1 gives the training to children with developmental difficulties who cannot have it on another ground and who "prema
  psihofizičkim sposobnostima i godinama života, mogu osposobiti za rad". It names no time within which the training must be done.
* Cantonal čl. 39 gives it up to 15 (exceptionally 18) years of age through primary education; from then on čl. 40 st. 1 gives it in a secondary
  school "ako su ispunjeni slijedeći uvjeti", c) that it can probably be achieved "u roku od najviše četiri godine". Who does not meet c)
  has no right: that is read from the word 'ako', and the authority refuses.
* Cantonal čl. 40 st. 2 ("Izuzetno, … i djetetu do navršene 21. godine života, odnosno i poslije …") is read as an exception about age. Read as
  freeing from the conditions of st. 1 it would leave them nothing to do. An inference: `no_collision_if_st2_lifts_conditions`.
* Cantonal čl. 145 st. 1: "Na pitanja lica sa invaliditetom, odnosno lica sa teškoćama u razvoju … i druga pitanja koja nisu uređena ovim
  Zakonom, primjenjuje se Federalni zakon." 'Druga … koja nisu uređena' shows that the first questions too are those the law does not
  regulate; otherwise čl. 39 to 44 would never apply. An inference: `settled_if_federal_law_governs`.
* Federal čl. 19 st. 2 leaves the canton conditions "ukoliko to nije uređeno ovim zakonom"; čl. 29 says who has the right. An inference:
  `settled_if_conditions_delegated`.
* What the child can achieve and in what time is what the expert body found (federal čl. 24 st. 2; cantonal čl. 23 st. 2, 41 st. 1).
* Two legal orders: `enacted` is left out. Conduct: whether the training (at secondary level) is granted.
-/

namespace BihLaw.Findings.Bih4328CrossCheck

open BihLaw

/-- A child who asks for training for life and work, with the expert body's finding. -/
structure Child where
  /-- completed years of age -/
  age : Nat
  /-- a child with difficulties of federal čl. 14, cantonal čl. 13 -/
  difficulties : Bool
  /-- abilities and age allow training for work (federal čl. 29 st. 1; cantonal čl. 40 st. 1 a) -/
  trainable : Bool
  /-- finished primary education in an institution or special group of cantonal čl. 40 st. 1 b -/
  primaryDone : Bool
  /-- years the training will probably take -/
  yearsNeeded : Nat
  /-- can have the right on another ground (federal čl. 29 st. 1, 7 st. 2; cantonal čl. 6 st. 2) -/
  otherGround : Bool
  /-- citizen of BiH (federal čl. 7 st. 4) -/
  citizen : Bool
  /-- residence in the canton (cantonal čl. 145 st. 2) -/
  resident : Bool

/-- FBiH Zakon o osnovama socijalne zaštite. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- Zakon o socijalnoj zaštiti of Zeničko-dobojski kanton. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
    article := article }

/-- Federal čl. 29 st. 1: "Osposobljavanje za život i rad ostvaruju djeca ometena u psihofizičkom razvoju … ako to pravo ne mogu ostvariti po
nekom drugom osnovu, a koja se prema psihofizičkim sposobnostima i godinama života, mogu osposobiti za rad." A child is a person up to 18
(čl. 6 st. 1). -/
def right : Norm Child Bool :=
  { source := federal "čl. 29 st. 1"
    scope := fun c => c.age < 18 ∧ c.difficulties = true ∧ c.otherGround = false ∧ c.trainable = true ∧ c.resident = true
    exceptions := [⟨federal "čl. 7 st. 4", fun c => c.citizen = false⟩]
    deontic := .permission fun _ granted => granted = true }

/-- Cantonal čl. 40 st. 1 c, for a child of 15 or more who meets a and b: "da postoji vjerovatnoća da se osposobljavanje djeteta … može
postići u roku od najviše četiri godine". Otherwise there is no right. -/
def limit : Norm Child Bool :=
  { source := cantonal "čl. 40 st. 1 tač. c"
    scope := fun c => 15 ≤ c.age ∧ c.difficulties = true ∧ c.trainable = true ∧ c.primaryDone = true ∧ c.resident = true
    deontic := .duty fun c granted => granted = true → c.yearsNeeded ≤ 4 }

/-- 15 years old, primary education finished in a special group, can be trained for work in five years, no other ground. -/
def witness : Child := ⟨15, true, true, true, 5, false, true, true⟩

theorem collide : Collide right limit witness := by
  refine ⟨⟨⟨by decide, rfl, rfl, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl, rfl⟩, true, rfl,
    fun h => absurd (h rfl) (by decide : ¬ (5 : Nat) ≤ 4)⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact nomatch h

/-- The child can be trained for work, in five years. The federal law gives the training; the cantonal law gives it from 15 on only if
four years will do. Neither law gives way. -/
theorem conflict : GenuineConflict right limit :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If four years will do, nothing collides. -/
theorem no_collision_within_four_years (c : Child) (h : c.yearsNeeded ≤ 4) : ¬ Collide right limit c := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

/-- The limit if čl. 40 st. 2 freed every child under 21 from the conditions of st. 1. -/
def limitLifted : Norm Child Bool :=
  { limit with exceptions := [⟨cantonal "čl. 40 st. 2", fun c => c.age < 21⟩] }

theorem no_collision_if_st2_lifts_conditions (c : Child) : ¬ Collide right limitLifted c := by
  intro hc
  have h18 : c.age < 18 := hc.1.1.1
  exact hc.2.1.2 _ (List.mem_singleton.2 rfl) (show c.age < 21 by omega)

/-- The limit if čl. 145 st. 1 sent every question of persons with developmental difficulties to the federal law. -/
def limitYielding : Norm Child Bool :=
  { limit with yields := fun src => src = right.source }

theorem settled_if_federal_law_governs : Settled right limitYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Jurisdiction.canton "Zeničko-dobojski" = Jurisdiction.fbih from hp.1)
  | posterior => exact nomatch (show Jurisdiction.canton "Zeničko-dobojski" = Jurisdiction.fbih from hp.1)
  | superior =>
    rcases hp.1 with ⟨ho, _⟩ | ⟨hs, _⟩ | ho
    · exact nomatch (show Jurisdiction.canton "Zeničko-dobojski" = Jurisdiction.fbih from ho)
    · exact nomatch hs
    · exact ho
  | express =>
    rcases hp with hy | ho
    · exact hy
    · exact ho.1

/-- The federal right if čl. 19 st. 2 let the canton add conditions. -/
def rightDelegating : Norm Child Bool :=
  { right with yields := fun src => src = limit.source }

theorem settled_if_conditions_delegated : Settled limit rightDelegating := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from hp.1)
  | posterior => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from hp.1)
  | superior =>
    rcases hp.1 with ⟨ho, _⟩ | ⟨hs, _⟩ | ho
    · exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from ho)
    · exact nomatch hs
    · exact ho
  | express =>
    rcases hp with hy | ho
    · exact hy
    · exact ho.1

end BihLaw.Findings.Bih4328CrossCheck
