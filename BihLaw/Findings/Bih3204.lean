import BihLaw.Findings.Bih3202

/-!
# BIH-3204: the taxpayer proves the decision on the fine wrong (Zakon o PDV čl. 68 st. 13) vs presumed innocent until liability is proved (state Zakon o prekršajima čl. 5 st. 1 tač. a): no genuine conflict

Formalized in MH-2202. **Rejected**, for the reason of BIH-3202; "ZU", "ZP" and the evidence for ZU čl. 68 are in `BihLaw/Findings/Bih3202.lean`. "ZPDV":
Zakon o porezu na dodatu vrijednost, Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25.

* ZPDV čl. 68 st. 1 tač. 2: a review may be asked of a 'rješenje kojim mu se nameće određena administrativna kazna'; st. 6: then an appeal to the
  'Osnovnom sudu za prekršaje'; st. 13: 'Teret dokazivanja da je rješenje UIO pogrešno leži na podnisiocu žalbe.'
* ZP čl. 5 st. 1 tač. a: the accused 'se smatraju nevinim dok se ne dokaže njihova odgovornost u skladu sa zakonom'.

ZPDV čl. 68 is one of the 'posebni zakoni' of ZU čl. 68 as far as it concerns fines: its appeal is against a decision by which the Authority itself imposes one.
ZU (89/05) is later than that article (9/05) and gave the procedure an end. Where the ZP applies, the Authority fines only by an order (čl. 26, 27), which a
request to the court makes void (čl. 32 st. 2): no decision is left for the taxpayer to prove wrong. St. 13 keeps its use for decisions on tax, seizure and
registration (st. 1 tač. 1, 3, 4, 5).

Situation type: a contested decision of the Authority, before the court, where neither the liability nor the error of the decision is proved.
-/

namespace BihLaw.Findings.Bih3204

open BihLaw BihLaw.Findings.Bih3202

/-- A misdemeanour fine before the court, the evidence evenly balanced. -/
structure Balanced where
  /-- imposed for a misdemeanour of the VAT law -/
  vat : Bool
  entityLawsApply : Bool
  deriving Repr

inductive Outcome where
  | liable
  | notLiable
  deriving DecidableEq, Repr

def zpdvSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := article }

/-- ZU čl. 68, as in BIH-3202. -/
def procedureEnded : Exception Balanced := { source := zuSource, holds := fun s => s.entityLawsApply = true }

/-- ZPDV čl. 68 st. 13 with st. 1 tač. 2 and st. 6. Condition: a fine under the VAT law. Compliant: the decision, not proved wrong, stands. Dated by the
year of 9/05; the exact day does not change the result. -/
def burden : Norm Balanced Outcome :=
  { source := zpdvSource "čl. 68 st. 13"
    enacted := 20050101
    scope := fun s => s.vat = true
    exceptions := [procedureEnded]
    deontic := .duty fun _ d => d = .liable }

/-- ZP čl. 5 st. 1 tač. a. Condition: the ZP applies (čl. 49). Compliant: not liable, since liability is not proved. -/
def presumption : Norm Balanced Outcome :=
  { source := zpSource "čl. 5 st. 1 tač. a"
    enacted := 20070612
    scope := fun s => s.entityLawsApply = true
    deontic := .duty fun _ d => d = .notLiable }

theorem not_genuine : ¬ GenuineConflict burden presumption := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨procedureEnded, by simp [burden], h.1.2.1.1⟩) h

/-! ## Control: the reading not taken -/

/-- Čl. 68 of the law on the Authority ended nothing. -/
def burdenGoesOn : Norm Balanced Outcome :=
  { burden with scope := fun s => s.vat = true ∧ s.entityLawsApply = true, exceptions := [] }

/-- Neither side can prove whether an invoice was issued. -/
def witness : Balanced := ⟨true, true⟩

theorem conflict_if_not_ended : GenuineConflict burdenGoesOn presumption :=
  have h : ¬ Settled burdenGoesOn presumption ∧ ¬ Settled presumption burdenGoesOn := unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, { witness with vat := false }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Outcome.noConfusion (h1.symm.trans h2)⟩, h.1, h.2⟩

end BihLaw.Findings.Bih3204
