import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3439, cross-check (MH-2514)

Second formalization, written without reading `BihLaw.Findings.Bih3439` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2514 and the two acts in `corpus/`.

**The canton.** Čl. 28 (državni službenik) and čl. 64 (namještenik): the candidate "mora ispunjavati slijedeće opće uvjete: … g) da
se ne vodi kazneni postupak protiv tog kandidata, odnosno da mu pravomoćnom sudskom presudom nije izrečena zaštitna mjera
zabrane obavljanja poslova u državnoj službi a čije trajanje nije isteklo do dana objavljivanja javnog natječaja."

'Odnosno' joins two requirements of one list of conditions that must all be met; a person already barred by a protective
measure and one under proceedings are different cases, and each fails the item. Only the first is formalized. The item
names no offence and no stage.

**The Federation.** Čl. 19 of the Zakon o krivičnom postupku fixes when a prescribed restriction of rights that follows from
the opening of criminal proceedings sets in. Being kept out of the civil service because of proceedings is such a
restriction: 'jednak pristup javnim službama' is a right (Ustav Federacije BiH čl. II.A.2 st. 2 tač. b), and before a final
judgment the accused may be limited in 'drugim pravima, samo pod uvjetima koje propisuje ovaj zakon' (čl. 2 st. 2 of the
code).

**The conduct** is what the body deciding on the candidate does with the running proceedings: it counts them as a bar, or it
does not. There is no third answer, and refusing the candidate for another reason answers neither article.

**Priority.** A cantonal and a federal law: two legal orders, neither text yields to the other.
-/

namespace BihLaw.Findings.Bih3439CrossCheck

open BihLaw

inductive Position where
  /-- "državni službenik" -/
  | civilServant
  /-- "namještenik" -/
  | employee
  deriving DecidableEq, Repr

/-- How far the criminal proceedings against the candidate have come (čl. 231, 243 and 19 of the code). -/
inductive Stage where
  | noProceedings
  | investigation
  | indictmentConfirmed
  /-- a convicting judgment is given, not yet final -/
  | convictedNotFinal
  | finallyEnded
  deriving DecidableEq, Repr

/-- A candidate for a post in the canton's civil service. -/
structure Situation where
  position : Position
  stage : Stage
  /-- the longest prison term prescribed for the offence, in months; 0 when a fine is the only principal punishment -/
  maxMonths : Nat
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the proceedings are counted as a bar: the candidate fails the general condition -/
  | countedAsBar
  | notCounted
  deriving DecidableEq, Repr

/-- Proceedings are conducted ('vodi se'), the investigation included (part two of the code, 'Tok postupka'). The witness
does not depend on that: its indictment is confirmed. -/
def Running (t : Stage) : Prop :=
  t = .investigation ∨ t = .indictmentConfirmed ∨ t = .convictedNotFinal

/-- "da se ne vodi kazneni postupak protiv tog kandidata": while that is so the
candidate must be held not to meet the general conditions. Civil servants and employees alike. -/
def canton : Norm Situation Conduct :=
  { source := { jurisdiction := .canton "Posavski", rank := .law
                act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
                gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
                article := "čl. 28 tač. g; čl. 64 tač. g" }
    enacted := 20131128
    scope := fun s => Running s.stage
    deontic := .duty fun _ c => c = .countedAsBar }

/-- FBiH Zakon o krivičnom postupku čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu
ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice.
Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove
posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna."

The day the consequences set in, as a condition on the case. -/
def ConsequencesSetIn (s : Situation) : Prop :=
  if s.maxMonths ≤ 60 then s.stage = .convictedNotFinal
  else s.stage = .indictmentConfirmed ∨ s.stage = .convictedNotFinal

instance (s : Situation) : Decidable (ConsequencesSetIn s) := by
  unfold ConsequencesSetIn; infer_instance

/-- Čl. 19 as a duty: while the proceedings run, whoever decides on a right they restrict may count them against the
person only once the consequences have set in. That a provision attaches such a consequence to the proceedings ('kad je
propisano') is the cantonal item itself. 'Ovim zakonom' is the procedure code: none of its articles sets another moment for
admission to the civil service, and a cantonal law is not 'ovaj zakon', so the norm does not yield to it. -/
def zkp19 : Norm Situation Conduct :=
  { source := { jurisdiction := .fbih, rank := .law
                act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
                gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
                article := "čl. 19" }
    enacted := 20030801
    scope := fun s => Running s.stage
    deontic := .duty fun s c => c = .countedAsBar → ConsequencesSetIn s }

/-- A candidate for a civil servant's post, indicted for aggravated theft (FBiH Krivični zakon čl. 287 st. 1: six months to
five years); the indictment is confirmed, no judgment is given. -/
def witness : Situation :=
  { position := .civilServant, stage := .indictmentConfirmed, maxMonths := 60 }

theorem unsettled : ¬ Settled canton zkp19 ∧ ¬ Settled zkp19 canton :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The canton's item makes the running proceedings a bar for the witness; čl. 19 forbids counting them before a convicting
judgment, because the offence is punishable by up to five years. No conduct honours both. -/
theorem conflict : GenuineConflict canton zkp19 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      fun _ h => absurd (h.2 h.1) (by decide)⟩,
    unsettled⟩

/-- The same for an employee's post. -/
theorem conflict_employee : GenuineConflictAt canton zkp19 { witness with position := .employee } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      fun _ h => absurd (h.2 h.1) (by decide)⟩,
    unsettled⟩

/-- Control: once the consequences have set in under čl. 19, counting the proceedings honours both articles. -/
theorem no_collision_once_set_in (s : Situation) (h : ConsequencesSetIn s) : ¬ Collide canton zkp19 s :=
  fun hc => hc.2.2 .countedAsBar ⟨rfl, fun _ => h⟩

/-! ## Added after the comparison with the first module -/

/-- Another reading, which the first module raises and this one had not weighed. Tač. g of both articles names no day and no stage. Čl. 19
is written for a rule that attaches a restriction to criminal proceedings and says from which day it begins. So read, the
canton orders the exclusion and čl. 19 gives its first day. -/
def cantonFromOnset : Norm Situation Conduct :=
  { canton with scope := fun s => canton.scope s ∧ ConsequencesSetIn s }

/-- On that reading the two laws complete each other and never collide. The words do not decide between the readings. -/
theorem no_collision_if_zkp_sets_the_day (s : Situation) : ¬ Collide cantonFromOnset zkp19 s :=
  fun h => h.2.2 .countedAsBar ⟨rfl, fun _ => h.1.1.2⟩

end BihLaw.Findings.Bih3439CrossCheck
