import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2883: converting a gas pistol so that it fires live ammunition, Županija Posavska: 1.500–5.000 KM (čl. 60 st. 1 tač. d with čl. 53 st. 2) vs 800–2.000 KM (čl. 61 st. 1 tač. a with čl. 6 st. 9)

Formalized in MH-2038. Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25 (the amendments are applied in `corpus/`).
Čl. 53 and 60 are of 4/18; 11/22 wrote čl. 5 and 6 and tač. a of čl. 61 st. 1. 8/25 touched none of the words used here.

**The text.**
* čl. 60 st. 1: 'Novčanom kaznom od 1500,00 do 5.000,00 KM kaznit će se za prekršaj: … d) tko izradi ili prepravi konvertibilno oružje u vatreno oružje, na način da može
  ispaljivati zrno, kuglu, sačmu ili druge projektile (Članak 53. Stavak (2)).'
* čl. 61 st. 1: 'Novčanom kaznom od 800,00 do 2.000,00 KM kaznit će se fizička osoba za prekršaj: a) Tko postupi protivno odredbama članka 6.ovog Zakona.'
* čl. 6 st. 9: 'Zabranjeno je popravljanje, modifikacija ili prepravljanje zračnog, plinskog, airsoft i paintball naprava i reprodukcije oružja, za ispaljivanje bojevog streljiva,
  kao i svakog drugog oružja, osim onog navedenog u članku 53. ovog Zakona.'
* čl. 5 tač. a item 21: 'konvertibilno oružje' is 'plinsko, startno i signalno oružje, kao i svako drugo oružje koje ima cijev i izgledom podsjeća na vatreno oružje i koje se …
  može prepraviti tako da ispaljuje bojevo streljivo'.

**Modelling choices.**
* One misdemeanour: both prohibitions forbid the same conversion of the same thing (`docs/method/conflicts--fines-and-penalties.md`, 'Two fine ranges for one act'). Were they two,
  nothing would collide (`no_collision_if_two`).
* Conduct: the fine, with čl. 60 as the permission to use its range and čl. 61 as the limit (as in BIH-0096 and BIH-2882). Read as two duties only, 1.500 to 2.000 KM meets both.
* **'Osim onog navedenog u članku 53'** is read with the words it follows, 'svakog drugog oružja': čl. 53 st. 1 lets authorised workshops take in weapons with a document, and a ban on
  altering any other weapon needs that exception. A gas weapon is named before, and is no 'drugo oružje'. On the other reading the exception takes out every weapon čl. 53 names, also
  the convertible one of st. 2; then čl. 60 alone applies (`no_collision_if_article53_excepts_convertible`). The place of the words speaks for the first reading, and decides nothing.
* **Specialis.** The prohibitions are compared whole and cross: čl. 53 st. 2 also covers making, and projectiles that are no live ammunition; čl. 6 st. 9 also repairs, and a firearm
  that is not convertible. Were only the conversion of a gas weapon compared in čl. 6 st. 9, that would be the narrower rule and the lighter fine would prevail
  (`settled_if_gas_conversion_alone`). No words decide this either.
-/

namespace BihLaw.Findings.Bih2883

inductive Thing where
  /-- 'plinsko oružje' (čl. 5 tač. a item 19). -/
  | gas
  /-- An air weapon, airsoft or paintball device, or a reproduction. -/
  | airOrReproduction
  /-- 'startno i signalno oružje'. -/
  | signal
  /-- Any other weapon, as a hunting rifle. -/
  | other
  deriving DecidableEq, Repr

inductive Act where
  | make
  | convert
  | repair
  deriving DecidableEq, Repr

/-- What the thing can fire after the act. -/
inductive Fires where
  | liveAmmunition
  /-- A bullet, ball, shot or other projectile that is no live ammunition. -/
  | otherProjectile
  | nothing
  deriving DecidableEq, Repr

structure Case where
  naturalPerson : Bool
  thing : Thing
  /-- It has a barrel, looks like a firearm and can be converted (čl. 5 tač. a item 21). -/
  convertible : Bool
  act : Act
  fires : Fires
  /-- A weapon with a document, taken in by an authorised workshop (čl. 53 st. 1). -/
  workshop53 : Bool
  deriving DecidableEq, Repr

/-- The fine, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article }

/-- čl. 60 st. 1 tač. d with čl. 53 st. 2 (quoted above). Conditions encoded: a natural person (the title of čl. 60) makes or converts a convertible weapon into a firearm
that fires a projectile. Allowed: any fine from 1.500 to 5.000 KM. -/
def range60 : Norm Case FineKM :=
  { source := src "čl. 60 st. 1 tač. d, čl. 53 st. 2"
    scope := fun s => s.naturalPerson = true ∧ s.convertible = true ∧ s.act ≠ .repair ∧ s.fires ≠ .nothing
    deontic := .permission fun _ c => 1500 ≤ c ∧ c ≤ 5000 }

