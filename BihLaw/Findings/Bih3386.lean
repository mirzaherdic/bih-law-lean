import BihLaw.Defeasible

/-!
# BIH-3386 (rejected): termination of a licence for an unpermitted sublicence in the first year

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

* čl. 706: "Davalac licence može otkazati ugovor o licenci bez otkaznog roka ako je podlicenca data bez njegove dozvole, kad je
  ova prema zakonu ili prema ugovoru potrebna."
* čl. 710 st. 1: "Ugovor o licenci čije trajanje nije određeno prestaje otkazom koji svaka strana može dati drugoj, poštujući
  određeni otkazni rok."; st. 2: "Ako otkazni rok nije ugovorom određen, iznosi šest meseci, s tim što davalac licence ne može
  otkazati ugovor tokom prve godine njegovog važenja."

The ban is a rider ('s tim što') to the sentence that fixes the length of the notice period, for the notice of st. 1, which is
given with a period. The termination of čl. 706 has none, so the ban does not reach it (`not_genuine`). If the ban reached every
termination by the licensor, the two would collide (`conflict_if_every_termination`).
-/

namespace BihLaw.Findings.Bih3386

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- A licensor that wants to end a contract of licence. -/
structure Licence where
  /-- 'čije trajanje nije određeno' (čl. 710 st. 1). -/
  noSetDuration : Bool
  /-- The contract fixes the notice period (čl. 710 st. 2: 'ako otkazni rok nije ugovorom određen'). -/
  noticePeriodAgreed : Bool
  /-- Whole months the contract has been in force. -/
  monthsInForce : Nat
  /-- 'podlicenca data' (čl. 706). -/
  sublicenceGiven : Bool
  /-- The licensor permitted it. -/
  permitted : Bool
  /-- The permission is needed 'prema zakonu ili prema ugovoru' (čl. 706; čl. 704 st. 2). -/
  permissionNeeded : Bool
  deriving Repr

/-- What the licensor does. -/
inductive Act where
  /-- 'otkazati … bez otkaznog roka' (čl. 706). -/
  | terminateWithoutPeriod
  /-- 'otkazom …, poštujući određeni otkazni rok' (čl. 710 st. 1). -/
  | terminateWithPeriod
  /-- The contract goes on. -/
  | keep
  deriving Repr, DecidableEq

/-- Čl. 706: the licensor may terminate without a notice period if the sublicence was given without its permission, where that
is needed. The article names neither the age nor the duration of the contract. -/
def mayTerminate : Norm Licence Act :=
  { source := zoo "čl. 706"
    scope := fun s => s.sublicenceGiven = true ∧ s.permitted = false ∧ s.permissionNeeded = true
    deontic := .permission fun _ a => a = .terminateWithoutPeriod }

/-- The conditions of the ban of čl. 710 st. 2: no set duration (st. 1), no agreed notice period, the first year. -/
def firstYear (s : Licence) : Prop :=
  s.noSetDuration = true ∧ s.noticePeriodAgreed = false ∧ s.monthsInForce < 12

/-- Čl. 710 st. 2, read with st. 1: in the first year the licensor may not give the notice that runs with a period. -/
def noNotice : Norm Licence Act :=
  { source := zoo "čl. 710 st. 2"
    scope := firstYear
    deontic := .duty fun _ a => a ≠ .terminateWithPeriod }

theorem not_genuine : ¬ GenuineConflict mayTerminate noNotice := by
  intro ⟨_, h⟩
  obtain ⟨a, ha, hn⟩ := h.1.2.2
  exact hn (fun e => Act.noConfusion (Eq.trans (Eq.symm ha) e))

/-- A contract of no set duration and without a notice period, four months old; an unpermitted sublicence. -/
def fourMonths : Licence :=
  { noSetDuration := true, noticePeriodAgreed := false, monthsInForce := 4, sublicenceGiven := true, permitted := false,
    permissionNeeded := true }

/-- So read, both rules govern the case, and one conduct uses the permission and keeps the ban. -/
theorem both_honoured : mayTerminate.applies fourMonths ∧ noNotice.applies fourMonths ∧
    ∃ a, a = Act.terminateWithoutPeriod ∧ a ≠ Act.terminateWithPeriod :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    _, rfl, by decide⟩

/-! ## The reading not taken -/

/-- Čl. 710 st. 2 if 'ne može otkazati ugovor' meant every termination by the licensor, also the one of čl. 706. -/
def noTermination : Norm Licence Act :=
  { noNotice with deontic := .duty fun _ a => a = .keep }

theorem conflict_if_every_termination : GenuineConflict mayTerminate noTermination :=
  ⟨fourMonths,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      .terminateWithoutPeriod, rfl, fun h => Act.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { fourMonths with noSetDuration := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { fourMonths with sublicenceGiven := false }) ⟨rfl, rfl, by decide⟩
        (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3386
