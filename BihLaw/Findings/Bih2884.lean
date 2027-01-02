import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2884: a craftsman who repairs or deactivates weapons, Županija Posavska: 3.000–15.000 KM (čl. 63 st. 1) vs 500–1.500 KM (čl. 63 st. 2) for the same misdemeanour

Formalized in MH-2038. Zakon o oružju i streljivu, Narodne novine Županije Posavske 4/18, 11/22, 8/25 (the amendments are applied in `corpus/`).
Čl. 63 st. 2 and both ranges are of 4/18, as are tač. x and z of st. 1, which name the craftsman too; 11/22 added čl. 53a to 53d and tač. ya to yd. 8/25 changed only tač. h here, and in
čl. 53c only who issues the certificate (st. 3).

**The text.**
* čl. 63 st. 1: 'Novčanom kaznom od 3.000,00 do 15.000,00 KM, kaznit će se za prekršaj: … yc) Pravna osoba ili obrtnik koja ne prijavi onesposobljavanje vatrenog oružja u roku iz
  članka 53c. (1).'
* čl. 63 st. 2: 'Za prekršaje iz stavka (1) ovog članka kaznit će se novčanom kaznom od 500,00 do 1.500,00 KM i odgovorna osoba u pravnoj osobi, u županijskim organima državne službe,
  drugim županijskim organima, jedinicama lokalne uprave ili obrtnik.'
* čl. 53c st. 1: 'Obrtnik i pravna osoba iz članka 52. ovog Zakona dužna je da o onesposobljavanju vatrenog oružja u roku od 48 sati obavijesti nadležnu policijsku stanicu …'.

**Modelling choices.**
* Situation: an offender and the item of st. 1 that describes the omission or act. Conduct: the fine. The ranges share no amount, so both are duties. A mitigated fine (FBiH Zakon o
  prekršajima čl. 19) may go below the minimum, for a craftsman not below 100 KM (čl. 22 st. 4): it is part of what each range allows, and the witness has no mitigating circumstances.
* **What is compared.** A legal person and a craftsman are different facts, and so are the misdemeanours of the items: each is taken alone. Then st. 1 tač. yc and st. 2 have the same
  case, the craftsman who does not notify, and nothing orders them.
* **The other readings** (none is excluded by the words):
  - st. 2 takes from st. 1 the acts of every item, also those worded for legal persons only. For a craftsman it is then the general rule, the items that name the craftsman are the
    special one, and the heavier fine prevails (`settled_if_all_items_compared`). So too if 'obrtnik' in st. 2 means only the items that do not name one (`not_genuine_if_only_unnamed_items`).
  - st. 1 is compared whole, with legal persons: then st. 2 is the narrower and the lighter fine prevails (`settled_if_persons_compared_whole`). In Kanton 10 that reading decided a
    like pair (BIH-2970), because otherwise the craftsman's fine there could never be applied. Here it can be: for the items that name only a legal person.
  - 'kaznit će se … i … obrtnik' orders a second fine beside the first (`no_collision_if_added`): one person, one misdemeanour, two fines. For a company st. 2 adds a second person; for
    a craftsman there is none.
-/

namespace BihLaw.Findings.Bih2884

inductive Offender where
  /-- 'obrtnik', a natural person. -/
  | craftsman
  /-- 'pravna osoba'. -/
  | legalPerson
  /-- 'odgovorna osoba' in a legal person or a body of the canton or a municipality. -/
  | responsiblePerson
  deriving DecidableEq, Repr

/-- The items of st. 1, as far as they matter here. -/
inductive Item where
  /-- tač. yc: a deactivation not notified within 48 hours. -/
  | yc
  /-- tač. x, ya, yb, yd, z: the others that name the craftsman. -/
  | otherNamingCraftsman
  /-- The items worded for a legal person only, as tač. y (taking in a weapon without a document), which the duty of čl. 53 st. 1 puts on craftsmen too. -/
  | legalPersonOnly
  deriving DecidableEq, Repr

structure Case where
  offender : Offender
  item : Item
  /-- No graver consequences and mitigating circumstances (FBiH Zakon o prekršajima čl. 19). -/
  mitigating : Bool
  deriving DecidableEq, Repr

/-- The fine, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Posavske 4/18, 11/22, 8/25", article }

/-- A fine within a range, or below it from 100 KM with mitigation. -/
def Within (lo hi : Nat) (s : Case) (c : FineKM) : Prop := c ≤ hi ∧ (lo ≤ c ∨ (s.mitigating = true ∧ 100 ≤ c))

