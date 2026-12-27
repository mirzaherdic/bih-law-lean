import BihLaw.Defects

/-!
# BIH-3779: statement of assets after a mandate ended by death (Izborni zakon BiH čl. 19.10 tač. b): no impossible duty, čl. 15.8 st. 1 leaves the case out

Rejected in MH-2477. Text: Izborni zakon Bosne i Hercegovine, technical consolidated text of May 2024.
* čl. 15.8 st. 1: 'Kandidati izabrani u tijela na svim nivoima vlasti dužni su Centralnoj izbornoj komisiji BiH predati izjavu o imovinskom stanju, u roku od 30
  dana od dana prestanka mandata na koji su izabrani, kao i u slučaju prestanka mandata u situacijama opisanim u članu 1.10, stavu (1), osim tačke 3 ovog
  zakona, u roku od 30 dana od dana prestanka mandata.'
* čl. 19.10: 'Novčanom kaznom … kaznit će se za povrede kandidat izabran na svim nivoima vlasti, ako: … b) u roku od 30 dana nakon isteka mandata na koji je
  izabran, kao i u slučaju prestanka mandata u smislu člana 1. 10 stav (1) tačke 1., 3., 5., 6. i 7. ovog Zakona u roku od 30 dana od dana prestanka mandata,
  ne podnese izvještaj o imovinskom stanju (član 15.8 stav (2)).'
* čl. 1.10 st. 1 tač. 3: 'danom smrti'.

**Whose duty.** Čl. 19.10 stands among the penal provisions, punishes 'povrede' (breaches) and names in brackets the article breached, čl. 15.8. The duty is laid
down there, and st. 1 excepts tač. 3 in words. Where it asks for nothing, nothing is breached. This is an inference: the bracket names st. 2, which holds no
duty of the elected person, and čl. 19.10 does not repeat the exception. So the exception is written as an `Exception` of the duty that čl. 19.10 enforces
(`not_impossible`); čl. 19.10 read as a duty of its own is the control (`impossible_if_own_duty`).

Compliance: the elected person files the statement ('Kandidati izabrani … dužni su … predati'); nobody dead can.
-/

namespace BihLaw.Findings.Bih3779

open BihLaw

/-- How the mandate ended: by its expiry, or by the point of čl. 1.10 st. 1. -/
inductive End where
  | expiry
  | point (n : Nat)
  deriving DecidableEq, Repr

structure Filing where
  /-- The elected person filed the statement within 30 days of the end of the mandate. -/
  filed : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := article }

/-- čl. 19.10 tač. b (quoted above): the ends of a mandate it lists. -/
def Listed (e : End) : Prop :=
  e = .expiry ∨ e = .point 1 ∨ e = .point 3 ∨ e = .point 5 ∨ e = .point 6 ∨ e = .point 7

/-- Filed by the elected person, who must be alive: čl. 1.10 st. 1 tač. 3 is death. -/
def Files (e : End) (c : Filing) : Prop := c.filed = true ∧ e ≠ .point 3

/-- čl. 15.8 st. 1: 'osim tačke 3'. -/
def exceptDeath : Exception End :=
  { source := source "čl. 15.8 st. 1", holds := fun e => e = .point 3 }

/-- The duty čl. 19.10 tač. b enforces, with the exception of the article that lays it down. -/
def fileStatement : Norm End Filing :=
  { source := source "čl. 19.10 tač. b, čl. 15.8 st. 1"
    scope := Listed
    exceptions := [exceptDeath]
    deontic := .duty Files }

/-- In every case the duty governs, it can be met. -/
theorem not_impossible : ¬ ImpossibleDuty fileStatement :=
  not_impossibleDuty_of_meetable rfl fun _ h => ⟨⟨true⟩, rfl, h.2 exceptDeath (List.Mem.head _)⟩

/-- Control: čl. 19.10 tač. b as a duty of its own, without the exception. -/
theorem impossible_if_own_duty : ImpossibleDuty { fileStatement with exceptions := [] } :=
  ⟨.point 3, ⟨Or.inr (Or.inr (Or.inl rfl)), fun _ h => by cases h⟩, fun _ h => h.2 rfl⟩

end BihLaw.Findings.Bih3779
