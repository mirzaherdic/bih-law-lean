import BihLaw.Defeasible

/-!
# BIH-2494: reallocation within the budget of a user in Zeničko-dobojski kanton, decided by the Government with no ceiling

Formalized in MH-1864.

Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2026. godinu (Službene novine ZDK 24/25, 19/26; "ZDK") čl. 15:
* st. 1: the minister of finance may, once a quarter, reallocate within the total approved for a budget user, 'najviše do 10% ukupno odobrenih rashoda
  i izdataka za budžetskog korisnika na nivou godine'. St. 2 to 4 limit the economic codes.
* st. 5: 'Izuzetno, preraspodjela sredstava na zahtjev budžetskog korisnika, u okviru ukupnog iznosa odobrenog za budžetskog korisnika je dozvoljena na
  svim ekonomskim kodovima u okviru odobrenog Budžeta, kao i umanjenje na ekonomskim kodovima 611000 i 612000, o čemu odlučuje Vlada Kantona na
  prijedlog Ministarstva finansija.'

Zakon o budžetima u Federaciji BiH (102/13 … 6/26; "B"):
* čl. 59 st. 1: 'Preraspodjela sredstava na budžetskim stavkama na zahtjev budžetskog korisnika može se izvršiti najviše do 10% ukupno odobrenih
  rashoda i izdataka za tog budžetskog korisnika na osnovu rješenja ministra finansija.'
* čl. 59 st. 2: 'Zakonom o izvršavanju budžeta regulirat će se obim i vrste rashoda za preraspodjelu.'
* čl. 59 st. 3: by exception the Government decides on a reallocation 'između budžetskih korisnika'.
* čl. 59 st. 5: no reallocation 'osim pod uvjetima i na način kako je utvrđeno ovim zakonom i zakonom o izvršavanju budžeta'.
* čl. 66: čl. 46 to 65 apply 'shodno' to the execution of cantonal budgets.

**No ceiling in ZDK st. 5.** It opens with 'Izuzetno', gives the decision to another body than st. 1 and sets one amount only: the total approved for
the user. If it lifts the limits on codes and leaves the 10% of st. 1, nothing collides (`compatible_if_st1_ceiling_stays`).

**'Obim' in B st. 2** is read as the extent within the ceiling: st. 1 says 'najviše', and st. 5 asks for the conditions of this law *and* the
yearly law. If it lets the yearly law go above 10%, nothing collides (`compatible_if_extent_free`).

**The ceiling only.** B st. 1 also names the minister of finance as the one who issues the decision. The Government's decision and a decision of the
minister that carries it out could stand together, so the collision proved here does not rest on who decides.

**Priority.** Two legal orders. ZDK has no clause on contrary laws; B čl. 105 names B as the law to apply, which does not settle the pair.

Modelling choices. Situation: a user's request for a reallocation in 2026. Conduct: the amount reallocated. B st. 1 counts what was already
reallocated at that user's request in the year; the witness has none.
-/

namespace BihLaw.Findings.Bih2494

open BihLaw

structure Request where
  fiscalYear : Nat
  /-- approved expenses and outlays of the user for the year, KM -/
  approved : Nat
  /-- already reallocated at this user's request in the year, KM -/
  before : Nat
  /-- made by the budget user -/
  byUser : Bool
  /-- between items of the same user; otherwise the reallocation is between users (B čl. 59 st. 3, ZDK čl. 15 st. 6) -/
  sameUser : Bool
  /-- the Ministry of Finance proposes it and the Government of the canton decides -/
  governmentOnProposal : Bool

/-- ZDK čl. 15 st. 5 (quoted above). Conditions: 2026; at the user's request; within the user's own budget; the Government decides on the proposal of
the Ministry. Allows: any amount within the total approved for the user. -/
def zdk : Norm Request Nat :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
                act := "Zakon o izvršavanju Budžeta Zeničko-dobojskog kantona za 2026. godinu",
                gazette := "Službene novine Zeničko-dobojskog kantona 24/25, 19/26", article := "čl. 15 st. 5" }
    enacted := 20260101
    scope := fun r => r.fiscalYear = 2026 ∧ r.byUser = true ∧ r.sameUser = true ∧ r.governmentOnProposal = true
    deontic := .permission fun r c => c ≤ r.approved }

/-- B čl. 59 st. 1, applied by čl. 66 (quoted above). Conditions: at the user's request, not between users (st. 3). Compliant: with what was moved
before, at most 10% of the user's approved expenses and outlays. -/
def fbih : Norm Request Nat :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
                article := "čl. 59 st. 1, čl. 66" }
    enacted := 20140102
    scope := fun r => r.byUser = true ∧ r.sameUser = true
    deontic := .duty fun r c => 100 * (r.before + c) ≤ 10 * r.approved }

/-- A user with 1.000.000 KM asks for its first reallocation of 2026, between its own items; the Government decides on the Ministry's proposal. -/
def witness : Request :=
  { fiscalYear := 2026, approved := 1000000, before := 0, byUser := true, sameUser := true, governmentOnProposal := true }

/-- The Government moves 150.000 KM, 15% of the user's approved expenses. ZDK čl. 15 st. 5 allows it; B čl. 59 st. 1 allows at most 100.000 KM. -/
theorem conflict : GenuineConflict zdk fbih :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨150000, by simp [witness], by simp [witness]⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a reallocation between users is outside both norms (B čl. 59 st. 3 leaves it to the Government too). -/
theorem compatible_between_users (r : Request) (h : r.sameUser = false) : ¬ Collide zdk fbih r := by
  intro ⟨_, ⟨⟨_, hs⟩, _⟩, _⟩
  rw [h] at hs
  cases hs

/-- Control: if the 10% of ZDK čl. 15 st. 1 also binds the Government under st. 5, nothing collides. -/
theorem compatible_if_st1_ceiling_stays (r : Request) :
    ¬ Collide { zdk with deontic := .permission fun r c => 100 * (r.before + c) ≤ 10 * r.approved } fbih r :=
  fun ⟨_, _, _, h, hn⟩ => hn h

/-- Control: if 'obim' (B čl. 59 st. 2) lets the yearly law set its own extent, the federal rule asks only for what ZDK allows. -/
theorem compatible_if_extent_free (r : Request) : ¬ Collide zdk { fbih with deontic := .duty fun r c => c ≤ r.approved } r :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih2494
