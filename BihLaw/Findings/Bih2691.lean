import BihLaw.Defeasible

/-!
# BIH-2691: a war invalid through illness (FBiH Zakon o pravima branilaca čl. 3 st. 1 vs čl. 9 st. 3)

Formalized in MH-3075 from the project's consolidation of 33/04 to 6/26; čl. 3 as 90/17 čl. 1 replaced it, čl. 9 unchanged since 33/04.

Modelling choices.
* **The case** is a claim for the status of a 'ratni vojni invalid'. The peacetime invalid of čl. 3 st. 6 has another status and is outside.
* **Čl. 9 st. 3 is a bar for whoever has no wound or injury with visible traces**: 'može se steći samo na osnovu'. That lack is its condition. The scopes then cross: the
  bar also meets damage under 20 %, and čl. 3 also covers wounds with visible traces.
* **The bar written as a limit on every claim** (`limitOnEveryClaim`) makes čl. 3 the narrower rule, which would prevail (`settled_if_limit_on_every_claim`). It is not taken:
  the bar would then give way in every case čl. 3 admits and keep only claims that čl. 3 itself refuses (`bar_would_be_idle`).
* **The bar confined to claims that rest on a wound or injury** (`confined`) leaves the ill soldier alone (`no_collision_if_confined`). Čl. 9 st. 2, 11, 45 and 49 st. 1 speak for it, since they
  regulate the percentage, the proof and the new assessment of illness. But 'samo' and the words 'svojstvo ratnog vojnog invalida' have no such limit. No clause decides.
-/

namespace BihLaw.Findings.Bih2691

open BihLaw

/-- What damaged the organism (čl. 3 st. 1: 'ranu, povredu, bolest ili … pogoršanje bolesti'). -/
inductive Cause where
  | woundOrInjury
  | illness
  | worsenedIllness
  deriving DecidableEq, Repr

/-- A claim for the status of a war invalid. -/
structure Claim where
  /-- 'državljanin Bosne i Hercegovine' -/
  citizen : Bool
  /-- 'vršeći vojne dužnosti, druge dužnosti za ciljeve odbrane u sastavu Oružanih snaga, učestvujući u odbrani … u periodu i pod uvjetima i okolnostima iz člana 2. stav 1.', and the damage came 'zbog toga' -/
  throughService : Bool
  cause : Cause
  /-- 'vidne tragove' as čl. 9 st. 4 defines them: on the surface of the body, or damage to inner organs found by diagnostic methods, left by the wound or injury -/
  visibleTraces : Bool
  /-- 'oštećenje njegovog organizma', in per cent -/
  damage : Nat
  /-- čl. 36 st. 1: desertion, self-inflicted wounds, convictions -/
  barred : Bool
  deriving Repr

/-- What the deciding body does with the claim. -/
inductive Decision where
  | recognise
  | refuse
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

/-- Čl. 3 st. 1: 'Ratni vojni invalid je državljanin Bosne i Hercegovine koji je, vršeći vojne dužnosti, … zadobio ranu, povredu, bolest ili je vršenje dužnosti uticalo na pogoršanje bolesti, pa je zbog
toga nastupilo oštećenje njegovog organizma najmanje za 20%.' Every cause of `Cause` is enough. Exception: čl. 36 st. 1. -/
def definition : Norm Claim Decision :=
  { source := src "čl. 3 st. 1"
    enacted := 20040620
    scope := fun s => s.citizen = true ∧ s.throughService = true ∧ 20 ≤ s.damage
    exceptions := [{ source := src "čl. 36 st. 1", holds := fun s => s.barred = true }]
    deontic := .duty fun _ d => d = .recognise }

/-- 'rane ili povrede … koja je ostavila vidne tragove' -/
def visibleWound (s : Claim) : Prop := s.cause = .woundOrInjury ∧ s.visibleTraces = true

