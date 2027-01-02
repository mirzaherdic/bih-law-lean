import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2882: acquiring, holding or carrying a category B weapon without a document, Županija Posavska: 1.500–5.000 KM (čl. 60 st. 1 tač. a with čl. 8 st. 3) vs 800–2.000 KM (čl. 61 st. 1 tač. a with čl. 6 st. 5)

Formalized in MH-2038. Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25 (the amendments are applied in `corpus/`).
Čl. 60 is of 4/18. 11/22 wrote čl. 6 and 8 and tač. a of čl. 61 st. 1. 8/25 added čl. 6 st. 10 and čl. 8 st. 5 and 6 and touched none of the words used here.

**The text.**
* čl. 60 st. 1: 'Novčanom kaznom od 1500,00 do 5.000,00 KM kaznit će se za prekršaj: a) tko bez odobrenja nabavi, drži ili nosi oružje kategorije B, dijelove za
  vatreno oružje ili streljivo, kad je za nabavljanje tog oružja, dijelova za oružje i streljivo potrebno odobrenje (članak 8. Stavak (3))'.
* čl. 61 st. 1: 'Novčanom kaznom od 800,00 do 2.000,00 KM kaznit će se fizička osoba za prekršaj: a) Tko postupi protivno odredbama članka 6.ovog Zakona.'
* čl. 6 st. 5: 'Zabranjeno je nabavljanje, posjedovanje, držanje ili nošenje oružja i bitnih dijelova kategorije B bez odgovarajuće isprave o oružju.'
* čl. 8 st. 3: 'Zabranjeno je nabavljanje, držanje ili nošenje oružja kategorije B bez odgovarajuće isprave o oružju.'

**Modelling choices.**
* One misdemeanour: čl. 6 st. 5 and čl. 8 st. 3 state one prohibition twice (`docs/method/conflicts--fines-and-penalties.md`, 'Two fine ranges for one act').
  FBiH Zakon o prekršajima čl. 24 then has nothing to join. Were they two, nothing would collide (`no_collision_if_two`).
* Conduct: the fine. The ranges share 1.500 to 2.000 KM, so čl. 60 is read as leaving every amount in its range to the court and čl. 61 as a limit, as in BIH-0096. Read as two
  duties only, nothing collides. The witness amount, 3.000 KM, is above a ceiling, which mitigation (čl. 19) does not touch.
* Čl. 61 st. 1 tač. a covers every ban of čl. 6; they are different facts, so only st. 5 is compared. Ammunition of category B is in none of them.
* **What each item covers.** 'Bez odobrenja' is read by the words as without the approval to acquire, one of the documents of čl. 9 st. 1 (tač. a). Who acquired with an approval
  and then carries the weapon on a licence that only allows keeping it (čl. 9 st. 1 tač. b, c) is without the proper document, but not without an approval: čl. 61 only. Ammunition
  bought without an approval: čl. 60 only. Since tač. a cites čl. 8 st. 3, an heir with a licence but no approval (čl. 27 st. 2) is not fined.
* **Specialis.** Tač. a names the weapon with its parts and ammunition, one list compared whole, so the conditions cross. Were the weapon taken alone, čl. 60 would be the
  narrower and prevail (`settled_if_weapon_alone`); were 'bez odobrenja' also read as 'without the proper document', as the cited čl. 8 st. 3 says, the two would have the same cases
  and the conflict would stay (`conflict_if_weapon_alone_and_same_condition`). No words of the act decide between these.
* Čl. 62 st. 1 tač. c (400 to 1.000 KM, holding or carrying without the document) cites čl. 21 st. 3. It does not reach the witness, who acquires;
  for who only holds (`collide_holder`) it is a third range and leaves the collision of the other two as it is.
-/

namespace BihLaw.Findings.Bih2882

inductive Object where
  /-- A weapon of category B. -/
  | weapon
  /-- An essential part of one. -/
  | part
  /-- Ammunition whose acquisition needs an approval. -/
  | ammunition
  deriving DecidableEq, Repr

inductive Act where
  | acquire
  /-- To hold, which is also to possess (čl. 5 tač. e item 2). -/
  | hold
  | carry
  deriving DecidableEq, Repr

structure Case where
  naturalPerson : Bool
  object : Object
  act : Act
  /-- The person has, or acquired the thing with, the approval to acquire it (čl. 9 st. 1 tač. a). -/
  approval : Bool
  /-- The person has the document this act needs (čl. 9). -/
  properDocument : Bool
  deriving DecidableEq, Repr

