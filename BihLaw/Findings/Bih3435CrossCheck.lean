import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3435, cross-check (MH-2514)

Second formalization, written without reading `BihLaw.Findings.Bih3435` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2514 and the two acts in `corpus/`.

**The canton.** Čl. 35 st. 1 tač. h and, in the same words, čl. 89 st. 1 tač. h: "u državnu službu ne mogu biti primljene osobe
protiv kojih se vodi kazneni postupak ili koje su osuđene za kaznena djela za koje je propisana kazna od najmanje dvije
godine zatvora prema domaćem ili međunarodnom pravu za kaznena djela protiv života i tijela, čovječnosti, morala, javnog
ili privatnog vlasništva, javne uprave i javnog interesa ili zbog pronevjere u javnom sektoru, osim ako je nastupila
rehabilitacija prema posebnom zakonu."

**Which offences.** The words 'za kaznena djela za koje je propisana kazna od najmanje dvije godine …' can belong to both
limbs (proceedings and conviction) or to the conviction alone, and 'kazna od najmanje dvije godine' can mean a punishment
that reaches two years or a statutory minimum of two years. The main norm takes both limbs and a punishment that reaches
two years. `conflict_every_reading` proves the conflict on the other readings too. On the statutory-minimum reading it needs
an offence punished with two to five years; the FBiH Krivični zakon has none in the corpus (the RS Krivični zakonik has, e.g.
čl. 130 st. 2), so there `conflict_investigation` matters: a graver offence, counted before the indictment is confirmed.

**Rehabilitation** (FBiH Krivični zakon čl. 121) follows a served sentence; it can only concern a convicted person. It is
kept as an exception.

**The Federation.** Čl. 19 of the Zakon o krivičnom postupku fixes when a prescribed restriction of rights that follows from
the opening of criminal proceedings sets in. Being kept out of the civil service because of proceedings is such a
restriction: 'jednak pristup javnim službama' is a right (Ustav Federacije BiH čl. II.A.2 st. 2 tač. b), and before a final
judgment the accused may be limited in 'drugim pravima, samo pod uvjetima koje propisuje ovaj zakon' (čl. 2 st. 2 of the
code).

**The conduct** is what the body deciding on the candidate does with the running proceedings: it counts them as a bar, or it
does not. There is no third answer, and refusing the candidate for another reason answers neither article.

**Priority.** A cantonal and a federal law: two legal orders, neither text yields to the other.
-/

namespace BihLaw.Findings.Bih3435CrossCheck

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

/-- The groups of offences of tač. h. -/
inductive OffenceGroup where
  | lifeAndBody
  | humanity
  | morals
  | publicOrPrivateProperty
  | publicAdministration
  | publicInterest
  | publicSectorEmbezzlement
  | other
  deriving DecidableEq, Repr

/-- A candidate for a post in the canton's civil service. -/
structure Situation where
  position : Position
  stage : Stage
  /-- the longest prison term prescribed for the offence, in months; 0 when a fine is the only principal punishment -/
  maxMonths : Nat
  /-- the shortest prison term prescribed for the offence, in months -/
  minMonths : Nat
  offence : OffenceGroup
  rehabilitated : Bool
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

/-- "kaznena djela za koje je propisana kazna od najmanje dvije godine zatvora … protiv života i tijela, čovječnosti, morala,
javnog ili privatnog vlasništva, javne uprave i javnog interesa ili zbog pronevjere u javnom sektoru": the punishment reaches
two years. -/
def ListedOffence (s : Situation) : Prop := 24 ≤ s.maxMonths ∧ s.offence ≠ .other

def cantonSource : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22"
    article := "čl. 35 st. 1 tač. h; čl. 89 st. 1 tač. h" }

