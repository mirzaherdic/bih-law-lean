import BihLaw.Defeasible

/-!
# BIH-2361 (rejected): criteria for checking judges' property reports: published (Zakon o VSTV čl. 86b st. 7) vs confidential (čl. 86b st. 5)

Formalized in MH-1783.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (Službeni glasnik BiH 25/04 to 50/24), čl. 86b, added by 63/23:
* st. 7: 'Postupak provjere izvještaja zatvoren je za javnost, a kriteriji i rezultati provjere se objavljuju.'
* st. 5: 'U svrhu provjere izvještaja, Vijeće putem Odjela … donosi i redovno revidira kriterije rizika koji su povjerljive prirode. Kriteriji rizika predstavljaju okolnost ili
  skup okolnosti na osnovu kojih se određuju prioriteti za provođenje redovne provjere …, sačinjava raspored provjera, te provodi dodatna provjera.'

**The criteria of the check are more than the risk criteria.** St. 5 defines the risk criteria by their use: which reports are taken first, when, and which get an additional check. The act
has other criteria of the check:
* what a report is measured by: submitted in time and complete (st. 2 tač. a), 'srazmjernost podataka finansijskih priliva i odliva' (st. 2 tač. b), agreement with data collected later (tač. c);
* other grounds for an additional check, listed beside the risk criteria: a disproportion found in the regular check, random selection, missing data (čl. 86c st. 1 tač. a, c, e).

So st. 5 is the special rule for one kind of criterion and st. 7 the general one. They stand in one article of one date, with no clause on priority: *lex specialis* settles the pair (`settled`),
and st. 7 keeps its content for the other criteria (`other_criteria_published`).

**Reading not taken**: that 'kriteriji provjere' are the risk criteria and nothing else. Then the two conditions are the same and the pair would be a genuine conflict
(`conflict_if_only_risk_criteria`). It leaves the measures of st. 2 out of the words 'kriteriji provjere', and makes one paragraph publish what another of the same article keeps confidential.

'Povjerljive prirode' is read as a ban on publishing, the reading that favours a conflict.
-/

namespace BihLaw.Findings.Bih2361

open BihLaw

/-- A criterion used in checking the reports. -/
inductive Criterion where
  /-- in time and complete (čl. 86b st. 2 tač. a) -/
  | formal
  /-- proportion of inflows and outflows (čl. 86b st. 2 tač. b, čl. 86c st. 1 tač. a) -/
  | proportion
  /-- agreement with the data collected later (čl. 86b st. 2 tač. c) -/
  | agreement
  /-- random selection (čl. 86c st. 1 tač. c) -/
  | random
  /-- a risk criterion (čl. 86b st. 5, čl. 86c st. 1 tač. b) -/
  | risk
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- St. 7 (quoted above). Condition: a criterion of the check (the situation type). Compliant: it is published (`true`). -/
def published : Norm Criterion Bool :=
  { source := law "čl. 86b st. 7"
    scope := fun _ => True
    deontic := .duty fun _ c => c = true }

/-- St. 5 (quoted above). Condition: a risk criterion. Compliant: it is not published. -/
def confidential : Norm Criterion Bool :=
  { source := law "čl. 86b st. 5"
    scope := fun k => k = .risk
    deontic := .duty fun _ c => c = false }

/-- The literal collision, on a risk criterion. -/
theorem collide : Collide confidential published .risk :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun c ⟨h1, h2⟩ => Bool.noConfusion ((show c = false from h1).symm.trans (show c = true from h2))⟩

/-- St. 5 is the special rule and prevails. -/
theorem settled : Settled confidential published :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, .proportion, trivial, fun h => by cases h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict confidential published :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Control: for the other criteria st. 5 is silent and st. 7 has them published. -/
theorem other_criteria_published (k : Criterion) (h : k ≠ .risk) : published.applies k ∧ ¬ confidential.applies k :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, fun hc => h hc.1⟩

/-- St. 7 on the reading not taken: its criteria are the risk criteria only. -/
def publishedRiskOnly : Norm Criterion Bool :=
  { published with scope := fun k => k = .risk }

/-- Control, the reading not taken: equal conditions, no rule decides. -/
theorem conflict_if_only_risk_criteria : GenuineConflict confidential publishedRiskOnly :=
  ⟨.risk, ⟨collide.1, Norm.applies_of_no_exceptions rfl rfl, collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2361
