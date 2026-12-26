import BihLaw.Defeasible

/-!
# BIH-2682, cross-check (MH-2363)

A school worker in Zeničko-dobojski kanton prosecuted for a listed offence punishable by up to five years: suspended while
the proceedings run (Zakon o osnovnoj školi čl. 77 st. 1; Zakon o srednjoj školi čl. 121 st. 1) vs consequences only from the
convicting judgment (FBiH Zakon o krivičnom postupku čl. 19).

The offence of the witness is teška tjelesna ozljeda, FBiH Krivični zakon čl. 172 st. 1 ('kaznom zatvora od šest mjeseci do
pet godina'), in the chapter 'Krivična djela protiv života i tijela'.

Left out of the situation type, for all norms alike:
* the school's head, for whom both laws have rules of their own (primary čl. 102 st. 4, secondary čl. 145 st. 3);
* the closing group of both lists, 'drugih krivičnih djela koji zbog svoje prirode ne dozvoljavaju rad sa djecom', which needs a
  judgment (`other` stands for an offence outside the named groups that is not of that nature).

St. 2 of both articles lets the school suspend on 'osnovi sumnje', but only 'do okončanja istražnog … postupka', or for a
disciplinary proceeding. The witness stands after the investigation, without a disciplinary proceeding, so st. 2 gives no
other ground there.
-/

namespace BihLaw.Findings.Bih2682CrossCheck

/-- The law that governs the worker's school. -/
inductive School where
  | primary | secondary
  deriving DecidableEq, Repr

/-- The groups of offences the two lists name. -/
inductive Offence where
  | constitutionalOrder | humanityAndInternationalLaw | lifeAndLimb | property | dignityAndMorals
  | marriageAndFamily | officialDuty | other
  deriving DecidableEq, Repr

/-- How far the criminal proceedings have come (Zakon o krivičnom postupku FBiH čl. 231 'Naredba o provođenju istrage',
čl. 241 'Podizanje optužnice', čl. 243 'Odlučivanje o optužnici', then the first convicting judgment and its finality). -/
inductive Stage where
  | none | investigation | indictmentFiled | indictmentConfirmed | convictedNotFinal | convictedFinal
  deriving DecidableEq, Repr

/-- The order of the stages. -/
def Stage.rank : Stage → Nat
  | .none => 0
  | .investigation => 1
  | .indictmentFiled => 2
  | .indictmentConfirmed => 3
  | .convictedNotFinal => 4
  | .convictedFinal => 5

structure Situation where
  /-- 'Radnik škole', other than its head. -/
  worker : Bool
  school : School
  offence : Offence
  /-- The highest prison sentence laid down for the offence, in years (0: none). -/
  maxYears : Nat
  /-- 'Novčanom kaznom kao glavnom kaznom'. -/
  fineAsMainPenalty : Bool
  /-- The proceedings run under the FBiH criminal procedure law (its čl. 1). -/
  federationCourt : Bool
  stage : Stage
  deriving DecidableEq, Repr

/-- What the school does about the person's work at the given stage, on account of the criminal proceedings alone. A
suspension on another ground (a disciplinary proceeding) is a different act and is not in this type. -/
inductive Conduct where
  | suspends
  | leavesAtWork
  deriving DecidableEq, Repr

/-- Primary čl. 76 st. 1: 'protiv ustavnog poretka, protiv čovječnosti i međunarodnog prava, protiv života i tijela, protiv
imovine, protiv dostojanstva lica i morala, protiv braka i porodice, protiv službene i druge odgovorne dužnosti'. -/
def primaryList (o : Offence) : Prop := o ≠ .other

/-- Secondary čl. 120 st. 1: the same groups without 'protiv imovine'. -/
def secondaryList (o : Offence) : Prop := o ≠ .other ∧ o ≠ .property

/-- 'Ako je protiv njega pokrenut krivični postupak … do okončanja krivičnog postupka': open, not yet finally ended. Čl. 17 of the
procedure law has proceedings opened at the prosecutor's request; whether that is the order for an investigation or a later step does
not matter to the witness, whose indictment is confirmed. -/
def Pending (s : Situation) : Prop := 1 ≤ s.stage.rank ∧ s.stage.rank < 5

/-- Čl. 19, second sentence: 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom
kaznom'. Five years is included ('do pet godina'). -/
def LesserOffence (s : Situation) : Prop := s.maxYears ≤ 5 ∨ s.fineAsMainPenalty = true

instance (s : Situation) : Decidable (LesserOffence s) :=
  inferInstanceAs (Decidable (s.maxYears ≤ 5 ∨ s.fineAsMainPenalty = true))

/-- The stage from which čl. 19 lets the consequence begin: the convicting judgment, final or not, for the lesser offences
(second sentence), the confirmed indictment for the others (first sentence). -/
def earliest (s : Situation) : Stage :=
  if LesserOffence s then .convictedNotFinal else .indictmentConfirmed

/-- Zakon o osnovnoj školi čl. 77 st. 1: 'Radnik škole privremeno se suspenduje sa poslova i radnih zadataka koje vrši ako je
protiv njega pokrenut krivični postupak za djela iz člana 76. stav (1) ovog zakona, do okončanja krivičnog postupka.' St. 2 has
'može se … suspendovati' for the optional cases, so st. 1 is a duty. In force on the eighth day after 2. 3. 2018 (čl. 121). -/
def primary77 : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18",
    article := "čl. 77 st. 1 (with čl. 76 st. 1)" }
  enacted := 20180310
  scope s := s.worker = true ∧ s.school = .primary ∧ primaryList s.offence ∧ Pending s
  deontic := .duty fun _ c => c = .suspends

