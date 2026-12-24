import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0837, cross-check (MH-1148)

Second formalization, written without reading `BihLaw.Findings.Bih0837` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The law.**

* Okvirni zakon čl. 5 st. 1, second item: the second cycle "traje jednu ili dvije godine, a vrednuje se sa 60 odnosno 120
  ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova"; st. 2: "Jedan semestar studija nosi 30 ECTS
  bodova u svakom ciklusu."
* KS čl. 89 st. 2: the second cycle "traje jednu ili dvije studijske godine, a vrednuje se sa najmanje 60, odnosno najmanje
  120 ECTS bodova i to tako da u zbiru s prvim ciklusom studija nosi najmanje 300 ECTS bodova".

**Readings.**

* 'Sa 60 odnosno 120' is an exact value: the item before it, on the first cycle, says 'najmanje 180 odnosno 240', and st. 2
  gives a semester 30 ECTS 'u svakom ciklusu'. 'Odnosno' goes with the length: 60 for one year, 120 for two.
* The canton's 'najmanje' lets a programme carry more. No other cantonal article closes that: čl. 92 st. 1 also gives a
  semester 'najmanje 30' and a year 'najmanje 60'.
* It is the value of the programme, not the credits one student collects (KS čl. 92 st. 3 recognizes additional ones).
* The exemption of čl. 5 st. 3 (medical studies) is for the first cycle; the integrated study is a separate form (KS čl. 89
  st. 3). Neither is a case here.

**Why both bind.** The framework law sets 'osnovne principe i standarde za sticanje visokog obrazovanja u Bosni i
Hercegovini' (čl. 2 st. 1), and 'kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona'
(čl. 63 st. 1); cantons regulate only 'pitanja … koja nisu regulirana ovim zakonom' (st. 2). It does not apply to
'teološke fakultete, visoke teološke škole i akademije' (čl. 65). Neither act has a clause giving way to the other here.
-/

namespace BihLaw.Findings.Bih0837CrossCheck

open BihLaw

/-- A second-cycle programme in Kanton Sarajevo, following a first cycle. -/
structure Situation where
  /-- a theological faculty, college or academy (Okvirni zakon čl. 65) -/
  teoloska : Bool
  /-- length in years: one or two -/
  godina : Nat
  /-- ECTS of the first cycle it follows -/
  ectsPrvog : Nat
  deriving Repr, DecidableEq

def srcOkvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def srcKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Okvirni zakon čl. 5 st. 1: a second cycle of one or two years carries 60 or 120 ECTS, 300 with the first cycle; outside
theological institutions (čl. 65). The conduct is the ECTS the programme is valued at. -/
def okvirni5 : Norm Situation Nat :=
  { source := srcOkvirni "čl. 5 st. 1", enacted := 20070815,
    scope := fun s => s.teoloska = false ∧ (s.godina = 1 ∨ s.godina = 2),
    deontic := .duty fun s c => c = 60 * s.godina ∧ s.ectsPrvog + c = 300 }

/-- KS čl. 89 st. 2: a second cycle of one or two years may carry any value from 60 or 120 ECTS up, if it makes at least
300 with the first cycle. -/
def ks89 : Norm Situation Nat :=
  { source := srcKs "čl. 89 st. 2", enacted := 20220916,
    scope := fun s => s.godina = 1 ∨ s.godina = 2,
    deontic := .permission fun s c => 60 * s.godina ≤ c ∧ 300 ≤ s.ectsPrvog + c }

/-- Wherever both govern, whatever the first cycle carried, the canton allows a value the framework law does not. -/
theorem collide_whenever_both {s : Situation} (h₁ : okvirni5.applies s) (h₂ : ks89.applies s) :
    Collide okvirni5 ks89 s := by
  refine ⟨h₁, h₂, 60 * s.godina + 300, ⟨by omega, by omega⟩, ?_⟩
  intro h
  have := h.1
  omega

/-- The witness: a one-year programme after a four-year first cycle of 240 ECTS. -/
def svjedok : Situation := ⟨false, 1, 240⟩

/-- For `svjedok` the canton allows a programme of 66 ECTS (306 in sum); the framework law allows 60 (300) only. The two
legal orders differ and neither law yields. -/
theorem conflict : GenuineConflict okvirni5 ks89 := by
  refine ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl (Or.inl rfl), 66, ⟨by decide, by decide⟩, ?_⟩, ?_⟩
  · intro h
    exact absurd h.1 (by decide)
  · exact unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-! ## Control -/

/-- Both laws can be honoured by keeping to the exact values: for `svjedok`, 60 ECTS. The conflict is in what the canton
allows beyond them. -/
theorem zajednicka_vrijednost : (60 = 60 * svjedok.godina ∧ svjedok.ectsPrvog + 60 = 300) ∧
    (60 * svjedok.godina ≤ 60 ∧ 300 ≤ svjedok.ectsPrvog + 60) := by decide

end BihLaw.Findings.Bih0837CrossCheck