/-- "u državnu službu ne mogu biti primljene osobe protiv kojih se vodi kazneni postupak …, osim ako je nastupila
rehabilitacija prema posebnom zakonu": while that is so the
candidate must be held not to meet the general conditions. Civil servants and employees alike. -/
def canton : Norm Situation Conduct :=
  { source := cantonSource
    enacted := 20140121
    scope := fun s => Running s.stage ∧ ListedOffence s
    exceptions := [{ source := cantonSource, holds := fun s => s.rehabilitated = true }]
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
  { position := .civilServant, stage := .indictmentConfirmed, maxMonths := 60,
    minMonths := 6, offence := .publicOrPrivateProperty, rehabilitated := false }

theorem unsettled : ¬ Settled canton zkp19 ∧ ¬ Settled zkp19 canton :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The canton's item makes the running proceedings a bar for the witness; čl. 19 forbids counting them before a convicting
judgment, because the offence is punishable by up to five years. No conduct honours both. -/
theorem conflict : GenuineConflict canton zkp19 :=
  ⟨witness,
    ⟨⟨⟨Or.inr (Or.inl rfl), by decide, by decide⟩, by simp [canton, witness]⟩,
      Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      fun _ h => absurd (h.2 h.1) (by decide)⟩,
    unsettled⟩

/-- The same for an employee's post. -/
theorem conflict_employee : GenuineConflictAt canton zkp19 { witness with position := .employee } :=
  ⟨⟨⟨⟨Or.inr (Or.inl rfl), by decide, by decide⟩, by simp [canton, witness]⟩,
      Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      fun _ h => absurd (h.2 h.1) (by decide)⟩,
    unsettled⟩

/-- Control: once the consequences have set in under čl. 19, counting the proceedings honours both articles. -/
theorem no_collision_once_set_in (s : Situation) (h : ConsequencesSetIn s) : ¬ Collide canton zkp19 s :=
  fun hc => hc.2.2 .countedAsBar ⟨rfl, fun _ => h⟩

/-- Čl. 35 and 89 tač. h with another reading of the offences meant. -/
def cantonRead (offences : Situation → Prop) : Norm Situation Conduct :=
  { canton with scope := fun s => Running s.stage ∧ offences s }

theorem unsettled_read (offences : Situation → Prop) :
    ¬ Settled (cantonRead offences) zkp19 ∧ ¬ Settled zkp19 (cantonRead offences) :=
  unsettled_of_order_ne (a := cantonRead offences) (b := zkp19) (fun h => nomatch h) (fun h => h) (fun h => h)

/-- Whatever the item means by the offences, it collides with čl. 19 in each case of an offence it means whose proceedings
run and whose consequences have not set in under čl. 19. -/
theorem conflict_of_reading (offences : Situation → Prop) (s : Situation) (ho : offences s)
    (hrun : Running s.stage) (hset : ¬ ConsequencesSetIn s) (hr : s.rehabilitated = false) :
    GenuineConflict (cantonRead offences) zkp19 :=
  ⟨s, ⟨⟨⟨hrun, ho⟩, by simp [cantonRead, canton, hr]⟩, Norm.applies_of_no_exceptions rfl hrun,
      fun _ h => hset (h.2 h.1)⟩, unsettled_read offences⟩

/-- An offence against morals punished with two to five years, indictment confirmed. -/
def witnessTwoToFive : Situation := { witness with minMonths := 24, offence := .morals }

/-- An offence against property punished with two to ten years, under investigation. -/
def witnessInvestigation : Situation :=
  { witness with stage := .investigation, minMonths := 24, maxMonths := 120 }

/-- Both limbs, a statutory minimum of two years. -/
def StatutoryMinimum (s : Situation) : Prop := 24 ≤ s.minMonths ∧ s.offence ≠ .other

/-- The offence words belong to the conviction limb only; or they bind both limbs and mean a statutory minimum of two
years. -/
theorem conflict_every_reading :
    GenuineConflict (cantonRead fun _ => True) zkp19 ∧ GenuineConflict (cantonRead StatutoryMinimum) zkp19 :=
  ⟨conflict_of_reading _ witness trivial (Or.inr (Or.inl rfl)) (by decide) rfl,
    conflict_of_reading _ witnessTwoToFive ⟨by decide, by decide⟩ (Or.inr (Or.inl rfl)) (by decide) rfl⟩

/-- On the statutory-minimum reading the item also collides with the first sentence of čl. 19. -/
theorem conflict_investigation : GenuineConflictAt (cantonRead StatutoryMinimum) zkp19 witnessInvestigation :=
  ⟨⟨⟨⟨Or.inl rfl, by decide, by decide⟩, by simp [cantonRead, canton, witnessInvestigation, witness]⟩,
      Norm.applies_of_no_exceptions rfl (Or.inl rfl), fun _ h => absurd (h.2 h.1) (by decide)⟩,
    unsettled_read StatutoryMinimum⟩

/-! ## Added after the comparison with the first module -/

/-- Another reading, which the first module raises and this one had not weighed. Tač. h of both articles names no day and no stage. Čl. 19
is written for a rule that attaches a restriction to criminal proceedings and says from which day it begins. So read, the
canton orders the exclusion and čl. 19 gives its first day. -/
def cantonFromOnset : Norm Situation Conduct :=
  { canton with scope := fun s => canton.scope s ∧ ConsequencesSetIn s }

/-- On that reading the two laws complete each other and never collide. The words do not decide between the readings. -/
theorem no_collision_if_zkp_sets_the_day (s : Situation) : ¬ Collide cantonFromOnset zkp19 s :=
  fun h => h.2.2 .countedAsBar ⟨rfl, fun _ => h.1.1.2⟩

/-- `conflict_every_reading` needs, for the statutory minimum, an offence punished with two to five years. No such offence was
found in the codes the courts of the Federation apply (čl. 2 st. 1 of the procedure code), only in the RS code. So on that
reading what is left is `conflict_investigation`, an offence outside the claim, and the witness of `conflict` is not barred. -/
theorem witness_not_barred_if_statutory_minimum : ¬ (cantonRead StatutoryMinimum).applies witness :=
  fun h => absurd h.1.2.1 (by decide)

end BihLaw.Findings.Bih3435CrossCheck
