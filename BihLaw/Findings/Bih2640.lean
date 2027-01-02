import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2640 (rejected): new assessment, asked for after 10 September 2021, of a person who had a disability right before: the rulebook 63/21 with its List (čl. 41 st. 2, 18 st. 1) vs the earlier rulebooks and the List 32/10 (Lista invaliditeta 63/21 čl. 1 st. 1)

Rejected in MH-3072.

* Rulebook čl. 41 st. 2: 'Na zahtjeve podnesene nakon stupanja na snagu ovog Pravilnika primjenjivati će se odredbe ovog Pravilnika.'
* Rulebook čl. 18 st. 1: 'Ocjena …, kada se prava ostvaruju na osnovu stepena tjelesnog oštećenja, izražava se u procentima prema Listi
  invaliditeta broj U.O. 10/21 …, koja čini sastavni dio ovog Pravilnika.' Čl. 42: 'Sastavni dio ovog Pravilnika čini Lista invaliditeta …'
* List čl. 1 st. 1: 'Za lica korisnike prava … koji su svoja prava stekli do dana stupanja na snagu ove Liste invaliditeta u svim postupcima u
  primjeni ostaju svi pravilnici koji su bili na snazi do donošenja ove Liste …'; st. 3: 'Za lica koja prvi put podnose zahtjev … primjenjuje se
  ova Lista invaliditeta.'

The List is a part of the rulebook, so 'odredbe ovog Pravilnika' takes in the List's čl. 1, and an assessment 'prema Listi' follows the List's own
rule on whom it covers. That rule is written as an exception of čl. 41 st. 2 with čl. 18 st. 1, which keep the first applicants
(`first_applicants_left`) and the procedure. This is an inference, not a clause 'osim ako'. A second ground points the same way: for a request
filed before that day čl. 41 st. 1 gives the earlier rules anyway, so List čl. 1 st. 1 adds something only for later requests, and compared there
it is the narrower rule (`settled_for_later_requests`). Read side by side with no link between them, the two would be a genuine conflict
(`conflict_without_link`). Čl. 43, which ends the List 32/10, does not change this: an ended act may be kept for older cases.
-/

namespace BihLaw.Findings.Bih2640

/-- A request for a medical assessment by the Institute. -/
structure Request where
  /-- Filed after the rulebook and the List entered into force. -/
  later : Bool
  /-- The person had acquired the right before that day. -/
  earlierBeneficiary : Bool
  /-- The right depends on the degree of damage to the body (čl. 18 st. 1). -/
  byDegree : Bool
  /-- In the control of veterans' rights under the law 82/09 (čl. 41 st. 3). -/
  control8209 : Bool
  deriving Repr, DecidableEq

/-- The rules by which the percentage is set. -/
inductive Rules where
  | list1021
  | earlierRules
  deriving Repr, DecidableEq

/-- The rulebook and the List that is a part of it (čl. 42): one act. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja"
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- Čl. 41 st. 2 with čl. 18 st. 1 (quoted above), without the List's čl. 1. Conditions encoded: a later request; a right that depends on the
degree of damage; not a control under 82/09 (čl. 41 st. 3). -/
def newListAlone : Norm Request Rules :=
  { source := rulebook "čl. 41 st. 2, čl. 18 st. 1"
    enacted := 20210910
    scope := fun r => r.later = true ∧ r.byDegree = true ∧ r.control8209 = false
    deontic := .duty fun _ c => c = .list1021 }

/-- List čl. 1 st. 1 (quoted above), a provision of the rulebook by its čl. 42. -/
def earlierBeneficiaries : Exception Request :=
  { source := rulebook "Lista invaliditeta čl. 1 st. 1", holds := fun r => r.earlierBeneficiary = true }

/-- Čl. 41 st. 2 with čl. 18 st. 1, read with the List that is a part of the rulebook. -/
def newList : Norm Request Rules := { newListAlone with exceptions := [earlierBeneficiaries] }

/-- List čl. 1 st. 1 (quoted above). Conditions encoded: the right was acquired before; the degree of damage is assessed. -/
def oldRules : Norm Request Rules :=
  { source := rulebook "Lista invaliditeta čl. 1 st. 1"
    enacted := 20210910
    scope := fun r => r.earlierBeneficiary = true ∧ r.byDegree = true
    deontic := .duty fun _ c => c = .earlierRules }

theorem no_collision (r : Request) : ¬ Collide newList oldRules r :=
  fun h => not_collide_of_defeated_left ⟨earlierBeneficiaries, List.mem_singleton_self _, h.2.1.1.1⟩ h

theorem not_genuine : ¬ GenuineConflict newList oldRules :=
  fun ⟨r, h⟩ => no_collision r h.1

/-- The rulebook's rule is not emptied: it keeps those who apply for the first time. -/
theorem first_applicants_left :
    newList.applies { later := true, earlierBeneficiary := false, byDegree := true, control8209 := false } := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he h
  have : e = earlierBeneficiaries := List.mem_singleton.1 he
  subst this
  exact Bool.noConfusion h

/-- The List's rule where it adds something to čl. 41 st. 1 and 3: later requests outside the control under 82/09. -/
def oldRulesLater : Norm Request Rules :=
  { oldRules with
    scope := fun r => r.earlierBeneficiary = true ∧ r.later = true ∧ r.byDegree = true ∧ r.control8209 = false }

/-- Even without the exception, the List's rule is the special one for later requests, and prevails. -/
theorem settled_for_later_requests : Settled oldRulesLater newListAlone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { later := true, earlierBeneficiary := false, byDegree := true, control8209 := false },
      ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the two rules side by side, each with its own words only, would be a genuine conflict. -/
theorem conflict_without_link : GenuineConflict newListAlone oldRules :=
  ⟨{ later := true, earlierBeneficiary := true, byDegree := true, control8209 := false },
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => Rules.noConfusion (h.1.symm.trans h.2)⟩,
   unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { later := true, earlierBeneficiary := false, byDegree := true, control8209 := false })
      ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := { later := false, earlierBeneficiary := true, byDegree := true, control8209 := false })
      ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2640
