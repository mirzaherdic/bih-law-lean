import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2581: travel for an official task to a place up to 50 km away: not official travel (travel decision čl. 2 st. 2) vs official travel (pay law čl. 40 st. 1)

Formalized in MH-1904.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"):
* čl. 40 st. 1: 'Službenim putovanjem u smislu ovog zakona smatra se putovanje na teritoriji Bosne i Hercegovine, kao i putovanje u inozemstvo na koje se zaposleni upućuje da izvrši službeni zadatak.'
* čl. 30 st. 1 tač. j names official travel among the allowances 'ovim zakonom utvrđuju se'; st. 2 leaves the Council of Ministers 'način i postupak ostvarivanja prava'.
* čl. 40 st. 2: 'Odobrenje za službeno putovanje, naknada, trajanje, izvještavanje sa službenog puta i drugo bit će uređeno posebnim podzakonskim aktom Vijeća ministara'.

Zakon o radu u institucijama Bosne i Hercegovine čl. 50 st. 5: 'Zaposlenik ima pravo na naknadu troškova u vezi sa službenim putovanjem, kao što su: dnevnice, troškovi prijevoza, i slično'; st. 6: the
amount is set by an act of the Council of Ministers, of the employer or by contract.

Odluka … na naknadu za službeno putovanje (6/12, 10/18, 75/18):
* čl. 2 st. 2: 'Pod službenim putovanjem na teritoriji Bosne i Hercegovine podrazumijeva se putovanje na koje se zaposleni … upućuje radi izvršenja službenog zadatka izvan mjesta rada, pod uslovom da je
  mjesto na koje se zaposleni … upućuje udaljeno od mjesta rada više od 50 km.' St. 1 repeats the law's definition without the distance.
* čl. 3 st. 1: who is sent on official travel has the right to the allowance.

Modelling choices.
* Conduct: whether the institution treats the travel as official travel, with the right to the costs that follows from it. How much is paid is no part of the collision.
* The law's 'smatra se' is a duty to treat it so. The decision's condition is taken in its weaker sense, that the institution may treat the travel as not official; read as an order it collides too
  (`conflict_if_order`).
* **Čl. 40 st. 2 is not read as reaching the definition**: it speaks of the allowance for official travel, a term st. 1 has just fixed, and čl. 30 st. 2 leaves 'način i postupak'. An inference. If it lets
  the Council say for which travel an allowance is due, nothing collides (`no_collision_if_delegated`).
-/

namespace BihLaw.Findings.Bih2581

open BihLaw

/-- Travel in Bosnia and Herzegovina on which an institution of BiH sends its employee. -/
structure Travel where
  /-- 'da izvrši službeni zadatak' -/
  officialTask : Bool
  /-- 'izvan mjesta rada' -/
  outsidePlaceOfWork : Bool
  /-- from the place of work to the place of the task -/
  distanceKm : Nat
  deriving Repr

/-- Conduct: the travel is treated as official travel, with the right to its costs (`true`), or not. -/
abbrev Treated := Bool

/-- PL čl. 40 st. 1 (quoted above). Condition for travel in BiH: the employee is sent to carry out an official task. No distance. -/
def law : Norm Travel Treated :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 40 st. 1" }
    enacted := 20080701
    scope := fun t => t.officialTask = true
    deontic := .duty fun _ c => c = true }

/-- Travel decision čl. 2 st. 2 (quoted above): travel for an official task that is within the place of work or to a place no more than 50 km away is not official travel. -/
def decision : Norm Travel Treated :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Odluka o načinu i postupku ostvarivanja prava zaposlenih u institucijama Bosne i Hercegovine na naknadu za službeno putovanje",
                gazette := "Službeni glasnik BiH 6/12, 10/18, 75/18", article := "čl. 2 st. 2" }
    scope := fun t => t.officialTask = true ∧ ¬ (t.outsidePlaceOfWork = true ∧ 50 < t.distanceKm)
    deontic := .permission fun _ c => c = false }

/-- Every travel for an official task to another place up to 50 km away is a case of the collision. -/
theorem collide_of_rule (t : Travel) (ho : t.officialTask = true) (hd : t.distanceKm ≤ 50) : Collide decision law t :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ho, fun h => absurd h.2 (by omega)⟩, Norm.applies_of_no_exceptions rfl ho,
    false, rfl, fun h => by cases (show false = true from h)⟩

/-- An employee is sent to a town 40 km away for a ten-hour inspection and goes in their own car. -/
def witness : Travel := { officialTask := true, outsidePlaceOfWork := true, distanceKm := 40 }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law counts the travel to the town as official travel; under the decision it is none, because the town is not more than 50 km away. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness rfl (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness rfl (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- To another place more than 50 km away nothing collides. -/
theorem no_collision_over_50 (t : Travel) (ho : t.outsidePlaceOfWork = true) (hd : 50 < t.distanceKm) : ¬ Collide decision law t :=
  fun h => h.1.1.2 ⟨ho, hd⟩

/-- The decision read as an order not to treat the travel as official. -/
def decisionOrder : Norm Travel Treated :=
  { decision with deontic := .duty fun _ c => c = false }

theorem conflict_if_order : GenuineConflict decisionOrder law :=
  ⟨witness, ⟨(collide_of_rule witness rfl (by decide)).1, (collide_of_rule witness rfl (by decide)).2.1,
      fun c ⟨(h1 : c = false), (h2 : c = true)⟩ => by rw [h1] at h2; cases h2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken: čl. 40 st. 2 ('naknada … i drugo') lets the Council of Ministers say for which travel the allowance is due, so the law orders nothing for travel the decision leaves out. -/
def lawDelegated : Norm Travel Treated :=
  { law with exceptions := [{ source := { law.source with article := "čl. 40 st. 2" }, holds := decision.scope }] }

theorem no_collision_if_delegated (t : Travel) : ¬ Collide decision lawDelegated t :=
  fun h => not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h.1.1⟩ h

end BihLaw.Findings.Bih2581
