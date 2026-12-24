import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0878, cross-check (MH-1162)

Second formalization, written without reading `BihLaw.Findings.Bih0878` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1162 and the articles in `corpus/`.

**HBŽ Zakon o zdravstvenoj zaštiti** (11/05, 10/22; 10/22 changed only čl. 43 to 46):

* čl. 100 st. 1: "Zdravstveni djelatnici, koji obavljaju privatnu praksu, mogu privremeno obustaviti rad zbog bolesti,
  vojne obaveze ili drugog opravdanog razloga. O toj činjenici dužni su izvijestiti ministarstvo zdravstva, ako su
  odsutni više od 30 radnih dana u tijeku godine."
* čl. 100 st. 2: "Ministarstvo zdravstva će utvrditi postoje li uvjeti za privremenu obustavu rada i o tome donijeti
  rješenje."
* čl. 129 alineja 7: a fine for the private health worker who "privremeno obustavi rad bez rješenja ministarstva
  zdravstva (članak 100. stavak 2.)".

**Reading of the claim.** St. 1 gives the right by its reasons alone and asks for a notice only above 30 working days;
the offence has no such threshold. A decision cannot be had on a suspension the ministry need not hear of.

**Two readings under which the provisions agree**, both proved below. The offence cites čl. 100 st. 2, and st. 2 stands
in the article that gives the right:

* st. 2 makes the ministry's decision a condition of every suspension under st. 1 (`no_conflict_decision_required`);
* st. 2 speaks of the suspensions the ministry is told of under st. 1, and the decision is a condition of those only,
  as is the offence that cites it (`no_conflict_reported_only`).

The theorem `conflict` is therefore about st. 1 taken without st. 2, and the offence taken without the threshold.

**The scope of the offence** matters too. Its citation of čl. 100 st. 2 ties it to the suspensions that article is
about, those for a listed reason (`offence`). Read by its words alone it covers every suspension, also one without a
reason (`offenceUnlimited`); then st. 1 is the strictly narrower rule of the same act, and *lex specialis* settles
the pair for the permission (`settled_if_unlimited`).
-/

namespace BihLaw.Findings.Bih0878CrossCheck

open BihLaw

structure Situation where
  /-- a health worker "koji obavlja privatnu praksu" -/
  privatePractice : Bool
  /-- "zbog bolesti" -/
  illness : Bool
  /-- "vojne obaveze" -/
  militaryService : Bool
  /-- "drugog opravdanog razloga": for the ministry to judge; the witness does not use it -/
  otherJustifiedReason : Bool
  /-- working days absent in the year -/
  absentDays : Nat

structure Conduct where
  suspends : Bool
  notifiesMinistry : Bool
  /-- the ministry's decision under čl. 100 st. 2 has been obtained -/
  hasDecision : Bool

def Reason (s : Situation) : Prop :=
  s.illness = true ∨ s.militaryService = true ∨ s.otherJustifiedReason = true

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22"
    article }

/-- čl. 100 st. 1: may suspend work for a listed reason, telling the ministry when absent more than 30 working days. -/
def permission : Norm Situation Conduct :=
  { source := src "čl. 100 st. 1"
    enacted := 20051228
    scope := fun s => s.privatePractice = true ∧ Reason s
    deontic := .permission fun s c =>
      c.suspends = true ∧ (30 < s.absentDays → c.notifiesMinistry = true) }

/-- čl. 129 alineja 7: no suspension without the ministry's decision, whatever the number of days. Through its
citation of čl. 100 st. 2 it covers the suspensions čl. 100 is about: those for a listed reason. -/
def offence : Norm Situation Conduct :=
  { source := src "čl. 129 alineja 7"
    enacted := 20051228
    scope := fun s => s.privatePractice = true ∧ Reason s
    deontic := .duty fun _ c => c.suspends = true → c.hasDecision = true }

/-- The same words without the limit the citation gives: every suspension, with or without a reason. -/
def offenceUnlimited : Norm Situation Conduct :=
  { offence with scope := fun s => s.privatePractice = true }

/-- First reading that reconciles: st. 2 makes the decision a condition of the right itself. -/
def permissionWithDecision : Norm Situation Conduct :=
  { permission with
    source := src "čl. 100 st. 1 and 2"
    deontic := .permission fun s c =>
      c.suspends = true ∧ (30 < s.absentDays → c.notifiesMinistry = true) ∧ c.hasDecision = true }

/-- Second reading that reconciles: the decision is a condition of the suspensions the ministry is told of … -/
def permissionReported : Norm Situation Conduct :=
  { permission with
    source := src "čl. 100 st. 1 and 2"
    deontic := .permission fun s c =>
      c.suspends = true ∧ (30 < s.absentDays → c.notifiesMinistry = true ∧ c.hasDecision = true) }

/-- … and the offence, which cites st. 2, punishes the lack of a decision only there. -/
def offenceReported : Norm Situation Conduct :=
  { offence with scope := fun s => s.privatePractice = true ∧ Reason s ∧ 30 < s.absentDays }

/-- Ill for ten working days. -/
def shortIllness : Situation := ⟨true, true, false, false, 10⟩

/-- Suspends work, tells nobody, has no decision. -/
def staysHome : Conduct := ⟨true, false, false⟩

/-- On the claim's reading a ten-day suspension for illness is allowed by čl. 100 st. 1 and punished by čl. 129
alineja 7. Both have the same conditions, stand in one act and carry no clause on priority. -/
theorem conflict : GenuineConflict permission offence := by
  refine ⟨shortIllness, ⟨?_, ?_, staysHome, ⟨rfl, fun h => absurd h (by decide)⟩, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩
  · intro h
    cases h rfl
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With the offence read as covering every suspension, the permission is the special rule and prevails. -/
theorem settled_if_unlimited : Settled permission offenceUnlimited := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ⟨true, false, false, false, 10⟩, rfl, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro ⟨_, h⟩
  rcases h with h | h | h <;> cases h

/-- If st. 2 makes the decision a condition of the right, nothing collides. -/
theorem no_conflict_decision_required : ¬ GenuineConflict permissionWithDecision offence := by
  intro ⟨_, ⟨_, _, _, hp, hn⟩, _⟩
  exact hn fun _ => hp.2.2

/-- If the decision belongs to the reported suspensions only, in the right and in the offence alike, nothing
collides. -/
theorem no_conflict_reported_only : ¬ GenuineConflict permissionReported offenceReported := by
  intro ⟨_, ⟨_, ho, _, hp, hn⟩, _⟩
  exact hn fun _ => (hp.2 ho.1.2.2).2

end BihLaw.Findings.Bih0878CrossCheck
