import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1324: work for pay without a written contract in Kanton 10: employment for an indefinite term is deemed established (K10 čl. 24 st. 3) vs unless the employer proves otherwise (FBiH čl. 24 st. 3)

Formalized in MH-1001. The conflict rests on an open term: whether the cantonal 'smatra se' leaves the employer a proof to the contrary.
Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu (Službene novine Federacije BiH
26/16, 89/18, 23/20, 44/22, 39/24; "FBiH").

* K10 čl. 24 st. 3: 'Ako poslodavac ne zaključi ugovor o radu s radnikom u pisanoj formi, a radnik obavlja poslove za poslodavca uz
  naknadu, smatra se da je zasnovan radni odnos na neodređeno vrijeme.'
* FBiH čl. 24 st. 3: the same sentence, and '…, ako poslodavac drugačije ne dokaže.'

**Why an open term.** The cantonal text does not say whether 'smatra se' is a fixed legal consequence or a presumption.
* A fixed consequence: the canton left out the one clause that admits the proof; 'smatra se' and 'smatrat će se' stand for fixed
  consequences elsewhere in the law (čl. 22 st. 3 and 6, čl. 40 st. 1); and where the law deals with proof it says so (čl. 12 st. 3,
  102).
* A presumption: the general rules of evidence in civil procedure may let a party disprove what a law presumes. The FBiH law on civil
  procedure is not in `corpus/`, so it is not cited and the point is left open. Then the two laws agree (`compatible_if_rebuttable`).

**Priority (čl. 1 of both laws).** Both laws govern employment 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije
(drukčije) određeno'. Decided in MH-1001: neither general labour law is a 'drugi zakon' for the other (reasons in
`BihLaw/Findings/Bih1320.lean`), so neither norm `yields`. The clause is encoded for what it does cover, a special law that regulates
the matter otherwise, as an exception to both norms. If the same words made both laws yield, the pair would still be unsettled
(`conflict_if_both_yield`); it is settled only if one law yields and the other does not (`Bih1320.settled_if_only_one_yields`).
Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a person works for an employer in Kanton 10. Conduct: whether the body that decides holds employment for an indefinite
  term to be established.
-/

namespace BihLaw.Findings.Bih1324

/-- A person who works for an employer in Kanton 10. -/
structure Case where
  /-- The contract was concluded in writing. -/
  written : Bool
  /-- 'radnik obavlja poslove za poslodavca uz naknadu' -/
  worksForPay : Bool
  /-- The employer has proved that no employment for an indefinite term was established (FBiH 'drugačije … dokaže'). -/
  provedOtherwise : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- What the court or the inspector holds. -/
inductive Holding where
  /-- 'zasnovan radni odnos na neodređeno vrijeme' -/
  | indefiniteEmployment
  | otherwise
  deriving Repr, DecidableEq

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- K10 čl. 24 st. 3 'smatra se': held to be met when the consequence stands also against the employer's proof to the contrary. -/
def deemedAgainstProof : OpenTerm Case :=
  { term := "smatra se da je zasnovan radni odnos na neodređeno vrijeme"
    source := k10Src "čl. 24 st. 3"
    decidedBy := "the court deciding a dispute on the employment"
    why := "the law does not say whether the employer may prove otherwise" }

/-- K10 čl. 24 st. 3 (quoted above).

Conditions encoded: no written contract, work for pay; and, where the employer has proved otherwise, that the consequence stands against
the proof (open term). Exception: čl. 1. -/
def cantonalDeemed : Norm Case Holding :=
  { source := k10Src "čl. 24 st. 3"
    enacted := 20220921
    scope := fun s => s.written = false ∧ s.worksForPay = true ∧ (s.provedOtherwise = true → deemedAgainstProof.Holds s)
    exceptions := [specialLaw (k10Src "čl. 1")]
    deontic := .duty fun _ c => c = .indefiniteEmployment }

/-- FBiH čl. 24 st. 3 (quoted above): employment for an indefinite term is held to be established exactly when the employer has not
proved otherwise.

Conditions encoded: no written contract, work for pay. Exception: čl. 1. -/
def federalPresumed : Norm Case Holding :=
  { source := fbihSrc "čl. 24 st. 3"
    scope := fun s => s.written = false ∧ s.worksForPay = true
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun s c => c = if s.provedOtherwise then .otherwise else .indefiniteEmployment }

/-- A seasonal worker without a written contract; the employer proved an oral agreement for the season only. -/
def witness : Case := { written := false, worksForPay := true, provedOtherwise := true, specialLaw := false }

theorem collision (h : Determined [deemedAgainstProof] witness) : Collide cantonalDeemed federalPresumed witness := by
  refine ⟨⟨⟨rfl, rfl, fun _ => h _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · simp [cantonalDeemed, specialLaw, witness]
  · simp [federalPresumed, specialLaw, witness]
  · intro c ⟨h₁, h₂⟩
    have e : Holding.indefiniteEmployment = Holding.otherwise := Eq.trans (Eq.symm h₁) h₂
    exact Holding.noConfusion e

/-- A worker worked for pay for four months without a written contract, and the employer proves by witnesses that they had agreed on the
four months of the season. **If** the cantonal 'smatra se' stands against that proof, the cantonal law makes it employment for an
indefinite term and the federal law does not. -/
theorem conflict (h : Determined [deemedAgainstProof] witness) : GenuineConflict cantonalDeemed federalPresumed :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if 'drugim zakonom' in čl. 1 reached the other labour law in both laws, each would yield to the other and the conflict
would stand. -/
theorem conflict_if_both_yield (h : Determined [deemedAgainstProof] witness) :
    GenuineConflict { cantonalDeemed with yields := fun src => src.jurisdiction = .fbih }
      { federalPresumed with yields := fun src => src.jurisdiction = .canton "10" } :=
  ⟨witness, collision h, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- Control: where the employer has proved nothing the two laws agree. -/
theorem no_collision_without_proof (s : Case) (h : s.provedOtherwise = false) : ¬ Collide cantonalDeemed federalPresumed s := by
  intro ⟨_, _, hc⟩
  refine hc .indefiniteEmployment ⟨rfl, ?_⟩
  show Holding.indefiniteEmployment = if s.provedOtherwise then .otherwise else .indefiniteEmployment
  rw [h]; rfl

/-- Control, the other reading: where 'smatra se' gives way to the employer's proof, nothing collides in any situation. -/
theorem compatible_if_rebuttable (s : Case) (h : ¬ deemedAgainstProof.Holds s) : ¬ Collide cantonalDeemed federalPresumed s := by
  intro hc
  cases hp : s.provedOtherwise with
  | false => exact no_collision_without_proof s hp hc
  | true => exact h (hc.1.1.2.2 hp)

end BihLaw.Findings.Bih1324
