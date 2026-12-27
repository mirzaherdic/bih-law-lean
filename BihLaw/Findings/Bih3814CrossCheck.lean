import BihLaw.Defeasible

/-!
# BIH-3814, blind cross-check (MH-2567)

Independent second formalization, from the claim and the corpus text only. Čl. 203a st. 2 of the Federation's code punishes sexual harassment with prison up to one year; st. 3 with three months to
three years when, among other grounds, it is done 'iz mržnje'. Čl. 2 st. 11 defines a crime from hatred as one done 'zbog … spola … druge
osobe'. State čl. 29 gives six months to five years when the harassment is on the ground of sex and endangers the victim.

The conduct is the sentence a court passes on one adult for one act. Mitigation below the prescribed range is a separate power of the
court (state Krivični zakon čl. 49, and the matching articles of the other code). It is an exception to the state duty here, and the
permission is only the ordinary range, so the conflict does not rest on it.
-/

namespace BihLaw.Findings.Bih3814CrossCheck

/-- The Krivični zakon Federacije Bosne i Hercegovine, at the article given. -/
def code (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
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
  /-- the victim is a family member or a close person -/
  familyOrClose : Bool
  /-- done through information and communication technology -/
  viaTechnology : Bool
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

/-- Čl. 203a st. 1: 'svako verbalno, neverbalno ili tjelesno neželjeno ponašanje spolne prirode koje ima za cilj ili stvarno predstavlja povredu
dostojanstva osobe, koje uzrokuje strah, neprijateljsko, ponižavajuće ili uvredljivo okruženje'. -/
def CodeHarassment (s : Situation) : Prop :=
  s.unwantedSexualConduct = true ∧ (s.aimsAtDignity = true ∨ s.violatesDignity = true) ∧
    (s.causesFear = true ∨ s.hostileEnvironment = true)

/-- The grounds of čl. 203a st. 3 other than hatred. -/
def OtherGround (s : Situation) : Prop :=
  s.dependentVictim = true ∨ s.vulnerableVictim = true ∨ s.familyOrClose = true ∨ s.viaTechnology = true

/-- Čl. 203a st. 3: 'kaznom zatvora od tri mjeseca do tri godine'. -/
def GraverBand : Sentence → Prop
  | .fine => False
  | .prison m => 3 ≤ m ∧ m ≤ 36

/-- Čl. 203a st. 2: 'kaznom zatvora do jedne godine', with the general minimum of 30 days (čl. 43 st. 1). -/
def BasicBand : Sentence → Prop
  | .fine => False
  | .prison m => 1 ≤ m ∧ m ≤ 12

/-- Čl. 203a st. 3, with 'iz mržnje' read by its definition in čl. 2 st. 11 ('učinjeno zbog … spola … druge osobe'): harassment because of
the victim's sex is from hatred. -/
def graver : Norm Situation Sentence where
  source := code "čl. 203a st. 3, čl. 203a st. 1, čl. 2 st. 11"
  scope s := CodeHarassment s ∧ (OtherGround s ∨ s.onGroundOfSex = true)
  deontic := .permission fun _ c => GraverBand c

/-- Čl. 203a st. 2 if harassment on the ground of sex is not, for that alone, counted as from hatred: no ground of st. 3 is met. -/
def basic : Norm Situation Sentence where
  source := code "čl. 203a st. 2, čl. 203a st. 1"
  scope s := CodeHarassment s ∧ ¬ OtherGround s
  deontic := .permission fun _ c => BasicBand c

/-- A man follows a woman at a public event because she is a woman, with sexual remarks and gestures, and presses against her until she
is afraid. Her peace, mental health and bodily integrity are endangered. She is neither dependent on him nor specially vulnerable, he uses
no communication technology, and nothing mitigates. -/
def witness : Situation :=
  { unwantedSexualConduct := true, aimsAtDignity := true, violatesDignity := true, causesFear := true, hostileEnvironment := true
    onGroundOfSex := true, endangersPeace := true, endangersMentalHealth := true, endangersBody := true
    dependentVictim := false, vulnerableVictim := false, familyOrClose := false, viaTechnology := false, mitigation := false }

/-- The witness is sexual harassment in both laws, done because of the victim's sex. Čl. 203a st. 3 lets the court pass three months, which
state čl. 29 excludes. Two legal orders, and no clause by which either norm yields. -/
theorem conflict : GenuineConflict graver state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 3, ?_, ?_⟩, unsettled_of_order_ne (by simp [graver, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [graver, CodeHarassment, OtherGround, witness]
  · simp [graver]
  · simp [state, StateHarassment, witness]
  · simp [state, witness]
  · simp [graver, GraverBand]
  · simp [StateBand]

/-- The same witness under the other reading of 'iz mržnje': čl. 203a st. 2 lets the court pass three months. The conflict does not depend on
which paragraph applies. -/
theorem conflict_basic : GenuineConflict basic state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 3, ?_, ?_⟩, unsettled_of_order_ne (by simp [basic, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [basic, CodeHarassment, OtherGround, witness]
  · simp [basic]
  · simp [state, StateHarassment, witness]
  · simp [state, witness]
  · simp [basic, BasicBand]
  · simp [StateBand]

/-- The ranges overlap: a sentence of 12 months meets both. The conflict is the sentence the code allows and state law forbids, not two
duties no sentence can meet. -/
theorem overlap : GraverBand (.prison 12) ∧ StateBand (.prison 12) := by simp [GraverBand, StateBand]

/-- Added after the comparison with the first module, on the norms above, unchanged: the other end of the ranges, on which the first module's
`conflict` rests. Four years are allowed by state čl. 29 and above the ceiling of the code. Mitigation does not matter there. -/
theorem conflict_ceiling :
    GenuineConflict { state with deontic := .permission fun _ c => StateBand c } { graver with deontic := .duty fun _ c => GraverBand c } := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled_of_order_ne (by simp [graver, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [state, StateHarassment, witness]
  · simp [state, witness]
  · simp [graver, CodeHarassment, OtherGround, witness]
  · simp [graver]
  · simp [StateBand]
  · simp [GraverBand]

end BihLaw.Findings.Bih3814CrossCheck
