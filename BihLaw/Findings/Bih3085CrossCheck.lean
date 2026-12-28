import BihLaw.Defeasible

/-!
# BIH-3085, second formalization (MH-2770)

Written from the claim and the articles alone.

The cantonal law lets a fire service take on as a trainee only a person who is not older than 25; the state law forbids
leaving a person out of employment because of age. The conduct judged is the service's decision on one applicant. How a
younger applicant in a similar situation is treated is a fact of the situation, because čl. 3 st. 1 measures
discrimination against how others are treated.
-/

namespace BihLaw.Findings.Bih3085CrossCheck

/-- An application for a traineeship (pripravnički staž) with a civil protection body in Srednjobosanski kanton. -/
structure Situation where
  /-- The body is the Kantonalna uprava za civilnu zaštitu or a municipal civil protection service (čl. 108 st. 1). -/
  civilProtectionBody : Bool
  /-- "Ako u svome sastavu imaju profesionalnu vatrogasnu jedinicu" (čl. 108 st. 1). -/
  hasProfessionalUnit : Bool
  /-- The applicant asks to be taken on as "vatrogasac pripravnik". -/
  asTrainee : Bool
  /-- The applicant meets čl. 105 st. 2: the general conditions, the technical schooling (a), fitness (b), no criminal
  proceedings or listed conviction (c). -/
  meets105 : Bool
  /-- Completed years of age. -/
  age : Nat
  /-- A trainee's place is free for the applicant. -/
  placeFree : Bool
  /-- An applicant not older than 25 who meets the same conditions of čl. 105 st. 2 is taken on: the "sličnim
  situacijama" of the state law's čl. 3 st. 1. -/
  youngerTaken : Bool
  deriving Repr, DecidableEq

/-- What the body decides on the applicant. -/
structure Conduct where
  takenOn : Bool
  deriving Repr, DecidableEq

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 15/12"
    article := "čl. 108 st. 2; čl. 157 tač. p" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1 and 2; čl. 3 st. 1; čl. 6 st. 1 tač. a" }

/-- Čl. 108 st. 2: "Za vatrogasca pripravnika može se primiti lice koje ispunjava uvjete iz stava (2) člana 105. ovoga
zakona i koje nije starije od 25 godina života." 'Može se primiti' states who may be taken on, so whoever does not fit may
not be: čl. 157 tač. p fines the head of the body "ako za vatrogasca pripravnika primi lice koje ne ispunjava uvjete iz
stava (2) člana 108." The bodies are those of st. 1. No exception is written, and čl. 105, which has no age limit, is on
employment as a firefighter and not as a trainee. Whether 'stariji od 25' begins the day after the 25th birthday or at 26 is left
aside: `25 < age` in completed years is over the limit on both readings. In force 15. 12. 2012 (čl. 165). -/
def ageLimit : Norm Situation Conduct :=
  { source := cantonSource
    enacted := 20121215
    scope := fun s => s.civilProtectionBody = true ∧ s.hasProfessionalUnit = true ∧ s.asTrainee = true
    deontic := .duty fun s c => s.meets105 = false ∨ 25 < s.age → c.takenOn = false }

/-- Čl. 5, first sentence: "Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na nepovoljno
razlikovanje ili različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti." -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { banSource with article := "čl. 5" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether the reasons of the age limit are objective and reasonable is a judgment the text does not make" }

