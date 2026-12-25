import BihLaw.Defeasible

/-!
# BIH-2063 (rejected): the development fee of a user who develops the land himself (FBiH Zakon o građevinskom zemljištu čl. 72 st. 2, st. 3)

* Čl. 72 st. 2: 'Ako je dodijeljeno gradsko građevinsko zemljište koje nije uređeno, korisnik tog zemljišta dužan je da izvrši uređenje na
  cijeloj površini zemljišta …, u kojem slučaju korisnik zemljišta nije dužan da plati naknadu za uređenje zemljišta.'
* Čl. 72 st. 3: 'Kada je to potrebno, sa korisnikom će se ugovoriti dinamika uređenja gradskog građevinskog zemljišta, kao i obaveze i
  sankcije za neizvršenje obaveza. Ugovorom će se utvrditi da korisnik plaća naknadu za uređenje cijele površine.'

Formalized in MH-1492.

**Why settled.** 'Ugovorom' in the second sentence of st. 3 is the contract of the first, made with the user of st. 2 'kada je to potrebno'.
So st. 3 governs the user of st. 2 with one condition more: the contract was needed. It is strictly narrower, of the same act, and prevails
(`settled`, `not_genuine`). Where no contract is needed st. 2 stands (`no_contract_apart`), so it keeps its use.

**Other readings.** If the second sentence only says what is owed on non-performance, a performing user falls under st. 2 alone
(`no_collision_if_sanction`). If it bound every user of st. 2, with or without the need, the paragraphs would collide with equal conditions
(`conflict_if_always`); but a contract nobody has to make cannot provide anything.
-/

namespace BihLaw.Findings.Bih2063

/-- A user of town building land that was allotted to them. -/
structure Case where
  /-- 'koje nije uređeno' -/
  undeveloped : Bool
  /-- 'kada je to potrebno': the development had to be contracted -/
  contractNeeded : Bool
  /-- the user does not perform the contracted works ('neizvršenje obaveza') -/
  defaults : Bool
  deriving Repr

/-- What the user is charged with for the development of the whole area. -/
inductive Charge where
  | nothing
  | fee
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)", article }

/-- Čl. 72 st. 2 (quoted above): the user of undeveloped allotted land need not pay the fee. -/
def noFee : Norm Case Charge :=
  { source := src "čl. 72 st. 2"
    scope := fun s => s.undeveloped = true
    deontic := .permission fun _ c => c = .nothing }

/-- Čl. 72 st. 3 (quoted above): the same user, where the contract is needed; the contract is to provide that the fee is paid. -/
def contractFee : Norm Case Charge :=
  { source := src "čl. 72 st. 3"
    scope := fun s => s.undeveloped = true ∧ s.contractNeeded = true
    deontic := .duty fun _ c => c = .fee }

/-- With a contract the two paragraphs do say opposite things. -/
theorem collide : Collide noFee contractFee ⟨true, true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .nothing, rfl, fun h => Charge.noConfusion h⟩

theorem settled : Settled contractFee noFee :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2063 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict noFee contractFee :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Without the need of a contract st. 3 does not reach the user. -/
theorem no_contract_apart (d : Bool) : ¬ contractFee.applies ⟨true, false, d⟩ :=
  fun h => Bool.noConfusion h.1.2

/-- The second sentence read as the sanction for a user who does not perform. -/
def feeAsSanction : Norm Case Charge :=
  { contractFee with scope := fun s => s.undeveloped = true ∧ s.contractNeeded = true ∧ s.defaults = true }

theorem no_collision_if_sanction (s : Case) (h : s.defaults = false) : ¬ Collide noFee feeAsSanction s := by
  intro hc
  have hd := hc.2.1.1.2.2
  rw [h] at hd
  exact Bool.noConfusion hd

/-- The second sentence read as binding every user of st. 2. -/
def feeAlways : Norm Case Charge :=
  { contractFee with scope := fun s => s.undeveloped = true }

theorem conflict_if_always : GenuineConflict noFee feeAlways :=
  ⟨⟨true, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      .nothing, rfl, fun h => Charge.noConfusion h⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2063
