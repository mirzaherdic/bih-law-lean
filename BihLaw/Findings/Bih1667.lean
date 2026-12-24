import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1667: official travel of a federal minister to a place less than 30 km away: costs due for any work outside the seat of the institution (Zakon o plaćama i naknadama u organima vlasti čl. 17 st. 1, 2) vs official travel only from 30 km (Uredba o naknadama troškova za službena putovanja čl. 3 st. 2, 17)

Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10, 111/12, 20/17) and
Uredba o naknadama troškova za službena putovanja (Službene novine Federacije BiH 44/16, 50/16, 31/23, 100/25). Formalized in MH-1238.

The texts.
* Law čl. 17 st. 1: 'Izabrani dužnosnici, nosioci izvršnih funkcija i savjetnici upućeni na službeno putovanje imaju pravo na naknadu
  troškova dnevnice, noćenja, prijevoza i ostalih izdataka nastalih u vezi sa službenim putovanjem.' St. 2: 'Službenim putovanjem, u
  smislu ovog zakona, smatra se obavljanje poslova izvan sjedišta institucije u kome izabrani dužnosnik, nosilac izvršne funkcije i
  savjetnik obavlja svoju funkciju.' St. 3: 'Visina dnevnica i drugih troškova službenog putovanja i način njihovog obračuna uređuje se
  aktom Vlade Federacije.' Holders of executive functions: the President and Vice-Presidents and the members of the Government (čl. 2 tač. 2).
* Decree čl. 3 st. 2: 'Pod službenim putovanjem na području Bosne i Hercegovine smatra se ono putovanje kada je državni službenik upućen
  u mjesto koje je udaljeno najmanje 30 km od mjesta rada državnog službenika …'; its allowances are for official travel only (čl. 1, 2, 4).
  Čl. 17: 'Sukladno odredbi člana 17. Zakona …, odredbe ove uredbe primjenjuju se i na naknade troškova za službeno putovanje predsjednika
  Federacije, potpredsjednika Federacije, premijera Vlade Federacije, zamjenika premijera i ministara u Vladi Federacije.'

Readings the proof rests on.
* 'Izvan sjedišta institucije' has no distance: a town 20 km away is outside the seat.
* Čl. 17 of the decree applies all its provisions, čl. 3 st. 2 included, to the office-holders; it does not say 'shodno', as čl. 20 does
  for advisers. For them 'državni službenik' reads as the office-holder. If the distance were not carried over, nothing would collide
  (`apart_if_not_carried_over`).
* A journey the decree does not take as official travel gives no costs under it; the body that decides by the decree refuses them. The
  law orders them paid.

What does not decide it. The law is above the decree (*lex superior* tells which to apply, and is no reconciling rule). St. 3 lets the
Government set the amounts and the way of calculating, not what official travel is, which st. 2 defines; so it is no clause by
which the law gives way.

Modelling choices. The conduct is whether the transport costs are repaid as costs of official travel. A per diem would not show the conflict: a short
journey may earn none for its length (decree čl. 6 st. 2), which is calculation.
-/

namespace BihLaw.Findings.Bih1667

open BihLaw

/-- The offices of law čl. 17 st. 1. -/
inductive Office where
  | president
  | vicePresident
  | primeMinister
  | deputyPrimeMinister
  | minister
  /-- member of either House of the Parliament (čl. 2 tač. 1) -/
  | electedOfficial
  | adviser
  deriving DecidableEq, Repr

/-- A journey for work. -/
structure Journey where
  office : Office
  /-- 'upućeni na službeno putovanje' -/
  sent : Bool
  /-- 'obavljanje poslova izvan sjedišta institucije' -/
  workOutsideSeat : Bool
  /-- the destination is in Bosnia and Herzegovina (decree čl. 3 st. 2) -/
  inBiH : Bool
  /-- distance from the place of work, by the shortest road (decree čl. 3 st. 2, 10 st. 3 and 4) -/
  distanceKm : Nat
  /-- transport costs arose and are proved -/
  transportCosts : Bool
  deriving DecidableEq, Repr

/-- The office-holders decree čl. 17 names. -/
def inDecree : Office → Bool
  | .electedOfficial => false
  | .adviser => false
  | _ => true

def lawSrc : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 17 st. 1, 2" }

def decreeSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o naknadama troškova za službena putovanja",
    gazette := "Službene novine Federacije BiH 44/16, 50/16, 31/23, 100/25", article := "čl. 3 st. 2, čl. 17" }

/-- Law čl. 17 st. 1 with st. 2 (quoted above). Conditions encoded: one of the offices (every `Office`); sent; work outside the seat of
the institution; transport costs arose. Compliant: they are repaid. -/
def costsDue : Norm Journey Bool :=
  { source := lawSrc, enacted := 20100730,
    scope := fun j => j.sent = true ∧ j.workOutsideSeat = true ∧ j.transportCosts = true,
    deontic := .duty fun _ repaid => repaid = true }

/-- Decree čl. 3 st. 2 with čl. 17 (quoted above). Conditions encoded: an office-holder čl. 17 names; a destination in BiH; less than 30 km
from the place of work. Compliant: the costs are not repaid as costs of official travel. -/
def noOfficialTravel : Norm Journey Bool :=
  { source := decreeSrc, enacted := 20160616,
    scope := fun j => inDecree j.office = true ∧ j.inBiH = true ∧ j.distanceKm < 30,
    deontic := .duty fun _ repaid => repaid = false }

/-- A minister sent to work in a town 20 km from the seat of the ministry, with proved transport costs. -/
def witness : Journey :=
  { office := .minister, sent := true, workOutsideSeat := true, inBiH := true, distanceKm := 20, transportCosts := true }

/-- The witness in words: a federal minister is sent to work in another town, 20 km from the seat of the ministry, and has transport costs.
The law takes work outside the seat as official travel and orders the costs repaid; the decree, applied to ministers by its čl. 17,
takes a journey under 30 km as no official travel. A bylaw against its law, and no clause by which either gives way. -/
theorem conflict : GenuineConflict costsDue noOfficialTravel :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 20 < 30)⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: from 30 km the decree's definition refuses nothing. -/
theorem no_collision_from_thirty (j : Journey) (h : 30 ≤ j.distanceKm) : ¬ Collide costsDue noOfficialTravel j :=
  fun hc => Nat.not_lt.2 h hc.2.1.1.2.2

/-- The decree's rule on the reading **not** taken: the distance is for civil servants only, so it governs no journey of the
office-holders. -/
def civilServantsOnly : Norm Journey Bool := { noOfficialTravel with scope := fun _ => False }

theorem apart_if_not_carried_over (j : Journey) : ¬ Collide costsDue civilServantsOnly j :=
  fun hc => hc.2.1.1

end BihLaw.Findings.Bih1667
