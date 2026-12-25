import BihLaw.Defeasible

/-!
# BIH-1667, cross-check (MH-1501)

FBiH Zakon o plaćama i naknadama u organima vlasti čl. 17 st. 1–3 (official travel is any work outside the seat of the
institution, and its costs are reimbursed) against the Uredba o naknadama troškova za službena putovanja čl. 3 st. 2 with
čl. 17 (inside BiH, official travel is only travel to a place at least 30 km away). Written from the claim and the corpus
text, before the first module was opened.

**Why the law does not leave the 30 km to the Government.** Čl. 17 st. 3 hands over 'visina dnevnica i drugih troškova
službenog putovanja i način njihovog obračuna': the amounts and the calculation. What official travel is, st. 2 says
itself, 'u smislu ovog zakona', with no distance.

**'Izvan sjedišta institucije'** is read as outside the town of the seat, the narrower reading (work in another building
of the same town is left out). The witness is in another town.
-/

namespace BihLaw.Findings.Bih1667CrossCheck

open BihLaw

/-- Who travels. -/
inductive Traveller where
  /-- president, vice-presidents, prime minister, deputies and ministers: the 'nosioci izvršnih funkcija' of the law's
  čl. 2 tač. 2, and the persons the decree's čl. 17 lists -/
  | executiveOffice
  /-- 'izabrani dužnosnici' (čl. 2 tač. 1): members of the Parliament, not in the decree's čl. 17 -/
  | elected
  /-- 'savjetnici' (čl. 2 tač. 3); the decree reaches some of them 'shodno' (čl. 20 st. 1), left out here -/
  | adviser
  /-- civil servants and employees of the federal bodies: the decree's čl. 1, the law's čl. 34 -/
  | civilServant
  deriving DecidableEq, Repr

/-- One journey for work. -/
structure Journey where
  traveller : Traveller
  /-- 'upućeni na službeno putovanje': sent, with a travel order -/
  sent : Bool
  /-- the work is done outside the town of the institution's seat -/
  outsideSeat : Bool
  insideBiH : Bool
  /-- shortest road distance from the place of work to the destination, in metres (decree čl. 10 st. 3 and 4) -/
  distanceM : Nat
  /-- transport or other costs of the journey arose and are documented -/
  costsArose : Bool
  /-- the budget has funds for them (law čl. 3 tač. 3) -/
  fundsPlanned : Bool
  /-- the income census of the law's čl. 42 bars the allowance -/
  censusBars : Bool
  deriving DecidableEq, Repr

/-- Whether the costs are reimbursed as costs of official travel. -/
inductive Handling where
  | reimbursed
  | notReimbursed
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17"
    article := article }

def decreeSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o naknadama troškova za službena putovanja"
    gazette := "Službene novine Federacije BiH 44/16, 50/16, 31/23, 100/25"
    article := article }

/-- Čl. 42 st. 1: 'oporezive naknade, osim plaće, uvjetovane su prihodovnim cenzusom'. -/
def census : Exception Journey :=
  { source := lawSrc "čl. 42 st. 1", holds := fun s => s.censusBars = true }

/-- Law čl. 17 st. 1: 'Izabrani dužnosnici, nosioci izvršnih funkcija i savjetnici upućeni na službeno putovanje imaju
pravo na naknadu troškova dnevnice, noćenja, prijevoza i ostalih izdataka nastalih u vezi sa službenim putovanjem.'
St. 2: 'Službenim putovanjem, u smislu ovog zakona, smatra se obavljanje poslova izvan sjedišta institucije u kome
izabrani dužnosnik, nosilac izvršne funkcije i savjetnik obavlja svoju funkciju.' The right of the traveller is the duty
of the institution. Čl. 3 tač. 3 lets allowances be paid 'samo do visine planiranih sredstava'. -/
def anyWorkOutsideSeat : Norm Journey Handling :=
  { source := lawSrc "čl. 17 st. 1, čl. 17 st. 2"
    enacted := 20100730
    scope := fun s => s.traveller ≠ .civilServant ∧ s.sent = true ∧ s.outsideSeat = true ∧ s.costsArose = true ∧
      s.fundsPlanned = true
    exceptions := [census]
    deontic := .duty fun _ c => c = .reimbursed }

/-- Decree čl. 3 st. 2: 'Pod službenim putovanjem na području Bosne i Hercegovine smatra se ono putovanje kada je državni
službenik upućen u mjesto koje je udaljeno najmanje 30 km od mjesta rada državnog službenika'. Čl. 17: 'Sukladno odredbi
člana 17. Zakona …, odredbe ove uredbe primjenjuju se i na naknade troškova za službeno putovanje predsjednika
Federacije, potpredsjednika Federacije, premijera Vlade Federacije, zamjenika premijera i ministara u Vladi Federacije.'

What it asks below 30 km: a journey that is no official travel has no allowance. Čl. 2 gives reimbursement only for
official travel and only 'prema odredbama ove uredbe'; čl. 16 st. 4 says the account 'mora biti izvršen prema odredbama
ove uredbe'. Čl. 17 has no reservation for another act (čl. 19 and 20 do), so `yields` keeps its default. -/
def onlyFromThirtyKm : Norm Journey Handling :=
  { source := decreeSrc "čl. 3 st. 2, čl. 17"
    enacted := 20160616
    scope := fun s => (s.traveller = .executiveOffice ∨ s.traveller = .civilServant) ∧ s.sent = true ∧
      s.insideBiH = true ∧ s.distanceM < 30000
    deontic := .duty fun _ c => c = .notReimbursed }

/-- A minister seated in Sarajevo is sent to a meeting in another town 20 km away and has transport costs. -/
def witness : Journey := ⟨.executiveOffice, true, true, true, 20000, true, true, false⟩

theorem not_barred {s : Journey} (h : s.censusBars = false) : ∀ e ∈ [census], ¬ e.holds s := by
  intro e he hh
  simp only [List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (h.symm.trans hh)

/-- **The conflict.** A federal minister is sent to work in a town 20 km from the seat of the ministry. The work is
outside the seat, so the law has the transport costs reimbursed; the place is under 30 km away, so for the decree there is
no official travel and nothing to reimburse. A decree against its law is not settled by date or specialty. -/
theorem conflict : GenuineConflict anyWorkOutsideSeat onlyFromThirtyKm :=
  ⟨witness,
    ⟨⟨by simp [anyWorkOutsideSeat, witness], not_barred rfl⟩,
      Norm.applies_of_no_exceptions rfl (by simp [onlyFromThirtyKm, witness]),
      fun _ h => Handling.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: from 30 km on the two do not collide. -/
theorem no_collision_from_thirty {s : Journey} (h : 30000 ≤ s.distanceM) :
    ¬ Collide anyWorkOutsideSeat onlyFromThirtyKm s :=
  fun hc => Nat.not_lt.mpr h hc.2.1.1.2.2.2

/-- Control: civil servants have no definition of official travel in the law (čl. 34), so čl. 17 gives no collision. -/
theorem no_collision_for_civil_servants {s : Journey} (h : s.traveller = .civilServant) :
    ¬ Collide anyWorkOutsideSeat onlyFromThirtyKm s :=
  fun hc => hc.1.1.1 h

end BihLaw.Findings.Bih1667CrossCheck