/-- Čl. 5, second sentence with tač. a: "legitiman cilj", "razuman odnos proporcionalnosti", and "privremenih posebnih
mjera", among others for "omladina". The cantonal limit is permanent and names no such aim, but whether it is such a
measure is left to the court. -/
def youthMeasure : OpenTerm Situation :=
  { term := "proizilaze iz provođenja ili donošenja privremenih posebnih mjera"
    source := { banSource with article := "čl. 5 tač. a" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether the limit makes up for a disadvantage of the young, for a legitimate aim and in proportion, is a judgment" }

/-- Čl. 5, second sentence with tač. b: "zbog prirode konkretnih profesionalnih aktivnosti … takvo obilježje predstavlja
stvarni i određujući uslov u pogledu izbora zvanja", with a legitimate aim and in proportion. -/
def occupationalRequirement : OpenTerm Situation :=
  { term := "stvarni i određujući uslov u pogledu izbora zvanja"
    source := { banSource with article := "čl. 5 tač. b" }
    decidedBy := "the court in proceedings for protection from discrimination (čl. 12)"
    why := "whether being 25 or younger is a real and determining condition of a firefighter's traineeship is a judgment" }

def exceptionOf (t : OpenTerm Situation) : Exception Situation :=
  { source := t.source, holds := fun s => t.Holds s }

/-- Čl. 2 st. 1: "svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … na
osnovu … starosna dob"; čl. 3 st. 1: a person put "u nepovoljniji položaj za razliku od nekog drugog lica … u sličnim
situacijama"; čl. 2 st. 2: the ban binds "sve javne organe"; čl. 6 st. 1: "svih javnih tijela na nivou … kantona …,
općinskih institucija", tač. a: "zapošljavanja, …, uključujući pristup zaposlenju, zanimanju" (tač. e adds training). So it
binds the body in every situation of the type. An applicant over 25 who meets the same conditions, for whom there is a place,
is left out because of age when the younger one is taken on. The other items of čl. 5 (c religion, d retirement age, e
citizenship, f disability, g family, h churches) are on other matters. `enacted` is the day 66/16
(čl. 1, 'starosna dob') entered into force, 14. 9. 2016; no rule used here depends on it. Čl. 24 st. 1 ("u postupcima po ovom zakonu") names the state law as the one applied in
proceedings under it; across legal orders that settles nothing, and it is no clause by which the cantonal law gives way. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20160914
    scope := fun _ => True
    exceptions := [exceptionOf justified, exceptionOf youthMeasure, exceptionOf occupationalRequirement]
    deontic := .duty fun s c =>
      25 < s.age → s.meets105 = true → s.placeFree = true → s.youngerTaken = true → c.takenOn = true }

/-- A municipal service with a professional unit has a free trainee's place; an applicant of 30 with the schooling and
fitness of čl. 105 st. 2 asks for it, and an applicant of 22 with the same qualifications is taken on. -/
def witness : Situation :=
  { civilProtectionBody := true, hasProfessionalUnit := true, asTrainee := true, meets105 := true, age := 30
    placeFree := true, youngerTaken := true }

/-- **BIH-3085**, if a court finds none of the grounds of čl. 5 in this case. The service may not take the applicant of 30 on
(čl. 108 st. 2, with a fine in čl. 157 tač. p), and may not leave that applicant out because of age (čl. 2, 3, 6). -/
theorem conflict (hj : ¬ justified.Holds witness) (hy : ¬ youthMeasure.Holds witness)
    (ho : ¬ occupationalRequirement.Holds witness) : GenuineConflict ageLimit ban := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_of_order_ne (show Jurisdiction.canton "Srednjobosanski" ≠ .state by decide) id id⟩
  · intro e he
    simp only [ban, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact hj
    · exact hy
    · exact ho
  · intro c hc
    have h1 : c.takenOn = false := hc.1 (Or.inr (by decide))
    have h2 : c.takenOn = true := hc.2 (by decide) rfl rfl rfl
    rw [h1] at h2; cases h2

/-- Control: if a court finds any one of the three grounds of čl. 5, nothing collides in that situation. -/
theorem no_collision_if_article5 (s : Situation)
    (h : justified.Holds s ∨ youthMeasure.Holds s ∨ occupationalRequirement.Holds s) :
    ¬ GenuineConflictAt ageLimit ban s := by
  refine not_genuine_of_defeated (Or.inr ?_)
  rcases h with h | h | h
  · exact ⟨exceptionOf justified, by simp [ban], h⟩
  · exact ⟨exceptionOf youthMeasure, by simp [ban], h⟩
  · exact ⟨exceptionOf occupationalRequirement, by simp [ban], h⟩

/-- Control: an applicant of 25 or younger meets no collision. -/
theorem no_conflict_within_limit (s : Situation) (h : s.age ≤ 25) : ¬ GenuineConflictAt ageLimit ban s := by
  intro hg
  exact hg.1.2.2 ⟨false⟩ ⟨fun _ => rfl, fun h' => absurd h' (Nat.not_lt.mpr h)⟩

/-- Control: where no younger applicant in a similar situation is taken on, leaving the applicant out honours both texts as
modelled. The words 'bi mogla biti dovedena' (čl. 3 st. 1) may need no actual comparator; the witness has one. -/
theorem no_conflict_without_comparator (s : Situation) (h : s.youngerTaken = false) :
    ¬ GenuineConflictAt ageLimit ban s := by
  intro hg
  refine hg.1.2.2 ⟨false⟩ ⟨fun _ => rfl, ?_⟩
  intro _ _ _ h'
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3085CrossCheck
