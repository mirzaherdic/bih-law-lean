import BihLaw.Defeasible

/-!
# BIH-1699: a copy of the founder's identity card with a request for a banking licence

* State Zakon o ličnoj karti državljana Bosne i Hercegovine (ID law; Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07,
  56/08, 18/12) čl. 3 st. 7 (inserted by 18/12): "Od državljanina BiH može se tražiti kopija lične karte, samo u
  postupku revizije ili prestanka državljanstva BiH i kada je to zakonom propisano."
* FBiH Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke (Banking Agency;
  Službene novine Federacije BiH 90/17) čl. 13 st. 3 tač. a: the documents on the founders (st. 2) include "za fizička
  lica - ovjerenu fotokopiju lične karte, odnosno pasoša"; čl. 14 st. 1 tač. a: the Agency refuses the request if "nije
  dostavljena dokumentacija za izdavanje dozvole za rad propisan[a] … ovom odlukom".
* State Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97 … 60/13) čl. 2 st. 3: "Kopija putne
  isprave može se tražiti samo u postupku revizije državljanstva, prestanka državljanstva i u drugim slučajevima kada je
  to izričito zakonom propisano."

Formalized in MH-1249.

**Both govern.** Founders can be domestic natural persons (decision čl. 3 st. 2) and file the request themselves (čl. 3
st. 1). The state law protects 'državljanin BiH' against whoever asks, with no exception for entity bodies; the identity
card is uniform and valid in all of BiH (čl. 1 st. 4).

**The passport.** The decision takes a copy of the identity card 'odnosno' of the passport. A citizen over 18 residing in
BiH must have an identity card (ID law čl. 3 st. 1); a passport is issued on request (travel documents law čl. 16 st. 1,
čl. 18 st. 1). For a founder without one only the copy
of the identity card meets the decision, and that is the witness of `conflict`. For a founder with both, the way out is
closed by the travel documents law, so that no demand is lawful under all three (`no_way_out_with_passport`).

**No law prescribes the copy.** FBiH Zakon o bankama čl. 10 st. 2 asks for data on the shareholders and st. 3 lets the
Agency prescribe the documents; neither it nor the law on the Agency names an identity card or its copy. A document
prescribed by the Agency's decision is not 'zakonom propisan'. The copy that Zakon o sprečavanju pranja novca (čl. 15
st. 14) prescribes is taken by obliged entities identifying their clients, not by the Agency licensing a bank.

**"i kada je to zakonom propisano"** can add a second case or a second condition (`Reading`); the theorem holds on both.

**Priority.** Two legal orders and no clause by which either gives way: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih1699

open BihLaw

/-- A person whose identity papers an authority deals with; for the decision, a founder of a bank. -/
structure Person where
  /-- a citizen of BiH -/
  citizen : Bool
  /-- a natural person who founds a bank and whose documents čl. 13 st. 2 asks for -/
  founder : Bool
  /-- holds a passport of BiH -/
  hasPassport : Bool
  /-- the procedure is one of revision or cessation of citizenship -/
  citizenshipProcedure : Bool
  /-- a law prescribes a copy of the document for the procedure -/
  prescribedByLaw : Bool
  deriving Repr

/-- The copy the authority requires of the person. -/
inductive Demand where
  | identityCardCopy
  | passportCopy
  | noCopy
  deriving Repr, DecidableEq

/-- How the two parts of ID law čl. 3 st. 7 are joined. -/
inductive Reading where
  /-- a citizenship procedure, and also wherever a law prescribes the copy -/
  | twoCases
  /-- only a citizenship procedure, and there only if a law prescribes it -/
  | bothConditions
  deriving Repr, DecidableEq

/-- When a copy of the identity card may be asked for. -/
def MayAsk (r : Reading) (s : Person) : Prop :=
  match r with
  | .twoCases => s.citizenshipProcedure = true ∨ s.prescribedByLaw = true
  | .bothConditions => s.citizenshipProcedure = true ∧ s.prescribedByLaw = true

/-- ID law čl. 3 st. 7 (quoted above). Condition encoded: the person asked is a citizen of BiH. Compliant: no copy of the
identity card is required, unless `MayAsk`. -/
def noCardCopy (r : Reading) : Norm Person Demand :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12",
        article := "čl. 3 st. 7" }
    scope := fun s => s.citizen = true
    deontic := .duty fun s c => c = .identityCardCopy → MayAsk r s }

/-- Travel documents law čl. 2 st. 3 (quoted above), for the passport of a citizen. Compliant: no copy of the passport is
required, except in a citizenship procedure or where a law prescribes it. -/
def noPassportCopy : Norm Person Demand :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 2 st. 3" }
    scope := fun s => s.citizen = true ∧ s.hasPassport = true
    deontic := .duty fun s c => c = .passportCopy → (s.citizenshipProcedure = true ∨ s.prescribedByLaw = true) }

/-- Decision čl. 13 st. 3 tač. a (quoted above). Condition encoded: a natural person who founds a bank and whose documents
st. 2 asks for. Compliant: the Agency requires a copy of the identity card, or of the passport if the founder has one. -/
def founderCopy : Norm Person Demand :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
        gazette := "Službene novine Federacije BiH 90/17",
        article := "čl. 13 st. 3 tač. a" }
    scope := fun s => s.founder = true
    deontic := .duty fun s c => c = .identityCardCopy ∨ (c = .passportCopy ∧ s.hasPassport = true) }

/-- The witness: a citizen of BiH without a passport who founds a bank with a qualifying holding; no citizenship
procedure, and no law prescribes the copy. -/
def founder : Person := ⟨true, true, false, false, false⟩

/-- **BIH-1699.** The Agency must require a certified copy of the founder's identity card, as there is no passport; the
state law forbids asking a citizen for one here. On either reading of čl. 3 st. 7 no demand honours both. -/
theorem conflict (r : Reading) : GenuineConflict (noCardCopy r) founderCopy := by
  refine ⟨founder, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [noCardCopy, founderCopy]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  rcases h2 with h2 | ⟨_, h2⟩
  · have h := h1 h2
    cases r
    · rcases h with h | h <;> cases h
    · cases h.1
  · cases h2

/-- For a founder who has a passport too, the two state laws together leave no demand that meets the decision. -/
theorem no_way_out_with_passport (r : Reading) (c : Demand) :
    let s : Person := ⟨true, true, true, false, false⟩
    ¬ ((c = .identityCardCopy → MayAsk r s) ∧
       (c = .passportCopy → (s.citizenshipProcedure = true ∨ s.prescribedByLaw = true)) ∧
       (c = .identityCardCopy ∨ (c = .passportCopy ∧ s.hasPassport = true))) := by
  intro s ⟨h1, h2, h3⟩
  rcases h3 with h3 | ⟨h3, _⟩
  · have h := h1 h3
    cases r
    · rcases h with h | h <;> cases h
    · cases h.1
  · rcases h2 h3 with h | h <;> cases h

end BihLaw.Findings.Bih1699
