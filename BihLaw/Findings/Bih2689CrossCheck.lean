import BihLaw.Defeasible

/-!
# BIH-2689, cross-check (MH-2363)

The head of a secondary school in Bosansko-podrinjski kanton Goražde prosecuted for a listed offence punishable by up to five years:
suspended at once when proceedings start (Закон о средњем образовању и одгоју čl. 144 st. 1) vs consequences only from the convicting
judgment (FBiH Zakon o krivičnom postupku čl. 19).

The offence of the witness is teška tjelesna ozljeda, FBiH Krivični zakon čl. 172 st. 1 ('kaznom zatvora od šest mjeseci do
pet godina'), in the chapter 'Krivična djela protiv života i tijela'.

Čl. 144 st. 1 has three grounds: proceedings for an offence of čl. 117 st. 1, detention, and being caught committing an offence. Only the
first is a consequence of opening proceedings, so čl. 19 is applied only where it is the sole ground. The words 'за које се може
изрећи казна затвора у трајању од најмање пет година' follow the third ground and are read with it. If they went with all three,
an offence punishable by up to exactly five years would still meet both them and čl. 19 (`conflict_if_five_years_for_all`).
-/

namespace BihLaw.Findings.Bih2689CrossCheck

/-- The groups of offences čl. 117 st. 1 names. -/
inductive Offence where
  | constitutionalOrder | lifeAndLimb | freedomsAndRights | sexualFreedomAndMorals | marriageFamilyYouth | health
  | generalSafety | publicOrderAndLegalTraffic | justice | labourRelations | bribery | officialDuty
  | humanityAndInternationalLaw | other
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
  /-- 'Директор школе', a secondary school under the law. -/
  head : Bool
  offence : Offence
  /-- The highest prison sentence laid down for the offence, in years (0: none). -/
  maxYears : Nat
  /-- 'Novčanom kaznom kao glavnom kaznom'. -/
  fineAsMainPenalty : Bool
  /-- The proceedings run under the FBiH criminal procedure law (its čl. 1). -/
  federationCourt : Bool
  stage : Stage
  /-- 'Се налази у притвору'. -/
  inDetention : Bool
  /-- 'Је затечен у извршењу кривичног дјела'. -/
  caughtInTheAct : Bool
  /-- The court has banned the head from official duties (procedure law čl. 140a st. 1 tač. a). Added after the comparison. -/
  courtBan : Bool
  deriving DecidableEq, Repr

/-- What the school does about the person's work at the given stage, on account of the criminal proceedings alone. A
suspension on another ground (a disciplinary proceeding) is a different act and is not in this type. -/
inductive Conduct where
  | suspends
  | leavesAtWork
  deriving DecidableEq, Repr

/-- Čl. 117 st. 1: 'против уставног поретка, против живота и тијела, против слободе и права човјека и грађанина, против сполне
слободе и морала, против брака, породице и младежи, против здравља људи, против опште сигурности људи и имовине, против јавног реда и
правног промета, против правосуђа, против радних односа, кривична дјела подмићивања и … против службене и друге одговорне
функције, … против човјечности и вриједности заштићених међународним правом'. The words on a final conviction and on
rehabilitation there describe who is unfit, not the kind of offence čl. 144 takes over. -/
def Listed (o : Offence) : Prop := o ≠ .other

/-- 'Ако се покрене поступак против директора за кривична дјела из члана 117. став (1)', and it is not finally ended. -/
def ProceedingsOpen (s : Situation) : Prop := Listed s.offence ∧ 1 ≤ s.stage.rank ∧ s.stage.rank < 5

/-- Čl. 19, second sentence: 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom
kaznom'. Five years is included ('do pet godina'). -/
def LesserOffence (s : Situation) : Prop := s.maxYears ≤ 5 ∨ s.fineAsMainPenalty = true

instance (s : Situation) : Decidable (LesserOffence s) :=
  inferInstanceAs (Decidable (s.maxYears ≤ 5 ∨ s.fineAsMainPenalty = true))

/-- The stage from which čl. 19 lets the consequence begin: the convicting judgment, final or not, for the lesser offences
(second sentence), the confirmed indictment for the others (first sentence). -/
def earliest (s : Situation) : Stage :=
  if LesserOffence s then .convictedNotFinal else .indictmentConfirmed

/-- Закон о средњем образовању и одгоју čl. 144 st. 1: 'Ако се покрене поступак против директора за кривична дјела из члана 117.
став (1), овог Закона или се налази у притвору или је затечен у извршењу кривичног дјела за које се може изрећи казна затвора у
трајању од најмање пет година, школски одбор је обавезан одмах да суспендира директора школе.' Text of 10/11, which no later act
changed; in force on the eighth day after 4. 7. 2011 (čl. 183). -/
def head144 : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25",
    article := "čl. 144 st. 1 (with čl. 117 st. 1)" }
  enacted := 20110712
  scope s := s.head = true ∧
    (ProceedingsOpen s ∨ s.inDetention = true ∨ (s.caughtInTheAct = true ∧ 5 ≤ s.maxYears))
  deontic := .duty fun _ c => c = .suspends

