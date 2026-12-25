import BihLaw.Defeasible

/-!
# BIH-1914: form 15 (Book of the use of the facsimile) in Zapadnohercegovački kanton: vertical A-4 (Pravilnik o uredskom poslovanju čl. 98 st. 1 tač. d) vs horizontal A-5 (tač. e)

Proved in MH-1396. Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 1/21).

* Čl. 98 st. 1: 'Obrasci predviđeni ovim pravilnikom izrađuju se u sljedećim formatima, i to: … d) obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu
  A-4, e) obrasci broj 11 i 15 u vodoravnom formatu A-5'.
* Čl. 99 st. 1: 'Pri tiskanju obrazaca predviđenih ovim pravilnikom ne može se odstupiti od oblika, veličine, sadržaja i kvalitete papira, koji su
  propisani ovim pravilnikom.' So each format binds whoever prints the form.
* Čl. 70 st. 7: 'Knjiga uporabe faksimila vodi se na obrascu broj 15.'

**The likely slip.** No item of čl. 98 names form 16, the receipt of čl. 94 st. 3, whose printed form (gazette 1/21 p. 59, seen in the source PDF, not in the corpus)
is marked 'Format A- 5'; item e) probably meant it. Corrected so, the items do not meet
(`no_clash_if_e_means_16`). The text in force says 15, and a reader cannot correct it by reading.
-/

namespace BihLaw.Findings.Bih1914

open BihLaw

/-- A form of the rulebook to be printed, by its number. -/
structure Form where
  number : Nat
  deriving DecidableEq, Repr

inductive Size where
  | a4
  | a5
  deriving DecidableEq, Repr

inductive Orientation where
  | vertical
  | horizontal
  deriving DecidableEq, Repr

structure Format where
  size : Size
  orientation : Orientation
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- An item of čl. 98 st. 1: the forms it lists are made in its format, with no departure (čl. 99 st. 1). -/
def item (article : String) (forms : List Nat) (format : Format) : Norm Form Format :=
  (fixes (src article) (fun f => f.number ∈ forms) format).toNorm

/-- Item d): 'obrasci broj 5, 6, 9, 13, 14 i 15 u okomitom formatu A-4'. -/
def itemD : Norm Form Format := item "čl. 98 st. 1 tač. d" [5, 6, 9, 13, 14, 15] ⟨.a4, .vertical⟩

/-- Item e): 'obrasci broj 11 i 15 u vodoravnom formatu A-5'. -/
def itemE : Norm Form Format := item "čl. 98 st. 1 tač. e" [11, 15] ⟨.a5, .horizontal⟩

/-- Witness: a municipality prints form 15 for its Book of the use of the facsimile. Both items name form 15, and one sheet has one format. Neither
item is narrower: d) alone covers form 5, e) alone form 11. -/
theorem conflict : GenuineConflict itemD itemE :=
  ⟨⟨15⟩, ⟨Norm.applies_of_no_exceptions rfl (by simp [itemD, item, fixes, Duty.toNorm]),
      Norm.applies_of_no_exceptions rfl (by simp [itemE, item, fixes, Duty.toNorm]),
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨5⟩) (by simp [itemD, item, fixes, Duty.toNorm]) (by simp [itemE, item, fixes, Duty.toNorm]))
      (not_moreSpecific_of (t := ⟨11⟩) (by simp [itemE, item, fixes, Duty.toNorm]) (by simp [itemD, item, fixes, Duty.toNorm]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with 16 in place of 15 in item e), no form has two formats. -/
theorem no_clash_if_e_means_16 (f : Form) :
    ¬ Collide itemD (item "čl. 98 st. 1 tač. e" [11, 16] ⟨.a5, .horizontal⟩) f := by
  intro ⟨h₁, h₂, _⟩
  have h₁ := h₁.1
  have h₂ := h₂.1
  simp [itemD, item, fixes, Duty.toNorm] at h₁ h₂
  omega

end BihLaw.Findings.Bih1914
