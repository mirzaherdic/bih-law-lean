import BihLaw.Defeasible

/-!
# BIH-3287, cross-check (MH-3934)

Second formalization, written without reading `BihLaw.Findings.Bih3287` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the whole of `corpus/fbih/zakon-o-zdravstvenoj-zastiti/` čl. 160 to 178 and
`corpus/fbih/pravilnik-o-uvjetima-za-obavljanje-privatne-prakse-grupne-privatne-prakse/` čl. 1 to 17 and 55 to 69.

* Rulebook čl. 58 st. 2 tač. 11: the application has with it "dokaz da nije u radnom odnosu, odnosno da ne obavlja drugu samostalnu
  djelatnost, odnosno dokaz o najavi prekida radnog odnosa". Čl. 61 st. 1: "Na osnovu podnijetog dokumentiranog zahtjeva …, a po
  provedenom postupku utvrđenom članom 60. ovog pravilnika, Ministarstvo donosi rješenje kojim se utvrđuje ispunjenost uvjeta prostora,
  opreme i kadra … ili donosi rješenje kojim se zahtjev odbija kao neosnovan."
* Law čl. 165 st. 1: the cantonal minister "rješenjem utvrđuje ispunjenost uslova za obavljanje privatne prakse iz čl. 162. i 164.";
  čl. 162 st. 1 tač. 6: "da nije u radnom odnosu, odnosno da ne obavlja drugu samostalnu djelatnost" (for the workers of čl. 164
  through its st. 2). Čl. 166: no work before the ruling.

**The main doubt.** Čl. 58 is a list of papers. Čl. 54 st. 1 of the rulebook says that private practitioners "moraju ispunjavati uvjete
kadra utvrđene članom 162. Zakona", and čl. 61 st. 1 has the ruling find just those 'uvjete … kadra' met; čl. 6 st. 1 has the Ministry judge
"saglasno odredbama Zakona, … i ovog pravilnika". On that reading the notice only completes the application, and the ruling
waits until the employment has ended or refuses: `no_conflict_if_law_judged`. Against it: the rulebook asks for no later proof of the end.
-/

namespace BihLaw.Findings.Bih3287CrossCheck

open BihLaw

/-- An application for private practice, as it stands on the day the Ministry decides. -/
structure Application where
  /-- a health worker of čl. 162 or čl. 164 of the law -/
  healthWorker : Bool
  /-- "u radnom odnosu", on the day of the ruling -/
  employed : Bool
  /-- "obavlja drugu samostalnu djelatnost" -/
  otherActivity : Bool
  /-- proof "o najavi prekida radnog odnosa" is with the application -/
  noticeProved : Bool
  /-- the other papers of čl. 58 are complete -/
  otherPapers : Bool
  /-- the procedure of čl. 60 is over and the commission found rooms, equipment and staff in order -/
  commissionFound : Bool
  /-- the other conditions of čl. 162 st. 1 (or 164 st. 2) are met -/
  otherConditions : Bool

/-- What the Ministry does on that day. -/
inductive Decision where
  | approve | refuse | wait
  deriving DecidableEq

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom",
    gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article := "čl. 58 st. 2 tač. 11; čl. 61 st. 1" }

/-- The papers of tač. 11: no employment and no other activity, or, for the employment alone, the notice of its end. -/
def item11 (a : Application) : Prop :=
  a.otherActivity = false ∧ (a.employed = false ∨ a.noticeProved = true)

/-- čl. 58 and 61 st. 1: on a documented application and after the procedure of čl. 60 the Ministry may find the conditions met. -/
def rulingOnPapers : Norm Application Decision :=
  { source := rulebookSource, enacted := 20140107,
    scope := fun a => a.healthWorker = true ∧ a.otherPapers = true ∧ item11 a ∧ a.commissionFound = true ∧ a.otherConditions = true,
    deontic := .permission fun _ d => d = .approve }

/-- čl. 165 st. 1 with čl. 162 st. 1 and 164 st. 2: the ruling finds the conditions of the law met, so it may be given only when they
are, tač. 6 among them. -/
def rulingOnConditions : Norm Application Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
                gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 162 st. 1 tač. 6; čl. 165 st. 1" },
    enacted := 20100810,
    scope := fun a => a.healthWorker = true,
    deontic := .duty fun a d => d = .approve → a.employed = false ∧ a.otherActivity = false ∧ a.otherConditions = true }

/-- A doctor still employed, with proof that the employment will end and everything else in order. -/
def witness : Application := ⟨true, true, false, true, true, true, true⟩

theorem collide : Collide rulingOnPapers rulingOnConditions witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨rfl, Or.inr rfl⟩, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .approve, rfl, fun h => by cases (h rfl).1⟩

/-- A doctor in employment applies with proof that the employment will end. The rulebook takes that paper in place of the proof that
there is no employment and has the Ministry rule on the papers; the law lets the ruling find the conditions met only when the doctor is
not employed. -/
theorem conflict : GenuineConflict rulingOnPapers rulingOnConditions :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails rulingOnConditions rulingOnPapers witness :=
  (superior_beats_posterior (a := rulingOnConditions) (b := rulingOnPapers) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- Nothing collides once the employment has ended by the day of the ruling. -/
theorem no_collision_if_ended (a : Application) (h : a.employed = false) : ¬ Collide rulingOnPapers rulingOnConditions a := by
  intro ⟨hp, _, d, _, hn⟩
  exact hn fun _ => ⟨h, hp.1.2.2.1.1, hp.1.2.2.2.2⟩

/-- The rulebook if its čl. 54 st. 1 ('uvjete kadra utvrđene članom 162. Zakona') and 6 st. 1 ('saglasno odredbama Zakona') have the Ministry judge tač. 6 of the law itself and the list of papers
only says what comes with the application. -/
def rulingJudgedByLaw : Norm Application Decision :=
  { rulingOnPapers with scope := fun a => rulingOnPapers.scope a ∧ a.employed = false }

theorem no_conflict_if_law_judged : ¬ GenuineConflict rulingJudgedByLaw rulingOnConditions := by
  intro ⟨a, ⟨hp, _, d, _, hn⟩, _⟩
  exact hn fun _ => ⟨hp.1.2, hp.1.1.2.2.1.1, hp.1.1.2.2.2.2⟩

end BihLaw.Findings.Bih3287CrossCheck
