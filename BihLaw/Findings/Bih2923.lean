import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2923 (rejected): unsafe keeping of a weapon by its owner in Kanton Sarajevo: a fine of 500 to 1.000 KM (čl. 76 st. 1 tač. a) vs 1.000 to 2.000 KM (čl. 77 st. 1 tač. l with čl. 43 st. 1)

Decided in MH-2045: two rules, so two misdemeanours, each with its own fine; nothing collides.

Zakon o nabavljanju, držanju i nošenju oružja i municije (Službene novine Kantona Sarajevo 18/26). Čl. 76 st. 1: 'Novčanom kaznom od 500,00 do
1.000,00 KM kaznit će se za prekršaj fizičko lice: a) koje ne ispunjava uslove za siguran smještaj i čuvanje oružja (član 11. stav (5) tačka c) ovog
zakona);'. Čl. 77 st. 1: 'Novčanom kaznom od 1.000,00 do 2.000,00 KM kaznit će se za prekršaj fizičko lice koje: … l) postupi suprotno odredbama člana
43. ovog zakona;'. Čl. 11 st. 5 tač. c, among the special conditions of the approval to acquire: 'da ispunjava uslove za siguran smještaj i čuvanje oružja o
čemu daje pismenu izjavu …'. Čl. 43 st. 1: 'Oružje i municija moraju se čuvati tako da nisu dostupni fizičkom licu koje nije ovlašteno posjedovati ga,
a naročito djeci, zaključani i odvojeni u metalnom ormaru, sefu ili sličnom spremištu …'.

Modelling choices.
* Situation: a natural person with a weapon; whether there is the storage the conditions ask for; whether the weapon is kept by that person, and
  whether it is locked in the storage.
* **Two rules** (`docs/method/conflicts--fines-and-penalties.md`, 'Two fine ranges for one act': points that punish breaches of different rules are two
  misdemeanours, though by one act). Each point names its own rule. Čl. 11 st. 5 tač. c is about what the person has: the storage, stated before any
  weapon is bought. Čl. 43 st. 1 is about what is done with the weapon. Each can be broken alone: an owner with a cabinet who leaves the pistol on
  the table (`only_keeping`), and an owner without one whose weapon lies with a dealer (`only_storage`, čl. 43 st. 3). An inference from the
  articles cited; no words say how many misdemeanours there are.
* Then a fine is fixed for each (FBiH Zakon o prekršajima čl. 2 st. 1, čl. 24 st. 1) and each range bounds its own.
* What the storage must be is laid down by a bylaw (čl. 21 st. 7) that is not in the corpus; it is read as the cabinet, safe or like storage of čl. 43 st. 1.
* Čl. 3 (persons who carry weapons under special rules) is an exception of both.
-/

namespace BihLaw.Findings.Bih2923

structure Case where
  naturalPerson : Bool
  /-- Has storage that meets the conditions (čl. 11 st. 5 tač. c). -/
  storage : Bool
  /-- Keeps the weapon himself or herself (not left with a dealer, a club or another licensed person, čl. 43 st. 3). -/
  keepsWeapon : Bool
  /-- The weapon is locked away in that storage. -/
  locked : Bool
  /-- A person of čl. 3. -/
  service : Bool
  /-- The court mitigates the fine (Zakon o prekršajima čl. 19). -/
  mitigated : Bool
  deriving Repr

/-- One fine for each point (Zakon o prekršajima čl. 24 st. 1), in KM. -/
structure Fines where
  forStorage : Nat
  forKeeping : Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije"
    gazette := "Službene novine Kantona Sarajevo 18/26", article }

def serviceException : Exception Case :=
  { source := src "čl. 3", holds := fun s => s.service = true }

/-- A fine within a range, or a mitigated one from 30 KM (Zakon o prekršajima čl. 19, čl. 22 st. 4). -/
def Within (lo hi : Nat) (s : Case) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigated = true ∧ 30 ≤ c)) ∧ c ≤ hi

/-- Čl. 76 st. 1 tač. a's conditions: a natural person without the storage of čl. 11 st. 5 tač. c. -/
def StorageMissing (s : Case) : Prop := s.naturalPerson = true ∧ s.storage = false

/-- Čl. 77 st. 1 tač. l's conditions, for čl. 43 st. 1: a natural person keeps the weapon otherwise than locked in such storage. -/
def KeptUnsafely (s : Case) : Prop :=
  s.naturalPerson = true ∧ s.keepsWeapon = true ∧ ¬ (s.storage = true ∧ s.locked = true)

