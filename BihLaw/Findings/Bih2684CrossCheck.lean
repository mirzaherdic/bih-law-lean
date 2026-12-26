import BihLaw.Defeasible

/-!
# BIH-2684, cross-check (MH-2363)

A school employee in Županija Zapadnohercegovačka charged with a listed offence punishable by up to five years: the school board
decides on suspension when the indictment is filed (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 77 st. 10; u srednjoj školi
čl. 86 st. 10) vs consequences only from the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19).

The offence of the witness is teška tjelesna ozljeda, FBiH Krivični zakon čl. 172 st. 1 ('kaznom zatvora od šest mjeseci do
pet godina'), in the chapter 'Krivična djela protiv života i tijela'.

Two points of reading:
* **Duty or power.** St. 10 says 'donosi odluku o suspenziji', where st. 9 says 'dužan je donijeti odluku'. The indicative after
  'ukoliko … bude podignuta optužnica' names what follows, without a choice or a criterion for one: a duty. If it were only a power,
  it would allow at once what čl. 19 forbids, and the conflict stays (`conflict_if_power`).
* **'Pokretanje krivičnog postupka'.** St. 10 names the filed indictment, not the opening of proceedings. The indictment is the
  prosecutor's request without which no trial is held (procedure law čl. 17), either the opening itself or a step after it. Čl. 19
  fixes when consequences of being prosecuted begin, and puts them after the filing in every case (confirmation, or the
  convicting judgment). A rule that starts the same consequence at the filing is within it; otherwise naming the indictment would
  be enough to escape it. This is an inference from čl. 19, not its wording.
-/

namespace BihLaw.Findings.Bih2684CrossCheck

/-- The law that governs the employee's school. -/
inductive School where
  | primary | secondary
  deriving DecidableEq, Repr

/-- The groups of offences both laws name, from the FBiH Krivični zakon. -/
inductive Offence where
  | lifeAndLimb | sexualFreedomAndMorals | health | property | other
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
  /-- 'Zaposlenik škole'. -/
  employee : Bool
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

/-- 'Kaznena djela protiv života i tijela, kaznena djela protiv spolne slobode i ćudoređa i kaznena djela protiv zdravlja ljudi i
imovine iz Kaznenog zakona Federacije BiH'. -/
def Listed (o : Offence) : Prop := o ≠ .other

/-- 'Bude podignuta optužnica', until the final judgment (st. 11: 'do donošenja pravomoćne presude'; a finally convicted
employee falls under st. 9). -/
def Indicted (s : Situation) : Prop := 2 ≤ s.stage.rank ∧ s.stage.rank < 5

/-- Čl. 19, second sentence: 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom
kaznom'. Five years is included ('do pet godina'). -/
def LesserOffence (s : Situation) : Prop := s.maxYears ≤ 5 ∨ s.fineAsMainPenalty = true

instance (s : Situation) : Decidable (LesserOffence s) :=
  inferInstanceAs (Decidable (s.maxYears ≤ 5 ∨ s.fineAsMainPenalty = true))

/-- The stage from which čl. 19 lets the consequence begin: the convicting judgment, final or not, for the lesser offences
(second sentence), the confirmed indictment for the others (first sentence). -/
def earliest (s : Situation) : Stage :=
  if LesserOffence s then .convictedNotFinal else .indictmentConfirmed

/-- Zakon o odgoju i obrazovanju u osnovnoj školi čl. 77 st. 10: 'Ukoliko protiv zaposlenika škole bude podignuta optužnica za kaznena
djela protiv života i tijela, kaznena djela protiv spolne slobode i ćudoređa i kaznena djela protiv zdravlja ljudi i imovine iz
Kaznenog zakona Federacije BiH, … školski odbor donosi odluku o suspenziji zaposlenika.' Text of 11/24. -/
def primary77 : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24",
    article := "čl. 77 st. 10" }
  scope s := s.employee = true ∧ s.school = .primary ∧ Listed s.offence ∧ Indicted s
  deontic := .duty fun _ c => c = .suspends

/-- Zakon o odgoju i obrazovanju u srednjoj školi čl. 86 st. 10: the same words. Text of 11/24. -/
def secondary86 : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u srednjoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24",
    article := "čl. 86 st. 10" }
  scope s := s.employee = true ∧ s.school = .secondary ∧ Listed s.offence ∧ Indicted s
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
  scope s := s.federationCourt = true ∧ (primary77.scope s ∨ secondary86.scope s)
  deontic := .duty fun s c => c = .suspends → (earliest s).rank ≤ s.stage.rank

