import BihLaw.Defeasible

/-!
# BIH-3877: RS employer who is a natural person: fine of up to 50.000 KM for employing a foreigner without a permit (Zakon o zapošljavanju stranih državljana i lica bez državljanstva čl. 15 st. 1) vs no fine over 10.000 KM for a natural person or 20.000 KM for an entrepreneur (Zakon o prekršajima Republike Srpske čl. 43 st. 3)

Formalized in MH-2594, on the shape of BIH-3737.

* Employment law (24/09, published 1. 4. 2009, in force on the eighth day; 117/11 and 56/22 did not touch čl. 3 and 15) čl. 15 st. 1: 'Novčanom kaznom od 500 do 50.000 KM kazniće se za prekršaj poslodavac, ako: a) zaposli stranca bez radne
  dozvole, …'. Čl. 3 st. 1: 'pravno ili fizičko lice koje obavlja privrednu ili drugu djelatnost i zapošljava radnike na teritoriji Republike Srpske'. One range for all employers; the responsible person has st. 3.
* Misdemeanour law ("ZP"; 63/14, published 18. 7. 2014, in force on the eighth day; čl. 43 never amended) čl. 43 st. 3: 'Za prekršaj propisan zakonom novčana kazna ne može se propisati za fizičko lice u iznosu većem od 10.000 KM, za
  odgovorno lice u pravnom licu i preduzetniku u iznosu većem od 20.000 KM, a za pravno lice u iznosu većem od 200.000 KM.' St. 5: tax, customs and financial misdemeanours have a measure of their own.

**Does čl. 43 st. 3, worded for whoever lays a fine down, reach the power to fine under an older law? Read here, as in BIH-3737: yes.** The ZP takes the limits of the kind of penalty as bounds of the fine imposed: a mitigated fine is 'ne ispod najmanje
zakonske mjere te vrste kazne' (čl. 46 st. 1 tač. 1), one for a continued misdemeanour may not exceed 'najveću mjeru te vrste kazne' (čl. 49 st. 6), the single fine for several is measured by 'najveće novčane kazne predviđene ovim zakonom' (čl. 48
st. 2 tač. 2). And since no law binds later laws, st. 3 would otherwise limit no law. An inference: the ZP has no clause on contrary laws, čl. 4 st. 2 speaks to the bodies that make regulations, and čl. 45 st. 1 sends the court to the bounds
'propisanim za taj prekršaj'. If čl. 43 speaks to the legislator only, nothing collides (`no_conflict_if_legislator_only`).

**The entrepreneur.** 'Preduzetniku' can be read as the offender or as the place of the responsible person; then the entrepreneur is a natural person with a limit of 10.000 KM. The witness is a fine over both limits (`conflict_if_entrepreneur_is_natural`).

Conduct: the fine imposed, in KM. A range is a permission to fix any amount in it. No mitigating circumstances. A fine within both ranges keeps both laws (`both_can_be_met`).
**Priority.** One order and rank, no clause. The employment law is narrower and earlier, the ZP general and later: the principles point opposite ways.
-/

namespace BihLaw.Findings.Bih3877

/-- The classes of offender of ZP čl. 43. -/
inductive Offender where
  /-- 'Fizičko lice' who is not an entrepreneur. -/
  | natural
  | entrepreneur
  /-- 'Odgovorno lice'. -/
  | responsible
  | legal
  deriving Repr, DecidableEq

/-- A misdemeanour laid down by a law of Republika Srpska, before the court. -/
structure Case where
  offender : Offender
  /-- The offender carries on an activity and employs workers in Republika Srpska (employment law čl. 3 st. 1). -/
  employer : Bool
  /-- One of the breaches of čl. 15 st. 1 tač. a to d, as employing a foreigner without a work permit. -/
  foreignerBreach : Bool
  /-- From the field of taxes, customs and finance (ZP čl. 43 st. 5). -/
  fiscal : Bool
  deriving Repr, DecidableEq

/-- Employment law čl. 15 st. 1 with čl. 3 st. 1 (quoted above). Conditions: an employer, natural or legal person (the responsible person has st. 3); a listed breach. Allowed: 500 to 50.000 KM. -/
def employmentRange : Norm Case Nat :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o zapošljavanju stranih državljana i lica bez državljanstva",
                gazette := "Službeni glasnik Republike Srpske 24/09, 117/11, 56/22", article := "čl. 15 st. 1" }
    enacted := 20090409
    scope := fun c => c.employer = true ∧ c.foreignerBreach = true ∧ c.offender ≠ .responsible
    deontic := .permission fun _ f => 500 ≤ f ∧ f ≤ 50000 }