/-- The craftsman who does not notify a deactivation in time. -/
def NoNotice (s : Case) : Prop := s.offender = .craftsman ∧ s.item = .yc

/-- čl. 63 st. 1 tač. yc (quoted above), for the craftsman. Compliant: a fine from 3.000 to 15.000 KM. -/
def paragraph1 : Norm Case FineKM :=
  { source := src "čl. 63 st. 1 tač. yc", scope := NoNotice, deontic := .duty (Within 3000 15000) }

/-- čl. 63 st. 2 (quoted above), for the craftsman and the same misdemeanour. Compliant: a fine from 500 to 1.500 KM. -/
def paragraph2 : Norm Case FineKM :=
  { source := src "čl. 63 st. 2", scope := NoNotice, deontic := .duty (Within 500 1500) }

/-- A gunsmith who runs a craft deactivates a hunting rifle and does not notify the police within 48 hours. -/
def witness : Case := { offender := .craftsman, item := .yc, mitigating := false }

theorem no_common_fine {s : Case} (h : s.mitigating = false) (c : FineKM) : ¬ (Within 3000 15000 s c ∧ Within 500 1500 s c) := by
  intro ⟨⟨_, h1⟩, h2, _⟩
  rcases h1 with h1 | ⟨h1, _⟩
  · exact absurd (Nat.le_trans h1 h2) (by decide)
  · rw [h] at h1; exact Bool.noConfusion h1

theorem collide : Collide paragraph1 paragraph2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, no_common_fine rfl⟩

/-- The witness in words: a gunsmith who runs a craft deactivates a hunting rifle and does not notify the police within 48 hours, with no mitigating circumstances. St. 1 tač. yc names
the craftsman and asks for at least 3.000 KM; st. 2 names the craftsman for the misdemeanours of st. 1 and stops at 1.500 KM. The same person, the same omission, one act, no clause
on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict paragraph1 paragraph2 :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: the readings not taken -/

/-- St. 2 for a craftsman and the act of any item of st. 1. -/
def paragraph2AllItems : Norm Case FineKM := { paragraph2 with scope := fun s => s.offender = .craftsman }

/-- The main objection: then the item that names the craftsman is the special rule and the heavier fine prevails. -/
theorem settled_if_all_items_compared : Settled paragraph1 paragraph2AllItems :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with item := .legalPersonOnly }, rfl, fun h => Item.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 if its 'obrtnik' meant only the items of st. 1 that do not name one. -/
def paragraph2UnnamedOnly : Norm Case FineKM :=
  { paragraph2AllItems with exceptions := [{ source := src "čl. 63 st. 1 tač. x, ya, yb, yc, yd, z", holds := fun s => s.item ≠ .legalPersonOnly }] }

theorem not_genuine_if_only_unnamed_items : ¬ GenuineConflict paragraph1 paragraph2UnnamedOnly := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h : s.item = .yc := ha.1.2
  exact hb.2 _ (List.mem_singleton.mpr rfl) (show s.item ≠ .legalPersonOnly by rw [h]; decide)

/-- St. 1 tač. yc with both its offenders. -/
def paragraph1Whole : Norm Case FineKM :=
  { paragraph1 with scope := fun s => (s.offender = .craftsman ∨ s.offender = .legalPerson) ∧ s.item = .yc }

/-- Compared with legal persons counted in, st. 2 is the narrower rule and the lighter fine prevails. -/
theorem settled_if_persons_compared_whole : Settled paragraph2 paragraph1Whole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.1, h.2⟩, { witness with offender := .legalPerson }, ⟨Or.inr rfl, rfl⟩, fun h => Offender.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The fines under each paragraph, if both were imposed. -/
structure Fines where
  first : FineKM
  second : FineKM

def paragraph1Added : Norm Case Fines :=
  { source := paragraph1.source, scope := paragraph1.scope, deontic := .duty fun s f => Within 3000 15000 s f.first }

def paragraph2Added : Norm Case Fines :=
  { source := paragraph2.source, scope := paragraph2.scope, deontic := .duty fun s f => Within 500 1500 s f.second }

/-- If st. 2 added a second fine on the same craftsman, nothing would collide. -/
theorem no_collision_if_added (s : Case) : ¬ Collide paragraph1Added paragraph2Added s :=
  fun ⟨_, _, h⟩ => h ⟨3000, 500⟩ ⟨⟨by decide, Or.inl (by decide)⟩, ⟨by decide, Or.inl (by decide)⟩⟩

end BihLaw.Findings.Bih2884
