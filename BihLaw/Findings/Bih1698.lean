import BihLaw.Defeasible

/-!
# BIH-1698: a copy of the identity card for registration as an excise payer

* State Zakon o ličnoj karti državljana Bosne i Hercegovine (ID law; Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07,
  56/08, 18/12) čl. 3 st. 7 (inserted by 18/12): "Od državljanina BiH može se tražiti kopija lične karte, samo u
  postupku revizije ili prestanka državljanstva BiH i kada je to zakonom propisano."
* State Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza (Službeni glasnik BiH
  51/12, 68/16) čl. 15 st. 1: "Obveznik akcize uz zahtjev podnosi u fotokopiji uz predočenje originala ili ovjerenoj
  fotokopiji, sljedeću dokumentaciju: … b) fizičko lice-preduzetnik … 3) ličnu kartu fizičkog lica-preduzetnika"; čl. 16
  st. 1: "Podnosilac zahtjeva dužan je priložiti propisanu dokumentaciju iz ovog Pravilnika u fotokopiji uz predočenje
  originala ili ovjerenoj fotokopiji."

Formalized in MH-1249.

**The case.** The candidate named tač. f, the certified copy of the *previous* owner's card, which is asked of another
person than its holder. The theorem takes tač. b, where the applicant is the holder: an entrepreneur who registers for
excise and is asked for a copy of their own card. The same demand stands in čl. 15 st. 1 tač. a, c, d and f, čl. 12
(VAT) and čl. 13 (foreign trade).

**Both govern.** An entrepreneur can be an excise payer (Zakon o akcizama čl. 12 st. 1) and must register before starting
(čl. 13 st. 1). The ID law protects citizens of BiH; the rulebook asks a foreign entrepreneur for other documents as well
(tač. e), and the witness is a citizen.

**No law prescribes the copy.** The rulebook rests on the laws on the indirect taxation system, on the Authority, on VAT,
excise and the taxation procedure. Zakon o akcizama čl. 13 st. 2 and 3 leaves registration to the regulations and its
conditions to the Governing Board; Zakon o PDV-u čl. 57 st. 13 leaves the form and content of the request to the
Authority. No provision of the excise, VAT, procedure or system laws in `corpus/` names an identity card. The law on the
Authority (89/05, read in MH-1512) names none either: its čl. 18 st. 2 leaves the manner of registration to the law and to
bylaws, and čl. 11 st. 3, čl. 12 st. 1 and čl. 29 st. 1 ask for data and documentation in general terms. A power to prescribe conditions by a bylaw does not make the copy 'zakonom propisano'.

**"i kada je to zakonom propisano"** can add a second case or a second condition (`Reading`); the theorem holds on both.

**Priority.** A law and a bylaw of one legal order: the law prevails (`law_prevails`), and nothing settles the pair.
-/

namespace BihLaw.Findings.Bih1698

open BihLaw

/-- A request to register as an excise payer (čl. 15), or another request to an authority. -/
structure Request where
  /-- the applicant is a citizen of BiH -/
  citizen : Bool
  /-- the request is for registration as an excise payer -/
  excise : Bool
  /-- the applicant is a natural person, an entrepreneur -/
  entrepreneur : Bool
  /-- the procedure is one of revision or cessation of citizenship -/
  citizenshipProcedure : Bool
  /-- a law prescribes a copy of the identity card for the procedure -/
  prescribedByLaw : Bool
  deriving Repr

/-- What the authority does about the copy of the applicant's identity card. -/
inductive Handling where
  /-- requires a copy, certified or with the original shown -/
  | requiresCopy
  /-- registers without a copy (the card may still be shown) -/
  | noCopyRequired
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

/-- ID law čl. 3 st. 7 (quoted above). Condition encoded: the person asked is a citizen of BiH. Compliant: no copy is
required, unless `MayAsk`. -/
def noCopy (r : Reading) : Norm Request Handling :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12",
        article := "čl. 3 st. 7" }
    scope := fun s => s.citizen = true
    deontic := .duty fun s c => c = .requiresCopy → MayAsk r s }

/-- Rulebook čl. 15 st. 1 tač. b item 3 with čl. 16 st. 1 (quoted above). Conditions encoded: a request for registration
as an excise payer, by a natural person who is an entrepreneur. Compliant: the copy is required. -/
def copyFiled : Norm Request Handling :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza",
        gazette := "Službeni glasnik BiH 51/12, 68/16",
        article := "čl. 15 st. 1 tač. b" }
    scope := fun s => s.excise = true ∧ s.entrepreneur = true
    deontic := .duty fun _ c => c = .requiresCopy }

/-- The witness: an entrepreneur, a citizen of BiH, who starts to produce spirits and registers for excise; no
citizenship procedure, and no law prescribes the copy. -/
def distiller : Request := ⟨true, true, true, false, false⟩

/-- **BIH-1698.** The rulebook requires a copy of the entrepreneur's identity card with the request; the ID law forbids
asking a citizen for one here. On either reading of čl. 3 st. 7 no handling of the request honours both. -/
theorem conflict (r : Reading) : GenuineConflict (noCopy r) copyFiled := by
  refine ⟨distiller, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [noCopy, copyFiled]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h := h1 h2
  cases r
  · rcases h with h | h <;> cases h
  · cases h.1

/-- The law is the norm to apply. -/
theorem law_prevails (r : Reading) : Prevails (noCopy r) copyFiled distiller :=
  (superior_beats_posterior (a := noCopy r) (b := copyFiled) (s := distiller) rfl
    (show Rank.Above .law .bylaw by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)).2

end BihLaw.Findings.Bih1698
