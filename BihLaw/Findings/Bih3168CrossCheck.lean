import BihLaw.Defeasible

/-!
# BIH-3168, second formalization (MH-2399)

Written from the claim and the articles alone. Čl. 38 of the labour law of the institutions of BiH gives a mother half-time
work without a condition about the father, and the father only while the mother works full time; otherwise the employer may
refuse him. The state law on the prohibition of discrimination forbids different treatment by sex in working conditions and,
in proceedings under it, applies over laws not in line with it (čl. 24 st. 1).

Dates: čl. 38 was replaced as a whole by 88/23 čl. 1 (published 29. 12. 2023, in force on the eighth day, 6. 1. 2024; read
on the act's page of sluzbenilist.ba), so the labour law is the later one.
-/

namespace BihLaw.Findings.Bih3168CrossCheck

/-- An employee of an institution of BiH, the father of a child, asks to work half of full time. -/
structure Situation where
  /-- "zaposlenik" under čl. 1 and 2 of the labour law (also a civil servant, čl. 1 st. 3). -/
  employee : Bool
  /-- He is the child's father. -/
  father : Bool
  /-- The maternity leave is over ("Nakon isteka porođajnog odsustva"). -/
  maternityLeaveOver : Bool
  childAgeMonths : Nat
  /-- "za blizance, treće i svako sljedeće dijete". -/
  twinsOrThirdChild : Bool
  /-- "žena za to vrijeme radi u punom radnom vremenu" (st. 2). -/
  motherWorksFullTime : Bool
  /-- A doctor found that the child, under three, needs more care (st. 3): then both parents have the right. -/
  increasedCare : Bool
  /-- The refusal is judged in a lawsuit under čl. 12 of the discrimination law ("u postupcima po ovom zakonu"). -/
  discriminationLawsuit : Bool
  /-- The measure is one of those listed in čl. 5 tač. a to h (a temporary special measure, family relations, …). -/
  listedMeasure : Bool
  deriving Repr, DecidableEq

/-- What the employer does with the request. -/
structure Conduct where
  refuses : Bool
  deriving Repr, DecidableEq

def labourSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23"
    article := "čl. 38 st. 1, 2" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1, 2; čl. 6 st. 1 tač. a; čl. 24 st. 1" }

/-- The child's age for which st. 1 gives the right: under one year, for twins, a third and each further child under two.
('najmanje do jedne godine života' is read as the least the right covers.) -/
def ChildInAge (s : Situation) : Prop :=
  s.childAgeMonths < 12 ∨ (s.twinsOrThirdChild = true ∧ s.childAgeMonths < 24)

/-- St. 3: "Žena s djetetom ili zaposlenik - otac djeteta imaju pravo da rade polovinu punog radnog vremena dok dijete ne
navrši tri godine ako mu je, prema nalazu ovlaštenog doktora medicine, potrebna pojačana njega." -/
def increasedCareException : Exception Situation :=
  { source := { labourSource with article := "čl. 38 st. 3" }
    holds := fun s => s.increasedCare = true ∧ s.childAgeMonths < 36 }

/-- St. 2: "Pravo iz stava 1. ovog člana može koristiti i zaposlenik - otac djeteta ako žena za to vrijeme radi u punom
radnom vremenu …". Where she does not, he has no right, and the employer may refuse. -/
def mayRefuseFather : Norm Situation Conduct :=
  { source := labourSource
    enacted := 20240106
    scope := fun s => s.employee = true ∧ s.father = true ∧ s.maternityLeaveOver = true ∧ ChildInAge s ∧
      s.motherWorksFullTime = false
    exceptions := [increasedCareException]
    deontic := .permission fun _ c => c.refuses = true }

/-- Čl. 5: "Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno razlikovanje ili
različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti." -/
def justified : OpenTerm Situation :=
  { term := "ako su zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court deciding the lawsuit for protection from discrimination (čl. 12)"
    why := "the law gives no test for when a reason for a difference is objective and reasonable" }

/-- Čl. 5, second sentence: "kada se njima ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti". -/
def proportionate : OpenTerm Situation :=
  { term := "kada se njima ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court deciding the lawsuit for protection from discrimination (čl. 12)"
    why := "a weighing of the aim against the means" }

def justifiedException : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => justified.Holds s }

