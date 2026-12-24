import BihLaw.Patterns.Numeric
import BihLaw.Temporal

/-!
# BIH-1649 (rejected): an existing public or business building in Kanton 10: accessibility conditions met within two years of the cantonal decree, by 8. 3. 2019 (K10 Uredba 2/17 čl. 65 st. 1) and within two years of the federal decree, by 4. 8. 2011 (FBiH Uredba 48/09 čl. 65 st. 1)

Examined in MH-1217. This module also holds the general theorem and the cantonal norm for BIH-1650.

* K10 čl. 65 st. 1: 'Građevine javne i poslovne namjene moraju ispuniti uvjete pristupačnosti primjerene ovom Uredbom u roku od dvije godine od
  dana njenog stupanja na snagu.' In force 8. 3. 2017.
* FBiH čl. 65 st. 1: 'Građevine javne i poslovne namjene moraju ispuniti uvjete pristupačnosti propisane ovom Uredbom u roku od dvije godine
  od dana njenog stupanja na snagu.' In force 4. 8. 2009.

**Why rejected: a period for performing a duty is an outer limit, not leave to wait** (as BIH-0133, 0179, 0845, and MH-1209 for the periods of five cantonal
laws). Both articles command ('moraju ispuniti'). Neither says that the owner may keep a barrier until the last day, or that the other's date is
put off. A building that met a condition by 4. 8. 2011 has met it by 8. 3. 2019 too.

**Unlike BIH-0632**, where an outer limit would have added nothing for anyone, the later period has work of its own: each decree speaks of its own
conditions, and the cantonal one has some the federal one lacks, such as the marking of glass in the railing of a ramp (K10 čl. 10 st. 2 tač. 8). For these
the owner had to have a period from 2017 (`own_work`). It could not run from 2009.

**What stays.** Where a condition differs so that both cannot be met, the clash is between the conditions, not the periods (BIH-1646, BIH-1647). That the
cantonal decree ends the application of the federal one (čl. 67) is BIH-1645; it does not say that a breach since 2011 is cured. St. 2 of each article
(outdoor stairs: one year, two years) is decided the same way.

`conflict_if_leave` records the reading not taken.
-/

namespace BihLaw.Findings.Bih1649

open BihLaw

/-- One accessibility condition at a public or business building in Kanton 10 that stood on 4. 8. 2009. -/
structure Condition where
  /-- The federal decree sets it. -/
  federal : Bool
  /-- The cantonal decree sets it. -/
  cantonal : Bool
  /-- Not meeting it is a barrier that prevents access and movement (K10 Zakon o građenju čl. 10 st. 3). -/
  barrier : Bool
  deriving DecidableEq, Repr

def cantonalDecreeSrc : Source :=
  { jurisdiction := .canton "10", rank := .bylaw,
    act := "Uredba o osiguranju uvjeta i načina nesmetanog pristupa, kretanja, boravka i rada osoba smanjenih tjelesnih mogućnosti i osobama smanjene pokretljivosti te uvjetima i načinu jednostavne prilagodbe građevina",
    gazette := "Narodne novine Hercegbosanske županije 2/17", article := "čl. 65 st. 1" }

def federalDecreeSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima",
    gazette := "Službene novine Federacije BiH 48/09, 99/14", article := "čl. 65 st. 1" }

/-- Two years from 8. 3. 2017. -/
def cantonalEnd : Date := ⟨2019, 3, 8⟩

/-- Two years from 4. 8. 2009. -/
def federalEnd : Date := ⟨2011, 8, 4⟩

/-- K10 čl. 65 st. 1 (quoted above). Condition encoded: a condition the cantonal decree sets (the building is part of the situation type).
Compliant: met by 8. 3. 2019. Conduct: the day on which the building comes to meet the condition. -/
def cantonal : Norm Condition Date :=
  { source := cantonalDecreeSrc, enacted := 20170308, scope := fun c => c.cantonal = true, deontic := .duty fun _ d => d ≤ cantonalEnd }

/-- FBiH čl. 65 st. 1 (quoted above). Condition encoded: a condition the federal decree sets. Compliant: met by 4. 8. 2011. -/
def federal : Norm Condition Date :=
  { source := federalDecreeSrc, enacted := 20090804, scope := fun c => c.federal = true, deontic := .duty fun _ d => d ≤ federalEnd }

/-- Two duties to act by a day are honoured by acting by the earlier one. -/
theorem no_clash {S : Type} (e f : Date) (s : S) :
    ¬ Deontic.Clash (.duty fun (_ : S) (d : Date) => d ≤ e) (.duty fun _ d => d ≤ f) s := by
  intro h
  by_cases hef : e ≤ f
  · exact h e ⟨Nat.le_refl e.key, hef⟩
  · exact h f ⟨Nat.le_of_lt (Nat.lt_of_not_le hef), Nat.le_refl f.key⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  Patterns.not_genuine_of_no_clash fun s => no_clash cantonalEnd federalEnd s

/-- A step at the only entrance: a barrier both decrees forbid. -/
def step : Condition := { federal := true, cantonal := true, barrier := true }

/-- Both govern it: the theorem is not vacuous. -/
theorem both_govern : cantonal.applies step ∧ federal.applies step :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- The marking of glass in the railing of a ramp (K10 čl. 10 st. 2 tač. 8). -/
def glassMarking : Condition := { federal := false, cantonal := true, barrier := false }

/-- The cantonal period governs it alone: as an outer limit it has work of its own. -/
theorem own_work : cantonal.applies glassMarking ∧ ¬ federal.applies glassMarking :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, fun h => Bool.noConfusion h.1⟩

/-! ## The reading not taken -/

/-- The two years as leave to keep the building as it is up to their last day. -/
def asLeave : Norm Condition Date := { cantonal with deontic := .permission fun _ d => d ≤ cantonalEnd }

/-- On that reading a step removed on 1. 6. 2018 is in time under the one decree and late under the other. -/
theorem conflict_if_leave : GenuineConflict asLeave federal :=
  ⟨step, ⟨Norm.applies_of_no_exceptions rfl rfl, both_govern.2, ⟨2018, 6, 1⟩, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1649