/-- An employee of a primary school charged with teška tjelesna ozljeda; the indictment is filed and confirmed, no judgment yet. -/
def witness : Situation :=
  { employee := true, school := .primary, offence := .lifeAndLimb, maxYears := 5, fineAsMainPenalty := false,
    federationCourt := true, stage := .indictmentConfirmed }

/-- Every case of the cantonal rule before the earliest day of čl. 19 is a collision, not only the witness. -/
theorem primary_collides (s : Situation) (hc : primary77.scope s) (hz : zkp19.scope s)
    (h : s.stage.rank < (earliest s).rank) : Collide primary77 zkp19 s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hz,
    fun _ hb => Nat.not_le_of_lt h (hb.2 hb.1)⟩

/-- Every case of the cantonal rule before the earliest day of čl. 19 is a collision, not only the witness. -/
theorem secondary_collides (s : Situation) (hc : secondary86.scope s) (hz : zkp19.scope s)
    (h : s.stage.rank < (earliest s).rank) : Collide secondary86 zkp19 s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hz,
    fun _ hb => Nat.not_le_of_lt h (hb.2 hb.1)⟩

/-- The witness is an employee of a primary school indicted for an offence against life and limb punishable by up to five years. St. 10
has the board suspend the employee on the indictment; čl. 19 lets no such consequence begin before the convicting judgment. The laws
belong to two legal orders and neither yields. -/
theorem conflict : GenuineConflict primary77 zkp19 :=
  ⟨witness,
    primary_collides _ (by simp [zkp19, primary77, secondary86, witness, Listed, Indicted, Stage.rank]) (by simp [zkp19, primary77, secondary86, witness, Listed, Indicted, Stage.rank]) (by decide),
    unsettled_of_order_ne (by simp [primary77, zkp19]) (fun h => h) (fun h => h)⟩

/-- The same for an employee of a secondary school (čl. 86 st. 10). -/
theorem conflict_secondary : GenuineConflict secondary86 zkp19 :=
  ⟨{ witness with school := .secondary },
    secondary_collides _ (by simp [zkp19, primary77, secondary86, witness, Listed, Indicted, Stage.rank]) (by simp [zkp19, primary77, secondary86, witness, Listed, Indicted, Stage.rank]) (by decide),
    unsettled_of_order_ne (by simp [secondary86, zkp19]) (fun h => h) (fun h => h)⟩

/-- St. 10 read as a power of the board only. -/
def primary77Power : Norm Situation Conduct :=
  { primary77 with deontic := .permission fun _ c => c = .suspends }

/-- Control: the conflict does not rest on reading 'donosi odluku' as a duty. -/
theorem conflict_if_power : GenuineConflict primary77Power zkp19 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [primary77Power, zkp19, primary77, secondary86, witness, Listed, Indicted, Stage.rank]),
      Norm.applies_of_no_exceptions rfl (by simp [zkp19, primary77, secondary86, witness, Listed, Indicted, Stage.rank]),
      .suspends, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (by simp [primary77Power, primary77, zkp19]) (fun h => h) (fun h => h)⟩

/-- Control: once the day of čl. 19 has come, suspending meets both rules. So nothing collides for an offence punishable by more
than five years after the indictment is confirmed, nor for any offence after the convicting judgment. -/
theorem no_clash_from_earliest (s : Situation) (h : (earliest s).rank ≤ s.stage.rank) :
    ¬ Collide primary77 zkp19 s :=
  fun hc => hc.2.2 .suspends ⟨rfl, fun _ => h⟩

/-! ## Added after the comparison -/

/-- St. 10 read as leaving to the board whether and when to suspend, with nothing said on doing it before the day of čl. 19: the rule is
honoured by every conduct. -/
def primary77Free : Norm Situation Conduct :=
  { primary77 with deontic := .duty fun _ _ => True }

/-- On that reading the board can wait for the day of čl. 19, and nothing collides. `conflict_if_power` shows the other way to
read a power, as leave to suspend at once. The text does not decide between them. -/
theorem no_collision_if_board_may_wait (s : Situation) : ¬ Collide primary77Free zkp19 s :=
  fun hc => hc.2.2 .leavesAtWork ⟨trivial, fun h => Conduct.noConfusion h⟩

end BihLaw.Findings.Bih2684CrossCheck