/-- A listed measure (tač. a to h) that also has a legitimate aim and is in proportion. -/
def listedException : Exception Situation :=
  { source := { banSource with article := "čl. 5 tač. a–h" }
    holds := fun s => s.listedMeasure = true ∧ proportionate.Holds s }

/-- Čl. 2 st. 1: discrimination is "svako različito postupanje … utemeljeno na stvarnim ili pretpostavljenim osnovama …
spola"; st. 2: the ban binds "sve javne organe kao i … sva fizička ili pravna lica … a naročito: zaposlenja"; čl. 6 st. 1
tač. a: "zapošljavanja, rada i radnih uslova". A mother with a child of that age has the right whatever the father does
(labour law čl. 38 st. 1), so refusing the father because the mother does not work full time treats him worse as a man.
Čl. 24 st. 1: "U slučaju neusaglašenosti drugih zakona s ovim zakonom u postupcima po ovom zakonu, primjenjivat će se ovaj
zakon": `overrides`, and only in such proceedings, so the lawsuit is a condition. In force 5. 8. 2009. -/
def equalTreatment : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun s => s.employee = true ∧ s.father = true ∧ s.maternityLeaveOver = true ∧ ChildInAge s ∧
      s.discriminationLawsuit = true
    exceptions := [justifiedException, listedException]
    overrides := fun src => src.act ≠ banSource.act
    deontic := .duty fun _ c => c.refuses = false }

/-- A father employed in an institution of BiH; the child is six months old, the mother ended her maternity leave early and
works part time. The institution refuses him half-time work, and he sues under čl. 12. -/
def witness : Situation :=
  { employee := true, father := true, maternityLeaveOver := true, childAgeMonths := 6, twinsOrThirdChild := false
    motherWorksFullTime := false, increasedCare := false, discriminationLawsuit := true, listedMeasure := false }

/-- The later law points one way, the clause of čl. 24 st. 1 the other. -/
theorem unsettled : ¬ Settled mayRefuseFather equalTreatment ∧ ¬ Settled equalTreatment mayRefuseFather :=
  ⟨fun h => h.2 .express (Or.inr ⟨show labourSource.act ≠ banSource.act by decide, rfl, rfl⟩),
   fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- **BIH-3168.** If the court finds no objective and reasonable justification for the difference, čl. 38 st. 2 allows the
refusal that čl. 2 and 6 forbid. The labour law is later, the discrimination law has the clause for its proceedings. -/
theorem conflict (hj : ¬ justified.Holds witness) : GenuineConflict mayRefuseFather equalTreatment := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, Or.inl (by decide), rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, Or.inl (by decide), rfl⟩, ?_⟩,
    ⟨true⟩, rfl, ?_⟩, unsettled⟩
  · intro e he
    cases he with
    | head => intro h; exact absurd h.1 (show ¬ (false = true) by decide)
    | tail _ h => cases h
  · intro e he
    cases he with
    | head => exact hj
    | tail _ he =>
      cases he with
      | head => intro h; exact absurd h.1 (show ¬ (false = true) by decide)
      | tail _ h => cases h
  · intro h; exact absurd h (show ¬ (true = false) by decide)

/-- Control: if the difference is justified, nothing collides. -/
theorem no_conflict_if_justified (s : Situation) (h : justified.Holds s) :
    ¬ GenuineConflictAt mayRefuseFather equalTreatment s :=
  not_genuine_of_defeated (Or.inr ⟨justifiedException, List.Mem.head _, h⟩)

/-- Control: while the mother works full time the father has the right too. -/
theorem no_conflict_if_mother_full_time (s : Situation) (h : s.motherWorksFullTime = true) :
    ¬ GenuineConflictAt mayRefuseFather equalTreatment s := by
  intro hg
  have h' : s.motherWorksFullTime = false := hg.1.1.1.2.2.2.2
  rw [h] at h'; cases h'

/-- Control: if čl. 24 st. 1 did not reach a law made after it, the later labour law would prevail. -/
theorem settled_if_clause_not_prospective :
    Settled mayRefuseFather { equalTreatment with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness with motherWorksFullTime := true } ⟨rfl, rfl, rfl, Or.inl (by decide), rfl⟩
    exact absurd h.2.2.2.2 (show ¬ (true = false) by decide)
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20240106 < 20090805) by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (show ¬ Rank.Above .law .law by decide)
    · exact absurd h (show ¬ (Rank.law = .constitution) by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih3168CrossCheck
