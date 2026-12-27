import BihLaw.Defeasible

/-!
# BIH-3606, second formalization (MH-2522)

Written from the claim and the articles alone, with the rule of `docs/method/conflicts.md`, "A law that refers a matter to another law",
which every cross-check session reads. The state law on the High Judicial and Prosecutorial Council čl. 83 lets a judge take part,
outside working hours, in academic, teaching, scientific and other activities compatible with the office (st. 1), also for income
(st. 4). The law on the courts of Brčko District čl. 41 st. 3 forbids a judge any other function and "bilo koji drugi posao" during the
mandate. The state law covers the judges of Brčko (čl. 17 tač. 1, čl. 18 tač. i, čl. 26, 28).

What carries the result:

* **Compatible with the office** ("spojive") is for the Council to determine (čl. 85): an open term, taken as a hypothesis.
* **Paid teaching under a contract is "drugi posao".** Čl. 41 st. 3 names no exception. An activity that is no work and no function (an
  unpaid talk) does not collide: `no_conflict_if_no_work`.
* **Čl. 38 st. 1 of the law on courts** says the state law lays down the incompatibility of judges' duties. Read as an exception it would
  empty čl. 41 st. 3, which is a rule on nothing else; so it is not one here. The other reading: `no_conflict_if_reference_displaces`.
* **Čl. 93 of the state law** ends provisions of the laws "koji su na snazi" in Brčko that do not agree with it. It is of 1 June 2004 and
  speaks of the laws it found; the law on courts is of 2007. If it also ended later provisions, čl. 41 st. 3 would no longer
  be in force against čl. 83: `no_conflict_if_art93_reaches_later_laws`.
-/

namespace BihLaw.Findings.Bih3606CrossCheck

/-- A judge or prosecutor means to take up an activity. -/
structure Situation where
  /-- A judge (čl. 83 also covers prosecutors). -/
  judge : Bool
  /-- The judge sits in the Basic or the Appellate Court of Brčko District. -/
  courtOfBrcko : Bool
  /-- The mandate is running. -/
  inMandate : Bool
  /-- The activity takes place outside working hours. -/
  outsideWorkingHours : Bool
  /-- A kind of activity čl. 83 st. 1 speaks of: academic, teaching, scientific, professional, cultural or other. -/
  additionalActivity : Bool
  /-- It is a function or activity in a political party or a body linked to one (čl. 82 st. 2). -/
  partyActivity : Bool
  /-- It is membership of, or a contract with, an organisation that discriminates (čl. 82 st. 3). -/
  discriminatingOrganisation : Bool
  /-- It is work as an advocate or notary, or a seat on a management or supervisory board (čl. 82 st. 4). -/
  advocateNotaryOrBoard : Bool
  /-- It is another function in the public or private sector. -/
  otherFunction : Bool
  /-- That function is a public one (čl. 82 st. 5). -/
  publicFunction : Bool
  /-- It is work ("posao"), as under a contract for pay. -/
  work : Bool
  /-- Income from additional activities in the year, in percent of the yearly net salary, as čl. 84 counts it. -/
  incomePercent : Nat
  deriving Repr, DecidableEq

/-- What the judge does. -/
inductive Conduct where
  | takesPart
  | abstains
  deriving Repr, DecidableEq

def councilLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
    article }

def courtsLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)"
    article }

/-- "aktivnosti koje su spojive sa sudijskom ili tužilačkom funkcijom" (čl. 83 st. 1); the reverse of "nespojiva s njegovom funkcijom"
(čl. 82 st. 1). -/
def compatible : OpenTerm Situation :=
  { term := "spojive sa sudijskom ili tužilačkom funkcijom"
    source := councilLaw "čl. 83 st. 1"
    decidedBy := "Visoko sudsko i tužilačko vijeće Bosne i Hercegovine (čl. 85)"
    why := "The law gives no test of compatibility; the Council gives a binding opinion on the activity at hand." }

/-- Čl. 84 st. 1: "Naknada za dodatne aktivnosti sudije odnosno tužioca ne smije na godišnjem nivou preći ukupni iznos od 40% njegove
godišnje neto plaće sudije ili tužioca." -/
def overIncomeLimit : Exception Situation :=
  { source := councilLaw "čl. 84 st. 1"
    holds := fun s => 40 < s.incomePercent }