/-- Čl. 9 st. 3: 'Svojstvo ratnog vojnog invalida može se steći samo na osnovu oštećenja organizma koje je nastalo usljed rane ili povrede zadobijene pod okolnostima iz člana 3. ovog Zakona koja je
ostavila vidne tragove.' Whoever has no such wound cannot gain the status. -/
def bar : Norm Claim Decision :=
  { source := src "čl. 9 st. 3"
    enacted := 20040620
    scope := fun s => ¬ visibleWound s
    deontic := .duty fun _ d => d = .refuse }

/-- A soldier whose service in the war caused a lung disease; no wound; 40 %. -/
def illSoldier : Claim :=
  { citizen := true, throughService := true, cause := .illness, visibleTraces := false, damage := 40, barred := false }

theorem definition_applies : definition.applies illSoldier := by
  refine ⟨⟨rfl, rfl, by decide⟩, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

theorem bar_applies : bar.applies illSoldier :=
  Norm.applies_of_no_exceptions rfl (fun h => Cause.noConfusion h.1)

/-- The conditions cross: a wound with visible traces and 40 %; an illness with 10 %. -/
theorem conditions_cross : ¬ MoreSpecific definition bar ∧ ¬ MoreSpecific bar definition :=
  ⟨not_moreSpecific_of (t := { illSoldier with cause := .woundOrInjury, visibleTraces := true }) ⟨rfl, rfl, by decide⟩ (fun h => h ⟨rfl, rfl⟩),
    not_moreSpecific_of (t := { illSoldier with damage := 10 }) (fun h => Cause.noConfusion h.1) (fun h => absurd h.2.2 (by decide))⟩

/-- The witness in words: a soldier took part in the defence, fell ill with a lung disease because of the service and has damage of 40 %, without any wound. Čl. 3 st. 1 makes this person a war
invalid, since it names 'bolest' beside the wound and asks for 20 %. Čl. 9 st. 3 lets the status be gained only through a wound or injury with visible traces. The body must recognise the
status and must refuse it. Both are articles of one act, their conditions cross and no clause puts one before the other. -/
theorem conflict : GenuineConflict definition bar :=
  ⟨illSoldier,
    ⟨definition_applies, bar_applies, fun _ h => Decision.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl conditions_cross.1 conditions_cross.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other readings -/

/-- Čl. 9 st. 3 confined to claims that rest on a wound or injury. -/
def confined : Norm Claim Decision :=
  { bar with scope := fun s => s.cause = .woundOrInjury ∧ s.visibleTraces = false }

/-- Then no claim through an illness meets the bar, and nothing collides there. -/
theorem no_collision_if_confined (s : Claim) (h : s.cause ≠ .woundOrInjury) : ¬ Collide definition confined s :=
  fun hc => h hc.2.1.1.1

/-- Čl. 9 st. 3 as a limit on every claim: whoever is recognised has a wound or injury with visible traces. -/
def limitOnEveryClaim : Norm Claim Decision :=
  { bar with
    scope := fun _ => True
    deontic := .duty fun s d => d = .recognise → visibleWound s }

/-- Compared so, čl. 3 st. 1 is the narrower rule of the same act and prevails. -/
theorem settled_if_limit_on_every_claim : Settled definition limitOnEveryClaim :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { illSoldier with damage := 10 }, trivial, fun h => absurd h.2.2 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Why that comparison is not taken: where čl. 3 st. 1 does not ask for recognition, its own conditions already fail, so the 'samo' of čl. 9 st. 3 would refuse only claims that have no ground anyway. -/
theorem bar_would_be_idle (s : Claim) (h : ¬ definition.scope s) :
    s.citizen = false ∨ s.throughService = false ∨ s.damage < 20 := by
  by_cases h1 : s.citizen = true
  · by_cases h2 : s.throughService = true
    · exact Or.inr (Or.inr (Nat.lt_of_not_le fun h3 => h ⟨h1, h2, h3⟩))
    · exact Or.inr (Or.inl (by simpa using h2))
  · exact Or.inl (by simpa using h1)

end BihLaw.Findings.Bih2691
