import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0801, cross-check (MH-3701)

Second formalization, written without reading `BihLaw.Findings.Bih0801` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3701 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-zdravstvenoj-zastiti/` and `corpus/fbih/zakon-o-zdravstvenoj-zastiti/`.

**The texts.**

* ŽZH čl. 112 st. 1: an institution may let part of its health and other capacity "(prostora i opreme) … ukoliko to ne
  remeti obavljanje njezine registrirane djelatnosti"; st. 2, 3: the board fixes the surplus with the Minister's positive
  opinion. Čl. 114 st. 2: "Davanje u najam dijela zdravstvenih ustanova drugim zdravstvenim ustanovama čiji je osnivač
  Županija obavlja se, nakon pribavljenog pozitivnog mišljenja Ministra, odlukom upravnoga vijeća …, bez javnog
  natječaja."
* FBiH čl. 134 st. 1 to 3: the same power and the same steps (opinion of the cantonal minister for primary care, of the
  federal minister for hospitals). Čl. 136 st. 1: "Nakon pribavljenog mišljenja … i odluke upravnog odbora …, direktor
  zdravstvene ustanove raspisuje javni oglas kojim oglašava prikupljanje ponuda za davanje u zakup jedinica zakupa, u
  skladu s ovim zakonom, propisima donijetim na osnovu ovog zakona, kao i propisima o javnim nabavkama …"

**Readings.**

* 'Najam' and 'zakup' name one contract: the definitions in čl. 112 st. 1 and čl. 134 st. 1 are the same sentence.
* 'Raspisuje' is a duty: it is a step between the decision and the lease, for every 'jedinica zakupa', whoever takes
  it; letting contrary to čl. 134 to 136 is a misdemeanour (čl. 225 st. 1). No article excepts a lessee founded by the
  canton, nor does the federal rulebook on leases (its čl. 5 repeats the notice).
* "U skladu … s propisima o javnim nabavkama" says how the notice is run. Were whether there is one left to those rules,
  and did they not cover the letting of an authority's own premises, the duty would be empty for every lease. An
  inference; `no_collision_if_left_to_procurement` proves the other reading.
* The witness is a health centre, for which both laws ask for the opinion of the cantonal minister.
-/

namespace BihLaw.Findings.Bih0801CrossCheck

open BihLaw

/-- A lease of part of a health institution's premises and equipment. -/
structure Lease where
  lessorInCanton : Bool
  /-- the lessee is another health institution founded by the canton -/
  lesseeFoundedByCanton : Bool
  /-- the unit is surplus and the lease does not disturb the registered activity -/
  surplusUndisturbed : Bool
  /-- positive opinion of the minister each law names -/
  cantonalOpinion : Bool
  competentOpinion : Bool
  /-- decision of the governing board -/
  boardDecision : Bool
  /-- the procurement rules do not ask for a notice for this contract -/
  outsideProcurement : Bool

/-- How the unit is let. -/
inductive Letting where
  | afterPublicNotice
  | withoutPublicNotice
  deriving DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22"
    article := "čl. 114 st. 2, čl. 112" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 136 st. 1, čl. 134" }

/-- ŽZH čl. 114 st. 2 with čl. 112: to another institution founded by the canton, without a public tender. -/
def noTender : Norm Lease Letting where
  source := cantonSource
  scope := fun s => s.lessorInCanton = true ∧ s.lesseeFoundedByCanton = true ∧ s.surplusUndisturbed = true ∧
    s.cantonalOpinion = true ∧ s.boardDecision = true
  deontic := .permission fun _ c => c = .withoutPublicNotice

/-- FBiH čl. 136 st. 1 with čl. 134: after the opinion and the decision, the unit is let on a public notice. -/
def publicNotice : Norm Lease Letting where
  source := federalSource
  scope := fun s => s.surplusUndisturbed = true ∧ s.competentOpinion = true ∧ s.boardDecision = true
  deontic := .duty fun _ c => c = .afterPublicNotice

/-- A cantonal health centre lets spare rooms to the cantonal emergency service. -/
def witness : Lease :=
  { lessorInCanton := true, lesseeFoundedByCanton := true, surplusUndisturbed := true, cantonalOpinion := true
    competentOpinion := true, boardDecision := true, outsideProcurement := true }

/-- A health centre in the canton has a surplus of rooms, the cantonal minister's positive opinion and the board's
decision, and lets them to another institution founded by the canton. The canton lets it do so without a tender; the
Federation has the director publish a notice collecting offers. Two legal orders, no clause giving way. -/
theorem conflict : GenuineConflict noTender publicNotice := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne
    (by simp [noTender, publicNotice, cantonSource, federalSource]) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [noTender, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [publicNotice, witness])
  · exact ⟨.withoutPublicNotice, rfl, fun h => by cases h⟩

/-- Control: a lessee the canton did not found is outside čl. 114 st. 2 (st. 1 there asks for a tender too). -/
theorem other_lessee_ok (s : Lease) (h : s.lesseeFoundedByCanton = false) :
    ¬ Collide noTender publicNotice s := by
  rintro ⟨⟨⟨_, h', _⟩, _⟩, _⟩
  rw [h] at h'; cases h'

/-- The reading not taken: the procurement rules decide whether a notice is needed. -/
def noticeIfProcurement : Norm Lease Letting :=
  { publicNotice with exceptions := [{ source := federalSource, holds := fun s => s.outsideProcurement = true }] }

/-- Control: on that reading nothing collides for a lease outside those rules. -/
theorem no_collision_if_left_to_procurement (s : Lease) (h : s.outsideProcurement = true) :
    ¬ Collide noTender noticeIfProcurement s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih0801CrossCheck
