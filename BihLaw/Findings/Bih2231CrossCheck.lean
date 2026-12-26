import BihLaw.Defeasible

/-!
# BIH-2231, blind cross-check (MH-1961)

Independent second formalization, from the claim and the corpus text only. Čl. 186 st. 2 and čl. 193 st. 1 both punish
the unauthorised use of personal data; čl. 186 st. 4 and čl. 193 st. 2 punish the official who does it in service. Čl. 49 st. 1
binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. The offender is an adult who acts with intent
(čl. 35 st. 1; neither article punishes negligence). 'Grubo kršeći uvjete' is an open term, determined by the criminal court.
-/

namespace BihLaw.Findings.Bih2231CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- What is done with the personal data. -/
structure Situation where
  /-- the data are in, or come from, a 'kompjutorska baza osobnih podataka' -/
  fromComputerDatabase : Bool
  /-- the data concern natural persons ('osobne podatke fizičkih osoba') -/
  ofNaturalPersons : Bool
  /-- 'neovlašćeno' -/
  unauthorised : Bool
  /-- 'prodre u kompjutorsku bazu' -/
  breaksIn : Bool
  uses : Bool
  /-- 'učini dostupnim drugoj osobi' -/
  makesAvailable : Bool
  /-- 'prikuplja, obrađuje' -/
  collectsOrProcesses : Bool
  /-- breaches the conditions of a law or of a regulation based on it; whether grossly is the open term -/
  breachesConditions : Bool
  /-- aim of gaining a benefit or of causing damage (čl. 186 st. 3) -/
  aimOfGainOrHarm : Bool
  /-- 'službena osoba … u obavljanju službe' (čl. 186 st. 4) -/
  officialInService : Bool
  /-- 'odgovorna osoba u vršenju službe ili javnih ovlašćenja' (čl. 193 st. 2) -/
  responsibleInService : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50 tač. b), or a ground of milder punishment in the law (tač. a) -/
  mitigation : Bool

/-- 'grubo kršeći uvjete koji su propisani zakonom ili propisom donesenim na osnovu zakona' (čl. 193 st. 1). -/
def gross : OpenTerm Situation :=
  { term := "grubo kršeći uvjete"
    source := kz "čl. 193 st. 1"
    decidedBy := "the criminal court"
    why := "The Code gives no measure of when a breach of the conditions for handling personal data is gross." }

/-- The acts of čl. 186 st. 2: 'Ko neovlašćeno prodre u kompjutorsku bazu osobnih podataka ili te podatke neovlašćeno koristi ili
ih učini dostupnim drugoj osobi'. -/
def DatabaseOffence (s : Situation) : Prop :=
  s.fromComputerDatabase = true ∧ s.unauthorised = true ∧ (s.breaksIn = true ∨ s.uses = true ∨ s.makesAvailable = true)

/-- The acts of čl. 193 st. 1: 'Ko grubo kršeći uvjete … prikuplja, obrađuje ili koristi osobne podatke fizičkih osoba'. -/
def DataOffence (s : Situation) : Prop :=
  s.ofNaturalPersons = true ∧ s.breachesConditions = true ∧ gross.Holds s ∧ (s.collectsOrProcesses = true ∨ s.uses = true)

/-- Čl. 186 st. 2: 'zatvorom do šest mjeseci'. A sentence is prison in full months. The graver forms of st. 3 (aim) and
st. 4 (official in service) have their own bands. -/
def database : Norm Situation Nat where
  source := kz "čl. 186 st. 2, čl. 49 st. 1"
  scope := DatabaseOffence
  exceptions :=
    [{ source := kz "čl. 186 st. 3", holds := fun s => s.aimOfGainOrHarm = true },
     { source := kz "čl. 186 st. 4", holds := fun s => s.officialInService = true }]
  deontic := .duty fun _ m => m ≤ 6

/-- Čl. 193 st. 1: 'kaznom zatvora do jedne godine'; st. 2 is the graver form. -/
def data : Norm Situation Nat where
  source := kz "čl. 193 st. 1, čl. 49 st. 1"
  scope := DataOffence
  exceptions :=
    [{ source := kz "čl. 193 st. 2", holds := fun s => s.officialInService = true ∨ s.responsibleInService = true }]
  deontic := .permission fun _ m => m ≤ 12

