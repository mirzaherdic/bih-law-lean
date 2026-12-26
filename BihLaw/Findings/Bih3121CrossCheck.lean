import BihLaw.Findings.Bih3120CrossCheck

/-!
# BIH-3121: second, independent formalization (MH-2388)

The foreign spouse of a returned emigrant: Zakon o državljanstvu BiH čl. 13 st. 2 gives a right to citizenship without the three
years of permanent residence after five years of marriage; Zakon o državljanstvu Republike Srpske čl. 13 st. 2 only on the
conditions of its čl. 11.

Written from the claim and the articles in `corpus/` only, before the first module was opened. The situation and the shared
conditions are those of the second formalizations of BIH-3119 and BIH-3120.
-/

namespace BihLaw.Findings.Bih3121CrossCheck

open Bih3119CrossCheck Bih3120CrossCheck

/-- State law čl. 13 st. 2: "Bračni drug lica navedenog u stavu (1) ovog člana, ima pravo na sticanje državljanstva BiH na osnovu
molbe bez ispunjavanja uslova iz člana 9. stav (1) tačka b) ukoliko ispuni uslove člana 10. tač. a) i b)."

So: married to a returned emigrant or descendant for five years and still (čl. 10 tač. a), the former citizenship settled
(čl. 10 tač. b, čl. 9 st. 1 tač. f), and the rest of čl. 9 st. 1. The guarantee (tač. l) is not needed where a dual citizenship
agreement covers the applicant, or renunciation is not permitted or not reasonable (state rulebook on the guarantee, čl. 5
st. 1 and 2). No permanent residence is asked: neither čl. 9 st. 1 tač. b nor čl. 10 tač. c. -/
def stateReturneeSpouse : Norm Situation Decision :=
  { source := stateSource "čl. 13 st. 2"
    scope := fun s =>
      s.foreigner = true ∧ (∃ m, s.spouse = some m ∧ m.returnee ≠ .no ∧ FiveYears m) ∧ FormerSettled s ∧
        (s.guarantee = true ∨ s.dualAgreement = true ∨ s.renunciationNotPermitted = true ∨ unreasonable.Holds s) ∧
        StateRest s
    deontic := .permission fun _ c => c = .grant }

/-- RS law čl. 13 st. 2: "Bračni supružnik lica navedenih u stavu 1. ovog člana ima pravo na sticanje državljanstva Republike
Srpske na osnovu zahtjeva uz ispunjavanje uslova iz člana 11. ovog zakona." It asks for no length of marriage. A spouse who
meets čl. 12 (the emigrant is by then a citizen of Republika Srpska, five years of marriage, permanent residence) may use that
article instead: `RsGround` has it. -/
def rsReturneeSpouse : Norm Situation Decision :=
  rsLimit "čl. 13 st. 2" fun s => ∃ m, s.spouse = some m ∧ m.returnee ≠ .no

/-- A Swedish citizen married for twenty years to an emigrant who came back to Republika Srpska with them and is not yet a
citizen; the applicant has no permanent residence. -/
def witness : Situation :=
  { Bih3119CrossCheck.witness with
    age := 58, permanentBih := none, permanentRs := none
    spouse := some { citizenship := .foreign, returnee := .emigrant, years := 20, lasting := true } }

/-- **BIH-3121.** The spouse has the right under the state law, if the body finds no threat and no ground of refusal; the RS law
lets its body grant only after three years of permanent residence. -/
theorem conflict (hthreat : noThreat.Holds witness) (hrefusal : ¬ refusalGround.Holds witness) :
    GenuineConflict stateReturneeSpouse rsReturneeSpouse := by
  refine ⟨witness, ⟨?_, ?_, .grant, rfl, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, ⟨_, rfl, by decide, by decide, rfl⟩, Or.inr (Or.inl rfl), Or.inr (Or.inl rfl),
        by decide, rfl, rfl, rfl, rfl, hthreat, rfl, rfl, rfl, hrefusal⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, _, rfl, by decide⟩
  · intro h
    rcases h rfl with h | h | h
    · obtain ⟨y, hy, _⟩ := h.2.1
      cases hy
    · exact h.2.2.1 rfl
    · cases h

/-- The clash does not need the emigrant to be a foreigner still: without permanent residence čl. 12 is closed too. -/
theorem conflict_spouse_rs_citizen (s : Situation)
    (hs : s = { witness with spouse := some { citizenship := .rs, returnee := .emigrant, years := 20, lasting := true } }) :
    ¬ RsGround s := by
  subst hs
  rintro (h | h | h)
  · obtain ⟨y, hy, _⟩ := h.2.1
    cases hy
  · exact h.2.2.1 rfl
  · cases h

end BihLaw.Findings.Bih3121CrossCheck
