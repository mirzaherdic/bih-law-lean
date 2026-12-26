import BihLaw.Defeasible

/-!
# BIH-3024, second formalization (MH-2383): which law founds the municipal courts of Srednjobosanski kanton

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Ustav Srednjobosanskog kantona (SBK) čl. 62–68, 84–89; Zakon o sudovima u Federaciji BiH (38/05, …) čl. 1–8, 21–24,
80, 81; Ustav Federacije BiH čl. IV.C.3, V.4, V.11, VI.7.

**Reading.** 'Sudovi se osnivaju i ukidaju ovim Zakonom' is exclusive: a court of the Federation is founded by this law and by
no other, and čl. 22 st. 6 names the canton's four. If it only stated that this law founds courts, leaving a cantonal law to
found them once more, both could be met (`no_collision_if_not_exclusive`); but a court is founded once, and čl. 80 st. 4
obliges the cantons to bring their rules into line.

**Priority.** Čl. 80 st. 2 of the courts law ('U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji
primjenjivat će se ovaj Zakon') speaks of laws, not of a canton's constitution, and does not reconcile across legal orders.
The Constitution of the Federation leaves the kind of law open: 'Općinski sudovi se osnivaju zakonom i finansira ih kantonalna
vlast' (čl. VI.7 tač. 2). The canton's čl. 84 has no clause giving way to a law of the Federation (čl. 65, on
additional rules of organisation, has one).
-/

namespace BihLaw.Findings.Bih3024CrossCheck

inductive Court where
  | municipal
  | cantonal
  | supreme
  deriving DecidableEq

/-- The founding of a court in the Federation. -/
structure Situation where
  /-- the court is in Srednjobosanski kanton -/
  sbk : Bool
  court : Court
  /-- day of the founding, YYYYMMDD -/
  day : Nat

/-- By which laws the court is founded. -/
structure Founding where
  byCantonLaw : Bool
  byCourtsLaw : Bool

/-! ## Sources -/

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution
    act := "Ustav Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
    article := article }

def courtsLawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21"
    article := article }

/-! ## The norms -/

/-- SBK čl. 84 st. 1: "Općinski sudovi osnivaju se zakonom Kantona." Condition: a municipal court of the canton. In force
since 28. 3. 1996 (čl. 92 st. 3), before every founding considered here. -/
def canton : Norm Situation Founding :=
  { source := cantonSource "čl. 84 st. 1"
    enacted := 19960328
    scope := fun s => s.sbk = true ∧ s.court = .municipal
    deontic := .duty fun _ c => c.byCantonLaw = true }

/-- FBiH Zakon o sudovima čl. 4: "Sudovi se osnivaju i ukidaju ovim Zakonom." Čl. 22 st. 6: "Općinski sudovi u Srednjobosanskom
kantonu su: 1) Općinski sud u Travniku …; 2) … Bugojnu …; 3) … Kiseljaku …; 4) … Jajcu …". Condition: any court the law
covers (čl. 1: municipal, cantonal, Supreme), founded since it entered into force, 12. 7. 2005. -/
def federation : Norm Situation Founding :=
  { source := courtsLawSource "čl. 4; čl. 22 st. 6"
    enacted := 20050712
    scope := fun s => 20050712 ≤ s.day
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law
    deontic := .duty fun _ c => c.byCourtsLaw = true ∧ c.byCantonLaw = false }

/-! ## The conflict -/

/-- Witness: a municipal court of the canton founded after the courts law, as that in Jajce was by 63/10 (published 29. 9. 2010,
in force the day after). The canton's Constitution wants a law of the canton, the courts law founds the court itself. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨{ sbk := true, court := .municipal, day := 20100930 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl (show 20050712 ≤ 20100930 by decide), ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h, h'⟩
  exact absurd (h.symm.trans h'.2) (by decide)

/-! ## Control: the reading not taken -/

/-- Čl. 4 read as saying only that this law founds the courts, not that no other may. -/
def federationNotExclusive : Norm Situation Founding :=
  { federation with deontic := .duty fun _ c => c.byCourtsLaw = true }

theorem no_collision_if_not_exclusive (s : Situation) : ¬ Collide canton federationNotExclusive s :=
  fun h => h.2.2 { byCantonLaw := true, byCourtsLaw := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3024CrossCheck