/-- Zakon o srednjoj školi čl. 121 st. 1: the same words, 'za djela iz člana 120. stav (1) ovog Zakona, do okončanja krivičnog
postupka'. In force on the eighth day after 7. 8. 2017 (čl. 177). -/
def secondary121 : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o srednjoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17",
    article := "čl. 121 st. 1 (with čl. 120 st. 1)" }
  enacted := 20170815
  scope s := s.worker = true ∧ s.school = .secondary ∧ secondaryList s.offence ∧ Pending s
  deontic := .duty fun _ c => c = .suspends

/-- FBiH Zakon o krivičnom postupku čl. 19: 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu
ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice.
Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove
posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.'

Conditions: proceedings under this law (čl. 1) are open, and a rule attaches a restriction of rights to them; here the
cantonal rule, which takes from the person the right to do the work of the post. Content: the restriction may not take effect
before `earliest`. The reservation 'ako ovim zakonom nije drugačije određeno' speaks of the criminal procedure law only,
which has no other rule on suspension from work; it is no yielding to a cantonal law. -/
def zkp19 : Norm Situation Conduct where
  source := {
    jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 19" }
  enacted := 20030801
  scope s := s.federationCourt = true ∧ (primary77.scope s ∨ secondary121.scope s)
  deontic := .duty fun s c => c = .suspends → (earliest s).rank ≤ s.stage.rank

/-- A worker of a primary school charged with teška tjelesna ozljeda; the indictment is confirmed, no judgment yet. -/
def witness : Situation :=
  { worker := true, school := .primary, offence := .lifeAndLimb, maxYears := 5, fineAsMainPenalty := false,
    federationCourt := true, stage := .indictmentConfirmed }

/-- Every case of the cantonal rule before the earliest day of čl. 19 is a collision, not only the witness. -/
theorem primary_collides (s : Situation) (hc : primary77.scope s) (hz : zkp19.scope s)
    (h : s.stage.rank < (earliest s).rank) : Collide primary77 zkp19 s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hz,
    fun _ hb => Nat.not_le_of_lt h (hb.2 hb.1)⟩

/-- Every case of the cantonal rule before the earliest day of čl. 19 is a collision, not only the witness. -/
theorem secondary_collides (s : Situation) (hc : secondary121.scope s) (hz : zkp19.scope s)
    (h : s.stage.rank < (earliest s).rank) : Collide secondary121 zkp19 s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hz,
    fun _ hb => Nat.not_le_of_lt h (hb.2 hb.1)⟩

/-- The witness is a worker of a primary school whose indictment for an offence of čl. 76 st. 1 punishable by up to five years is
confirmed. Čl. 77 st. 1 has the worker suspended until the proceedings end; čl. 19 lets no such consequence begin before the
convicting judgment. The two laws belong to two legal orders and neither yields. -/
theorem conflict : GenuineConflict primary77 zkp19 :=
  ⟨witness,
    primary_collides _ (by simp [zkp19, primary77, secondary121, witness, primaryList, secondaryList, Pending, Stage.rank]) (by simp [zkp19, primary77, secondary121, witness, primaryList, secondaryList, Pending, Stage.rank]) (by decide),
    unsettled_of_order_ne (by simp [primary77, zkp19]) (fun h => h) (fun h => h)⟩

/-- The same for a worker of a secondary school (čl. 121 st. 1). -/
theorem conflict_secondary : GenuineConflict secondary121 zkp19 :=
  ⟨{ witness with school := .secondary },
    secondary_collides _ (by simp [zkp19, primary77, secondary121, witness, primaryList, secondaryList, Pending, Stage.rank]) (by simp [zkp19, primary77, secondary121, witness, primaryList, secondaryList, Pending, Stage.rank]) (by decide),
    unsettled_of_order_ne (by simp [secondary121, zkp19]) (fun h => h) (fun h => h)⟩

/-- Control: once the day of čl. 19 has come, suspending meets both rules. So nothing collides for an offence punishable by more
than five years after the indictment is confirmed, nor for any offence after the convicting judgment. -/
theorem no_clash_from_earliest (s : Situation) (h : (earliest s).rank ≤ s.stage.rank) :
    ¬ Collide primary77 zkp19 s :=
  fun hc => hc.2.2 .suspends ⟨rfl, fun _ => h⟩

/-! ## Added after the comparison -/

/-- The other reading of čl. 77 st. 1 (and of čl. 121 st. 1): the article names no day and does not say 'odmah', so čl. 19, written for
rules of just this kind, gives the first day of the suspension. -/
def fromZkpDay (n : Norm Situation Conduct) : Norm Situation Conduct :=
  { n with scope := fun s => n.scope s ∧ (earliest s).rank ≤ s.stage.rank }

/-- On that reading nothing collides, in either school. -/
theorem no_collision_if_zkp_sets_the_day (s : Situation) :
    ¬ Collide (fromZkpDay primary77) zkp19 s ∧ ¬ Collide (fromZkpDay secondary121) zkp19 s :=
  ⟨fun hc => hc.2.2 .suspends ⟨rfl, fun _ => hc.1.1.2⟩, fun hc => hc.2.2 .suspends ⟨rfl, fun _ => hc.1.1.2⟩⟩

end BihLaw.Findings.Bih2682CrossCheck
