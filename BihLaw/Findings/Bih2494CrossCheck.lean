import BihLaw.Defeasible

/-!
# BIH-2494, cross-check (MH-2294)

Second formalization, made from the claim and the articles alone. How much of its approved budget a
budget user of Zeničko-dobojski kanton may have moved between its own items in 2026.
-/

namespace BihLaw.Findings.Bih2494CrossCheck

/-- A reallocation a budget user asks for. Amounts in KM. -/
structure Request where
  /-- the budget is that of Zeničko-dobojski kanton for 2026 -/
  zdk2026 : Bool
  /-- 'na zahtjev budžetskog korisnika', with the documents (ZDK čl. 15 st. 7, FBiH čl. 59 st. 4) -/
  userAsked : Bool
  /-- between items of the one user, not between users (FBiH čl. 59 st. 3, ZDK čl. 15 st. 6) -/
  withinOneUser : Bool
  /-- 'na prijedlog Ministarstva finansija' -/
  ministryProposes : Bool
  /-- all expenses approved for the user for the year -/
  approved : Nat

inductive Decider where
  | government
  | financeMinister
  deriving DecidableEq

/-- What is decided: who decides, and how much is moved in the year in all. -/
structure Decision where
  by' : Decider
  moved : Nat

def cantonLaw : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2026. godinu"
    gazette := "Službene novine Zeničko-dobojskog kantona 24/25, 19/26"
    article := "čl. 15 st. 5" }

def budgetLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
    article := "čl. 59 st. 1 i 5, čl. 66" }

/-- ZDK čl. 15 st. 5: 'Izuzetno, preraspodjela sredstava na zahtjev budžetskog korisnika, u okviru ukupnog
iznosa odobrenog za budžetskog korisnika je dozvoljena na svim ekonomskim kodovima u okviru odobrenog
Budžeta, kao i umanjenje na ekonomskim kodovima 611000 i 612000, o čemu odlučuje Vlada Kantona na
prijedlog Ministarstva finansija.' Its one limit in amount is the user's own total; the words 'najviše do
10%' of st. 1 are not repeated. When the case is exceptional the paragraph does not say. -/
def exceptionalMove : Norm Request Decision :=
  { source := cantonLaw
    enacted := 20260101
    scope := fun s => s.zdk2026 = true ∧ s.userAsked = true ∧ s.withinOneUser = true ∧
      s.ministryProposes = true
    deontic := .permission fun s d => d.by' = .government ∧ d.moved ≤ s.approved }

/-- FBiH čl. 59 st. 1: 'Preraspodjela sredstava na budžetskim stavkama na zahtjev budžetskog korisnika može
se izvršiti najviše do 10% ukupno odobrenih rashoda i izdataka za tog budžetskog korisnika na osnovu
rješenja ministra finansija'; st. 5: funds cannot be reallocated 'osim pod uvjetima i na način kako je
utvrđeno ovim zakonom i zakonom o izvršavanju budžeta', read as both laws together. Čl. 66 applies
both to the cantons. The ceiling only; who decides is `decider` below. -/
def tenPercent : Norm Request Decision :=
  { source := budgetLaw
    enacted := 20140102
    scope := fun s => s.userAsked = true ∧ s.withinOneUser = true
    overrides := fun _ => True
    deontic := .duty fun s d => 10 * d.moved ≤ s.approved }

/-- A school with 2 million KM approved asks to move 300.000 KM from wages to equipment; the Ministry of
Finance proposes it. -/
def witness : Request :=
  { zdk2026 := true, userAsked := true, withinOneUser := true, ministryProposes := true
    approved := 2000000 }

/-- The Government may grant it under the canton's law, since it stays within the school's total; it is 15% of
that total, which the Federation's law forbids. -/
theorem conflict : GenuineConflict exceptionalMove tenPercent := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨.government, 300000⟩, ⟨rfl, by simp [witness]⟩, by simp [witness]⟩⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [exceptionalMove, tenPercent, cantonLaw, budgetLaw]) id id

/-! ## Controls: other readings -/

/-- FBiH čl. 59 st. 2: 'Zakonom o izvršavanju budžeta regulirat će se obim i vrste rashoda za
preraspodjelu.' If 'obim' let that law set another ceiling, its rule would be an exception of st. 1. -/
def tenPercentUnlessRegulated : Norm Request Decision :=
  { tenPercent with
    exceptions := [{ source := { budgetLaw with article := "čl. 59 st. 2" }
                     holds := exceptionalMove.scope }] }

theorem none_if_canton_sets_extent : ¬ GenuineConflict exceptionalMove tenPercentUnlessRegulated := by
  rintro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) ha.1

/-- If st. 5 is an exception only from the limits of st. 2 to 4 on the economic codes, and the 10% of st. 1
stays (also in FBiH čl. 59 st. 1, which the canton's law does not say it leaves), the ceilings agree. -/
def exceptionalMoveCapped : Norm Request Decision :=
  { exceptionalMove with
    deontic := .permission fun s d => d.by' = .government ∧ 10 * d.moved ≤ s.approved }

theorem none_if_only_codes_lifted : ¬ GenuineConflict exceptionalMoveCapped tenPercent := by
  rintro ⟨_, ⟨_, _, _, hd, hn⟩, _⟩
  exact hn hd.2

/-- Who decides under FBiH čl. 59 st. 1: 'na osnovu rješenja ministra finansija'. -/
def decider : Norm Request Decision :=
  { tenPercent with deontic := .duty fun _ d => d.by' = .financeMinister }

/-- A point beside the claim: if only the minister may decide, the Government's decision collides at any
amount, also on the capped reading. -/
theorem conflict_on_decider : GenuineConflict exceptionalMoveCapped decider := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨.government, 100000⟩, ⟨rfl, by simp [witness]⟩, by simp⟩⟩, ?_⟩
  exact unsettled_of_order_ne
    (by simp [exceptionalMoveCapped, exceptionalMove, decider, tenPercent, cantonLaw, budgetLaw]) id id

end BihLaw.Findings.Bih2494CrossCheck