/-- Čl. 76 st. 1 tač. a: 500 to 1.000 KM for the missing storage. -/
def storageFine : Norm Case Fines :=
  { source := src "čl. 76 st. 1 tač. a, čl. 11 st. 5 tač. c", scope := StorageMissing, exceptions := [serviceException]
    deontic := .duty fun s f => Within 500 1000 s f.forStorage }

/-- Čl. 77 st. 1 tač. l with čl. 43 st. 1: 1.000 to 2.000 KM for the unsafe keeping. -/
def keepingFine : Norm Case Fines :=
  { source := src "čl. 77 st. 1 tač. l, čl. 43 st. 1", scope := KeptUnsafely, exceptions := [serviceException]
    deontic := .duty fun s f => Within 1000 2000 s f.forKeeping }

/-- No cabinet, the pistol in an unlocked drawer: both points apply. -/
def drawer : Case :=
  { naturalPerson := true, storage := false, keepsWeapon := true, locked := false, service := false, mitigated := false }

theorem ordinary {s : Case} (h : s.service = false) : ∀ e ∈ [serviceException], ¬ e.holds s := by
  intro e he hs
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion (h.symm.trans hs)

theorem drawer_both : storageFine.applies drawer ∧ keepingFine.applies drawer :=
  ⟨⟨⟨rfl, rfl⟩, ordinary rfl⟩, ⟨rfl, rfl, fun h => Bool.noConfusion h.1⟩, ordinary rfl⟩

/-- An owner with a cabinet who leaves the pistol out breaks only čl. 43 st. 1. -/
theorem only_keeping : KeptUnsafely { drawer with storage := true } ∧ ¬ StorageMissing { drawer with storage := true } :=
  ⟨⟨rfl, rfl, fun h => Bool.noConfusion h.2⟩, fun h => Bool.noConfusion h.2⟩

/-- An owner without a cabinet whose weapon lies with a dealer breaks only the condition of čl. 11 st. 5 tač. c. -/
theorem only_storage : StorageMissing { drawer with keepsWeapon := false } ∧ ¬ KeptUnsafely { drawer with keepsWeapon := false } :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩

/-- Each range bounds its own fine: 1.000 KM for the storage and 1.000 KM for the keeping meet both. -/
theorem no_collision (s : Case) : ¬ Collide storageFine keepingFine s :=
  fun h => h.2.2 ⟨1000, 1000⟩ ⟨⟨Or.inl (by decide), by decide⟩, Or.inl (by decide), by decide⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict storageFine keepingFine :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ## Controls: the reading not taken, one misdemeanour described twice -/

/-- One fine for both points. Čl. 76 st. 1 tač. a as the duty to stay within its range. -/
def storageOne : Norm Case Nat :=
  { source := storageFine.source, scope := StorageMissing, exceptions := [serviceException]
    deontic := .duty fun s c => Within 500 1000 s c }

/-- Čl. 77 st. 1 tač. l as the permission to fine within its range. -/
def keepingOne : Norm Case Nat :=
  { source := keepingFine.source, scope := KeptUnsafely, exceptions := [serviceException]
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 2000 }

theorem collide_if_one : Collide keepingOne storageOne drawer :=
  ⟨⟨drawer_both.2.1, ordinary rfl⟩, ⟨drawer_both.1.1, ordinary rfl⟩, 1500, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Were they one misdemeanour, the conditions would cross and the conflict would be genuine. -/
theorem genuine_if_one : GenuineConflict keepingOne storageOne :=
  ⟨drawer, collide_if_one, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of only_keeping.1 only_keeping.2) (not_moreSpecific_of only_storage.1 only_storage.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 76 st. 1 tač. a if it reached only a person who keeps the weapon. -/
def storageOneAtHome : Norm Case Nat :=
  { storageOne with scope := fun s => StorageMissing s ∧ s.keepsWeapon = true }

/-- Then it would be the narrower rule, and even as one misdemeanour the pair would be settled for the lower range. -/
theorem settled_if_one_and_at_home : Settled storageOneAtHome keepingOne :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2, fun k => Bool.noConfusion (h.1.2.symm.trans k.1)⟩, { drawer with storage := true },
      only_keeping.1, fun h => only_keeping.2 h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2923
