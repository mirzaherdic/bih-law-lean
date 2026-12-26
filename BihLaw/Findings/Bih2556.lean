import BihLaw.Defeasible

/-!
# BIH-2556 (rejected): deregistering the employees on the day of the final decision on the end of business (čl. 20 st. 1) or of the petition for liquidation (čl. 20 st. 3)

FBiH rulebook on applications for entry in the unified system of contributions (73/09 to 86/26; paragraphs by position). Formalized in MH-1897.

* Čl. 20 st. 1: 'Kada obveznik uplate doprinosa prestane sa poslovanjem, dužan je da sa danom donošenja pravosnažnog rješenja, pravosnažne sudske
  odluke ili rješenja nadležnog opštinskog organa o prestanku poslovanja nadležnoj ispostavi Porezne uprave dostavi: 1) obrazac odjave osiguranja za
  svakog zaposlenika (JS3100)'.
* Čl. 20 st. 3 (9/11, 1/13, 48/16): 'Obrazac iz stava 1. ovog člana obveznik uplate doprinosa podnosi sa danom podnošenja zahtjeva za pokretanje
  postupka likvidacije kod nadležnog suda.'

**Why it is no defect.** St. 3 has no case of its own: it sets the day for 'obrazac iz stava 1', the form a payer hands in because it ends its business,
where the business ends through liquidation. Its conditions are those of st. 1 and one more, so it is the special rule of the same act (`settled`).
The history says the same: 9/11 čl. 3 added the paragraph to an article that already covered the end of business by a final court decision. If st. 1 went
on governing liquidations beside it, the addition would only have ordered the same form twice. St. 1 keeps every other end of business.

**What the rejection rests on** is the reference 'iz stava 1', no clause of priority. Read apart, as a rule for any petition whether or not the business
ends, st. 3 crosses st. 1 and the conflict would be genuine (`genuine_if_read_apart`). That st. 3 has employees deregistered who may still work during
the liquidation is a question about the rule, not a clash of these two: the law (čl. 14 st. 1) and čl. 19 st. 1 set a last day ('najkasnije') only.
-/

namespace BihLaw.Findings.Bih2556

open BihLaw

/-- One employee's deregistration by a contribution payer. Days are numbered from one common day. -/
structure Closure where
  /-- the payer ends its business -/
  ends : Bool
  /-- a petition for liquidation was filed with the court -/
  liquidation : Bool
  petitionDay : Nat
  /-- the day of the final decision on the end of business -/
  finalDay : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    article }

/-- Čl. 20 st. 1 (quoted above). Condition encoded: the payer ends its business. Compliant: the form is filed on the day of the final decision. -/
def onDecision : Norm Closure Nat :=
  { source := src "čl. 20 st. 1", scope := fun s => s.ends = true, deontic := .duty fun s d => d = s.finalDay }

/-- Čl. 20 st. 3 (quoted above). Conditions encoded: the case of st. 1, whose form it is, and a petition for liquidation. -/
def onPetition : Norm Closure Nat :=
  { source := src "čl. 20 st. 3", scope := fun s => s.ends = true ∧ s.liquidation = true, deontic := .duty fun s d => d = s.petitionDay }

/-- Petition on 1 March, final decision in September. -/
def march : Closure := { ends := true, liquidation := true, petitionDay := 1, finalDay := 190 }

/-- The raw collision: one form, two days. -/
theorem collide : Collide onPetition onDecision march :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩

theorem more_specific : MoreSpecific onPetition onDecision :=
  ⟨fun _ h => h.1, { march with liquidation := false }, rfl, fun h => Bool.noConfusion h.2⟩

/-- *Lex specialis* within one act: st. 3 for liquidations. -/
theorem settled : Settled onPetition onDecision :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict onPetition onDecision :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The reading not taken: st. 3 for every petition, also one that does not lead to the end of the business. -/
def onAnyPetition : Norm Closure Nat := { onPetition with scope := fun s => s.liquidation = true }

theorem genuine_if_read_apart : GenuineConflict onAnyPetition onDecision :=
  ⟨march, ⟨Norm.applies_of_no_exceptions rfl rfl, collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { march with ends := false }) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { march with liquidation := false }) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2556