/-- Čl. 83 st. 1: "Sudija ili tužilac može, van radnog vremena, biti uključen u akademske, nastavne, naučne, stručne, kulturne i druge
aktivnosti koje su spojive sa sudijskom ili tužilačkom funkcijom i koje se ne mogu podvesti pod zabrane iz člana 82. ovog zakona." St. 4:
"Sudija ili tužilac može ostvariti prihod za vršenje dodatnih aktivnosti iz stava (1) ovog člana." The wording is of 63/23, in force
since 23 September 2023. Statut čl. 1 st. 4: "Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama
institucija Bosne i Hercegovine", so this norm stands above a law of the District. -/
def mayTakePart : Norm Situation Conduct :=
  { source := councilLaw "čl. 83 st. 1; čl. 83 st. 4"
    enacted := 20230923
    scope := fun s =>
      s.inMandate = true ∧ s.outsideWorkingHours = true ∧ s.additionalActivity = true ∧ compatible.Holds s ∧
      s.partyActivity = false ∧ s.discriminatingOrganisation = false ∧ s.advocateNotaryOrBoard = false ∧ s.publicFunction = false
    exceptions := [overIncomeLimit]
    outranks := fun src => src.jurisdiction = .brcko ∧ src.rank = .law
    deontic := .permission fun _ c => c = .takesPart }

/-- Čl. 41 st. 3: "Sudije ne mogu obavljati nikakvu drugu funkciju u javnom ili privatnom sektoru za vrijeme trajanja njihovog mandata,
niti obavljati bilo koji drugi posao." -/
def noOtherWork : Norm Situation Conduct :=
  { source := courtsLaw "čl. 41 st. 3"
    enacted := 20070717
    scope := fun s => s.judge = true ∧ s.courtOfBrcko = true ∧ s.inMandate = true ∧ (s.otherFunction = true ∨ s.work = true)
    deontic := .duty fun _ c => c = .abstains }

/-- A judge of the Basic Court of Brčko District teaches a course at a law faculty on Saturdays under a contract for a fee that is a tenth
of the yearly net salary, and holds no function there. -/
def witness : Situation :=
  { judge := true, courtOfBrcko := true, inMandate := true, outsideWorkingHours := true, additionalActivity := true
    partyActivity := false, discriminatingOrganisation := false, advocateNotaryOrBoard := false, otherFunction := false
    publicFunction := false, work := true, incomePercent := 10 }

theorem mayTakePart_applies (h : Determined [compatible] witness) : mayTakePart.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, h _ (by simp), rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [mayTakePart, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  show ¬ 40 < 10
  decide

theorem noOtherWork_applies : noOtherWork.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr rfl⟩

theorem unsettled : ¬ Settled mayTakePart noOtherWork ∧ ¬ Settled noOtherWork mayTakePart :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-3606.** Where the Council holds the teaching compatible with the office, the state law allows it to the judge of the witness
situation and the law of the District forbids it. Two legal orders, and no clause by which either gives way. -/
theorem conflict (h : Determined [compatible] witness) : GenuineConflict mayTakePart noOtherWork :=
  ⟨witness, ⟨mayTakePart_applies h, noOtherWork_applies, .takesPart, rfl, fun h => by cases h⟩, unsettled⟩

/-- The state law is the one to apply (Statut čl. 1 st. 4); the District's law is contrary to it where they collide. -/
theorem state_law_prevails (h : Determined [compatible] witness) : Prevails mayTakePart noOtherWork witness := by
  refine ⟨mayTakePart_applies h, noOtherWork_applies, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, noOtherWork, mayTakePart, councilLaw, courtsLaw])
  | posterior => exact absurd hp.1 (by simp [SameOrder, noOtherWork, mayTakePart, councilLaw, courtsLaw])
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, noOtherWork, mayTakePart, councilLaw, courtsLaw])
    · exact absurd h.1 (by simp [noOtherWork, courtsLaw])
    · exact h

/-- Control: an activity that is neither work nor a function is outside čl. 41 st. 3. -/
theorem no_conflict_if_no_work (s : Situation) (hf : s.otherFunction = false) (hw : s.work = false) :
    ¬ GenuineConflictAt mayTakePart noOtherWork s := by
  intro hg
  have h := hg.1.2.1.1.2.2.2
  rw [hf, hw] at h
  rcases h with h | h <;> cases h

/-- Control: čl. 38 st. 1 of the law on courts ("Odredbama Zakona o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine propisani su
… nespojivost dužnosti sudija s drugim dužnostima …") read to leave the whole matter to the state law. -/
def referredToStateLaw : Norm Situation Conduct :=
  { noOtherWork with exceptions := [{ source := courtsLaw "čl. 38 st. 1", holds := fun _ => True }] }

theorem no_conflict_if_reference_displaces : ¬ GenuineConflict mayTakePart referredToStateLaw := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self .., trivial⟩) hg

/-- Control: čl. 93 of the state law ("… one odredbe koje nisu u skladu s ovim zakonom prestaju da važe") read to end later provisions
too, wherever čl. 83 allows the activity. -/
def endedByStateLaw : Norm Situation Conduct :=
  { noOtherWork with exceptions := [{ source := councilLaw "čl. 93", holds := fun s => mayTakePart.applies s }] }

theorem no_conflict_if_art93_reaches_later_laws : ¬ GenuineConflict mayTakePart endedByStateLaw := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self .., hg.1.1⟩) hg

end BihLaw.Findings.Bih3606CrossCheck
