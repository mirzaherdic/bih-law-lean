import BihLaw.Defeasible

/-!
# BIH-3170: discrimination by a legal person that followed neither the Ombudsman's recommendation nor a court's order: at most 6.500 KM (state Zakon o zabrani diskriminacije čl. 19 st. 4) vs 3.500 to 10.000 KM (st. 5)

Formalized in MH-2190. The shape is that of BIH-0096.

Zakon o zabrani diskriminacije, Službeni glasnik BiH 59/09, 66/16 (čl. 19 is as in 59/09):
* čl. 19 st. 1: 'Pravno lice koje dovede neko lice ili grupu lica u nepovoljan položaj na osnovama nabrojanim u članu 2. … kaznit će se za prekršaj novčanom kaznom u iznosu od 1.500 KM do
  5.000 KM.'
* st. 4: 'Ako se prekršaj iz stava (1) ovog člana učini propuštanjem da se postupi po preporuci Ombudsmena Bosne i Hercegovine, pravno lice će se kazniti novčanom kaznom u iznosu od 2.500
  KM do 6.500 KM, a odgovorno lice u pravnom licu ili fizičko lice … od 1.000 KM do 3.000 KM.'
* st. 5: 'Ako se prekršaj iz stava (1) ovog člana učini propuštanjem da se postupi po nalogu suda, pravno lice će se kazniti novčanom kaznom u iznosu od 3.500 KM do 10.000 KM a odgovorno
  lice u pravnom licu ili fizičko lice … od 2.000 KM do 5.000 KM.'

**One misdemeanour.** Both paragraphs grade the same offence, 'prekršaj iz stava (1) ovog člana', and say in what way it was committed. They lay down no offence of their own for ignoring a
recommendation or an order; failing to answer the Ombudsman is one (čl. 20 st. 1 tač. b). In the witness one refusal, kept up, is against both. The state Zakon o prekršajima čl. 21 joins
the fines of 'više prekršaja' and has nothing to join here. If they were two, each range would bound its own fine (`no_collision_if_two`).

**Priority.** One act, so no *posterior*. The conditions cross: a recommendation without an order, an order without a recommendation. Neither paragraph names the other. That both limits of
st. 5 are higher suggests that it is the graver form and takes the case, but the law does not say so; if it did, nothing would collide (`no_collision_if_st5_takes_the_case`).

**A range is a permission** for the court to choose any amount in it, and a bound on that choice. Read as two duties only, the ranges meet from 3.500 to 6.500 KM (`ranges_meet`).
The finding is that one paragraph allows a fine the other rules out. Amounts are in KM; no mitigating circumstances.
-/

namespace BihLaw.Findings.Bih3170

/-- A legal person that committed the misdemeanour of čl. 19 st. 1. -/
structure Case where
  /-- it did so by failing to follow a recommendation of the Ombudsman of BiH -/
  againstRecommendation : Bool
  /-- it did so by failing to follow a court's order -/
  againstOrder : Bool
  deriving Repr

abbrev FineKM := Nat

def zzdSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article }

/-- Čl. 19 st. 5 (quoted above). Condition: the offence of st. 1 committed by failing to follow a court's order. Allowed: 3.500 to 10.000 KM. -/
def orderIgnored : Norm Case FineKM :=
  { source := zzdSource "čl. 19 st. 5"
    scope := fun s => s.againstOrder = true
    deontic := .permission fun _ f => 3500 ≤ f ∧ f ≤ 10000 }

/-- Čl. 19 st. 4 (quoted above). Condition: the offence of st. 1 committed by failing to follow the Ombudsman's recommendation. Compliant: 2.500 to 6.500 KM. -/
def recommendationIgnored : Norm Case FineKM :=
  { source := zzdSource "čl. 19 st. 4"
    scope := fun s => s.againstRecommendation = true
    deontic := .duty fun _ f => 2500 ≤ f ∧ f ≤ 6500 }

def witness : Case := ⟨true, true⟩

theorem collide : Collide orderIgnored recommendationIgnored witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, 8000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a company keeps an employee out of a promotion because of ethnic origin. The Ombudsman recommends that it stop, then a court orders it to, and it goes on. It
committed the offence of st. 1 by failing to follow both, so st. 4 and st. 5 both fix the fine. St. 5 allows 8.000 KM; st. 4 allows no more than 6.500 KM. -/
theorem conflict : GenuineConflict orderIgnored recommendationIgnored :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true⟩) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨true, false⟩) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The other direction: st. 4 allows 3.000 KM, below the floor of st. 5. -/
theorem below_the_floor : (2500 ≤ 3000 ∧ 3000 ≤ 6500) ∧ ¬ (3500 ≤ 3000 ∧ 3000 ≤ 10000) := by decide

/-- A fine of 5.000 KM is within both ranges. -/
theorem ranges_meet : (2500 ≤ 5000 ∧ 5000 ≤ 6500) ∧ (3500 ≤ 5000 ∧ 5000 ≤ 10000) := by decide

/-- If st. 5 took the case from st. 4 as the graver form, nothing would collide. -/
theorem no_collision_if_st5_takes_the_case (s : Case) :
    ¬ Collide orderIgnored { recommendationIgnored with exceptions := [{ source := zzdSource "čl. 19 st. 5", holds := fun s => s.againstOrder = true }] } s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

/-- A fine fixed for one of two misdemeanours: against the order (`true`) or against the recommendation (`false`). -/
structure Fixing where
  forOrder : Bool
  amount : FineKM
  deriving Repr

def orderIfTwo : Norm Case Fixing :=
  { source := orderIgnored.source, scope := orderIgnored.scope
    deontic := .permission fun _ f => f.forOrder = true ∧ 3500 ≤ f.amount ∧ f.amount ≤ 10000 }

def recommendationIfTwo : Norm Case Fixing :=
  { source := recommendationIgnored.source, scope := recommendationIgnored.scope
    deontic := .duty fun _ f => f.forOrder = false → 2500 ≤ f.amount ∧ f.amount ≤ 6500 }

/-- As two misdemeanours, each with its own fine, nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide orderIfTwo recommendationIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3170
