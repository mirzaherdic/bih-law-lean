import BihLaw.Defeasible

/-!
# BIH-3815, blind cross-check (MH-2567)

Independent second formalization, from the claim and the corpus text only. Čl. 170 st. 1 of the RS code punishes sexual harassment with a fine or prison up to one year. St. 2 (dependent or specially
vulnerable victim) and st. 3 (computer network or other communication) are graver forms. Hatred is no graver form of this offence, only an
aggravating circumstance within the range (čl. 52 st. 3). State čl. 29 gives six months to five years.

The conduct is the sentence a court passes on one adult for one act. Mitigation below the prescribed range is a separate power of the
court (state Krivični zakon čl. 49, and the matching articles of the other code). It is an exception to the state duty here, and the
permission is only the ordinary range, so the conflict does not rest on it.
-/

namespace BihLaw.Findings.Bih3815CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def code (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The Zakon o ravnopravnosti spolova u Bosni i Hercegovini, at the article given. -/
def zrs (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)"
    article }

/-- The state criminal code, for its mitigation rule. -/
def kzBiH (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The main sentence passed. -/
inductive Sentence where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- State čl. 29: 'kaznit će se kaznom zatvora od 6 mjeseci do 5 godina'. A fine is not in it. -/
def StateBand : Sentence → Prop
  | .fine => False
  | .prison m => 6 ≤ m ∧ m ≤ 60

/-- One act of one adult against another person. -/
structure Situation where
  /-- 'neželjeno ponašanje' of a sexual nature, verbal, non-verbal or physical (both laws) -/
  unwantedSexualConduct : Bool
  /-- it aims at violating the person's dignity -/
  aimsAtDignity : Bool
  /-- it has that effect -/
  violatesDignity : Bool
  /-- it causes fear -/
  causesFear : Bool
  /-- it creates a hostile, humiliating or offensive environment -/
  hostileEnvironment : Bool
  /-- state čl. 29 'na osnovu spola': done because of the victim's sex -/
  onGroundOfSex : Bool
  /-- 'ugrozi mir' -/
  endangersPeace : Bool
  /-- 'duševno zdravlje' -/
  endangersMentalHealth : Bool
  /-- 'tjelesni integritet' -/
  endangersBody : Bool
  /-- the victim is subordinate to or dependent on the offender -/
  dependentVictim : Bool
  /-- the victim is specially vulnerable (age, illness, disability, pregnancy, serious impairment) -/
  vulnerableVictim : Bool
  /-- done through a computer network or another form of communication (čl. 170 st. 3) -/
  viaNetwork : Bool
  /-- the conduct is directed at the person's dignity 'u sferi polnog života' (čl. 170 st. 4) -/
  sexualSphere : Bool
  /-- a ground for a sentence below the prescribed range exists (state Krivični zakon čl. 49) -/
  mitigation : Bool

/-- State čl. 5 st. 2: 'svaki neželjeni oblik verbalnog, neverbalnog ili fizičkog ponašanja spolne prirode kojim se želi povrijediti
dostojanstvo osobe ili grupe osoba, ili kojim se postiže takav učinak, naročito kad to ponašanje stvara … okruženje'. 'Naročito' gives
an example, so the environment is not a condition. -/
def StateHarassment (s : Situation) : Prop :=
  s.unwantedSexualConduct = true ∧ (s.aimsAtDignity = true ∨ s.violatesDignity = true)

/-- State čl. 29: 'Ko na osnovu spola vrši … seksualno uznemiravanje kojim se ugrozi mir, duševno zdravlje i tjelesni integritet kaznit će
se kaznom zatvora od 6 mjeseci do 5 godina.' The three are joined by 'i', and all three are required. -/
def state : Norm Situation Sentence where
  source := zrs "čl. 29, čl. 5 st. 2"
  scope s := StateHarassment s ∧ s.onGroundOfSex = true ∧
    s.endangersPeace = true ∧ s.endangersMentalHealth = true ∧ s.endangersBody = true
  exceptions := [{ source := kzBiH "čl. 49", holds := fun s => s.mitigation = true }]
  deontic := .duty fun _ c => StateBand c

/-- Čl. 170 st. 4: 'svako verbalno, neverbalno ili fizičko neželjeno ponašanje polne prirode koje je usmjereno na povredu dostojanstva nekog lica
u sferi polnog života, a koje izaziva strah ili stvara neprijateljsko, ponižavajuće ili uvredljivo okruženje'. -/
def CodeHarassment (s : Situation) : Prop :=
  s.unwantedSexualConduct = true ∧ s.aimsAtDignity = true ∧ s.sexualSphere = true ∧
    (s.causesFear = true ∨ s.hostileEnvironment = true)

/-- Čl. 170 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine', with the general minimum of three months (čl. 46 st. 1). -/
def BasicBand : Sentence → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ 12

/-- Čl. 170 st. 1, where neither st. 2 nor st. 3 applies. -/
def basic : Norm Situation Sentence where
  source := code "čl. 170 st. 1, čl. 170 st. 4"
  scope s := CodeHarassment s ∧ s.dependentVictim = false ∧ s.vulnerableVictim = false ∧ s.viaNetwork = false
  deontic := .permission fun _ c => BasicBand c

/-- A man follows a woman at a public event because she is a woman, with sexual remarks and gestures, and presses against her until she
is afraid. Her peace, mental health and bodily integrity are endangered. She is neither dependent on him nor specially vulnerable, he uses
no communication technology, and nothing mitigates. -/
def witness : Situation :=
  { unwantedSexualConduct := true, aimsAtDignity := true, violatesDignity := true, causesFear := true, hostileEnvironment := true
    onGroundOfSex := true, endangersPeace := true, endangersMentalHealth := true, endangersBody := true
    dependentVictim := false, vulnerableVictim := false, viaNetwork := false, sexualSphere := true, mitigation := false }

/-- The witness is sexual harassment in both laws. Čl. 170 st. 1 lets the court pass a fine, which state čl. 29 excludes. Two legal orders,
and no clause by which either norm yields. -/
theorem conflict : GenuineConflict basic state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .fine, ?_, ?_⟩, unsettled_of_order_ne (by simp [basic, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [basic, CodeHarassment, witness]
  · simp [basic]
  · simp [state, StateHarassment, witness]
  · simp [state, witness]
  · simp [basic, BasicBand]
  · simp [StateBand]

/-- The conflict does not need the fine: three months in prison are allowed by the code and too short for state law. -/
theorem conflict_prison : GenuineConflict basic state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 3, ?_, ?_⟩, unsettled_of_order_ne (by simp [basic, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [basic, CodeHarassment, witness]
  · simp [basic]
  · simp [state, StateHarassment, witness]
  · simp [state, witness]
  · simp [basic, BasicBand]
  · simp [StateBand]

/-- The ranges overlap: a sentence of 12 months meets both. The conflict is the sentence the code allows and state law forbids, not two
duties no sentence can meet. -/
theorem overlap : BasicBand (.prison 12) ∧ StateBand (.prison 12) := by simp [BasicBand, StateBand]

/-- Added after the comparison with the first module, on the norms above, unchanged: the other end of the ranges, on which the first module's
`conflict` rests. Four years are allowed by state čl. 29 and above the ceiling of the code. Mitigation does not matter there. -/
theorem conflict_ceiling :
    GenuineConflict { state with deontic := .permission fun _ c => StateBand c } { basic with deontic := .duty fun _ c => BasicBand c } := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled_of_order_ne (by simp [basic, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [state, StateHarassment, witness]
  · simp [state, witness]
  · simp [basic, CodeHarassment, witness]
  · simp [basic]
  · simp [StateBand]
  · simp [BasicBand]

end BihLaw.Findings.Bih3815CrossCheck
