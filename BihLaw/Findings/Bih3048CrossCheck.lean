import BihLaw.Defeasible

/-!
# BIH-3048, cross-check (MH-2765)

FBiH Zakon o zaštiti od požara i vatrogastvu čl. 108 (firefighter trainees not older than 25) against the state
Zakon o zabrani diskriminacije čl. 2, 3 and 6 (no different treatment by age in access to employment). Written from
the corpus text and the claim only, before the first module was opened.

Two candidates apply to one body. That is the smallest model in which "different treatment" and "a similar situation"
(čl. 3 st. 1) can be written as the article has them, and in which taking nobody can be told from equal treatment.
-/

namespace BihLaw.Findings.Bih3048CrossCheck

/-- Who decides on the application. -/
inductive Employer where
  /-- 'Organi uprave civilne zaštite kantona, općine i grada' (čl. 108 st. 1). -/
  | cantonCivilProtection
  | municipalityCivilProtection
  | cityCivilProtection
  /-- Any other body, legal or natural person. -/
  | other
  deriving DecidableEq

/-- A person who applies. -/
structure Candidate where
  /-- Age in completed years. -/
  age : Nat
  /-- Meets the general conditions of the laws named in čl. 104 and the special ones of čl. 105 st. 2: schooling of
  the technical kind, 'psihofizički i zdravstveno sposoban' (found by a health institution, st. 4), no criminal
  proceedings and no conviction of the kinds named. None of them is an age limit. -/
  meets105 : Bool

structure Situation where
  employer : Employer
  /-- The places are for 'vatrogasac pripravnik', taken into employment (čl. 108 st. 1 to 3). -/
  firefighterTrainee : Bool
  /-- The matter is access to employment or an occupation (state law čl. 6 st. 1 tač. a). -/
  accessToEmployment : Bool
  /-- Free places. -/
  places : Nat
  first : Candidate
  second : Candidate
  /-- Something other than age sets the two apart for these places (results, schooling, order of ranking, …). -/
  otherDifference : Bool

/-- The decision: who is taken on. -/
structure Decision where
  first : Bool
  second : Bool

/-- čl. 108 st. 2: 'ispunjava uslove iz člana 105. stav 2. ovog zakona i koje nije starije od 25 godina života'. -/
def Eligible (c : Candidate) : Prop := c.meets105 = true ∧ c.age ≤ 25

/-- One of the bodies of čl. 108 st. 1. -/
def CivilProtectionBody (e : Employer) : Prop :=
  e = .cantonCivilProtection ∨ e = .municipalityCivilProtection ∨ e = .cityCivilProtection

def fireLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu"
    gazette := "Službene novine Federacije BiH 64/09, 77/25", article }

def discriminationLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16", article }

/-- FBiH čl. 108 st. 1: 'Organi uprave civilne zaštite kantona, općine i grada dužni su primati vatrogasce pripravnike
na pripravnički staž, na period od šest mjeseci.' St. 2: 'Za vatrogasca pripravnika može se primiti lice koje
ispunjava uslove iz člana 105. stav 2. ovog zakona i koje nije starije od 25 godina života.'

Scope: one of the three bodies, a trainee firefighter's place that is free, and somebody who may be taken. Compliance:
some eligible candidate is taken (st. 1), and nobody who is not eligible (st. 2). That st. 2 forbids and does not only
permit is said by čl. 168 st. 1 tač. 16, which fines the head of the body 'ako za vatrogasca pripravnika primi lice
koje ne ispunjava uslove iz člana 108. stav 2. ovog zakona'. The act has no exception from the age limit.
64/09 was published on 12 October 2009; 77/25 did not touch čl. 108. The article has no clause that gives way to
another law. -/
def ageLimit : Norm Situation Decision :=
  { source := fireLaw "čl. 108 st. 1 i 2, čl. 168 st. 1 tač. 16"
    enacted := 20091020
    scope := fun s => CivilProtectionBody s.employer ∧ s.firefighterTrainee = true ∧ 0 < s.places ∧
      (Eligible s.first ∨ Eligible s.second)
    deontic := .duty fun s d =>
      ((d.first = true ∧ Eligible s.first) ∨ (d.second = true ∧ Eligible s.second)) ∧
      (d.first = true → Eligible s.first) ∧ (d.second = true → Eligible s.second) }

/-- State čl. 5, first sentence: 'Zakonske mjere i radnje neće se smatrati diskriminacijskim kada se svode na
nepovoljno razlikovanje ili različito postupanje ako su zasnovane na objektivnoj i razumnoj opravdanosti.' -/
def justified : OpenTerm Situation :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := discriminationLaw "čl. 5"
    decidedBy := "the court in the proceedings of čl. 12, or the Ombudsmen in an opinion"
    why := "The law gives no test for when a difference is objectively and reasonably justified, and the fire law gives no reason for its age limit." }

