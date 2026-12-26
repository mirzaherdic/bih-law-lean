import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2310, cross-check (MH-2149)

Second formalization, written without reading `BihLaw.Findings.Bih2310` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2149 and the texts in
`corpus/fbih/poslovnik-ustavnog-suda-federacije-bosne-i-hercegovine/` (the rules, 40/10, 18/16) and
`corpus/fbih/zakon-o-postupku-pred-ustavnim-sudom-federacije-bosne-i-hercegovine/` (the law, 6/95, 37/03).

**The texts.**

* Law čl. 11 st. 1: "Странке у поступку и друга заинтересована лица могу у току поступка извршити увид у акте предмета, осим у акте
  који су одређени као тајна у смислу члана 3. овог закона."; st. 2: the secretary of the Court approves the inspection, which is made in the Court's
  official rooms and in the presence of an authorised employee.
* Law čl. 3 st. 2: the secrets meant are matters "која имају карактер државне, војне или друге законом или другим прописима одређене тајне".
* Rules čl. 7 st. 1: "Странке у поступку и друга заинтересована лица не могу вршити увид у реферате, нацрте пресуда, одлука,
  рјешења и мишљења као и друге акте који су припремљени за одлучивање."
* Rules čl. 30: the rapporteur must, at the latest eight days before the hearing, "припреми и у списе предмета уложи писани реферат".

**Reading.** The report lies in the case file (čl. 30), so it is one of the 'акти предмета'. The law excepts only documents designated as secret. Čl. 7 of
the rules does not designate the report a secret, and čl. 5 st. 1 tač. 4 of the rules lists the cases without inspection as those "у чл. 3. и 11. став 1.
Закона и члану 7. став 1. Пословника": its own ban stands beside the law's secrets, not among them. If the ban were such
a designation by 'други прописи', nothing would collide: `no_conflict_if_ban_makes_secret`. That deliberation and voting are closed to the public (law
čl. 3 st. 2) concerns who is present, not the file, and the report is in the file before the hearing.

The approval of st. 2 is part of the conduct: the permission is for an inspection approved and carried out as st. 2 says. The law gives no
ground for refusing the approval beyond the secrets of st. 1.

**Priority.** The rules are a bylaw of the Court made under čl. 5 st. 2 of the law ("Правила поступка која нису утврђена овим законом
прописаће се пословником Уставног суда"; čl. 1 of the rules says the same). They fill what the law leaves open, and no clause
of the law gives way to them. A bylaw against its law: only *lex superior* orders the two, which does not settle them.

The rules are read as amended to 18/16; the later decisions 26/23, 37/24 and 98/25 are not in the corpus (`meta.json`).
-/

namespace BihLaw.Findings.Bih2310CrossCheck

open BihLaw

structure Situation where
  /-- the person is a party or another interested person -/
  partyOrInterested : Bool
  /-- the proceeding before the Court is under way ('у току поступка') -/
  proceedingUnderWay : Bool
  /-- the document lies in the case file -/
  inCaseFile : Bool
  /-- a report, a draft, or another document prepared for the decision (rules čl. 7 st. 1) -/
  preparedForDecision : Bool
  /-- designated a state, military or other secret laid down by law or another regulation (law čl. 3 st. 2) -/
  designatedSecret : Bool
  deriving DecidableEq, Repr

/-- What the person does with the document. -/
inductive Conduct where
  | noInspection
  /-- inspection approved by the secretary, in the Court's rooms, with its employee present (law čl. 11 st. 2) -/
  | approvedInspection
  | inspectionWithoutApproval
  deriving DecidableEq, Repr

def rulesSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 40/10, 18/16"
    article }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 6/95, 37/03"
    article }

/-- Rules čl. 7 st. 1: the parties and other interested persons may not inspect reports and other documents prepared for the decision. -/
def noInspection : Norm Situation Conduct :=
  { source := rulesSrc "čl. 7 st. 1; čl. 30"
    scope := fun s => s.partyOrInterested = true ∧ s.preparedForDecision = true
    deontic := .duty fun _ c => c = .noInspection }

/-- Law čl. 11 st. 1 and 2: they may inspect the documents of the case during the proceeding, except those designated secret. -/
def mayInspect : Norm Situation Conduct :=
  { source := lawSrc "čl. 11 st. 1"
    scope := fun s => s.partyOrInterested = true ∧ s.proceedingUnderWay = true ∧ s.inCaseFile = true
    exceptions := [{ source := lawSrc "čl. 11 st. 1; čl. 3 st. 2", holds := fun s => s.designatedSecret = true }]
    deontic := .permission fun _ c => c = .approvedInspection }

/-- A party, some days before the hearing, asks to see the rapporteur's written report, which čl. 30 has put in the file; nothing in the case is
a secret. -/
def witness : Situation :=
  { partyOrInterested := true, proceedingUnderWay := true, inCaseFile := true
    preparedForDecision := true, designatedSecret := false }

theorem unsettled : ¬ Settled mayInspect noInspection ∧ ¬ Settled noInspection mayInspect :=
  unsettled_of_rank_ne (by simp [mayInspect, noInspection, rulesSrc, lawSrc])
    (by simp [mayInspect]) (by simp [noInspection])

/-- **The conflict.** The report lies in the file of a case without secrets: the law lets the party inspect it, the rules forbid it. -/
theorem conflict : GenuineConflict mayInspect noInspection :=
  ⟨witness, ⟨by simp [Norm.applies, mayInspect, witness], by simp [Norm.applies, noInspection, witness],
    ⟨.approvedInspection, rfl, by intro h; cases h⟩⟩, unsettled⟩

/-- Control: a report designated secret is outside the law's permission. -/
theorem no_conflict_if_secret (s : Situation) (h : s.designatedSecret = true) :
    ¬ GenuineConflictAt mayInspect noInspection s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.mpr rfl, h⟩)

/-- The reading not taken: čl. 7 of the rules is itself a designation of these documents as secret. -/
theorem no_conflict_if_ban_makes_secret
    (hr : ∀ s : Situation, s.preparedForDecision = true → s.designatedSecret = true) (s : Situation) :
    ¬ GenuineConflictAt mayInspect noInspection s :=
  fun hg => no_conflict_if_secret s (hr s hg.1.2.1.1.2) hg

end BihLaw.Findings.Bih2310CrossCheck
