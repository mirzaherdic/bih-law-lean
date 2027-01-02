import BihLaw.Defeasible

/-!
# BIH-4470, cross-check (MH-3970)

Second formalization, written from the claim and the two laws in `corpus/` without reading `BihLaw.Findings.Bih4470` or the finding's
explanation (`docs/method/cross-check.md`).

* Federal čl. 41 and cantonal čl. 70 st. 1 open a place in an institution to the same persons: children and adults who need constant care and
  cannot have it in their own or another family or otherwise. Cantonal st. 2 adds: "Pravo na smještaj u ustanove imaju osobe koje ispunjavaju
  uvjete iz članka 23. ovog Zakona", the seven persons unfit for or prevented from working. Read as a further condition: it
  says who has the right. Against it: st. 1 says 'mogu ostvariti' and st. 2 'pravo … imaju', so st. 2 could name those with a claim and leave
  the others a place the centre may grant; and the canton's rulebook on homes (Narodne novine Županije Zapadnohercegovačke 12/09) čl. 20 has the
  home for children without parental care take in "djeci bez roditelja" and "mlađim punoljetnim osobama" without naming čl. 23. No clause
  decides. The other reading: `no_collision_if_st2_only_adds`.
* Cantonal čl. 23 item 5: a child up to 15, in regular schooling up to 19. Cantonal čl. 6 defines 'dijete' by the same ages, so čl. 93, by which
  the home for children without parental care takes in such children, does not reach a person of 16 who has left school.
* Federal čl. 6 st. 1: a child is a person up to 18. Čl. 41 covers adults as well, so the age does not matter there.
* Federal čl. 19 st. 2 leaves to the canton the conditions "ukoliko to nije uređeno ovim zakonom"; čl. 41 says who can have the place. The
  other reading: `settled_if_conditions_delegated`.
* Conduct: whether the centre for social work grants the place (federal čl. 42, cantonal čl. 71). Whether the institution is full (federal
  čl. 43 st. 3, cantonal čl. 72 st. 3) concerns its admission, later and alike in both laws.
* Two legal orders: `enacted` is left out.
-/

namespace BihLaw.Findings.Bih4470CrossCheck

open BihLaw

/-- A person for whom a place in an institution of social care is asked. -/
structure Person where
  /-- completed years of age -/
  age : Nat
  /-- in regular schooling -/
  regularSchooling : Bool
  /-- one of the persons of cantonal čl. 23 st. 1 items 1 to 4, 6 and 7 -/
  otherItem : Bool
  /-- needs constant care and help in meeting the needs of life (federal čl. 41, cantonal čl. 70 st. 1) -/
  needsConstantCare : Bool
  /-- can have it in the own or another family or otherwise (the same) -/
  careOtherwise : Bool
  /-- has or can have the same right under other rules (federal čl. 7 st. 2, cantonal čl. 8 st. 1) -/
  sameRightElsewhere : Bool
  /-- citizen of BiH (federal čl. 7 st. 4, cantonal čl. 7 st. 1) -/
  citizen : Bool
  /-- permanently settled in the canton (federal čl. 42 st. 1, cantonal čl. 7 st. 1, 71) -/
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

/-- Cantonal čl. 23 st. 1; item 5: "dijete do navršene 15. godine života, a ako je na redovnom školovanju do navršene 19. godine života". -/
def UnfitOrPrevented (p : Person) : Prop :=
  p.age < 15 ∨ (p.regularSchooling = true ∧ p.age < 19) ∨ p.otherItem = true

/-- Needs constant care that no family and nothing else gives (federal čl. 41, cantonal čl. 70 st. 1). -/
def NeedsPlace (p : Person) : Prop :=
  p.needsConstantCare = true ∧ p.careOtherwise = false

/-- Federal čl. 41: "Smještaj u ustanovu socijalne zaštite …, mogu ostvariti djeca i odrasla lica kojima je potrebna stalna briga i pomoć u
zadovoljavanju njihovih životnih potreba, a ne mogu ih ostvariti u vlastitoj ili drugoj porodici ili na drugi način"; a right under čl. 19
st. 1 item 4. Exceptions: čl. 7 st. 1, 2, 4. -/
def right : Norm Person Bool :=
  { source := federal "čl. 41"
    scope := fun p => NeedsPlace p ∧ p.resident = true
    exceptions := [⟨federal "čl. 7 st. 1", fun p => p.barredByConviction = true⟩,
      ⟨federal "čl. 7 st. 2", fun p => p.sameRightElsewhere = true⟩,
      ⟨federal "čl. 7 st. 4", fun p => p.citizen = false⟩]
    deontic := .permission fun _ granted => granted = true }

/-- Cantonal čl. 70 st. 2 with čl. 23: the right to a place "imaju osobe koje ispunjavaju uvjete iz članka 23. ovog Zakona". It governs every
decision on a place for a citizen settled in the canton (čl. 7 st. 1, 71). -/
def limit : Norm Person Bool :=
  { source := cantonal "čl. 70 st. 2, čl. 23 st. 1 tač. 5"
    scope := fun p => p.citizen = true ∧ p.resident = true
    deontic := .duty fun p granted => granted = true → UnfitOrPrevented p }

/-- 16 years old, without parents, has left school, healthy, needs constant care, and no foster family or other care is found. -/
def witness : Person := ⟨16, false, false, true, false, false, true, true, false⟩

theorem collide : Collide right limit witness := by
  refine ⟨⟨⟨⟨rfl, rfl⟩, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, true, rfl, ?_⟩
  · intro e he h
    rcases List.mem_cons.1 he with rfl | he
    · exact nomatch h
    · rcases List.mem_cons.1 he with rfl | he
      · exact nomatch h
      · cases List.mem_singleton.1 he
        exact nomatch h
  · intro h
    rcases h rfl with h | ⟨h, _⟩ | h
    · exact absurd h (by decide : ¬ (16 : Nat) < 15)
    · exact nomatch h
    · exact nomatch h

/-- The child of 16 needs constant care that no family gives, so the federal law opens a place. The cantonal law gives the right only to the
persons of čl. 23; the child is over 15, not in school and under no other item. Neither law gives way. -/
theorem conflict : GenuineConflict right limit :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Nothing collides for the persons of cantonal čl. 23. -/
theorem no_collision_within_cl23 (p : Person) (h : UnfitOrPrevented p) : ¬ Collide right limit p := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

/-- The cantonal rule if st. 2 only added the persons of čl. 23 to those of st. 1. -/
def limitAdding : Norm Person Bool :=
  { limit with deontic := .duty fun p granted => granted = true → NeedsPlace p ∨ UnfitOrPrevented p }

theorem no_collision_if_st2_only_adds (p : Person) : ¬ Collide right limitAdding p := by
  intro ⟨hr, _, _, _, hn⟩
  exact hn fun _ => Or.inl hr.1.1

/-- The federal right if čl. 19 st. 2 let the canton lay down further conditions. -/
def rightDelegating : Norm Person Bool :=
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

end BihLaw.Findings.Bih4470CrossCheck