/-- State čl. 5, second sentence, lead-in: the condition every item a) to h) shares. -/
def proportionate : OpenTerm Situation :=
  { term := "kada se njima ostvaruje legitiman cilj i ako postoji razuman odnos proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati"
    source := discriminationLaw "čl. 5"
    decidedBy := "the court in the proceedings of čl. 12, or the Ombudsmen in an opinion"
    why := "Whether an aim is legitimate and the means are in reasonable proportion to it is a weighing the law leaves to whoever applies it." }

/-- State čl. 5 tač. a: temporary special measures, among others for 'omladina'. -/
def specialMeasure : OpenTerm Situation :=
  { term := "privremenih posebnih mjera osmišljenih bilo da se spriječe ili nadoknade štete koje lica trpe"
    source := discriminationLaw "čl. 5 tač. a"
    decidedBy := "the court in the proceedings of čl. 12, or the Ombudsmen in an opinion"
    why := "The fire law does not call its limit temporary or a measure for young people, and does not say what it is for." }

/-- State čl. 5 tač. b: a characteristic that is a genuine and determining occupational requirement. -/
def occupational : OpenTerm Situation :=
  { term := "zbog prirode konkretnih profesionalnih aktivnosti koje su u pitanju ili konteksta u kojem se izvršavaju, takvo obilježje predstavlja stvarni i određujući uslov u pogledu izbora zvanja"
    source := discriminationLaw "čl. 5 tač. b"
    decidedBy := "the court in the proceedings of čl. 12, or the Ombudsmen in an opinion"
    why := "Whether age as such, beside the health and fitness that are examined, is a determining requirement for a trainee firefighter depends on facts and a weighing the law does not settle." }

/-- čl. 5, first sentence, as an exception. -/
def exJustified : Exception Situation :=
  { source := discriminationLaw "čl. 5", holds := fun s => justified.Holds s }

/-- čl. 5 tač. a with the lead-in. -/
def exSpecial : Exception Situation :=
  { source := discriminationLaw "čl. 5 tač. a"
    holds := fun s => proportionate.Holds s ∧ specialMeasure.Holds s }

/-- čl. 5 tač. b with the lead-in. -/
def exOccupational : Exception Situation :=
  { source := discriminationLaw "čl. 5 tač. b"
    holds := fun s => proportionate.Holds s ∧ occupational.Holds s }

/-- Nothing but age can explain that one is taken and the other is not: both meet the conditions of čl. 105 st. 2,
nothing else sets them apart, and there is a place for each ('u sličnim situacijama', čl. 3 st. 1). -/
def OnlyAge (s : Situation) : Prop :=
  s.first.meets105 = true ∧ s.second.meets105 = true ∧ s.otherDifference = false ∧ 2 ≤ s.places

/-- State čl. 2 st. 1: 'Diskriminacijom će se … smatrati svako različito postupanje uključujući svako isključivanje,
ograničavanje ili davanje prednosti utemeljeno na stvarnim ili pretpostavljenim osnovama … na osnovu njihove …
starosna dob …'. Čl. 2 st. 2: 'Zabrana diskriminacije primjenjuje se na sve javne organe kao i na sva fizička ili pravna
lica …'. Čl. 3 st. 1: 'svako različito postupanje po osnovama određenim članom 2. … kada je neko lice … dovedena u
nepovoljniji položaj za razliku od nekog drugog lica … u sličnim situacijama'. Čl. 6 st. 1 tač. a: 'zapošljavanja, rada i
radnih uslova, uključujući pristup zaposlenju, zanimanju …', for 'svih javnih tijela na nivou … entiteta, kantona …,
općinskih institucija i tijela … svih pravnih i fizičkih lica'.

Scope: any employer, access to employment, two applicants of different age. Compliance: where only age sets them apart,
both are taken or neither is. Exceptions: čl. 5, first sentence, and tač. a and b with their common lead-in. The other
items cannot reach the case: c and h are about religion (h also about organisations with a doctrine), d about the age for
the end of employment and for retirement, e about citizenship, f about disabled persons, g about family relations.

Čl. 24 st. 1 ('u postupcima po ovom zakonu, primjenjivat će se ovaj zakon') speaks of proceedings under the law, not of
the body's decision, and `overrides` works only inside one legal order; it is left out. Čl. 24 st. 2 orders the other laws
to be aligned and names no prevailing norm. 59/09 was published on 28 July 2009, in force on the eighth day (čl. 25). -/
def equalTreatment : Norm Situation Decision :=
  { source := discriminationLaw "čl. 2, čl. 3 st. 1, čl. 6 st. 1 tač. a, čl. 5"
    enacted := 20090805
    scope := fun s => s.accessToEmployment = true ∧ s.first.age ≠ s.second.age
    exceptions := [exJustified, exSpecial, exOccupational]
    deontic := .duty fun s d => OnlyAge s → d.first = d.second }

