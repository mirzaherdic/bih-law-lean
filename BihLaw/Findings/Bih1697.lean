import BihLaw.Defeasible

/-!
# BIH-1697: a copy of the identity card for a diplomatic passport

* State Zakon o ličnoj karti državljana Bosne i Hercegovine (ID law; Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07,
  56/08, 18/12) čl. 3 st. 7 (inserted by 18/12): "Od državljanina BiH može se tražiti kopija lične karte, samo u
  postupku revizije ili prestanka državljanstva BiH i kada je to zakonom propisano."
* State Pravilnik o izdavanju diplomatskih pasoša (Službeni glasnik BiH 95/14, 28/18, 36/20) čl. 6 tač. a: "Za
  izdavanje diplomatskog pasoša prilaže se sljedeće: a) fotokopija lične karte;"

Formalized in MH-1249.

**Both govern.** Diplomatic passports are travel documents for citizens of BiH (Zakon o putnim ispravama BiH čl. 4 st. 1),
so the person whose card is copied is a citizen. The Ministry of Foreign Affairs issues them (rulebook čl. 2).

**No law prescribes the copy.** The travel documents law, under which the rulebook was made, asks that the identity card
be shown ("daje na uvid ličnu kartu", čl. 19 st. 1); for the diplomatic passport it says only who files the request
(čl. 18 st. 1, čl. 20 st. 1) and that the Ministry prescribes the form (čl. 16 st. 2). A search of the state and FBiH
laws in `corpus/` for a copy of an identity card found none for a passport. A rulebook is not 'zakon'.

**"i kada je to zakonom propisano"** can add a second case or a second condition (`Reading`). The parallel čl. 2 st. 3 of
the travel documents law ("i u drugim slučajevima kada je to izričito zakonom propisano") speaks for the first. The
theorem holds on both.

**"Tražiti".** The rulebook does not address the citizen: the request is filed by the body, or for a diplomat at the
Ministry's seat by the head of the unit (čl. 5). Making the copy a condition of the passport is read as asking the
citizen for it: the card is the citizen's, who need not even show it unless a law says so (ID law čl. 3 st. 4). Where the
body already holds a copy nothing is asked of the citizen; that case is left out of the ID law's scope
(`copyFromHolder`).

**Priority.** A law and a bylaw of one legal order: the law prevails (`law_prevails`), the rulebook is unlawful where it
collides, and nothing settles the pair (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih1697

open BihLaw

/-- A request for a document or right that concerns a person with an identity card. -/
structure Request where
  /-- the holder of the card is a citizen of BiH -/
  citizen : Bool
  /-- the request is for a diplomatic passport -/
  diplomaticPassport : Bool
  /-- no copy is on file: it would have to come from the holder -/
  copyFromHolder : Bool
  /-- the procedure is one of revision or cessation of citizenship -/
  citizenshipProcedure : Bool
  /-- a law prescribes a copy of the identity card for the procedure -/
  prescribedByLaw : Bool
  deriving Repr

/-- What the authority does about the copy. -/
inductive Handling where
  /-- makes the copy a condition of deciding -/
  | requiresCopy
  /-- decides without it (the card may still be shown) -/
  | decidesWithout
  deriving Repr, DecidableEq

/-- How the two parts of čl. 3 st. 7 are joined. -/
inductive Reading where
  /-- a citizenship procedure, and also wherever a law prescribes the copy -/
  | twoCases
  /-- only a citizenship procedure, and there only if a law prescribes it -/
  | bothConditions
  deriving Repr, DecidableEq

/-- When a copy may be asked for. -/
def MayAsk (r : Reading) (s : Request) : Prop :=
  match r with
  | .twoCases => s.citizenshipProcedure = true ∨ s.prescribedByLaw = true
  | .bothConditions => s.citizenshipProcedure = true ∧ s.prescribedByLaw = true

/-- ID law čl. 3 st. 7 (quoted above). Conditions encoded: the holder is a citizen of BiH and the copy would have to come
from them. Compliant: the copy is not required, unless `MayAsk`. -/
def noCopy (r : Reading) : Norm Request Handling :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12",
        article := "čl. 3 st. 7" }
    scope := fun s => s.citizen = true ∧ s.copyFromHolder = true
    deontic := .duty fun s c => c = .requiresCopy → MayAsk r s }

/-- Rulebook čl. 6 tač. a (quoted above). Condition encoded: a request for a diplomatic passport. Compliant: the copy is
a condition of the passport. -/
def copyEnclosed : Norm Request Handling :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Pravilnik o izdavanju diplomatskih pasoša",
        gazette := "Službeni glasnik BiH 95/14, 28/18, 36/20",
        article := "čl. 6 tač. a" }
    scope := fun s => s.diplomaticPassport = true
    deontic := .duty fun _ c => c = .requiresCopy }

/-- The witness: a diplomat at the Ministry's seat, a citizen, for whom a first diplomatic passport is requested; no copy
is on file, the procedure is no citizenship procedure and no law prescribes the copy. -/
def diplomat : Request := ⟨true, true, true, false, false⟩

/-- **BIH-1697.** For the diplomat's passport the rulebook makes a photocopy of the identity card a condition; the ID law
forbids asking a citizen for one here. On either reading of čl. 3 st. 7 no handling of the request honours both. -/
theorem conflict (r : Reading) : GenuineConflict (noCopy r) copyEnclosed := by
  refine ⟨diplomat, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by simp [noCopy, copyEnclosed]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h := h1 h2
  cases r
  · rcases h with h | h <;> cases h
  · cases h.1

/-- The law is the norm to apply. -/
theorem law_prevails (r : Reading) : Prevails (noCopy r) copyEnclosed diplomat :=
  (superior_beats_posterior (a := noCopy r) (b := copyEnclosed) (s := diplomat) rfl
    (show Rank.Above .law .bylaw by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) (Norm.applies_of_no_exceptions rfl rfl)).2

end BihLaw.Findings.Bih1697
