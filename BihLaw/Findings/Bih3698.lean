import BihLaw.Findings.Bih3696

/-!
# BIH-3698 (rejected): Brčko liquidation, a claim for damages against the liquidator: barred one year after deletion (Zakon o preduzećima čl. 328 st. 4) vs in the periods of the Zakon o obligacionim odnosima (Zakon o likvidacionom postupku čl. 19 st. 5)

Rejected in MH-2448: settled by *lex posterior*.

* Zakon o preduzećima čl. 328 st. 4: 'Zastarjelost potraživanja po osnovu naknade štete protiv likvidatora, nastupa u roku od jedne (1) godine od dana brisanja društva iz Registra.'
* Zakon o likvidacionom postupku čl. 19 st. 5: 'Potraživanje povjerioca prema likvidacionom upravniku zastarijeva u rokovima propisanim Zakonom o
  obligacionim odnosima.' Čl. 18: to members the trustee answers 'po opštim pravilima o odgovornosti za štetu i u rokovima zastare
  propisanim Zakonom o obligacionim odnosima'.
* Zakon o obligacionim odnosima čl. 376 st. 1: 'Potraživanje naknade prouzrokovane štete zastareva za tri godine od kad je oštećenik doznao za štetu i za
  lice koje je štetu učinilo.' St. 2: 'U svakom slučaju ovo potraživanje zastareva za pet godina od kad je šteta nastala.'

**Which law governs a company's liquidation.** The liquidation law governs every liquidation of a legal person before the Basic Court (čl. 1). A voluntary one rests on
a decision of the body named 'posebnim zakonom' and is carried out in the regular or shortened procedure 'koji je propisan ovim zakonom' (čl. 7 st. 1, 2); čl. 8 names the company
law. Čl. 5 tač. d lists 'likvidacioni postupci utvrđeni drugim zakonima', but čl. 9 leaves those laws only the persons who propose
them. So a company's liquidation falls under both laws, and čl. 5 tač. d does not keep them apart (an inference; the other reading:
`no_collision_if_apart`). Čl. 60 repeals only the law 1/02, so no clause orders the two.

**Priority.** The conditions cross. Čl. 328 st. 4 bars every claim for damages against the liquidator of a company, whoever was harmed (st. 3 takes
shareholders out of st. 2 only); čl. 19 st. 5 speaks of creditors, of every legal person. So neither is special and the later law prevails. Its
čl. 19 takes over čl. 328 st. 1 and 2 almost word for word and changes the period, which points the same way. Counted together with
čl. 18 (members) the result is the same (`settled_with_members`). If only the claims of creditors are compared, the company law is narrower and earlier and the
conflict genuine (`genuine_if_only_creditors`): the reading not taken, because čl. 328 st. 4 is one rule on its whole class.
-/

namespace BihLaw.Findings.Bih3698

open BihLaw.Findings.Bih3696 (companyLaw settled_of_later)

def liquidationLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o likvidacionom postupku",
    gazette := "Službeni glasnik Brčko distrikta BiH 16/19", article }

inductive Claimant where
  | creditor
  /-- A shareholder or member. -/
  | member
  /-- Anyone else harmed by the liquidator. -/
  | thirdPerson
  deriving Repr, DecidableEq

/-- A founded claim for damages against the liquidator, brought after the deletion; no crime (ZOO čl. 377), no pause or interruption; the
liquidator pleads limitation (ZOO čl. 360 st. 3). Times are full months until the lawsuit. -/
structure Claim where
  /-- The legal person deleted was a company (dioničko društvo; through čl. 101 st. 2 and 389 also d.n.o. and d.o.o.). -/
  company : Bool
  claimant : Claimant
  sinceDeletion : Nat
  sinceKnowledge : Nat
  sinceDamage : Nat
  /-- The liquidation began before the liquidation law entered into force. -/
  begunBefore : Bool
  deriving Repr, DecidableEq

/-- Čl. 328 st. 4 (quoted above). Condition encoded: a company; any claimant. Dated by the day the consolidated text 49/11 was
established, the latest day possible; 11/20 did not touch the article. Compliant: the court holds the claim barred exactly when a year has passed. -/
def oneYear : Norm Claim Bool :=
  { source := companyLaw "čl. 328 st. 4"
    enacted := 20111129
    scope := fun c => c.company = true
    deontic := .duty fun c barred => barred = decide (12 ≤ c.sinceDeletion) }

