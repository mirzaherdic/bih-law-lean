import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0835, cross-check (MH-1148)

Second formalization, written without reading `BihLaw.Findings.Bih0835` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/`.

**The law.**

* Okvirni zakon čl. 28, 'minimalni uslovi za izbor … u naučnonastavna zvanja': "vanredni profesor: proveden najmanje jedan
  izborni period u zvanju docenta"; "redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog
  profesora". The periods: five years for a docent, six for an associate professor (čl. 33 st. 1).
* KS čl. 128: a docent or associate professor "ima pravo biti izabran u više zvanje i prije isteka perioda na koji je biran
  ukoliko je u zvanju na visokoškolskoj ustanovi u kojoj je biran u zvanje proveo dvije trećine izbornog perioda, ispunio
  sve uslove za izbor u više akademsko zvanje bez supstitucija u toku prethodnog izbornog perioda te ukoliko je realizirao
  više od propisanog broja radova": three more for an associate, four more for a full professor.

**Readings.**

* 'Sve uslove' of čl. 128 are the conditions of results (papers, books, achievement, mentorship). KS čl. 112 st. 2 tač. e),
  f) also list 'proveden najmanje jedan izborni period'. Read into čl. 128, that would leave the article only to those
  already re-elected (`no_collision_puni_period`). The text is against it: the conditions are to be fulfilled 'u toku'
  the election period and 'bez supstitucija' (čl. 127 st. 2 substitutes results only), only what arose since the last
  election counts (čl. 119 st. 1), and the article sets its own time, 'dvije trećine izbornog perioda'.
* The framework law's conditions are 'minimalni': a canton may add to them, not lower them. More papers do not replace
  the time, for which čl. 28 has no exception.
* Čl. 28 is for scientific-teaching titles; the artistic ones (KS čl. 128 tač. c) fall under čl. 29, which asks for no
  period, so there is no collision there.

**Why both bind.** The framework law sets 'osnovne principe i standarde za sticanje visokog obrazovanja u Bosni i
Hercegovini' (čl. 2 st. 1), and 'kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona'
(čl. 63 st. 1); cantons regulate only 'pitanja … koja nisu regulirana ovim zakonom' (st. 2). It does not apply to
'teološke fakultete, visoke teološke škole i akademije' (čl. 65). Neither act has a clause giving way to the other here.
-/

namespace BihLaw.Findings.Bih0835CrossCheck

open BihLaw

/-- The higher title stood for; the lower one is held. -/
inductive ViseZvanje where
  /-- by a docent -/
  | vanredniProfesor
  /-- by an associate professor -/
  | redovniProfesor
  deriving Repr, DecidableEq

/-- The election period of the lower title in months (Okvirni zakon čl. 33 st. 1; KS čl. 117 st. 1 tač. e, f). -/
def izborniPeriod : ViseZvanje → Nat
  | .vanredniProfesor => 60
  | .redovniProfesor => 72

/-- The additional papers of KS čl. 128 tač. a), b). -/
def dodatniRadovi : ViseZvanje → Nat
  | .vanredniProfesor => 3
  | .redovniProfesor => 4

/-- A docent or an associate professor in Kanton Sarajevo standing for the next title. -/
structure Situation where
  vise : ViseZvanje
  /-- a scientific-teaching title; `false`: an artistic-teaching one -/
  naucnoNastavno : Bool
  /-- a theological faculty, college or academy (Okvirni zakon čl. 65) -/
  teoloska : Bool
  /-- months spent in the lower title in all -/
  mjeseciUZvanju : Nat
  /-- months of the current election period spent in the title at the institution that elected him -/
  mjeseciTekucegPerioda : Nat
  /-- every condition of the higher title other than time is met since the last election, without substitutions -/
  ostaliUsloviBezSupstitucija : Bool
  /-- papers in relevant scientific databases beyond the prescribed number -/
  radovaPreko : Nat
  /-- an additional work of art publicly presented, with international recognition (tač. c) -/
  dodatnoUmjetnickoDjelo : Bool
  deriving Repr, DecidableEq

inductive Odluka where
  | izabranUVise
  | nijeIzabran
  deriving Repr, DecidableEq

def srcOkvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def srcKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Okvirni zakon čl. 28: nobody is elected associate (full) professor in a scientific-teaching title without at least one
election period spent as docent (associate professor), and without the other minimum conditions; outside theological
institutions (čl. 65). -/
def okvirni28 : Norm Situation Odluka :=
  { source := srcOkvirni "čl. 28", enacted := 20070815,
    scope := fun s => s.naucnoNastavno = true ∧ s.teoloska = false,
    deontic := .duty fun s c => c = .izabranUVise →
      izborniPeriod s.vise ≤ s.mjeseciUZvanju ∧ s.ostaliUsloviBezSupstitucija = true }

/-- KS čl. 128: before the end of the period for which he was elected, after two thirds of it in the title at the
institution, with every condition met without substitutions and the additional papers (or the work of art, for the
artistic titles), he 'ima pravo biti izabran u više zvanje'. -/
def ks128 : Norm Situation Odluka :=
  { source := srcKs "čl. 128", enacted := 20220916,
    scope := fun s => s.mjeseciTekucegPerioda < izborniPeriod s.vise ∧
      2 * izborniPeriod s.vise ≤ 3 * s.mjeseciTekucegPerioda ∧ s.ostaliUsloviBezSupstitucija = true ∧
      (s.naucnoNastavno = true → dodatniRadovi s.vise ≤ s.radovaPreko) ∧
      (s.naucnoNastavno = false → s.dodatnoUmjetnickoDjelo = true),
    deontic := .permission fun _ c => c = .izabranUVise }

/-- Wherever both govern a candidate in the first period in the lower title, they collide. -/
theorem collide_prvi_period {s : Situation} (h₁ : okvirni28.applies s) (h₂ : ks128.applies s)
    (hp : s.mjeseciUZvanju = s.mjeseciTekucegPerioda) : Collide okvirni28 ks128 s := by
  refine ⟨h₁, h₂, .izabranUVise, rfl, fun h => ?_⟩
  have hlt := h₂.1.1
  have hge := (h rfl).1
  omega

/-- The witnesses: four years as docent (of five), four and a half as associate professor (of six). -/
def svjedokDocent : Situation := ⟨.vanredniProfesor, true, false, 48, 48, true, 3, false⟩
def svjedokVanredni : Situation := ⟨.redovniProfesor, true, false, 54, 54, true, 4, false⟩

theorem collide_docent : Collide okvirni28 ks128 svjedokDocent := by
  refine collide_prvi_period (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, fun _ => by decide, fun h => by cases h⟩) rfl

theorem collide_vanredni : Collide okvirni28 ks128 svjedokVanredni := by
  refine collide_prvi_period (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, fun _ => by decide, fun h => by cases h⟩) rfl

/-- A docent of the University of Sarajevo in the fifth year of the first period has everything the title of associate
professor asks for except time, and three papers more. The cantonal law gives the right to be elected; the framework law
asks for one whole election period as docent. The two legal orders differ and neither law yields. -/
theorem conflict : GenuineConflict okvirni28 ks128 :=
  ⟨svjedokDocent, collide_docent, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A candidate who has spent a whole period in the title (one already re-elected) meets both laws: this is the only case
left to čl. 128 if its 'sve uslove' included the full period of KS čl. 112 st. 2 tač. e), f). -/
theorem no_collision_puni_period {s : Situation} (h : izborniPeriod s.vise ≤ s.mjeseciUZvanju) :
    ¬ Collide okvirni28 ks128 s := by
  intro ⟨_, h₂, _, _, hn⟩
  exact hn fun _ => ⟨h, h₂.1.2.2.1⟩

/-- No collision for the artistic-teaching titles. -/
theorem no_collision_umjetnicko {s : Situation} (h : s.naucnoNastavno = false) : ¬ Collide okvirni28 ks128 s := by
  intro hc
  have h' : s.naucnoNastavno = true := hc.1.1.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih0835CrossCheck
