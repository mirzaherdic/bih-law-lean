import BihLaw.Defeasible

/-!
# BIH-2872: costs of a repeated examination that turns out in the party's favour: the party (FBiH Zakon o veterinarstvu čl. 131 st. 5), or the authority (state law čl. 32 st. 6)

Formalized in MH-2016 from Službene novine Federacije BiH 46/00 and Službeni glasnik BiH 34/02.

Modelling choices.
* **One examination under both laws.** 'Superanaliza' (FBiH čl. 131 st. 4) is a second laboratory analysis, of a sample taken with the first, at the Veterinary Faculty (čl. 132 st. 1). 'Ponovni pregled (superkontrola)' (state
  čl. 32 st. 4) is made by a commission the entity's body appoints. Both are the party's remedy against the finding that its goods are unfit, and the state finding may rest on 'kontrolnih pregleda i drugih ispitivanja'
  (st. 3). They meet where the commission has the second sample analysed at the Faculty: that analysis is a superanalysis made in the supervision and part of the repeated examination. Only such a case is claimed.
* **The doubt**: if the two were always separate procedures, each would have its own costs and nothing would collide (`no_collision_if_separate`).
* **Pathogens**: where pathogenic microorganisms were found the state law gives no repeated examination (čl. 32 st. 4), so the witness is about a residue.
* **Left out**: samples of the monitoring programme (FBiH čl. 131 st. 6), which the party pays for too; the costs of the first analysis, on which state čl. 32 says nothing.
* **Priority**: two legal orders. State čl. 99 orders the entities to bring 46/00 into line within a year and is no clause by which 46/00 gives way.
-/

namespace BihLaw.Findings.Bih2872

open BihLaw

/-- A second laboratory analysis of goods found unfit. -/
structure Case where
  /-- A superanalysis asked for by the party in the veterinary supervision (FBiH čl. 131 st. 2, 4, 5). -/
  superanalysisInSupervision : Bool
  /-- Part of the repeated examination by the commission (state čl. 32 st. 4). -/
  partOfRepeatedExamination : Bool
  /-- 'utvrđeno postojanje patogenih mikroorganizama'. -/
  pathogensFound : Bool
  /-- 'ako je rezultat u korist klijenta'. -/
  inPartysFavour : Bool
  deriving Repr

/-- Who bears the costs of this analysis. -/
inductive Payer where
  /-- 'stranka', 'klijent'. -/
  | party
  /-- 'nadležni organ entiteta i Brčko Distrikta'. -/
  | authority
  deriving DecidableEq, Repr

/-- FBiH čl. 131 st. 5: 'Troškove analize i superanalize, nastale u postupku obavljanja veterinarsko - zdravstvenog nadzora, snosi stranka.' Nothing on the result; st. 6, on another programme, adds 'neovisno od rezultata
pretrage'. -/
def partyPays : Norm Case Payer :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu"
                gazette := "Službene novine Federacije BiH 46/00", article := "čl. 131 st. 5" }
    enacted := 20001110
    scope := fun s => s.superanalysisInSupervision = true
    deontic := .duty fun _ p => p = .party }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 34/02", article }

/-- State čl. 32 st. 6: 'Troškove ponovnog pregleda snosi nadležni organ entiteta i Brčko Distrikta, ako je rezultat u korist klijenta. U suprotnom, troškove snosi klijent.' The repeated examination is that of st. 4, which
is not given 'ukoliko je utvrđeno postojanje patogenih mikroorganizama'. -/
def resultDecides : Norm Case Payer :=
  { source := stateLaw "čl. 32 st. 6"
    enacted := 20021130
    scope := fun s => s.partOfRepeatedExamination = true
    exceptions := [{ source := stateLaw "čl. 32 st. 4", holds := fun s => s.pathogensFound = true }]
    deontic := .duty fun s p => p = if s.inPartysFavour then .authority else .party }

/-- Cheese found unfit for a residue; the commission has the second sample analysed, and it is sound. -/
def witness : Case :=
  { superanalysisInSupervision := true, partOfRepeatedExamination := true, pathogensFound := false, inPartysFavour := true }

/-- **BIH-2872.** Witness: an inspector's sample of cheese shows a residue above the limit. The producer asks for a second finding; the commission has the sample kept for it analysed at the Faculty, and the cheese is sound.
It is a superanalysis made in the supervision, so by the FBiH law the producer pays for it. It is the repeated examination, no pathogens were found and the result is in the producer's favour, so by the state law the competent
body of the entity does. -/
theorem conflict : GenuineConflict partyPays resultDecides := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, fun e he hs => ?_⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · cases List.mem_singleton.mp he
    exact Bool.noConfusion hs
  · intro p ⟨(h₁ : p = .party), (h₂ : p = .authority)⟩
    exact Payer.noConfusion (h₁.symm.trans h₂)

/-! ## Controls -/

/-- If the first finding is confirmed, both laws have the party pay. -/
theorem no_collision_if_confirmed (s : Case) (h : s.inPartysFavour = false) : ¬ Collide partyPays resultDecides s :=
  fun hc => hc.2.2 .party ⟨rfl, by simp [h]⟩

/-- If the superanalysis is never part of the repeated examination, nothing collides. -/
theorem no_collision_if_separate (s : Case)
    (h : ¬ (s.superanalysisInSupervision = true ∧ s.partOfRepeatedExamination = true)) :
    ¬ Collide partyPays resultDecides s :=
  fun hc => h ⟨hc.1.1, hc.2.1.1⟩

end BihLaw.Findings.Bih2872
