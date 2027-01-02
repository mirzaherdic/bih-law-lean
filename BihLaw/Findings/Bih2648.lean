import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2648: injury of the skull with dementia, MMSE 22: 20-30 % (Lista invaliditeta 63/21, point 80 a) vs 40 % (point 204)

* Point 80: 'Povreda lobanje, sa ili bez frakture, sa oštećenjem kognitivnih funkcija i neurasteničnom simptomatologijom a) blagi oblik ( neznatno i
  lako oštećenje kognitivnih funkcija MMSE 22-25, lake neurastenične tegobe ) | 20-30%'
* Point 204: 'Demencije i trajni poremećaji ličnosti nakon vaskularnih ili drugih oštećenja mozga, prema težini kognitivnih oštećenja lakšeg
  stepena-potvrđeno sa CT ili MR mozga – prisutnost atrofije ili rijetkih vaskularnih promjena, ocjena na MMSE 21-22 | 40%'

Each point has conditions the other lacks (injury and neurasthenic complaints; dementia with changes on the scan), so neither is special, and no clause
orders them. `conflict` takes the loss of cognitive function as **one damage**, which gets one percentage.

The other reading: disability 'po više osnova' (List čl. 6). Rulebook 63/21 čl. 18 st. 2 wants 'pojedinačni procenat za svako oštećenje', and čl. 6
raises the greatest by up to 20 according to what the others add, which may be nothing, so the same loss need not be counted twice. Then the injury
and the dementia each get their own percentage and both points are kept (`both_kept_if_two_damages`). No words decide which it is.
-/

namespace BihLaw.Findings.Bih2648

/-- A person with a lasting damage to the brain. -/
structure Patient where
  /-- 'Povreda lobanje, sa ili bez frakture'. -/
  skullInjury : Bool
  /-- Mild neurasthenic complaints ('lake neurastenične tegobe'). -/
  mildNeurasthenia : Bool
  /-- Slight or light damage to cognitive functions. -/
  lightCognitiveDamage : Bool
  /-- Dementia or a lasting personality disorder after vascular or other damage to the brain. -/
  dementiaAfterBrainDamage : Bool
  /-- Atrophy or rare vascular changes, confirmed by CT or MR. -/
  confirmedOnScan : Bool
  mmse : Nat
  deriving Repr, DecidableEq

def src (a : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta"
    gazette := "Službene novine Federacije BiH 63/21", article := a }

def inPoint80a (p : Patient) : Prop :=
  p.skullInjury = true ∧ p.lightCognitiveDamage = true ∧ p.mildNeurasthenia = true ∧ 22 ≤ p.mmse ∧ p.mmse ≤ 25

def inPoint204 (p : Patient) : Prop :=
  p.dementiaAfterBrainDamage = true ∧ p.lightCognitiveDamage = true ∧ p.confirmedOnScan = true ∧ 21 ≤ p.mmse ∧ p.mmse ≤ 22

/-- Point 80 a) (quoted above), every condition. The conduct is the percentage set for the loss of cognitive function. -/
def point80a : Norm Patient Nat :=
  { source := src "Prilog tač. 80 a)"
    enacted := 20210910
    scope := inPoint80a
    deontic := .duty fun _ pct => 20 ≤ pct ∧ pct ≤ 30 }

/-- Point 204 (quoted above), every condition. -/
def point204 : Norm Patient Nat :=
  { source := src "Prilog tač. 204"
    enacted := 20210910
    scope := inPoint204
    deontic := .duty fun _ pct => pct = 40 }

def witness : Patient :=
  { skullInjury := true, mildNeurasthenia := true, lightCognitiveDamage := true
    dementiaAfterBrainDamage := true, confirmedOnScan := true, mmse := 22 }

theorem witness80 : inPoint80a witness :=
  ⟨rfl, rfl, rfl, (by decide : 22 ≤ (22 : Nat)), (by decide : (22 : Nat) ≤ 25)⟩

theorem witness204 : inPoint204 witness :=
  ⟨rfl, rfl, rfl, (by decide : 21 ≤ (22 : Nat)), (by decide : (22 : Nat) ≤ 22)⟩

/-- After a head injury the patient has mild neurasthenic complaints and a dementia shown by atrophy on the scan, and scores 22: at most 30 % by point
80 a), 40 % by point 204. -/
theorem conflict : GenuineConflict point80a point204 :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl witness80, Norm.applies_of_no_exceptions rfl witness204,
    fun c (h : (20 ≤ c ∧ c ≤ 30) ∧ c = 40) => by omega⟩,
   unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with dementiaAfterBrainDamage := false })
      ⟨rfl, rfl, rfl, witness80.2.2.2⟩ (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := { witness with skullInjury := false })
      ⟨rfl, rfl, rfl, witness204.2.2.2⟩ (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- An assessment that gives each of two damages its own percentage, and a total (List čl. 6). -/
structure Assessment where
  injury : Nat
  dementia : Nat
  total : Nat
  deriving Repr, DecidableEq

/-- Point 80 a) as the percentage of the injury. -/
def injuryOwn : Norm Patient Assessment :=
  { source := point80a.source, enacted := 20210910, scope := inPoint80a
    deontic := .duty fun _ a => 20 ≤ a.injury ∧ a.injury ≤ 30 }

/-- Point 204 as the percentage of the dementia. -/
def dementiaOwn : Norm Patient Assessment :=
  { source := point204.source, enacted := 20210910, scope := inPoint204
    deontic := .duty fun _ a => a.dementia = 40 }

/-- List čl. 6: 'najveći utvrđeni procenat invaliditeta biti uvećan do 20 procenata'. -/
def totalByArticle6 (a : Assessment) : Prop :=
  max a.injury a.dementia ≤ a.total ∧ a.total ≤ max a.injury a.dementia + 20

/-- Control: with two damages, 30 and 40 with a total of 40 keeps both points and čl. 6. -/
theorem both_kept_if_two_damages (p : Patient) :
    ¬ Collide injuryOwn dementiaOwn p ∧ totalByArticle6 { injury := 30, dementia := 40, total := 40 } :=
  ⟨fun h => h.2.2 { injury := 30, dementia := 40, total := 40 } ⟨⟨by decide, by decide⟩, rfl⟩,
   (by decide : max 30 40 ≤ 40 ∧ 40 ≤ max 30 40 + 20)⟩

end BihLaw.Findings.Bih2648
