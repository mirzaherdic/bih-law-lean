import BihLaw.Defeasible

/-!
# BIH-3461 (rejected): an act of the Assembly of Unsko-sanski kanton that the Constitutional Court finds to concern a vital national interest: deemed not adopted (Constitution of the canton čl. V.A.16 st. 4) vs deemed adopted (čl. V.A.16 st. 5)

Formalized in MH-2422. Ustav Unsko-sanskog kantona, official consolidated text 1/04 (the same words in Amendment XXXVII, 3/03):

* Čl. V.A.16 st. 2: where the clubs' majorities fail, the question goes to the Constitutional Court of the Federation, 'koji donosi konačnu odluku o tome da li
  se dati zakon, propis ili akt odnosi na vitalni interes konstitutivnog naroda'.
* St. 4: 'Ako Sud odluči da se radi o vitalnom nacionalnom interesu, zakon, propis ili akt se smatra neusvojenim, te se vraća predlagaču koji treba pokrenuti
  novu proceduru.'
* St. 5: 'U slučaju da Ustavni sud odluči da se radi o vitalnom interesu, zakon, propis ili akt se smatra usvojenim, odnosno usvaja prostom većinom.'

**Why it is no defect of substance.** In st. 5 the word 'ne' is missing ('da se ne radi'), and the article itself shows it:
* The Court answers a question with two answers ('da li'). St. 4 has taken the answer 'yes'. St. 5 opens a new case ('U slučaju da') with the opposite
  outcome; only the answer 'no' is left for it. As printed it would leave that answer without an outcome (`printed_leaves_gap`).
* 'Odnosno usvaja prostom većinom' lifts the clubs' majorities of st. 1. That has a sense only where no vital interest is at stake.
* As printed, st. 5 would undo st. 4 in every case, with its order to start again with another text.
The federal rule for the cantons, which the article repeats paragraph by paragraph, has the word: Ustav Federacije BiH čl. V.7b st. 5, 'U slučaju da Ustavni sud
odluči da se ne radi o vitalnom interesu, … se smatra usvojenim/usvaja se prostom većinom glasova'; so has čl. IV.A.18a tač. 8, to which st. 3 sends.

Read so, st. 4 and 5 never meet (`not_genuine`). The treatment is that of BIH-2160 (a wrong number that the act itself corrects). It is an inference from the
article, not a clause.

**The reading not taken.** By the letter, both paragraphs have one condition and opposite outcomes, and nothing in the act orders them (`literal_genuine`).
-/

namespace BihLaw.Findings.Bih3461

/-- An act that the clubs' majorities did not carry and that was put to the Constitutional Court (st. 2), and the Court's answer. -/
structure Ruling where
  /-- The question was referred under st. 2 and decided. -/
  decided : Bool
  /-- 'da se radi o vitalnom (nacionalnom) interesu' -/
  vital : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  | adopted
  | notAdopted
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution,
    act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
    article }

/-- Čl. V.A.16 st. 4 (quoted above). Conditions encoded: the Court has decided, and found a vital interest. Compliant: the act counts as not adopted. -/
def fails : Norm Ruling Outcome :=
  { source := src "čl. V.A.16 st. 4"
    scope := fun r => r.decided = true ∧ r.vital = true
    deontic := .duty fun _ o => o = .notAdopted }

/-- Čl. V.A.16 st. 5 as printed. Conditions encoded: the same. Compliant: the act counts as adopted. -/
def passesPrinted : Norm Ruling Outcome :=
  { source := src "čl. V.A.16 st. 5"
    scope := fun r => r.decided = true ∧ r.vital = true
    deontic := .duty fun _ o => o = .adopted }

/-- Čl. V.A.16 st. 5 with the missing 'ne': the Court found no vital interest. -/
def passes : Norm Ruling Outcome :=
  { passesPrinted with scope := fun r => r.decided = true ∧ r.vital = false }

/-- The rejection: with st. 5 read as the article itself requires, no ruling falls under both paragraphs. -/
theorem not_genuine : ¬ GenuineConflict fails passes := by
  rintro ⟨r, ⟨ha, hb, _⟩, _⟩
  have h1 : r.vital = true := ha.1.2
  have h2 : r.vital = false := hb.1.2
  rw [h1] at h2
  cases h2

/-- As printed, the two paragraphs say nothing for the answer that there is no vital interest. -/
theorem printed_leaves_gap : ¬ fails.applies ⟨true, false⟩ ∧ ¬ passesPrinted.applies ⟨true, false⟩ :=
  ⟨fun h => Bool.noConfusion h.1.2, fun h => Bool.noConfusion h.1.2⟩

/-- With the missing word, every ruling has exactly one of the two outcomes. -/
theorem corrected_covers (r : Ruling) (h : r.decided = true) : fails.applies r ∨ passes.applies r := by
  cases hv : r.vital with
  | true => exact .inl (Norm.applies_of_no_exceptions rfl ⟨h, hv⟩)
  | false => exact .inr (Norm.applies_of_no_exceptions rfl ⟨h, hv⟩)

/-- The reading not taken: by the letter the collision is genuine. -/
theorem literal_genuine : GenuineConflict fails passesPrinted :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Outcome.noConfusion (h1.symm.trans h2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3461