/-- The fine, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article }

/-- čl. 60 st. 1 tač. a (quoted above). Conditions encoded: a natural person (the title of čl. 60) who acquires, holds or carries a category B weapon, parts or ammunition
without an approval and without the document čl. 8 st. 3 asks for. Allowed: any fine from 1.500 to 5.000 KM. -/
def range60 : Norm Case FineKM :=
  { source := src "čl. 60 st. 1 tač. a"
    scope := fun s => s.naturalPerson = true ∧ s.approval = false ∧ s.properDocument = false
    deontic := .permission fun _ c => 1500 ≤ c ∧ c ≤ 5000 }

/-- čl. 61 st. 1 tač. a with čl. 6 st. 5 (quoted above). Conditions encoded: a natural person who acquires, possesses, holds or carries a category B weapon or an essential
part without the proper document. Compliant: a fine from 800 to 2.000 KM. -/
def range61 : Norm Case FineKM :=
  { source := src "čl. 61 st. 1 tač. a, čl. 6 st. 5"
    scope := fun s => s.naturalPerson = true ∧ s.object ≠ .ammunition ∧ s.properDocument = false
    deontic := .duty fun _ c => 800 ≤ c ∧ c ≤ 2000 }

/-- A person who buys a pistol from an acquaintance without any approval. -/
def witness : Case := { naturalPerson := true, object := .weapon, act := .acquire, approval := false, properDocument := false }

/-- The same purchase of ammunition: čl. 60 only. -/
def rounds : Case := { witness with object := .ammunition }

/-- An owner with an approval and a licence to keep the pistol, who carries it: čl. 61 only. -/
def carrier : Case := { witness with act := .carry, approval := true }

theorem collide : Collide range60 range61 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    ⟨3000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The same collision for a person who only holds a pistol without any document. Holding a category B weapon is no offence of the FBiH Krivični zakon (čl. 371 st. 1 asks for
weapons 'čija nabavka građanima uopće nije dozvoljena'), while buying one without authority is. -/
theorem collide_holder : Collide range60 range61 { witness with act := .hold } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
    ⟨3000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The witness in words: a person buys a pistol from an acquaintance without an approval. Čl. 60 st. 1 tač. a lets the court fine them 3.000 KM; čl. 61 st. 1 tač. a, for
the breach of the same prohibition written in čl. 6 st. 5, stops at 2.000 KM. Čl. 60 also covers ammunition, čl. 61 also who has an approval but not the document the act needs,
so neither is the special rule. One act, no clause on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict range60 range61 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := rounds) ⟨rfl, rfl, rfl⟩ (fun h => h.2.1 rfl))
      (not_moreSpecific_of (t := carrier) ⟨rfl, by decide, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 60 st. 1 tač. a for weapons alone. -/
def range60Weapon : Norm Case FineKM :=
  { range60 with scope := fun s => s.object = .weapon ∧ range60.scope s }

/-- Čl. 61 st. 1 tač. a for weapons alone. -/
def range61Weapon : Norm Case FineKM :=
  { range61 with scope := fun s => s.object = .weapon ∧ range61.scope s }

/-- The main objection: taken for weapons alone, čl. 60 is the narrower rule (no approval at all) and prevails. -/
theorem settled_if_weapon_alone : Settled range60Weapon range61Weapon :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, by rw [h.1]; decide, h.2.2.2⟩,
      carrier, ⟨rfl, rfl, by decide, rfl⟩, fun h => Bool.noConfusion h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 60 for weapons alone, with 'bez odobrenja' read as the cited čl. 8 st. 3 words it: without the proper document. -/
def range60WeaponNoDocument : Norm Case FineKM :=
  { range60 with scope := fun s => s.object = .weapon ∧ s.naturalPerson = true ∧ s.properDocument = false }

/-- Then the two items have the same cases and the conflict stays. -/
theorem conflict_if_weapon_alone_and_same_condition : GenuineConflict range60WeaponNoDocument range61Weapon :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩,
      ⟨3000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩,
    unsettled_within_act rfl rfl
      (fun _ => ⟨fun h => ⟨h.1, h.2.1, by rw [h.1]; decide, h.2.2⟩, fun h => ⟨h.1, h.2.1, h.2.2.2⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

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

end BihLaw.Findings.Bih2882