/-- Čl. 186 st. 4: 'Službena osoba koja učini krivično djelo iz st. 1. i 2. ovog člana u obavljanju službe … od tri mjeseca do
tri godine'. With mitigation (čl. 50) the floor falls to 30 days (čl. 51 st. 1 tač. e). St. 5 is the form with the aim of st. 3. -/
def databaseOfficial : Norm Situation Nat where
  source := kz "čl. 186 st. 4, čl. 49 st. 1"
  scope s := DatabaseOffence s ∧ s.officialInService = true
  exceptions := [{ source := kz "čl. 186 st. 5", holds := fun s => s.aimOfGainOrHarm = true }]
  deontic := .duty fun s m => (s.mitigation = true ∨ 3 ≤ m) ∧ m ≤ 36

/-- Čl. 193 st. 2: 'službena ili odgovorna osoba u vršenju službe ili javnih ovlašćenja … do tri godine', without a floor
(so 30 days, čl. 43 st. 1). -/
def dataOfficial : Norm Situation Nat where
  source := kz "čl. 193 st. 2, čl. 49 st. 1"
  scope s := DataOffence s ∧ (s.officialInService = true ∨ s.responsibleInService = true)
  deontic := .permission fun _ m => 1 ≤ m ∧ m ≤ 36

/-- A person without authority uses the data of patients from a clinic's computer database, out of curiosity, in breach of the
conditions of the law on personal data. -/
def witness : Situation :=
  { fromComputerDatabase := true, ofNaturalPersons := true, unauthorised := true, breaksIn := false, uses := true
    makesAvailable := false, collectsOrProcesses := false, breachesConditions := true, aimOfGainOrHarm := false
    officialInService := false, responsibleInService := false, mitigation := false }

/-- The same done by an official in service. -/
def officialWitness : Situation := { witness with officialInService := true }

/-- Only čl. 186: the offender breaks into the database and does nothing with the data. -/
def breakIn : Situation := { witness with breaksIn := true, uses := false }

/-- Only čl. 193: the data are in a paper file. -/
def paperFile : Situation := { witness with fromComputerDatabase := false }

/-- The witness: unauthorised use of patients' data from a computer database, without the aim of čl. 186 st. 3, by a person who
is not in service. It falls under čl. 186 st. 2 ('te podatke neovlašćeno koristi') and, if the court finds the breach gross, under
čl. 193 st. 1 ('koristi osobne podatke'). Nine months are within the second band and above the ceiling of the first.
The conditions cross: `breakIn` is only the first offence, `paperFile` (with a gross breach, the second hypothesis) only the
second, and nothing in the act orders them. -/
theorem conflict (h : Determined [gross] witness) (hp : Determined [gross] paperFile) : GenuineConflict data database := by
  have hg : gross.Holds witness := h gross (by simp)
  have hg' : gross.Holds paperFile := hp gross (by simp)
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 9, ?_, ?_⟩, ?_⟩
  · exact ⟨rfl, rfl, hg, Or.inr rfl⟩
  · simp [data, witness]
  · exact ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩
  · simp [database, witness]
  · simp
  · simp
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := paperFile) ⟨rfl, rfl, hg', Or.inr rfl⟩
        (by simp [database, DatabaseOffence, paperFile]))
      (not_moreSpecific_of (t := breakIn) ⟨rfl, rfl, Or.inl rfl⟩
        (by simp [data, DataOffence, breakIn, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The official in service, without mitigating circumstances: two months are within čl. 193 st. 2 and below the floor of
čl. 186 st. 4. -/
theorem conflict_official (h : Determined [gross] officialWitness)
    (hp : Determined [gross] { paperFile with officialInService := true }) :
    GenuineConflict dataOfficial databaseOfficial := by
  have hg := h gross (by simp)
  have hg' := hp gross (by simp)
  refine ⟨officialWitness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 2, ?_, ?_⟩, ?_⟩
  · exact ⟨⟨rfl, rfl, hg, Or.inr rfl⟩, Or.inl rfl⟩
  · simp [dataOfficial]
  · exact ⟨⟨rfl, rfl, Or.inr (Or.inl rfl)⟩, rfl⟩
  · simp [databaseOfficial, officialWitness, witness]
  · simp
  · simp [officialWitness, witness]
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { paperFile with officialInService := true })
        ⟨⟨rfl, rfl, hg', Or.inr rfl⟩, Or.inl rfl⟩
        (by simp [databaseOfficial, DatabaseOffence, paperFile]))
      (not_moreSpecific_of (t := { breakIn with officialInService := true })
        ⟨⟨rfl, rfl, Or.inl rfl⟩, rfl⟩
        (by simp [dataOfficial, DataOffence, breakIn, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2231CrossCheck
