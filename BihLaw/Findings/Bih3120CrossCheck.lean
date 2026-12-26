import BihLaw.Findings.Bih3119CrossCheck

/-!
# BIH-3120: second, independent formalization (MH-2388)

An emigrant who returned to Republika Srpska: Zakon o državljanstvu BiH čl. 13 st. 1 gives a right to citizenship without the
three years of permanent residence and without giving up the former citizenship; Zakon o državljanstvu Republike Srpske čl. 13
st. 1 only on the conditions of its čl. 11, both of these among them.

Written from the claim and the articles in `corpus/` only, before the first module was opened. The situation and the RS grounds
are those of the second formalization of BIH-3119.
-/

namespace BihLaw.Findings.Bih3120CrossCheck

open Bih3119CrossCheck

/-- State law čl. 9 st. 1 without tač. b and f, and without tač. l: a, c, d, e, g, h, i, j, k; no refusal under st. 2.
In tač. d the measure must still be in force ("i da je ova odluka još uvijek na snazi"). -/
def StateRest (s : Situation) : Prop :=
  18 ≤ s.age ∧ s.knowsLanguage = true ∧ s.expulsionInForce = false ∧ s.sentenced = false ∧ s.criminalProceedings = false ∧
    noThreat.Holds s ∧ s.incomeSecured = true ∧ s.taxesPaid = true ∧ s.statementSigned = true ∧ ¬ refusalGround.Holds s

/-- State law čl. 13 st. 1: "Slijedeća lica imaju pravo da dobiju državljanstvo BiH na osnovu zahtjeva bez ispunjavanja uslova
iz člana 9. stav (1), tač. b) i f). a) emigranti koji su se vratili u Bosnu i Hercegovinu, b) prva i druga generacija potomaka
lica navedenih u stavu (1) koje su se vratile u Bosnu i Hercegovinu."

The other conditions of čl. 9 stay. The valid guarantee (tač. l) serves the renunciation, and the state rulebook on the
guarantee, čl. 5 st. 1, frees these persons of it: "stranac koji je podnio zahtjev … u smislu odredaba čl. … 12. stav 1. …
Zakona, ne pribavlja garanciju" (čl. 12 is čl. 13 of the consolidated text). A right to the citizenship allows its grant. -/
def stateReturnee : Norm Situation Decision :=
  { source := stateSource "čl. 13 st. 1"
    scope := fun s => s.foreigner = true ∧ s.returnee ≠ .no ∧ StateRest s
    deontic := .permission fun _ c => c = .grant }

/-- RS law čl. 13 st. 1: "Lica koja imaju pravo da dobiju državljanstvo Republike Srpske na osnovu zahtjeva uz ispunjavanje
uslova iz člana 11. ovog zakona su: a) iseljenici koji su se vratili u Republiku Srpsku, b) prva i druga generacija potomaka …"
All of čl. 11 is meant: čl. 40 frees of tač. đ only the emigrants whose citizenship was unjustly taken away, which would be
needless if čl. 13 left it out for all. -/
def rsReturnee : Norm Situation Decision := rsLimit "čl. 13 st. 1" fun s => s.returnee ≠ .no

/-- An emigrant who came back to Republika Srpska, has no permanent residence yet and keeps the foreign citizenship. -/
def witness : Situation :=
  { Bih3119CrossCheck.witness with
    age := 60, permanentBih := none, permanentRs := none, dualAgreement := false, returnee := .emigrant, spouse := none }

theorem witness_no_rs_ground : ¬ RsGround witness := by
  rintro (h | h | h)
  · obtain ⟨y, hy, _⟩ := h.2.1
    cases hy
  · obtain ⟨m, hm, _⟩ := h.1
    cases hm
  · cases h

/-- **BIH-3120.** The returned emigrant has the right under the state law, if the body finds no threat and no ground of
refusal; the RS law lets its body grant only after three years of permanent residence. The clash on the residence does not
depend on what can reasonably be required about the former citizenship. -/
theorem conflict (hthreat : noThreat.Holds witness) (hrefusal : ¬ refusalGround.Holds witness) :
    GenuineConflict stateReturnee rsReturnee := by
  refine ⟨witness, ⟨?_, ?_, .grant, rfl, fun h => witness_no_rs_ground (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, by decide, by decide, rfl, rfl, rfl, rfl, hthreat, rfl, rfl, rfl, hrefusal⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

/-- The same emigrant after ten years of permanent residence, still keeping the foreign citizenship. -/
def longResident : Situation := { witness with permanentBih := some 10, permanentRs := some 10 }

/-- The second difference alone: with the residence complete, the former citizenship still bars the grant in Republika Srpska
where giving it up can reasonably be required, and does not under the state law. -/
theorem conflict_renunciation (hthreat : noThreat.Holds longResident) (hrefusal : ¬ refusalGround.Holds longResident)
    (hreason : ¬ unreasonable.Holds longResident) : GenuineConflict stateReturnee rsReturnee := by
  refine ⟨longResident, ⟨?_, ?_, .grant, rfl, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, by decide, by decide, rfl, rfl, rfl, rfl, hthreat, rfl, rfl, rfl, hrefusal⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩
  · intro h
    rcases h rfl with h | h | h
    · rcases h.2.2.2.2.2.1 with (h | h | h | h) | h
      · cases h
      · cases h
      · cases h
      · exact hreason h
      · cases h.2
    · obtain ⟨m, hm, _⟩ := h.1
      cases hm
    · cases h

end BihLaw.Findings.Bih3120CrossCheck
