import BihLaw.Defeasible

/-!
# BIH-3783, blind cross-check (MH-2561)

Independent second formalization, from the claim and the corpus text only. Dates of the words: 'predsjednik … redovnog suda' stood in 23/01,
'ili sudija' was put in by 24/06 čl. 25 (published 3 April 2006, in force on the eighth day); 24/24 čl. 18 added only 'pravobranilac'. Čl. 82
st. 5 of the law on the Council was written by 63/23 čl. 17 (published 15 September 2023, in force on the eighth day). Until then the law of
2004 (čl. 83 st. 1) forbade another public duty 'osim ako zakonom nije drugačije propisano'; the wording of 2023 keeps only offices in judicial
bodies.
-/

namespace BihLaw.Findings.Bih3783CrossCheck

/-- Who is asked to take the office. -/
inductive Person where
  /-- president or judge of a regular court -/
  | judge
  | prosecutor
  /-- secretary of a municipal council, employee of the municipality, attorney, another person -/
  | other
  deriving DecidableEq

/-- The office offered. -/
inductive Office where
  | municipalElectionCommission
  /-- an office in a judicial body that a law provides for, e.g. membership of the Council -/
  | judicialBody
  | otherPublic
  deriving DecidableEq

structure Situation where
  person : Person
  office : Office
  /-- čl. 2.2: right to vote, training and experience in elections -/
  qualified : Bool
  /-- čl. 2.3: may not be a candidate, party office, elected mandate or executive body, candidate at the last elections, penalty for a grave
  breach of election law -/
  impediment : Bool

/-- What the person does. -/
inductive Conduct where
  | holdsOffice
  | declines
  deriving DecidableEq

/-- Izborni zakon čl. 2.12 st. 4: 'Član općinske izborne komisije može biti predsjednik ili sudija redovnog suda, pravobranilac, sekretar
općinskog vijeća, … i druge osobe, ako ispunjavaju uvjete određene članom 2.2 ovog zakona, a nemaju smetnji iz člana 2.3. ovog zakona.' The
persons listed are different facts, each allowed for itself, so the norm is the one on judges (`docs/method/conflicts--fines-and-penalties.md`,
alternatives compared one by one); the whole list is in `wholeList`. -/
def mayBeMember : Norm Situation Conduct where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Izborni zakon Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
      article := "čl. 2.12 st. 4" }
  enacted := 20060411
  scope s := s.person = .judge ∧ s.office = .municipalElectionCommission ∧ s.qualified = true ∧ s.impediment = false
  deontic := .permission fun _ c => c = .holdsOffice

/-- Zakon o VSTV-u čl. 82 st. 5: 'Sudija ili tužilac ne smije vršiti bilo kakvu drugu javnu funkciju, izuzev funkcije u pravosudnim organima,
kada je to zakonom propisano.' 'Javna funkcija' is not defined. An election commission is a body that carries out elections (čl. 2.1 st. 1 of
the election law), its members are appointed by the municipal council for seven years (čl. 2.12 st. 5, 2.4), take an oath (čl. 2.1 st. 3) and
get a monthly payment (čl. 2.12 st. 9): that this is a public office, and not in a judicial body, is an inference from those rules. -/
def noOtherOffice : Norm Situation Conduct where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
      article := "čl. 82 st. 5" }
  enacted := 20230923
  scope s := (s.person = .judge ∨ s.person = .prosecutor) ∧ s.office ≠ .judicialBody
  deontic := .duty fun _ c => c = .declines

/-- A judge of a municipal court with experience in elections, and none of the impediments, is to be a member of the municipal commission. -/
def witness : Situation := { person := .judge, office := .municipalElectionCommission, qualified := true, impediment := false }

/-- A prosecutor and another public office: only čl. 82 st. 5. -/
def prosecutorElsewhere : Situation := { witness with person := .prosecutor, office := .otherPublic }

/-- The rule on judges in election commissions is the narrower one. -/
theorem special : PrevailsBy .specialis mayBeMember noOtherOffice := by
  refine ⟨rfl, rfl, fun s h => ⟨Or.inl h.1, ?_⟩, prosecutorElsewhere, ?_, ?_⟩
  · rw [h.2.1]; decide
  · simp [noOtherOffice, prosecutorElsewhere]
  · simp [mayBeMember, prosecutorElsewhere]

/-- The ban on other offices is the later one. -/
theorem later : PrevailsBy .posterior noOtherOffice mayBeMember := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [mayBeMember, noOtherOffice]

/-- The judge fulfils čl. 2.2 and 2.3, so čl. 2.12 st. 4 lets them sit in the commission; čl. 82 st. 5 forbids it. The earlier law is the special
one and the later law the general one, so neither rule of priority decides alone. -/
theorem conflict : GenuineConflict mayBeMember noOtherOffice := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .holdsOffice, rfl, ?_⟩,
    unsettled_specialis_posterior special later⟩
  · simp [mayBeMember, witness]
  · simp [noOtherOffice, witness]
  · simp

/-- Čl. 2.12 st. 4 with its whole list of persons as one condition. -/
def wholeList : Norm Situation Conduct :=
  { mayBeMember with scope := fun s => s.office = .municipalElectionCommission ∧ s.qualified = true ∧ s.impediment = false }

/-- Control: compared with the whole list, the conditions cross (a municipal secretary falls under the list alone), and the later ban would
prevail. -/
theorem settled_if_whole_list : Settled noOtherOffice wholeList := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [wholeList, mayBeMember, noOtherOffice], by simp [wholeList, mayBeMember],
    by simp [wholeList, mayBeMember, noOtherOffice]⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact absurd (h.2.2.1 { witness with person := .other } (by simp [wholeList, witness])) (by simp [noOtherOffice])
  | posterior => exact absurd h.2.2.2.2 (by simp [wholeList, mayBeMember, noOtherOffice])
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Čl. 82 st. 5 if membership of an election commission were no 'javna funkcija'. -/
def notPublic : Norm Situation Conduct :=
  { noOtherOffice with scope := fun s => (s.person = .judge ∨ s.person = .prosecutor) ∧ s.office = .otherPublic }

/-- Control: then the ban would not meet the permission. -/
theorem no_collision_if_not_public : ¬ GenuineConflict mayBeMember notPublic := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.1.2.1
  have h2 := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3783CrossCheck
