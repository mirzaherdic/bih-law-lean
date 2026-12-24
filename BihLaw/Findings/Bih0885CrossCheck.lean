import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0885, cross-check (MH-1160)

Second formalization, written without reading `BihLaw.Findings.Bih0885` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/`.

**The texts.**

* HBŽ Zakon o zdravstvenoj zaštiti čl. 33 st. 4: "Općina može biti osnivačem: doma zdravlja, područne ambulante, ustanove za
  zdravstvenu njegu u domu, ljekarne, lječilišta, opće i specijalne bolnice." Čl. 34 st. 2: the municipal council founds.
* FBiH Zakon o zdravstvenoj zaštiti čl. 53 (as replaced by 75/13): st. 1 "… zdravstvene ustanove koje osniva Federacija,
  kanton odnosno opština, te domaća i strana fizička ili pravna lica …"; st. 4 "Kanton može biti osnivač: bolnice, …"; st. 5
  "Opština može biti osnivač doma zdravlja, lječilišta, ustanove za zdravstvenu njegu u kući i apoteke."; st. 6 domestic and
  foreign natural and legal persons may found, among others, "opšte bolnice, specijalne bolnice"; st. 7 "Kantonalnim
  propisima može se bliže odrediti osnivanje zdravstvenih ustanova na primarnom nivou zdravstvene zaštite."
* FBiH čl. 234 st. 1: "Opština, kanton, Federacija preuzeće osnivačka prava nad zdravstvenim ustanovama čiji su osnivači, u
  roku od 24 mjeseca …" (institutions that already existed).

**Readings.**

* *St. 2 to 6 are closed lists.* The article gives each kind of founder its own list, and the lists differ; were st. 5 only
  examples, it would say nothing. So a municipality may found nothing outside st. 5.
* *A municipality is not one of the "pravna lica" of st. 6.* St. 1 names the municipality and, after "te", the natural and
  legal persons apart; čl. 57 st. 3 also counts the founders of st. 4, 5 and 6 apart. If st. 6 did cover municipalities, st. 5
  would be superfluous for sanatoria, home nursing and pharmacies.
* *St. 7* lets the canton rule on founding at the primary level. It is read generously, as if it let a canton add primary
  institutions to a municipality's list, so the "područna ambulanta" is no conflict (`ambulanta_dozvoljena`). Hospitals are
  among the institutions of the secondary level (the title above čl. 95–107).
* *Čl. 234* is an exception for founding rights over institutions that existed in 2010. The witness is a new founding.
-/

namespace BihLaw.Findings.Bih0885CrossCheck

open BihLaw

inductive Ustanova where
  | domZdravlja
  | podrucnaAmbulanta
  | zdravstvenaNjegaUKuci
  | apoteka
  | ljeciliste
  | opstaBolnica
  | specijalnaBolnica
  | poliklinika
  | zavod
  deriving Repr, DecidableEq

inductive Osnivac where
  | federacija
  | kanton
  | opstina
  /-- domestic or foreign natural or legal person -/
  | privatnoLice
  deriving Repr, DecidableEq

/-- Founder's rights over a health institution in the canton. -/
structure Situation where
  osnivac : Osnivac
  /-- rights taken over, under FBiH čl. 234, in an institution that existed in 2010; otherwise a new founding -/
  preuzimanje : Bool
  deriving Repr, DecidableEq

def srcHBZ (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def srcFBiH (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- HBŽ čl. 33 st. 4: what a municipality may found. The conduct is the kind of institution founded. -/
def opcinaMoze : Norm Situation Ustanova :=
  { source := srcHBZ "čl. 33 st. 4", enacted := 20051228
    scope := fun s => s.osnivac = .opstina
    deontic := .permission fun _ u =>
      u ∈ [.domZdravlja, .podrucnaAmbulanta, .zdravstvenaNjegaUKuci, .apoteka, .ljeciliste, .opstaBolnica,
        .specijalnaBolnica] }

/-- FBiH čl. 53 st. 5: the municipality's list. -/
def lista5 : List Ustanova := [.domZdravlja, .ljeciliste, .zdravstvenaNjegaUKuci, .apoteka]

/-- What the canton added at the primary level, under a generous reading of st. 7. -/
def kantonalnoPrimarno : List Ustanova := [.podrucnaAmbulanta]

/-- FBiH čl. 53 st. 5 with st. 7: a municipality founds only an institution of its list, or one the canton's rules on the
primary level add. Čl. 234 st. 1 takes out the rights over existing institutions. -/
def samoLista : Norm Situation Ustanova :=
  { source := srcFBiH "čl. 53 st. 5", enacted := 20130928
    scope := fun s => s.osnivac = .opstina
    exceptions := [{ source := srcFBiH "čl. 234 st. 1", holds := fun s => s.preuzimanje = true }]
    deontic := .duty fun _ u => u ∈ lista5 ∨ u ∈ kantonalnoPrimarno }

/-- A municipality of the canton founds a new institution. -/
def novaUstanova : Situation := ⟨.opstina, false⟩

theorem samoLista_applies : samoLista.applies novaUstanova :=
  ⟨rfl, fun e he => by
    cases List.mem_singleton.mp he
    exact fun h => Bool.noConfusion h⟩

/-- A municipality founds a new general hospital: the cantonal law allows it, the federal list for municipalities has no
hospital. The norms are of different legal orders and neither yields; st. 7 stops at the primary level. -/
theorem conflict : GenuineConflict opcinaMoze samoLista :=
  ⟨novaUstanova, ⟨Norm.applies_of_no_exceptions rfl rfl, samoLista_applies, .opstaBolnica, by decide, by decide⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

/-- The same for a special hospital. -/
theorem conflict_specijalna : GenuineConflict opcinaMoze samoLista :=
  ⟨novaUstanova, ⟨Norm.applies_of_no_exceptions rfl rfl, samoLista_applies, .specijalnaBolnica, by decide, by decide⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

/-- Control: everything else the canton lists is within the federal rule, so the hospitals alone collide. -/
theorem samo_bolnice (u : Ustanova)
    (h : u ∈ [Ustanova.domZdravlja, .podrucnaAmbulanta, .zdravstvenaNjegaUKuci, .apoteka, .ljeciliste]) :
    u ∈ lista5 ∨ u ∈ kantonalnoPrimarno := by
  revert h
  cases u <;> decide

theorem ambulanta_dozvoljena : Ustanova.podrucnaAmbulanta ∈ lista5 ∨ Ustanova.podrucnaAmbulanta ∈ kantonalnoPrimarno := by
  decide

end BihLaw.Findings.Bih0885CrossCheck
