import BihLaw.Findings.Bih3555

/-!
# BIH-3554: appeal in enforcement proceedings before the Court of BiH, decided by a panel of the Administrative Division (Zakon o izvršnom postupku pred Sudom BiH čl. 10 st. 1, 42 st. 1) or by Section III of the Appellate Division (Zakon o Sudu BiH čl. 16 st. 1 tač. c, 9 st. 1 tač. b)

Formalized in MH-2438. The special rule is the earlier, the general rule the later: no rule of priority decides.

**Dates.** The enforcement law: 18/03 of 1. 7. 2003, in force 9. 7. 2003 (čl. 257), never amended. The law on the Court:
* čl. 16 is čl. 26 of the numbering before 49/09. 61/04, čl. 10: 'Član 26. mijenja se i glasi: … c) Odjel III. odlučuje po žalbama na odluke Odjela III.
  Krivičnog odjeljenja i na odluke Upravnog odjeljenja.' Published 29. 12. 2004, in force 'osam dana nakon objavljivanja' (čl. 18): 6. 1. 2005.
* čl. 9 st. 1 tač. b is the old čl. 15 st. 1 tač. b in the words of 3/03, čl. 4 (in force 1. 2. 2003).

Modelling choices.
* **Only appeals.** Čl. 10 st. 1 also gives the panel the objection ('prigovor'), which čl. 16 does not name. The situation type holds appeals only; čl. 42 st. 1,
  which speaks of nothing but the appeal against an enforcement order, gives the same conflict (`conflict_order`).
* **Čl. 42 st. 1** lets the single judge grant a wholly founded appeal. It is a way to comply, and no help: čl. 16 gives the appeal to Section III.
* **Restatement.** Before 61/04 the old čl. 61 st. 1 (29/00) and čl. 15 st. 1 tač. b (3/03) already sent appeals against decisions of the Administrative
  Division to the Appellate Division. 61/04 repealed čl. 61 and wrote the rule anew with a day of its own, so it is the later law. Read as a mere
  restatement of 2003, the pair is settled for the enforcement law (`settled_if_restatement`).
* **Čl. 1 st. 1 of the enforcement law** ('ako posebnim zakonom neko pitanje nije drugačije uređeno') gives way to special laws. The law on the Court is
  the general one here, on the organisation of the Court, so `yields` stays empty. If it were such a special law, čl. 16 would prevail and nothing would be left to
  decide: a doubt, recorded in the finding.
* The law on the Court has no clause that keeps other rules on appeals ('ako zakonom nije drugačije propisano' in čl. 10 st. 4 is about assigning judges).
-/

namespace BihLaw.Findings.Bih3554

open BihLaw
open BihLaw.Findings.Bih3555 (courtLaw enforcementLaw settled_of_later)

/-- The decision of the Court against which an appeal is lodged. -/
inductive Appealed where
  /-- 'Rješenje o izvršenju' of the single judge of the Administrative Division. -/
  | enforcementOrder
  /-- Another ruling of that judge in enforcement or security proceedings. -/
  | otherEnforcementRuling
  /-- A decision of the Administrative Division outside enforcement. -/
  | otherAdministrative
  /-- A decision of Section III of the Criminal Division. -/
  | criminalSectionThree
  /-- A decision of Section I or II of the Criminal Division. -/
  | criminalSectionOneOrTwo
  deriving DecidableEq, Repr

/-- Who decides the appeal. -/
inductive Decider where
  /-- 'Vijeće Upravnog odjeljenja Suda, sastavljeno od trojice sudija'. -/
  | administrativePanel
  /-- The single judge who made the order, granting the appeal (čl. 42 st. 1). -/
  | singleJudgeGranting
  /-- 'Odjel III.' of the Appellate Division. -/
  | appellateSectionThree
  | other
  deriving DecidableEq, Repr

/-- Čl. 10 st. 1: 'Izvršni postupak i postupak obezbjeđenja provodi i odluke donosi sudija pojedinac Upravnog odjeljenja Suda …, a po žalbi, odnosno
prigovoru odlučuje Vijeće Upravnog odjeljenja Suda, sastavljeno od trojice sudija'. Condition: an appeal in those proceedings. The judge's power
of čl. 42 st. 1 is allowed for. -/
def panelDecides : Norm Appealed Decider :=
  { source := enforcementLaw "čl. 10 st. 1"
    enacted := 20030709
    scope := fun s => s = .enforcementOrder ∨ s = .otherEnforcementRuling
    deontic := .duty fun s d => d = .administrativePanel ∨ (s = .enforcementOrder ∧ d = .singleJudgeGranting) }

/-- Čl. 42 st. 1: 'O žalbi protiv rješenja o izvršenju odlučuje Vijeće. Povodom žalbe protiv rješenja o izvršenju sudija pojedinac ovlašten je žalbu
prihvatiti ako ocijeni da je u cijelosti osnovana'. -/
def panelDecidesOrder : Norm Appealed Decider :=
  { panelDecides with source := enforcementLaw "čl. 42 st. 1", scope := fun s => s = .enforcementOrder }

/-- Čl. 16 st. 1 tač. c: 'Odjel III. odlučuje po žalbama na odluke Odjela III. Krivičnog odjeljenja i na odluke Upravnog odjeljenja.' With čl. 9 st. 1
tač. b: the appellate jurisdiction covers 'žalbama protiv presuda ili odluka koje donese Upravno odjeljenje ovog Suda'. -/
def sectionThreeDecides : Norm Appealed Decider :=
  { source := courtLaw "čl. 16 st. 1 tač. c"
    enacted := 20050106
    scope := fun s => s ≠ .criminalSectionOneOrTwo
    deontic := .duty fun _ d => d = .appellateSectionThree }

theorem special : MoreSpecific panelDecides sectionThreeDecides :=
  ⟨fun t h => by rcases h with h | h <;> subst h <;> simp [sectionThreeDecides], .otherAdministrative,
    by simp [sectionThreeDecides], by simp [panelDecides]⟩

theorem special_order : MoreSpecific panelDecidesOrder sectionThreeDecides :=
  ⟨fun t h => by subst h; simp [sectionThreeDecides], .otherAdministrative, by simp [sectionThreeDecides],
    by simp [panelDecidesOrder]⟩

theorem clash (d : Decider) : ¬ ((d = .administrativePanel ∨
    (Appealed.enforcementOrder = .enforcementOrder ∧ d = .singleJudgeGranting)) ∧ d = .appellateSectionThree) := by
  cases d <;> decide

/-- A debtor appeals against an enforcement order that a single judge of the Administrative Division made. The enforcement law gives the appeal to a panel
of that division. The order is a decision of the Administrative Division, so the law on the Court gives the same appeal to Section III of the Appellate
Division. The special rule is of 2003, the general one of 2005. -/
theorem conflict : GenuineConflict panelDecides sectionThreeDecides :=
  ⟨.enforcementOrder,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (by simp [sectionThreeDecides]), clash⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, special⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- The same appeal under čl. 42 st. 1, which speaks of appeals alone. -/
theorem conflict_order : GenuineConflict panelDecidesOrder sectionThreeDecides :=
  ⟨.enforcementOrder,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (by simp [sectionThreeDecides]), clash⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, special_order⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-! ## Control: the reading not taken -/

/-- Dated as a restatement of the rule of 3/03, čl. 16 is the earlier rule and the enforcement law prevails. -/
theorem settled_if_restatement : Settled panelDecides { sectionThreeDecides with enacted := 20030201 } :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => by simpa [panelDecides, sectionThreeDecides] using h.1 .otherAdministrative) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3554
