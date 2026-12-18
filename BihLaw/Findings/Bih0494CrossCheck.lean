import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0494, cross-check (MH-596)

Second formalization, written without reading `BihLaw.Findings.Bih0494` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-596 and the texts in
`corpus/rs/zakon-o-porezu-na-dobit/` (94/15 with 1/17, 58/19, 48/24 and 114/25 applied by hand; not an official
consolidation) and `corpus/rs/pravilnik-o-transfernim-cijenama-i-metodama-za-njihovo-utvrdjivanje/` (47/16, the
gazette page).

**The texts.**

* Zakon o porezu na dobit (RS) čl. 34 st. 1 (as amended by 114/25): "Poreski obveznik koji ima transakcije sa
  povezanim licima (uključujući kredite i zajmove) u ukupnoj vrijednosti većoj od 50.000 KM u poreskoj godini,
  obavezan je da u vrijeme podnošenja poreske prijave poreza na dobit posjeduje dokumentaciju o transfernim cijenama
  …".
* čl. 34 st. 2 (replaced by 114/25 čl. 10, in force 1 January 2026): "Poreski obveznik je dužan dokumentaciju i
  analize o transfernim cijenama iz stava 1. ovog člana dostaviti u elektronskom obliku Poreskoj upravi u roku od 30
  dana od dana prijema zahtjeva Poreske uprave za njihovo dostavljanje, a najkasnije, i bez posebnog zahtjeva Poreske
  uprave, u roku od devet mjeseci nakon završetka poreske godine za koju se dokumentacija priprema."
* čl. 35 st. 1: "Ministar donosi pravilnik kojim se uređuje primjena pravila o transfernim cijenama iz čl. 31, 32,
  33. i 34. ovog zakona." No clause lets the pravilnik set another form.
* Pravilnik čl. 1: it governs the application of the rules of čl. 31 to 34 of the law; čl. 2 st. 1: a taxpayer with
  transactions with related persons ("контролисане трансакције"); čl. 12 st. 1 and 3: the documentation and its
  submission within 30 days of the request; čl. 12 st. 5: "Документација о трансферним цијенама може бити поднесена
  у папирној или електронској форми."
* The Pravilnik (47/16) was made under the law as it stood in 2016; no amending or repealing act was found (its
  `meta.json`: a later amendment cannot be excluded). Both are RS acts, the law of higher rank; neither yields.

**Reading.** čl. 34 st. 2 is a duty: documentation submitted to the Tax Administration must be in electronic form.
čl. 12 st. 5 is a permission: it may be submitted on paper. The law's version applies from 1 January 2026: a
submission is placed under it by its date (`YYYYMMDD`, compared as a number, which orders dates).

**The witness.** An RS company with transactions with related persons of 200.000 KM in 2026 submits its
transfer-pricing documentation for 2026 to the Tax Administration on 15 September 2027 (within nine months of the
year's end), on paper. The Pravilnik allows the paper form; the law requires the electronic one.
-/

namespace BihLaw.Findings.Bih0494CrossCheck

open BihLaw

/-- A submission of transfer-pricing documentation. -/
structure Situation where
  /-- a poreski obveznik of the RS profit tax -/
  taxpayer : Bool
  /-- total value of its transactions with related persons in the tax year, in fening -/
  relatedTransactions : Nat
  /-- it submits its transfer-pricing documentation to the Tax Administration (on request or by the deadline) -/
  submits : Bool
  /-- day of the submission, `YYYYMMDD` -/
  date : Nat

/-- The form of the submitted documentation. -/
inductive Form where
  | paper
  | electronic
  deriving DecidableEq

def zpd (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о трансферним цијенама и методама за њихово утврђивање",
    gazette := "Službeni glasnik Republike Srpske 47/16", article }

/-- Zakon o porezu na dobit čl. 34 st. 2 (114/25): "Poreski obveznik je dužan dokumentaciju i analize o transfernim
cijenama iz stava 1. ovog člana dostaviti u elektronskom obliku Poreskoj upravi …". Conditions: a taxpayer of st. 1
(related-party transactions "u ukupnoj vrijednosti većoj od 50.000 KM u poreskoj godini") submitting the
documentation, on or after 1 January 2026. -/
def lawElectronic : Duty Situation Form :=
  { source := zpd "čl. 34 st. 2"
    applies := fun s => s.taxpayer = true ∧ 5000000 < s.relatedTransactions ∧ s.submits = true ∧
      20260101 ≤ s.date
    compliant := fun _ f => f = .electronic }

/-- Pravilnik čl. 12 st. 5: "Документација о трансферним цијенама може бити поднесена у папирној или електронској
форми." Conditions: a taxpayer with controlled transactions (čl. 2 st. 1) submitting the documentation
(čl. 12 st. 3). -/
def bylawPaper : Permission Situation Form :=
  { source := pravilnik "čl. 12 st. 5"
    applies := fun s => s.taxpayer = true ∧ 0 < s.relatedTransactions ∧ s.submits = true
    allows := fun _ f => f = .paper ∨ f = .electronic }

def a : Norm Situation Form := bylawPaper.toNorm
def b : Norm Situation Form := lawElectronic.toNorm

/-- 200.000 KM of related-party transactions in 2026; documentation submitted on 15 September 2027. -/
def witness : Situation :=
  { taxpayer := true, relatedTransactions := 20000000, submits := true, date := 20270915 }

theorem collision : PermissionConflict bylawPaper lawElectronic :=
  ⟨witness, .paper, by simp [bylawPaper, witness], by simp [lawElectronic, witness], Or.inl rfl,
    by simp [lawElectronic]⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the Pravilnik allows paper documentation and the law requires the electronic form; a bylaw against
its law, neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0494CrossCheck
