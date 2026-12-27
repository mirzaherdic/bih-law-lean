import BihLaw.Defeasible

/-!
# BIH-3760, cross-check (MH-2563)

Written without sight of the first module. RS code of criminal procedure čl. 218 st. 1 (and čl. 61) against the
Constitution of Republika Srpska čl. 19 st. 3: defence counsel fined for what they did in the defence.
-/

namespace BihLaw.Findings.Bih3760CrossCheck

open BihLaw

/-- The code of criminal procedure (53/12 with 91/17, 66/18 and 15/21 applied). -/
def zkp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The Constitution of Republika Srpska. -/
def ustav (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- Those the two articles name. -/
inductive Person where
  | tuzilac | branilac | punomocnik | zakonskiZastupnik | osteceni
  deriving DecidableEq

/-- One act of one person before a criminal court. -/
structure Situation where
  person : Person
  /-- 'током поступка': criminal proceedings are pending. -/
  duringProceedings : Bool
  /-- The act is a submission or an oral statement to the court ('у поднеску или усмено'). -/
  submissionOrOral : Bool
  /-- 'radnje preduzete u postupku odbrane': counsel did it as counsel, for the accused, in the proceedings. -/
  takenInDefence : Bool

/-- What the court does about the act: the fine in KM, 0 when it fines nobody. -/
structure Conduct where
  fine : Nat

/-- 'очигледно усмјерени на одуговлачење кривичног поступка' (čl. 218 st. 1). -/
def delay : OpenTerm Situation :=
  { term := "очигледно усмјерени на одуговлачење кривичног поступка"
    source := zkp "čl. 218 st. 1"
    decidedBy := "the court conducting the criminal proceedings"
    why := "the code gives no test of when an act is evidently aimed at delay" }

/-- 'вријеђа суд' (čl. 61). -/
def insult : OpenTerm Situation :=
  { term := "вријеђа суд"
    source := zkp "čl. 61"
    decidedBy := "the court conducting the criminal proceedings, on appeal the higher court"
    why := "the code does not say which words insult the court" }

/-- Čl. 218 st. 1: 'Суд може током поступка новчаном казном до 5.000 КМ казнити тужиоца, браниоца, пуномоћника или
законског заступника и оштећеног, ако су њихови поступци очигледно усмјерени на одуговлачење кривичног поступка.'
Every value of `Person` is on the list. -/
def fineForDelay : Norm Situation Conduct :=
  { source := zkp "čl. 218 st. 1"
    scope := fun s => s.duringProceedings = true ∧ delay.Holds s
    deontic := .permission fun _ c => c.fine ≤ 5000 }

/-- Čl. 61: 'Суд ће новчаном казном до 5.000 КМ казнити тужиоца, браниоца, пуномоћника, законског заступника и
оштећеног који у поднеску или усмено вријеђа суд.' A duty of the court. -/
def fineForInsult : Norm Situation Conduct :=
  { source := zkp "čl. 61"
    scope := fun s => s.submissionOrOral = true ∧ insult.Holds s
    deontic := .duty fun _ c => 0 < c.fine ∧ c.fine ≤ 5000 }

/-- Ustav čl. 19 st. 3: 'Branilac ne može biti pozvan na odgovornost za radnje preduzete u postupku odbrane.' A fine
imposed for the act ('казнити', under the headings 'Кажњавање …') calls counsel to account for it. The paragraph has no
exception, and čl. 48 st. 1 says that the rights the Constitution guarantees may not be limited. -/
def immunity : Norm Situation Conduct :=
  { source := ustav "čl. 19 st. 3"
    scope := fun s => s.person = .branilac ∧ s.takenInDefence = true
    deontic := .duty fun _ c => c.fine = 0 }

/-- Counsel files a motion for the accused during the proceedings. -/
def witness : Situation :=
  { person := .branilac, duringProceedings := true, submissionOrOral := true, takenInDefence := true }

/-- If the court finds counsel's motion for the accused evidently aimed at delay, čl. 218 st. 1 lets it fine them (here
1,000 KM). The motion is an act taken in the defence, for which čl. 19 st. 3 lets nobody call them to account. The
Constitution is the higher act, which names the norm to apply and settles nothing. -/
theorem conflict (h : Determined [delay] witness) : GenuineConflict fineForDelay immunity := by
  refine ⟨witness, ⟨?_, ?_, ⟨1000⟩, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, h delay (by simp)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · show (1000 : Nat) ≤ 5000
    decide
  · show ¬ (1000 : Nat) = 0
    decide
  · exact unsettled_of_rank_ne (by decide) id id

/-- The same for čl. 61, where the fine is the court's duty: if the motion insults the court, no conduct meets both. -/
theorem conflict_insult (h : Determined [insult] witness) : GenuineConflict fineForInsult immunity := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, h insult (by simp)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · intro c hc
    have h1 : 0 < c.fine := hc.1.1
    have h2 : c.fine = 0 := hc.2
    omega
  · exact unsettled_of_rank_ne (by decide) id id

/-- The reading not taken: an act aimed at delay or an insult is no act 'u postupku odbrane'. -/
def immunityProperDefenceOnly : Norm Situation Conduct :=
  { immunity with
    scope := fun s => immunity.scope s ∧ ¬ delay.Holds s ∧ ¬ insult.Holds s }

/-- Control: on that reading nothing collides. The Constitution's words do not draw that line. -/
theorem no_collision_if_proper_defence_only :
    ¬ GenuineConflict fineForDelay immunityProperDefenceOnly ∧
      ¬ GenuineConflict fineForInsult immunityProperDefenceOnly :=
  ⟨fun ⟨_, hc, _⟩ => hc.2.1.1.2.1 hc.1.1.2, fun ⟨_, hc, _⟩ => hc.2.1.1.2.2 hc.1.1.2⟩

end BihLaw.Findings.Bih3760CrossCheck
