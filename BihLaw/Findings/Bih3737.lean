import BihLaw.Defeasible

/-!
# BIH-3737: RS employer who is a natural person: fine for a safety breach up to 15.000 KM (Zakon o zaštiti na radu čl. 64 st. 1) vs no fine over 10.000 KM for a natural person (Zakon o prekršajima Republike Srpske čl. 43 st. 3)

Formalized in MH-2471, on the shape of the state findings BIH-2396 to 2400.

* Safety law (1/08, published 4. 1. 2008, in force on the eighth day; 13/10 only renumbered the article) čl. 64 st. 1: 'Novčanom kaznom od 2.500 do 15.000 KM kazniće se za prekršaj poslodavac ako: …'.
  Čl. 3 st. 1: 'svako pravno i fizičko lice koje zapošljava jednog ili više radnika … (u daljem tekstu: poslodavac)'. One range for all employers.
* Misdemeanour law ("ZP"; 63/14, published 18. 7. 2014, in force on the eighth day; no later amendment touched čl. 43) čl. 43 st. 3: 'Za prekršaj propisan zakonom novčana kazna ne može se propisati za
  fizičko lice u iznosu većem od 10.000 KM, za odgovorno lice u pravnom licu i preduzetniku u iznosu većem od 20.000 KM, a za pravno lice u iznosu većem od 200.000 KM.' St. 5: tax, customs and
  financial misdemeanours have a measure of their own.

**Does čl. 43 st. 3, worded for whoever lays a fine down, reach the power to fine under an older law? Read here: yes.** The ZP's rules for the court take the limits of the kind of penalty as bounds of
the fine imposed: a mitigated fine is 'ne ispod najmanje zakonske mjere te vrste kazne' (čl. 46 st. 1 tač. 1), one for a continued misdemeanour may not exceed 'najveću mjeru te vrste kazne' (čl. 49 st. 6), and
the single fine for several is measured by 'najveće novčane kazne predviđene ovim zakonom' (čl. 48 st. 2 tač. 2). And since no law binds later laws, st. 3 would otherwise limit no law. This is an inference: the ZP
has no clause on contrary laws and no order to align them, čl. 4 st. 2 speaks to the bodies that make regulations, and čl. 45 st. 1 sends the court to the bounds 'propisanim za taj prekršaj'.
If čl. 43 speaks to the legislator only, nothing collides (`no_conflict_if_legislator_only`).

Modelling choices. Conduct: the fine imposed, in KM. A range is a permission to fix any amount in it. No mitigating circumstances. A fine up to 10.000 KM keeps both laws (`no_collision_up_to_limit`
says for which offenders nothing collides at all).

Priority: one order and rank, no clause. The safety law is narrower and earlier, the ZP general and later: the principles point opposite ways.
-/

namespace BihLaw.Findings.Bih3737

/-- The classes of offender of ZP čl. 43. -/
inductive Offender where
  /-- 'Fizičko lice' who is not an entrepreneur. -/
  | natural
  | entrepreneur
  /-- 'Odgovorno lice u pravnom licu'. -/
  | responsible
  | legal
  deriving Repr, DecidableEq

/-- A misdemeanour laid down by a law of Republika Srpska, before the court. -/
structure Case where
  offender : Offender
  /-- The offender employs one or more workers (safety law čl. 3 st. 1). -/
  employs : Bool
  /-- One of the breaches listed in čl. 64 st. 1 of the safety law. -/
  safetyBreach : Bool
  /-- From the field of taxes, customs and finance (ZP čl. 43 st. 5). -/
  fiscal : Bool
  deriving Repr, DecidableEq

/-- Safety law čl. 64 st. 1 with čl. 3 st. 1 (quoted above). Conditions: an employer, natural or legal person (the responsible person has st. 2); a listed breach. Allowed: 2.500 to 15.000 KM. -/
def safetyRange : Norm Case Nat :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti na radu",
                gazette := "Službeni glasnik Republike Srpske 1/08, 13/10", article := "čl. 64 st. 1" }
    enacted := 20080112
    scope := fun c => c.employs = true ∧ c.safetyBreach = true ∧ c.offender ≠ .responsible
    deontic := .permission fun _ f => 2500 ≤ f ∧ f ≤ 15000 }

/-- The greatest fine of čl. 43 st. 3 for each class, in KM. -/
def greatest : Offender → Nat
  | .natural => 10000
  | .entrepreneur => 20000
  | .responsible => 20000
  | .legal => 200000

def zpSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- ZP čl. 43 st. 3 (quoted above). Every misdemeanour laid down by a law; exception: st. 5. Compliant: no more than the class's greatest fine. -/
def limit : Norm Case Nat :=
  { source := zpSource "čl. 43 st. 3"
    enacted := 20140726
    scope := fun _ => True
    exceptions := [{ source := zpSource "čl. 43 st. 5", holds := fun c => c.fiscal = true }]
    deontic := .duty fun c f => f ≤ greatest c.offender }

/-- A person who employs household help (labour law čl. 46) and does not report a fatal injury (čl. 64 st. 1 tač. f). -/
def witness : Case := { offender := .natural, employs := true, safetyBreach := true, fiscal := false }

theorem limit_applies {c : Case} (h : c.fiscal = false) : limit.applies c := by
  refine ⟨trivial, fun e he h' => ?_⟩
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans h')
  | tail _ he => cases he

theorem collide : Collide safetyRange limit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Offender.noConfusion h⟩, limit_applies rfl,
   12000, ⟨by decide, by decide⟩, fun h => absurd (h : 12000 ≤ 10000) (by decide)⟩

/-- The witness in words: a natural person, no entrepreneur, employs household help and does not report a fatal injury. The safety law lets the court fine them 12.000 KM; the misdemeanour law stops at 10.000 KM
for a natural person. The earlier special law and the later general one point opposite ways. -/
theorem conflict : GenuineConflict safetyRange limit :=
  ⟨witness, collide,
   unsettled_specialis_posterior
     ⟨rfl, rfl, fun _ _ => trivial, { witness with safetyBreach := false }, trivial, fun h => Bool.noConfusion h.2.1⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- For an entrepreneur or a legal person the range stays below the limit. -/
theorem no_collision_up_to_limit (c : Case) (h : c.offender ≠ .natural) : ¬ Collide safetyRange limit c := by
  intro ⟨_, _, f, hf, hn⟩
  apply hn
  show f ≤ greatest c.offender
  have h15 := hf.2
  cases ho : c.offender with
  | natural => exact absurd ho h
  | entrepreneur => exact Nat.le_trans h15 (by decide)
  | responsible => exact Nat.le_trans h15 (by decide)
  | legal => exact Nat.le_trans h15 (by decide)

/-- The reading not taken: čl. 43 st. 3 asks nothing of the court. -/
def limitForLegislator : Norm Case Nat := { limit with deontic := .duty fun _ _ => True }

theorem no_conflict_if_legislator_only : ¬ GenuineConflict safetyRange limitForLegislator :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

end BihLaw.Findings.Bih3737
