import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3094: a task of an official of Srednjobosanski kanton outside the seat of the institution but within the canton: not official travel (travel decree 2/26 čl. 3 st. 2, 17 st. 1) vs official travel (pay law 12/25 čl. 18 st. 1, 2)

Formalized in MH-2132.

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 12/25):
* čl. 18 st. 1: 'Izabrani dužnosnik, nosilac izvršne funkcije i savjetnik … upućeni na službeno putovanje imaju pravo na naknadu troškova dnevnice, noćenja, prijevoza i ostalih izdataka …'
* čl. 18 st. 2: 'Službenim putovanjem, u smislu ovog Zakona, smatra se obavljanje poslova izvan sjedišta institucije u kojem izabrani dužnosnik, nosilac izvršne funkcije i savjetnik obavlja svoju dužnost.'
* čl. 18 st. 3: 'Iznos dnevnica i ostalih troškova u vezi sa službenim putovanjem te način njihova obračuna uređuje se uredbom Vlade Kantona.'

Uredba o naknadama troškova za službena putovanja (Službene novine Srednjobosanskog kantona 2/26):
* čl. 3 st. 2: 'Službenim putovanjem na području Bosne i Hercegovine smatra se putovanje kada je državni službenik upućen u mjesto van teritorije Srednjobosanskog kantona …'
* čl. 17 st. 1: 'U skladu s odredbom člana 18. Zakona o platama i naknadama …, odredbe ove Uredbe primjenjuju se i na naknade troškova za službeno putovanje izabranih dužnosnika, nosilaca izvršnih funkcija i
  savjetnika …'

Modelling choices.
* Situation: a task in Bosnia and Herzegovina on which a person is sent. Conduct: whether the body treats it as official travel, with the right to the costs that follows. The amount is no part of the collision.
* The law's 'smatra se' is a duty to treat it so. The decree's definition is taken in its weaker sense, that the body may treat the task as no official travel; read as an order it collides too (`conflict_if_order`).
* The Attorney and the deputy are named in st. 1 and not in the definition of st. 2; they are left out, as are civil servants, for whom the law has no definition.
* **Main reading**: čl. 17 st. 1 applies all 'odredbe ove Uredbe' to officials, so čl. 3 st. 2 with them. An inference. The same sentence opens 'U skladu s odredbom člana 18.', the article that defines the term for
  them. If it takes the term from there and only the amounts from the decree, nothing collides (`no_collision_if_term_from_law`). No words decide.
* **Čl. 18 st. 3 is not read as reaching the definition**: it leaves the decree the amounts and how they are counted. An inference; the other reading is `no_collision_if_delegated`.
-/

namespace BihLaw.Findings.Bih3094

open BihLaw

/-- A task in Bosnia and Herzegovina on which a person working for the canton is sent. -/
structure Task where
  /-- 'izabrani dužnosnik, nosilac izvršne funkcije i savjetnik' -/
  official : Bool
  /-- 'upućeni' -/
  sent : Bool
  /-- 'izvan sjedišta institucije u kojem … obavlja svoju dužnost' -/
  outsideSeat : Bool
  /-- 'u mjesto van teritorije Srednjobosanskog kantona' -/
  outsideCanton : Bool
  deriving Repr

/-- Conduct: the task is treated as official travel, with the right to its costs (`true`), or not. -/
abbrev Treated := Bool

/-- Law čl. 18 st. 1 and 2 (quoted above): an official sent to work outside the seat of the institution is on official travel. No condition on the canton's border. -/
def law : Norm Task Treated :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 12/25", article := "čl. 18 st. 1, 2" }
    enacted := 20251204
    scope := fun t => t.official = true ∧ t.sent = true ∧ t.outsideSeat = true
    deontic := .duty fun _ c => c = true }

/-- Decree čl. 3 st. 2 with čl. 17 st. 1 (quoted above): an official sent to a place within the canton is not on official travel. -/
def decree : Norm Task Treated :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Uredba o naknadama troškova za službena putovanja",
                gazette := "Službene novine Srednjobosanskog kantona 2/26", article := "čl. 3 st. 2, čl. 17 st. 1" }
    enacted := 20260206
    scope := fun t => t.official = true ∧ t.sent = true ∧ t.outsideCanton = false
    deontic := .permission fun _ c => c = false }

/-- Every task of an official outside the seat and within the canton is a case of the collision. -/
theorem collide_of_rule (t : Task) (ho : t.official = true) (hs : t.sent = true) (hseat : t.outsideSeat = true) (hc : t.outsideCanton = false) : Collide decree law t :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ho, hs, hc⟩, Norm.applies_of_no_exceptions rfl ⟨ho, hs, hseat⟩,
    false, rfl, fun h => by cases (show false = true from h)⟩

/-- The Prime Minister's adviser, whose office is in Travnik, is sent to Jajce, in the same canton, for a ten-hour task. -/
def witness : Task := { official := true, sent := true, outsideSeat := true, outsideCanton := false }

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The adviser works outside the seat of the institution, so the law counts the task as official travel; Jajce lies within the canton, so under the decree it is none. The decree stands below the law, so no
reconciling rule decides. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_of_rule witness rfl rfl rfl rfl, unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decree witness := by
  have hc := collide_of_rule witness rfl rfl rfl rfl
  exact (superior_beats_posterior (a := law) (b := decree) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- For a task outside the canton nothing collides. -/
theorem no_collision_outside_canton (t : Task) (h : t.outsideCanton = true) : ¬ Collide decree law t := by
  intro hc
  have h' := hc.1.1.2.2
  rw [h] at h'
  cases h'

/-- The decree read as an order not to treat the task as official travel. -/
def decreeOrder : Norm Task Treated :=
  { decree with deontic := .duty fun _ c => c = false }

theorem conflict_if_order : GenuineConflict decreeOrder law :=
  ⟨witness, ⟨(collide_of_rule witness rfl rfl rfl rfl).1, (collide_of_rule witness rfl rfl rfl rfl).2.1,
      fun c ⟨(h1 : c = false), (h2 : c = true)⟩ => by rw [h1] at h2; cases h2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of čl. 17 st. 1: 'U skladu s odredbom člana 18.' takes the term for officials from the law, so čl. 3 st. 2 says nothing of their work outside the seat. -/
def decreeTermFromLaw : Norm Task Treated :=
  { decree with exceptions := [{ source := { decree.source with article := "čl. 17 st. 1" }, holds := law.scope }] }

theorem no_collision_if_term_from_law (t : Task) : ¬ Collide decreeTermFromLaw law t :=
  fun h => not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h.2.1.1⟩ h

/-- The reading not taken: čl. 18 st. 3 lets the Government say for which tasks the costs are due, so the law orders nothing for those the decree leaves out. -/
def lawDelegated : Norm Task Treated :=
  { law with exceptions := [{ source := { law.source with article := "čl. 18 st. 3" }, holds := decree.scope }] }

theorem no_collision_if_delegated (t : Task) : ¬ Collide decree lawDelegated t :=
  fun h => not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h.1.1⟩ h

end BihLaw.Findings.Bih3094