/-- The things čl. 6 st. 9 covers: those named, and every other weapon except the one of čl. 53 st. 1. -/
def Covered (s : Case) : Prop := s.thing = .gas ∨ s.thing = .airOrReproduction ∨ s.workshop53 = false

/-- čl. 61 st. 1 tač. a with čl. 6 st. 9 (quoted above). Conditions encoded: a natural person repairs, modifies or converts a covered thing so that it fires live ammunition.
Compliant: a fine from 800 to 2.000 KM. -/
def range61 : Norm Case FineKM :=
  { source := src "čl. 61 st. 1 tač. a, čl. 6 st. 9"
    scope := fun s => s.naturalPerson = true ∧ Covered s ∧ s.act ≠ .make ∧ s.fires = .liveAmmunition
    deontic := .duty fun _ c => 800 ≤ c ∧ c ≤ 2000 }

/-- A person converts a gas pistol at home so that it fires live rounds. -/
def witness : Case :=
  { naturalPerson := true, thing := .gas, convertible := true, act := .convert, fires := .liveAmmunition, workshop53 := false }

/-- The same pistol, converted to fire steel balls: čl. 60 only. -/
def balls : Case := { witness with fires := .otherProjectile }

/-- A hunting rifle altered at home: čl. 61 only. -/
def rifle : Case := { witness with thing := .other, convertible := false }

theorem collide : Collide range60 range61 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide, rfl⟩,
    ⟨3000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The witness in words: a person converts a gas pistol that looks like a firearm so that it fires live rounds. It is a convertible weapon, so čl. 60 st. 1 tač. d lets the court
fine them 3.000 KM; it is a gas weapon converted for live ammunition, so čl. 61 st. 1 tač. a with čl. 6 st. 9 stops at 2.000 KM. Each item also has cases the other lacks; one act, no
clause on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict range60 range61 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := balls) ⟨rfl, rfl, by decide, by decide⟩ (fun h => Fires.noConfusion h.2.2.2))
      (not_moreSpecific_of (t := rifle) ⟨rfl, Or.inr (Or.inr rfl), by decide, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 6 st. 9 if its last words took out every weapon čl. 53 names, also the convertible one of st. 2. -/
def range61Excepting : Norm Case FineKM :=
  { range61 with exceptions := [{ source := src "čl. 6 st. 9, čl. 53 st. 2", holds := fun s => s.convertible = true }] }

/-- The main objection: then no case falls under both items. -/
theorem no_collision_if_article53_excepts_convertible (s : Case) : ¬ Collide range60 range61Excepting s :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.mpr rfl) hc.1.1.2.1

theorem not_genuine_if_article53_excepts_convertible : ¬ GenuineConflict range60 range61Excepting :=
  fun ⟨s, h⟩ => no_collision_if_article53_excepts_convertible s h.1

/-- Čl. 6 st. 9 cut down to the conversion of a gas weapon that can be converted. -/
def range61Gas : Norm Case FineKM :=
  { range61 with scope := fun s => s.naturalPerson = true ∧ s.thing = .gas ∧ s.convertible = true ∧ s.act = .convert ∧ s.fires = .liveAmmunition }

/-- Compared for that case alone, čl. 61 is the narrower rule and the lighter fine prevails. -/
theorem settled_if_gas_conversion_alone : Settled range61Gas range60 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.1, by rw [h.2.2.2.1]; decide, by rw [h.2.2.2.2]; decide⟩,
      balls, ⟨rfl, rfl, by decide, by decide⟩, fun h => Fires.noConfusion h.2.2.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Which item a fine is fixed under, were they two misdemeanours. -/
inductive Offence where
  | under60
  | under61
  deriving DecidableEq, Repr

/-- The fines fixed for each of two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1). -/
abbrev Fines := Offence → FineKM

def range60IfTwo : Norm Case Fines :=
  { source := range60.source, scope := range60.scope
    deontic := .permission fun _ f => (1500 ≤ f .under60 ∧ f .under60 ≤ 5000) ∧ 800 ≤ f .under61 ∧ f .under61 ≤ 2000 }

def range61IfTwo : Norm Case Fines :=
  { source := range61.source, scope := range61.scope
    deontic := .duty fun _ f => 800 ≤ f .under61 ∧ f .under61 ≤ 2000 }

/-- Two misdemeanours, each with its own fine: nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range60IfTwo range61IfTwo s :=
  fun ⟨_, _, _, h, hn⟩ => hn h.2

end BihLaw.Findings.Bih2883