/-- Čl. 59: 'Likvidacioni postupci koji su započeti do dana stupanja na snagu ovog zakona, okončat će se po odredbama zakona koji je bio na snazi u
vrijeme njihovog pokretanja.' -/
def pending : Exception Claim :=
  { source := liquidationLaw "čl. 59", holds := fun c => c.begunBefore = true }

/-- Čl. 19 st. 5 with ZOO čl. 376 st. 1 and 2 (quoted above). In force on the eighth day after publication (čl. 61), as the Zakon o
stečaju of the same issue 16/19: 29 June 2019. Condition encoded: a creditor's claim. Compliant: the
court holds it barred exactly when three years from knowledge or five from the damage have passed. -/
def generalPeriods : Norm Claim Bool :=
  { source := liquidationLaw "čl. 19 st. 5"
    enacted := 20190629
    scope := fun c => c.claimant = .creditor
    exceptions := [pending]
    deontic := .duty fun c barred => barred = decide (36 ≤ c.sinceKnowledge ∨ 60 ≤ c.sinceDamage) }

/-- Damage on 1 February 2024, deletion on 1 March, knowledge on 1 May, lawsuit on 1 June 2025. -/
def witness : Claim :=
  { company := true, claimant := .creditor, sinceDeletion := 15, sinceKnowledge := 13, sinceDamage := 16, begunBefore := false }

theorem not_pending {c : Claim} (h : c.begunBefore = false) : ∀ e ∈ [pending], ¬ e.holds c := by
  intro e he hh
  have : e = pending := List.mem_singleton.1 he
  subst this
  exact Bool.noConfusion (h.symm.trans hh)

theorem clash : Deontic.Clash oneYear.deontic generalPeriods.deontic witness :=
  fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)

/-- The rules do collide: barred under the one, not under the other. -/
theorem collide : Collide oneYear generalPeriods witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, not_pending rfl⟩, clash⟩

/-- Čl. 328 covers a third person's claim, čl. 19 does not; čl. 19 covers a creditor of another legal person, čl. 328 does not. -/
theorem conditions_cross : ¬ MoreSpecific oneYear generalPeriods ∧ ¬ MoreSpecific generalPeriods oneYear :=
  ⟨not_moreSpecific_of (t := { witness with claimant := .thirdPerson }) rfl (fun h => Claimant.noConfusion h),
   not_moreSpecific_of (t := { witness with company := false }) rfl (fun h => Bool.noConfusion h)⟩

/-- The later liquidation law prevails. -/
theorem settled : Settled generalPeriods oneYear :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩ conditions_cross.1 (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict oneYear generalPeriods :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inr settled) h

/-- Čl. 18 and 19 st. 5 taken together: creditors and members. -/
def generalPeriodsWithMembers : Norm Claim Bool :=
  { generalPeriods with scope := fun c => c.claimant = .creditor ∨ c.claimant = .member }

/-- Control: together they still do not cover all that čl. 328 st. 4 covers, and the later law prevails. -/
theorem settled_with_members : Settled generalPeriodsWithMembers oneYear :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩ (not_moreSpecific_of (t := { witness with claimant := .thirdPerson }) rfl
      (fun h => h.elim (fun h => Claimant.noConfusion h) (fun h => Claimant.noConfusion h))) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 328 st. 4 cut down to the claims of creditors. -/
def oneYearCreditors : Norm Claim Bool :=
  { oneYear with scope := fun c => c.company = true ∧ c.claimant = .creditor }

/-- Control, the reading not taken: the company law is then the narrower and earlier rule and the conflict genuine. -/
theorem genuine_if_only_creditors : GenuineConflict oneYearCreditors generalPeriods :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, not_pending rfl⟩, clash⟩,
   unsettled_specialis_posterior
     ⟨rfl, rfl, fun _ h => h.2, { witness with company := false }, rfl, fun h => Bool.noConfusion h.1⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Čl. 5 tač. d read as leaving a company's liquidation to the company law. -/
def ownProcedure : Exception Claim :=
  { source := liquidationLaw "čl. 5 tač. d", holds := fun c => c.company = true }

/-- Control: on that reading nothing collides either. -/
theorem no_collision_if_apart (c : Claim) :
    ¬ Collide oneYear { generalPeriods with exceptions := [pending, ownProcedure] } c :=
  fun h => not_collide_of_defeated_right
    ⟨ownProcedure, List.mem_cons_of_mem _ (List.mem_singleton_self _), h.1.1⟩ h

end BihLaw.Findings.Bih3698
