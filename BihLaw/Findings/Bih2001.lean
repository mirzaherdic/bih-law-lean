import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2001 (rejected): guarantee for the rescue or restructuring of an enterprise in financial difficulty: named as a purpose (FBiH Zakon o dugu čl. 41 st. 1 tač. b) vs excluded by the criteria of eligibility (guarantee rulebook čl. 3 st. 1 tač. a, st. 2)

Formalized in MH-1776.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25):
* čl. 41 st. 1: 'Federacija, kanton, grad i općina mogu izdavati garancije u sljedeće svrhe: … b) za finansiranje programa restrukturiranja ili
  finansijske sanacije privrednog subjekta koji pruža usluge od javnog interesa, ukoliko je takav program u skladu s propisima o državnoj pomoći
  i prethodno odobren od strane nadležnog zakonodavnog ili predstavničkog tijela.'
* čl. 39 st. 6: 'Garancija Federacije, kantona, grada i općine može se izdati samo dužniku, odnosno tražiocu garancije koji ispunjava kriterije
  podobnosti koje utvrđuje federalni ministar finansija.' Čl. 44 has the minister lay them down in a rulebook.

Pravilnik o postupku izdavanja garancija (98/25) čl. 3 st. 1: a guarantee may be issued 'samo ukoliko su kumulativno ispunjeni sljedeći
kriteriji: a) tražilac garancije nije u finansijskim poteškoćama ili procesu likvidacije; …'; st. 2 defines the difficulty.

**Why nothing collides.** The law itself makes the minister's criteria a condition of every guarantee (čl. 39 st. 6). Čl. 41 names purposes; it does
not let a guarantee be issued to an applicant who fails the criteria. Čl. 39 st. 6 is written as an exception of the permission; where the
applicant is in difficulty it holds, and the permission does not govern (`not_genuine`).

**Does the criterion empty tač. b?** That would speak against reading čl. 39 st. 6 so. It does not (`purpose_b_left`): tač. b speaks of a
restructuring or rescue programme, not of 'privredni subjekti u poteškoćama', a term the law defines (čl. 2 tač. 28) and does not use in čl. 41.
A programme adopted before the enterprise can no longer stop its losses without public help is still covered. Whether the minister may draw the
criteria so narrowly is a question of the use of the delegated power, not a collision of two norms.
-/

namespace BihLaw.Findings.Bih2001

/-- A request for a guarantee for purpose b. -/
structure Request where
  /-- The programme is one 'restrukturiranja ili finansijske sanacije' of an enterprise 'koji pruža usluge od javnog interesa'. -/
  rescueProgramme : Bool
  /-- The programme agrees with the State aid rules. -/
  stateAidRulesMet : Bool
  /-- The competent legislative or representative body approved it beforehand. -/
  approved : Bool
  /-- Čl. 3 st. 2 of the rulebook: unable to stop, with its own or its owners' or creditors' means, losses that without public help would almost
  certainly end its activity. -/
  inDifficulty : Bool
  inLiquidation : Bool
  /-- The other criteria of čl. 3 st. 1 (tač. b to e). -/
  otherCriteriaMet : Bool
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

def ruleSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := "čl. 3 st. 1 tač. a, st. 2" }

/-- The minister's criteria of eligibility: čl. 3 st. 1 of the rulebook. -/
def Eligible (r : Request) : Prop :=
  r.inDifficulty = false ∧ r.inLiquidation = false ∧ r.otherCriteriaMet = true

/-- Čl. 39 st. 6 of the law (quoted above): no guarantee to an applicant who does not meet the minister's criteria. -/
def notEligible : Exception Request :=
  { source := lawSrc "čl. 39 st. 6", holds := fun r => ¬ Eligible r }

/-- Čl. 41 st. 1 tač. b alone (quoted above). Conditions encoded: the programme, the State aid rules, the approval. The conduct is whether the
guarantee is issued. -/
def purposeAlone : Norm Request Bool :=
  { source := lawSrc "čl. 41 st. 1 tač. b"
    enacted := 20250626
    scope := fun r => r.rescueProgramme = true ∧ r.stateAidRulesMet = true ∧ r.approved = true
    deontic := .permission fun _ issued => issued = true }

/-- Čl. 41 st. 1 tač. b with čl. 39 st. 6. -/
def purpose : Norm Request Bool := { purposeAlone with exceptions := [notEligible] }

/-- Čl. 3 st. 1 of the rulebook (quoted above): a guarantee is issued only if the criteria are met. -/
def criteria : Norm Request Bool :=
  { source := ruleSrc
    enacted := 20251225
    scope := fun _ => True
    deontic := .duty fun r issued => issued = true → Eligible r }

/-- No collision in any situation: where the permission governs, čl. 39 st. 6 already demands the criteria. -/
theorem not_genuine : ¬ GenuineConflict purpose criteria := by
  intro ⟨r, ⟨ha, _, issued, _, hn⟩, _⟩
  exact hn fun _ => Classical.byContradiction fun h => ha.2 notEligible (List.mem_singleton.mpr rfl) h

/-- An enterprise in difficulty is outside the permission: čl. 39 st. 6 defeats it. -/
theorem defeated_in_difficulty (r : Request) (h : r.inDifficulty = true) : purpose.Defeated r :=
  ⟨notEligible, List.mem_singleton.mpr rfl, fun e => Bool.noConfusion (h.symm.trans e.1)⟩

/-- An enterprise with an approved restructuring programme that can still stop its losses. -/
def early : Request :=
  { rescueProgramme := true, stateAidRulesMet := true, approved := true, inDifficulty := false, inLiquidation := false, otherCriteriaMet := true }

/-- The criteria do not empty tač. b: for `early` the permission governs, and the guarantee honours the rulebook. -/
theorem purpose_b_left : purpose.applies early ∧ Eligible early := by
  have he : Eligible early := ⟨rfl, rfl, rfl⟩
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, he⟩
  intro e hm hh
  cases List.mem_singleton.mp hm
  exact hh he

/-- Control, the candidate's claim: read without čl. 39 st. 6, čl. 41 allows what the rulebook forbids for an enterprise in difficulty. -/
theorem collision_without_art39 : GenuineConflict purposeAlone criteria :=
  ⟨{ early with inDifficulty := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      true, rfl, fun h => Bool.noConfusion (h rfl).1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2001