/-- Čl. 19, 'ako ovim zakonom nije drugačije određeno': čl. 140a st. 1 tač. a lets the court order the 'zabranu preduzimanja određenih
poslovnih aktivnosti ili službenih dužnosti'. Taken from the first module after the comparison. -/
def courtBanException : Exception Situation where
  source := {
    jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 140a st. 1 tač. a" }
  holds s := s.courtBan = true

/-- Without a court ban čl. 19 governs every case of its scope. -/
theorem not_banned {n : Norm Situation Conduct} {s : Situation} (he : n.exceptions = [courtBanException]) (hs : n.scope s)
    (hb : s.courtBan = false) : n.applies s :=
  ⟨hs, by
    rw [he]
    intro e hm
    cases List.mem_singleton.1 hm
    exact fun h => Bool.false_ne_true (hb.symm.trans h)⟩

/-- FBiH Zakon o krivičnom postupku čl. 19: 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu
ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice.
Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove
posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.'

Conditions: proceedings under this law (čl. 1) are open, and a rule attaches a restriction of rights to them; here the
cantonal rule, which takes from the person the right to do the work of the post. Detention
and being caught in the act are other grounds, so the case is one without them. Content: the restriction may not take effect
before `earliest`. The reservation 'ako ovim zakonom nije drugačije određeno' speaks of the criminal procedure law only,
whose own rule on work is the court's ban on official duties (`courtBanException`); it is no yielding to a cantonal law. -/
def zkp19 : Norm Situation Conduct where
  source := {
    jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 19" }
  enacted := 20030801
  exceptions := [courtBanException]
  scope s := s.federationCourt = true ∧ s.head = true ∧ ProceedingsOpen s ∧
    s.inDetention = false ∧ s.caughtInTheAct = false
  deontic := .duty fun s c => c = .suspends → (earliest s).rank ≤ s.stage.rank

/-- A head at liberty charged with teška tjelesna ozljeda; the indictment is confirmed, no judgment yet. -/
def witness : Situation :=
  { head := true, offence := .lifeAndLimb, maxYears := 5, fineAsMainPenalty := false, federationCourt := true,
    stage := .indictmentConfirmed, inDetention := false, caughtInTheAct := false, courtBan := false }

/-- Every case of the cantonal rule before the earliest day of čl. 19 is a collision, not only the witness. -/
theorem head_collides (s : Situation) (hc : head144.scope s) (hz : zkp19.scope s) (hn : s.courtBan = false)
    (h : s.stage.rank < (earliest s).rank) : Collide head144 zkp19 s :=
  ⟨Norm.applies_of_no_exceptions rfl hc, not_banned rfl hz hn,
    fun _ hb => Nat.not_le_of_lt h (hb.2 hb.1)⟩

/-- The witness is a head at liberty, indicted for an offence of čl. 117 st. 1 punishable by up to five years. Čl. 144 st. 1 has the school
board suspend the head at once; čl. 19 lets no such consequence begin before the convicting judgment. The laws belong to two legal
orders and neither yields. -/
theorem conflict : GenuineConflict head144 zkp19 :=
  ⟨witness,
    head_collides _ (by simp [zkp19, head144, witness, ProceedingsOpen, Listed, Stage.rank]) (by simp [zkp19, head144, witness, ProceedingsOpen, Listed, Stage.rank]) rfl (by decide),
    unsettled_of_order_ne (by simp [head144, zkp19]) (fun h => h) (fun h => h)⟩

/-- Čl. 144 st. 1 with 'најмање пет година' read as a condition of all three grounds. -/
def head144FiveForAll : Norm Situation Conduct :=
  { head144 with scope := fun s => head144.scope s ∧ 5 ≤ s.maxYears }

/-- Control: the conflict does not rest on which grounds the five years belong to. -/
theorem conflict_if_five_years_for_all : GenuineConflict head144FiveForAll zkp19 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [head144FiveForAll, zkp19, head144, witness, ProceedingsOpen, Listed, Stage.rank]),
      not_banned rfl (by simp [zkp19, head144, witness, ProceedingsOpen, Listed, Stage.rank]) rfl,
      fun _ hb => absurd (hb.2 hb.1) (by decide)⟩,
    unsettled_of_order_ne (by simp [head144FiveForAll, head144, zkp19]) (fun h => h) (fun h => h)⟩

/-- Control: once the day of čl. 19 has come, suspending meets both rules. So nothing collides for an offence punishable by more
than five years after the indictment is confirmed, nor for any offence after the convicting judgment. -/
theorem no_clash_from_earliest (s : Situation) (h : (earliest s).rank ≤ s.stage.rank) :
    ¬ Collide head144 zkp19 s :=
  fun hc => hc.2.2 .suspends ⟨rfl, fun _ => h⟩

end BihLaw.Findings.Bih2689CrossCheck