/-- A cantonal civil protection administration has two free places for trainee firefighters. Two persons apply, aged 24
and 30, both found fit by the health institution and equal in everything else. -/
def witness : Situation :=
  { employer := .cantonCivilProtection, firefighterTrainee := true, accessToEmployment := true, places := 2
    first := { age := 24, meets105 := true }, second := { age := 30, meets105 := true }, otherDifference := false }

/-- The three exceptions of čl. 5 do not hold in `s`. -/
def NoExcuse (s : Situation) : Prop :=
  ¬ justified.Holds s ∧ ¬ (proportionate.Holds s ∧ specialMeasure.Holds s) ∧
    ¬ (proportionate.Holds s ∧ occupational.Holds s)

theorem unsettled : ¬ Settled ageLimit equalTreatment ∧ ¬ Settled equalTreatment ageLimit :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem equalTreatment_applies (h : NoExcuse witness) : equalTreatment.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h.1
  · exact h.2.1
  · exact h.2.2

theorem ageLimit_applies : ageLimit.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, by decide, Or.inl ⟨rfl, by decide⟩⟩

/-- **The conflict.** In `witness` the body must take the applicant of 24, because it must take trainees and that person
is the only one it may take (čl. 108 st. 1 and 2), and may not take the one of 30. Both meet every other condition and
there is a place for each, so only age sets them apart, and the state law asks for the same decision on both. No decision
does both. This holds if the age limit is not excused under čl. 5 (`NoExcuse`), which a court decides. The norms are of
different legal orders and neither gives way, so nothing settles the pair. -/
theorem conflict (h : NoExcuse witness) : GenuineConflict ageLimit equalTreatment := by
  refine ⟨witness, ⟨ageLimit_applies, equalTreatment_applies h, ?_⟩, unsettled⟩
  intro d ⟨⟨htaken, _, hsecond⟩, heq⟩
  have he : d.first = d.second := heq ⟨rfl, rfl, rfl, by decide⟩
  have h30 : ¬ Eligible witness.second := fun h => absurd h.2 (by decide)
  rcases htaken with ⟨h1, _⟩ | ⟨_, h2⟩
  · exact h30 (hsecond (he ▸ h1))
  · exact h30 h2

/-- Control: if the limit is objectively and reasonably justified, nothing collides, in any situation. -/
theorem no_collision_if_justified (s : Situation) (h : justified.Holds s) : ¬ Collide ageLimit equalTreatment s :=
  not_collide_of_defeated_right ⟨exJustified, by simp [equalTreatment], h⟩

/-- Control: nor if age is a determining occupational requirement in proportion to a legitimate aim. -/
theorem no_collision_if_occupational (s : Situation) (hp : proportionate.Holds s) (h : occupational.Holds s) :
    ¬ Collide ageLimit equalTreatment s :=
  not_collide_of_defeated_right ⟨exOccupational, by simp [equalTreatment], hp, h⟩

/-- Control: the collision needs somebody over 25. Two eligible applicants of different ages can both be taken. -/
theorem no_collision_if_both_eligible (s : Situation) (h1 : Eligible s.first) (h2 : Eligible s.second) :
    ¬ Collide ageLimit equalTreatment s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨true, true⟩ ⟨⟨Or.inl ⟨rfl, h1⟩, fun _ => h1, fun _ => h2⟩, fun _ => rfl⟩

/-- Control: čl. 108 st. 2 alone, without the duty of st. 1 to take trainees, could be kept together with equal
treatment by taking nobody. The conflict of duties needs st. 1. -/
theorem taking_nobody_keeps_st2_and_equality (s : Situation) :
    ∃ d : Decision, (d.first = true → Eligible s.first) ∧ (d.second = true → Eligible s.second) ∧
      (OnlyAge s → d.first = d.second) :=
  ⟨⟨false, false⟩, (fun h => by cases h), (fun h => by cases h), fun _ => rfl⟩

/-! ## Added after the comparison with the first module

The first module fills one place and makes the older candidate the better one; this one has a place for each of two equal
candidates. The fire law does the same to the older candidate in both. -/

/-- Whatever the number of places and whoever is better: if the first candidate is over 25, the fire law is kept only by
taking the second and refusing the first. So it also forces the choice the first module calls unequal. -/
theorem only_the_younger_is_taken (s : Situation) (d : Decision) (hage : 25 < s.first.age)
    (h : ((d.first = true ∧ Eligible s.first) ∨ (d.second = true ∧ Eligible s.second)) ∧
      (d.first = true → Eligible s.first) ∧ (d.second = true → Eligible s.second)) :
    d.first = false ∧ d.second = true := by
  have hn : ¬ Eligible s.first := fun e => Nat.not_lt.2 e.2 hage
  refine ⟨?_, ?_⟩
  · cases hd : d.first with
    | false => rfl
    | true => exact absurd (h.2.1 hd) hn
  · rcases h.1 with ⟨_, e⟩ | ⟨h2, _⟩
    · exact absurd e hn
    · exact h2

end BihLaw.Findings.Bih3048CrossCheck
