import BihLaw.Defeasible

/-!
# BIH-3474: cross-check (MH-2571)

Second formalization, written from the claim and the articles in `corpus/` without the first one. The founding of a cantonal or
municipal court in Tuzlanski kanton: by a law of the canton (Constitution of the canton čl. 47 st. 2) or by the Federation's law on
courts itself (čl. 4, 22 st. 3, 25).

Conduct: which acts found the court.
-/

namespace BihLaw.Findings.Bih3474CrossCheck

inductive Court where
  | municipal
  | cantonal
  | supremeCourtOfFederation
  deriving DecidableEq

structure Situation where
  court : Court
  /-- The court is one of Tuzlanski kanton. -/
  inTuzlanskiKanton : Bool
  /-- Day of the founding, `YYYYMMDD`. -/
  foundedOn : Nat
  /-- The canton has transferred the founding of courts to the federal authorities by agreement (added after the comparison). -/
  transferred : Bool

/-- The acts that found the court. -/
structure Founding where
  byLawOfCanton : Bool
  byFederalCourtsLaw : Bool
  byOtherAct : Bool

def transferSource : Source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .constitution
    act := "Ustav Tuzlanskog kantona"
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, 6/04, 10/04"
    article := "čl. 14 st. 1" }

/-- TK Constitution čl. 47 st. 2: 'Sudovi u Kantonu osnivaju se zakonom Kantona, …'; st. 1 names them: 'Kantonalni sud i općinski
sudovi'. Čl. 58 st. 1 says of municipal courts only 'osnivaju se zakonom', without saying whose, and takes nothing back.
Exception, added after the comparison: čl. 14 st. 1, 'Kanton može prenijeti svoje nadležnosti … na federalnu vlast, na osnovu međusobnog
dogovora i prihvatanja.' -/
def canton : Norm Situation Founding where
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .constitution
    act := "Ustav Tuzlanskog kantona"
    gazette := "Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, 6/04, 10/04"
    article := "čl. 47 st. 2" }
  enacted := 19970619
  scope s := s.inTuzlanskiKanton = true ∧ (s.court = .municipal ∨ s.court = .cantonal)
  exceptions := [{ source := transferSource, holds := fun s => s.transferred = true }]
  deontic := .duty fun _ c => c.byLawOfCanton = true

/-- FBiH Zakon o sudovima čl. 4: 'Sudovi se osnivaju i ukidaju ovim Zakonom.' Čl. 1: municipal and cantonal courts and the Supreme
Court; čl. 22 st. 3 and 25 list the municipal courts in Tuzlanski kanton and 'Kantonalni sud u Tuzli'. 'Ovim Zakonom' names the one
act that founds and abolishes: another act does not. In force 12. 7. 2005 (čl. 81). Čl. 80 st. 2: against 'drugim zakonima u
Federaciji' this law is applied (`overrides`); a constitution is no such law. -/
def federation : Norm Situation Founding where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21"
    article := "čl. 4; čl. 22 st. 3; čl. 25" }
  enacted := 20050712
  scope s := 20050712 ≤ s.foundedOn
  overrides := fun src => src.rank = .law
  deontic := .duty fun _ c => c.byFederalCourtsLaw = true ∧ c.byLawOfCanton = false ∧ c.byOtherAct = false

/-- The municipal court in Banovići (čl. 22 st. 3 tač. 8), added to the list by the amending law 63/10, in force 30. 9. 2010. -/
def witness : Situation := ⟨.municipal, true, 20100930, false⟩

theorem collide_of (s : Situation) (hk : s.inTuzlanskiKanton = true) (hc : s.court = .municipal ∨ s.court = .cantonal)
    (hd : 20050712 ≤ s.foundedOn) (ht : s.transferred = false) : Collide canton federation s := by
  refine ⟨⟨⟨hk, hc⟩, ?_⟩, Norm.applies_of_no_exceptions rfl hd, ?_⟩
  · intro e he hh
    cases he with
    | head => exact Bool.noConfusion (ht.symm.trans hh)
    | tail _ h => cases h
  intro c ⟨h1, _, h2, _⟩
  have h1' : c.byLawOfCanton = true := h1
  rw [h1'] at h2
  cases h2

/-- The court in Banovići should have been founded by a law of the canton, and only the federal law on courts founds it. The norms are
of different legal orders and neither yields. The competence of the Federation for the matter is not decided here. -/
theorem conflict : GenuineConflict canton federation :=
  ⟨witness, collide_of witness rfl (Or.inl rfl) (by decide) rfl,
    unsettled_of_order_ne (by simp [canton, federation]) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 4 let a law of the canton found the court as well, both could be met. -/
def federationNotExclusive : Norm Situation Founding :=
  { federation with deontic := .duty fun _ c => c.byFederalCourtsLaw = true }

theorem no_collision_if_not_exclusive : ∀ s, ¬ Collide canton federationNotExclusive s :=
  fun _ h => h.2.2 ⟨true, true, false⟩ ⟨rfl, rfl⟩

/-- Control: a court founded before the federal law came into force is not reached by it here. -/
theorem no_collision_before (s : Situation) (h : s.foundedOn < 20050712) : ¬ Collide canton federation s :=
  fun hc => absurd hc.2.1.1 (Nat.not_le_of_lt h)

end BihLaw.Findings.Bih3474CrossCheck
