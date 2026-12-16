import BihLaw.Patterns.Numeric
import BihLaw.Findings.Bih0075

/-!
# BIH-0075 through the numerical template (MH-350, regression example)

A third encoding of ZJN čl. 108 st. 1, made with `BihLaw.Patterns.Numeric` to show how the template is
filled. It does **not** replace either independent formalization of BIH-0075
(`BihLaw.Findings.Bih0075`, MH-313; `BihLaw.Findings.Bih0075CrossCheck`, MH-314), which are unchanged
and remain the finding's proof; it imports the first one only to check that the template reproduces it
(`same_scope_f`, `same_scope_g`, same exception). It certifies nothing.

Source, read in `corpus/state/zakon-o-javnim-nabavkama/articles.jsonl` (Zakon o javnim nabavkama,
Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation), čl. 108 st. 1:

"Žalilac je obavezan platiti naknadu za pokretanje žalbenog postupka u iznosu od:
a) 750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM;
b) 1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM;
c) 3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM;
d) 5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM;
e) 7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM;
f) 11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM;
g) 15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM."

and st. 5 ("Ako procijenjena vrijednost nabavke nije poznata … ili nije objavljena, naknada … plaća se
u iznosu od 2.000,00 KM.") as the exception of every class, reused from the first module.

Slots filled (`docs/patterns.md`): situation = the first module's `Appeal` (value in fening); `measure`
= its `value`; `band` = each point's ends as worded, "do" read inclusive as both formalizations do;
`outcome` = the fee, in fening; `exceptions` = [st. 5]; `conditions` = none beyond the band (as in the
first module; st. 2–3 only say which value is the measure).

What the template adds to the finding (statements about the formal schedule, not legal conclusions):

* the seven classes overlap only where f and g meet, at 9 000 000,00 KM (`only_f_g_overlap`);
* on values in whole KM every value has a class (`whole_km_no_hole`);
* in fening the "do X,00" / "od X+1,00" pairs leave values such as 50 000,50 KM in no class
  (`fening_hole_a_b`). Whether an estimated value can carry fening, and whether such a value would be
  a gap of the law or be read up or down, is an open reading; both formalizations left it aside, and
  it is no finding.
-/

namespace BihLaw.Patterns.Bih0075

open BihLaw BihLaw.Patterns
open BihLaw.Findings.Bih0075 (Appeal lawSource unknownValue witness)

/-- The measure: the estimated value, already kept in hundredths of a KM by the first module. -/
def value (a : Appeal) : Qty .fening := ⟨a.value⟩

/-- One point of st. 1: its band and fee. -/
def point (article : String) (band : Band .fening) (fee : Qty .fening) : ClassRule Appeal .fening .fening :=
  { source := lawSource article, measure := value, band, exceptions := [unknownValue], outcome := fee }

def classA := point "čl. 108 st. 1 tač. a" { upper := .atMost (km 50000) } (km 750)
def classB := point "čl. 108 st. 1 tač. b" { lower := .atLeast (km 50001), upper := .atMost (km 80000) } (km 1200)
def classC := point "čl. 108 st. 1 tač. c" { lower := .atLeast (km 80001), upper := .atMost (km 250000) } (km 3000)
def classD := point "čl. 108 st. 1 tač. d" { lower := .atLeast (km 250001), upper := .atMost (km 400000) } (km 5250)
def classE := point "čl. 108 st. 1 tač. e" { lower := .atLeast (km 400001), upper := .atMost (km 800000) } (km 7500)
def classF := point "čl. 108 st. 1 tač. f" { lower := .atLeast (km 800001), upper := .atMost (km 9000000) } (km 11250)
def classG := point "čl. 108 st. 1 tač. g" { lower := .atLeast (km 9000000) } (km 15000)

/-- The schedule in the order of st. 1. -/
def schedule : List (ClassRule Appeal .fening .fening) := [classA, classB, classC, classD, classE, classF, classG]

/-! ### Regression against the first formalization -/

/-- Point f has the conditions of `BihLaw.Findings.Bih0075.classF`. -/
theorem same_scope_f (a : Appeal) : classF.toNorm.scope a ↔ Findings.Bih0075.classF.scope a := by
  simp only [classF, point, ClassRule.toNorm, Band.Contains, Lower.Admits, Upper.Admits, value, km,
    Findings.Bih0075.classF, Qty.le_def, true_and]

/-- Point g has the conditions of `BihLaw.Findings.Bih0075.classG`. -/
theorem same_scope_g (a : Appeal) : classG.toNorm.scope a ↔ Findings.Bih0075.classG.scope a := by
  simp only [classG, point, ClassRule.toNorm, Band.Contains, Lower.Admits, Upper.Admits, value, km,
    Findings.Bih0075.classG, Qty.le_def, true_and, and_true]

theorem same_exceptions :
    classF.toNorm.exceptions = Findings.Bih0075.classF.exceptions ∧
      classG.toNorm.exceptions = Findings.Bih0075.classG.exceptions := ⟨rfl, rfl⟩

/-! ### The conflict, through the template -/

theorem no_exception {a : Appeal} (h : a.valueKnown = true) : ∀ e ∈ [unknownValue], ¬ e.holds a := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  simp [unknownValue, h]

/-- At exactly 9 000 000,00 KM (the first module's witness) f and g both apply (a closed split) and fix
different fees. -/
theorem collide : Collide classF.toNorm classG.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of trivial (by decide) (no_exception rfl))
    (ClassRule.applies_of trivial (by decide) (no_exception rfl))
    (by decide)

/-- The same `GenuineConflict` as the finding's, by `genuine_of_one_act`: one act, 800 001,00 KM only
in f, 10 000 000,00 KM only in g, no clause on priority. -/
theorem conflict : GenuineConflict classF.toNorm classG.toNorm :=
  genuine_of_one_act collide rfl
    (t₁ := { value := 80000100, valueKnown := true }) (t₂ := { value := 1000000000, valueKnown := true })
    ⟨trivial, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨trivial, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With the value unknown or unpublished (st. 5) the same value raises no conflict. -/
theorem st5_not_genuine :
    ¬ GenuineConflictAt classF.toNorm classG.toNorm { value := 900000000, valueKnown := false } :=
  not_genuine_of_defeated (Or.inl ⟨unknownValue, List.Mem.head _, rfl⟩)

/-! ### The whole schedule -/

/-- The bounds of each class as numbers, for `omega`. -/
theorem contains_iff (q : Qty .fening) :
    (classA.band.Contains q ↔ q.val ≤ 5000000) ∧
    (classB.band.Contains q ↔ 5000100 ≤ q.val ∧ q.val ≤ 8000000) ∧
    (classC.band.Contains q ↔ 8000100 ≤ q.val ∧ q.val ≤ 25000000) ∧
    (classD.band.Contains q ↔ 25000100 ≤ q.val ∧ q.val ≤ 40000000) ∧
    (classE.band.Contains q ↔ 40000100 ≤ q.val ∧ q.val ≤ 80000000) ∧
    (classF.band.Contains q ↔ 80000100 ≤ q.val ∧ q.val ≤ 900000000) ∧
    (classG.band.Contains q ↔ 900000000 ≤ q.val) := by
  simp only [classA, classB, classC, classD, classE, classF, classG, point, Band.Contains,
    Lower.Admits, Upper.Admits, km, Qty.le_def, true_and, and_true]

/-- Of the seven classes, only f and g share a value, and only 9 000 000,00 KM. -/
theorem only_f_g_overlap (q : Qty .fening) :
    ∀ r ∈ schedule, ∀ r' ∈ schedule, r.band.Contains q → r'.band.Contains q →
      r.band = r'.band ∨ ((r = classF ∧ r' = classG ∨ r = classG ∧ r' = classF) ∧ q = km 9000000) := by
  obtain ⟨hA, hB, hC, hD, hE, hF, hG⟩ := contains_iff q
  intro r hr r' hr' h h'
  simp only [schedule, List.mem_cons, List.not_mem_nil, or_false] at hr hr'
  rcases hr with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
  rcases hr' with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
  first
  | exact Or.inl rfl
  | (rw [hF] at h; rw [hG] at h'
     exact Or.inr ⟨Or.inl ⟨rfl, rfl⟩, Qty.ext_iff'.2 (by simp only [km]; omega)⟩)
  | (rw [hG] at h; rw [hF] at h'
     exact Or.inr ⟨Or.inr ⟨rfl, rfl⟩, Qty.ext_iff'.2 (by simp only [km]; omega)⟩)
  | (exfalso
     first
     | rw [hA] at h | rw [hB] at h | rw [hC] at h | rw [hD] at h | rw [hE] at h | rw [hF] at h | rw [hG] at h
     first
     | rw [hA] at h' | rw [hB] at h' | rw [hC] at h' | rw [hD] at h' | rw [hE] at h' | rw [hF] at h'
     | rw [hG] at h'
     omega)

/-- On values in whole KM, every value has a class: the "do X,00" / "od X+1,00" pairs are adjacent. -/
theorem whole_km_no_hole (q : Qty .fening) (h : q.val % 100 = 0) : ∃ r ∈ schedule, r.band.Contains q := by
  obtain ⟨hA, hB, hC, hD, hE, hF, hG⟩ := contains_iff q
  simp only [schedule, List.mem_cons, List.not_mem_nil, or_false, exists_eq_or_imp, exists_false,
    exists_eq_left, hA, hB, hC, hD, hE, hF, hG]
  omega

/-- In fening, 50 000,50 KM is in no class (between a "do 50.000,00" and b "od 50.001,00"); the same
holds between b–c, c–d, d–e and e–f. An open reading, not a finding (see the header). -/
theorem fening_hole_a_b : ∀ r ∈ schedule, ¬ r.band.Contains (km 50000 50) := by
  intro r hr
  simp only [schedule, List.mem_cons, List.not_mem_nil, or_false] at hr
  rcases hr with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide

end BihLaw.Patterns.Bih0075