/-- The greatest fine of čl. 43 st. 3 for each class, in KM; `e` is the limit of the entrepreneur. -/
def greatest (e : Nat) : Offender → Nat
  | .natural => 10000
  | .entrepreneur => e
  | .responsible => 20000
  | .legal => 200000

def zpSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- ZP čl. 43 st. 3 (quoted above). Every misdemeanour laid down by a law; exception: st. 5. Compliant: no more than the class's greatest fine. -/
def limitWith (e : Nat) : Norm Case Nat :=
  { source := zpSource "čl. 43 st. 3"
    enacted := 20140726
    scope := fun _ => True
    exceptions := [{ source := zpSource "čl. 43 st. 5", holds := fun c => c.fiscal = true }]
    deontic := .duty fun c f => f ≤ greatest e c.offender }

/-- The entrepreneur's limit is 20.000 KM. -/
def limit : Norm Case Nat := limitWith 20000

/-- An entrepreneur who runs a café and employs a foreigner without a work permit. -/
def witness : Case := { offender := .entrepreneur, employer := true, foreignerBreach := true, fiscal := false }

theorem limit_applies (e : Nat) {c : Case} (h : c.fiscal = false) : (limitWith e).applies c := by
  refine ⟨trivial, fun x hx h' => ?_⟩
  cases hx with
  | head => exact Bool.noConfusion (h.symm.trans h')
  | tail _ hx => cases hx

theorem unsettled (e : Nat) : ¬ Settled employmentRange (limitWith e) ∧ ¬ Settled (limitWith e) employmentRange :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => trivial, { witness with foreignerBreach := false }, trivial, fun h => Bool.noConfusion h.2.1⟩
    ⟨rfl, rfl, (by decide : (zpSource "čl. 43 st. 3").act ≠ employmentRange.source.act), (by decide : 0 < 20090409), (by decide : 20090409 < 20140726)⟩

/-- The witness in words: an entrepreneur who runs a café employs a foreigner without a work permit. The employment law lets the court fine them 30.000 KM; the misdemeanour law stops at 20.000 KM. The earlier special law and the later general one point
opposite ways. -/
theorem conflict : GenuineConflict employmentRange limit :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Offender.noConfusion h⟩, limit_applies 20000 rfl,
    30000, ⟨by decide, by decide⟩, fun h => absurd (h : 30000 ≤ 20000) (by decide)⟩,
   unsettled 20000⟩

/-- The same if the entrepreneur has the limit of a natural person. -/
theorem conflict_if_entrepreneur_is_natural : GenuineConflict employmentRange (limitWith 10000) :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Offender.noConfusion h⟩, limit_applies 10000 rfl,
    30000, ⟨by decide, by decide⟩, fun h => absurd (h : 30000 ≤ 10000) (by decide)⟩,
   unsettled 10000⟩

/-- A natural person who carries on another activity, not as an entrepreneur ('drugu djelatnost'), collides from 10.000 KM on. -/
theorem collide_natural : Collide employmentRange limit { witness with offender := .natural } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Offender.noConfusion h⟩, limit_applies 20000 rfl,
   30000, ⟨by decide, by decide⟩, fun h => absurd (h : 30000 ≤ 10000) (by decide)⟩

/-! ## Controls -/

/-- For a legal person the range stays below the limit. -/
theorem no_collision_legal_person (c : Case) (h : c.offender = .legal) : ¬ Collide employmentRange limit c := by
  intro ⟨_, _, f, hf, hn⟩
  apply hn
  show f ≤ greatest 20000 c.offender
  rw [h]
  exact Nat.le_trans hf.2 (by decide)

/-- A fine of 5.000 KM keeps both laws. -/
theorem both_can_be_met : (500 ≤ 5000 ∧ 5000 ≤ 50000) ∧ 5000 ≤ greatest 20000 witness.offender := by decide

/-- The reading not taken: čl. 43 st. 3 asks nothing of the court. -/
def limitForLegislator : Norm Case Nat := { limit with deontic := .duty fun _ _ => True }

theorem no_conflict_if_legislator_only : ¬ GenuineConflict employmentRange limitForLegislator :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

end BihLaw.Findings.Bih3877
