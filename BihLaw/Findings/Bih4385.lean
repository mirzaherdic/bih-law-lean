import BihLaw.Defeasible

/-!
# BIH-4385: the care allowance for a frail person over 65, Tuzlanski kanton

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ) čl. 21: 'Novčana i druga materijalna pomoć
  sastoji se od: 1) stalne novčane pomoći, 2) novčane naknade za pomoć i njegu od strane drugog lica, 3) druge materijalne pomoći.' Čl. 26 st. 1: 'Novčanu
  naknadu za pomoć i njegu od drugog lica mogu ostvariti lica iznad 65 godina života, ako su stara i nemoćna lica kojima je zbog trajnih promjena u
  zdravstvenom stanju prijeko potrebna pomoć i njega od drugog lica za zadovoljavanje njihovih osnovnih životnih potreba.' St. 3: 'Uvjeti i postupak u vezi
  sa ostvarivanjem prava iz stava 1. ovog člana uređuju se propisom kantona.' St. 4: the money 'osiguravaju se u budžetu kantona'.
* Tuzlanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 5: 'Novčana i druga materijalna pomoć
  sastoji se od: a) stalne novčane pomoći; b) novčane pomoći licima sa smetnjama u fizičkom ili psihičkom razvoju; c) novčane pomoći za djecu oboljelu od …;
  d) druge materijalne pomoći.' Čl. 4: the rights 'u smislu Federalnog zakona … i ovog zakona su: 1. novčana i druga materijalna pomoć …'. Čl. 94 st. 1: 'Rješenje o
  priznatom pravu doneseno suprotno odredbama ovog zakona, ništavo je.'

**KZ čl. 5 is read as a closed list.** 'Sastoji se od' names the whole; čl. 4 says that these are the rights also in the sense of the federal law; and
the allowance was taken out on purpose: 7/14 čl. 1 deleted čl. 17 to 19 on it, čl. 2 struck it from the forms carried out in full, and čl. 3 (now čl. 117) had
the centres end every allowance then paid. 'Druga materijalna pomoć' (čl. 19) is temporary, one-off and other aid to persons without means, another benefit
in FZ čl. 21 too. So a centre that applies KZ may not recognise the allowance.

**Does FZ čl. 26 st. 1 give the right by itself?** Taken: yes, st. 1 says who may obtain it and for what need; st. 3 leaves the canton its conditions and
procedure, not whether the right exists. Against: as long as the canton has no conditions, there may be nothing to obtain yet, and the canton only fails to
carry out st. 3. Then nothing collides (`no_collision_if_right_waits_for_canton`). No words decide this expressly: it is the finding's main doubt.

Persons whose need of care rests on bodily damage of 90 or 100 % may have the allowance of the law on persons with disabilities (13/25 čl. 7, 19), and then
FZ čl. 7 st. 2 takes them out; the witness has less.

**Priority.** Two legal orders; no clause of either article yields. FZ čl. 26 st. 3 refers conditions to the canton and is the control above.
-/

namespace BihLaw.Findings.Bih4385

open BihLaw

/-- A person with residence in Tuzlanski kanton who asks for the allowance for help and care by another person. -/
structure Applicant where
  age : Nat
  /-- Old and infirm, and because of lasting changes in health in urgent need of another's help for basic needs (FZ čl. 26 st. 1). -/
  needsCare : Bool
  /-- The canton has laid down conditions for this allowance (FZ čl. 26 st. 3). -/
  cantonHasConditions : Bool
  /-- The person meets them. -/
  meetsThem : Bool
  /-- Has or can have the same right under other rules (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool
  /-- Convicted of an offence of FZ čl. 7 st. 1. -/
  listedConviction : Bool
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool

inductive Act where
  | recognise
  | refuse
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

/-- FZ čl. 26 st. 1 with čl. 21 (quoted above). Conditions: over 65; the need for care; what st. 3 leaves to the canton, as `perCanton` reads it. Exceptions: FZ
čl. 7 st. 1, 2, 4. Allowed: the allowance is recognised. -/
def careAllowanceWith (perCanton : Applicant → Prop) : Norm Applicant Act :=
  { source := federal "čl. 26 st. 1"
    scope := fun s => 65 < s.age ∧ s.needsCare = true ∧ perCanton s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.listedConviction = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .recognise }

/-- The reading taken: conditions of the canton must be met where there are any. -/
def careAllowance : Norm Applicant Act := careAllowanceWith fun s => s.cantonHasConditions = true → s.meetsThem = true

/-- The reading not taken: the right exists only once the canton has laid down conditions and the person meets them. -/
def careAllowanceWaiting : Norm Applicant Act := careAllowanceWith fun s => s.cantonHasConditions = true ∧ s.meetsThem = true

/-- KZ čl. 5 with čl. 4 and 94 st. 1 (quoted above), as a closed list. It governs every claim for this allowance under KZ, which has no conditions for it.
Compliant: the allowance, not on the list, is not recognised. -/
def notOnList : Norm Applicant Act :=
  { source := cantonal "čl. 5"
    scope := fun s => s.cantonHasConditions = false
    deontic := .duty fun _ a => a ≠ .recognise }

/-- A citizen of 72 in Tuzla, infirm, with 70 % of bodily damage, who cannot wash, dress or shop without another person. -/
def witness : Applicant :=
  { age := 72, needsCare := true, cantonHasConditions := false, meetsThem := false, sameRightElsewhere := false, listedConviction := false, citizen := true }

/-- The person is in the group of FZ čl. 26 st. 1 and may obtain the allowance; the canton's list leaves it out, so its centre may not recognise it. -/
theorem conflict : GenuineConflict careAllowance notOnList :=
  ⟨witness, ⟨⟨⟨by decide, rfl, fun h => Bool.noConfusion h⟩, by
        intro e he
        simp only [careAllowance, careAllowanceWith, List.mem_cons, List.not_mem_nil, or_false] at he
        rcases he with he | he | he <;> subst he <;> simp [witness]⟩,
      Norm.applies_of_no_exceptions rfl rfl, .recognise, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if the federal right waits for the canton's conditions, nobody has it where there are none and nothing collides. -/
theorem no_collision_if_right_waits_for_canton (s : Applicant) : ¬ Collide careAllowanceWaiting notOnList s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.symm.trans ha.1.2.2.1)

end BihLaw.Findings.Bih4385
