import BihLaw.Defeasible

/-!
# BIH-3818, blind cross-check (MH-2567)

Independent second formalization, from the claim and the corpus text only. Čl. 190 st. 1 of the RS code punishes domestic violence with a fine or prison up to three years; st. 2 to 4 are graver forms
(weapon, serious injury, child, death). Hatred is no ground of them, only an aggravating circumstance within the range (čl. 52 st. 3). State
čl. 29 gives six months to five years for violence on the ground of sex, which čl. 6 st. 3 says includes violence in the family or
household.

The conduct is the sentence a court passes on one adult for one act. Mitigation below the prescribed range is a separate power of the
court (state Krivični zakon čl. 49, and the matching articles of the other code). It is an exception to the state duty here, and the
permission is only the ordinary range, so the conflict does not rest on it.
-/

namespace BihLaw.Findings.Bih3818CrossCheck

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

/-- One act of one adult. -/
structure Situation where
  /-- physical violence is used -/
  physicalViolence : Bool
  /-- sexual, psychological or economic violence is used -/
  otherViolence : Bool
  /-- a threat to attack life or body -/
  threat : Bool
  /-- 'drsko ili bezobzirno ponašanje' -/
  insolentConduct : Bool
  /-- the act causes or may cause physical, psychological, sexual or economic harm or suffering (state čl. 6 st. 2) -/
  harmful : Bool
  /-- it keeps the person from enjoying their rights and freedoms (state čl. 6 st. 2) -/
  hindersRights : Bool
  /-- state čl. 29 'na osnovu spola': done because of the victim's sex -/
  onGroundOfSex : Bool
  /-- peace ('mir', 'spokojstvo') is endangered -/
  endangersPeace : Bool
  /-- 'duševno zdravlje', 'psihička cjelovitost' -/
  endangersMentalHealth : Bool
  /-- 'tjelesni integritet', 'tjelesna cjelovitost' -/
  endangersBody : Bool
  /-- the victim is a person the code's domestic violence offence protects: a member of the family or family community (čl. 190 st. 6) -/
  protectedVictim : Bool
  /-- a weapon, dangerous tool or other means fit to injure seriously is used (st. 2) -/
  weapon : Bool
  /-- serious bodily injury or serious damage to health follows (st. 3) -/
  seriousInjury : Bool
  /-- the victim is a child, or a child is present (st. 3) -/
  child : Bool
  /-- death follows (st. 4) -/
  death : Bool
  /-- a ground for a sentence below the prescribed range exists (state Krivični zakon čl. 49) -/
  mitigation : Bool

/-- State čl. 6 st. 2: 'svako djelovanje kojim se nanosi ili može biti nanijeta fizička, psihička, seksualna ili ekonomska šteta ili patnja, kao i
prijetnja takvim djelovanjem koje sputavaju osobu ili grupu osoba da uživa u svojim ljudskim pravima i slobodama'. St. 3 a) includes 'nasilje
koje se dešava u porodici ili domaćinstvu'. The clause on rights is required here of every form, the narrower reading; threats alone are
left out. That violence happens in a family is not taken as enough for 'po osnovu spola', which stays a condition of its own below. -/
def StateViolence (s : Situation) : Prop :=
  (s.physicalViolence = true ∨ s.otherViolence = true) ∧ s.harmful = true ∧ s.hindersRights = true

/-- State čl. 29: 'Ko na osnovu spola vrši nasilje … kojim se ugrozi mir, duševno zdravlje i tjelesni integritet kaznit će se kaznom zatvora od 6
mjeseci do 5 godina.' The three are joined by 'i', and all three are required. -/
def state : Norm Situation Sentence where
  source := zrs "čl. 29, čl. 6 st. 2, čl. 6 st. 3"
  scope s := StateViolence s ∧ s.onGroundOfSex = true ∧
    s.endangersPeace = true ∧ s.endangersMentalHealth = true ∧ s.endangersBody = true
  exceptions := [{ source := kzBiH "čl. 49", holds := fun s => s.mitigation = true }]
  deontic := .duty fun _ c => StateBand c

/-- Čl. 190 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine', with the general minimum of three months (čl. 46 st. 1). -/
def BasicBand : Sentence → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ 36

/-- Čl. 190 st. 1: 'Ko primjenom nasilja, prijetnjom da će napasti na život ili tijelo, drskim ili bezobzirnim ponašanjem ugrožava spokojstvo,
tjelesni integritet ili duševno zdravlje člana svoje porodice ili porodične zajednice', where none of st. 2 to 4 applies. -/
def basic : Norm Situation Sentence where
  source := code "čl. 190 st. 1, čl. 190 st. 6"
  scope s := (s.physicalViolence = true ∨ s.otherViolence = true ∨ s.threat = true ∨ s.insolentConduct = true) ∧
    (s.endangersPeace = true ∨ s.endangersBody = true ∨ s.endangersMentalHealth = true) ∧
    s.protectedVictim = true ∧ s.weapon = false ∧ s.seriousInjury = false ∧ s.child = false ∧ s.death = false
  deontic := .permission fun _ c => BasicBand c

/-- A husband beats his wife because, as a woman, she would not obey him. She has no serious injury, but her peace, mental health and bodily
integrity are endangered and she no longer dares to leave home. No weapon is used, no child is involved, and nothing mitigates. -/
def witness : Situation :=
  { physicalViolence := true, otherViolence := false, threat := false, insolentConduct := false, harmful := true, hindersRights := true
    onGroundOfSex := true, endangersPeace := true, endangersMentalHealth := true, endangersBody := true
    protectedVictim := true, weapon := false, seriousInjury := false, child := false, death := false, mitigation := false }

/-- The witness falls under both. Čl. 190 st. 1 lets the court pass a fine, which state čl. 29 excludes. Two legal orders, and no clause by
which either norm yields. -/
theorem conflict : GenuineConflict basic state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .fine, ?_, ?_⟩, unsettled_of_order_ne (by simp [basic, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [basic, witness]
  · simp [basic]
  · simp [state, StateViolence, witness]
  · simp [state, witness]
  · simp [basic, BasicBand]
  · simp [StateBand]

/-- The conflict does not need the fine: three months in prison are allowed by the code and too short for state law. -/
theorem conflict_prison : GenuineConflict basic state := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 3, ?_, ?_⟩, unsettled_of_order_ne (by simp [basic, code, state, zrs]) (fun h => h) (fun h => h)⟩
  · simp [basic, witness]
  · simp [basic]
  · simp [state, StateViolence, witness]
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
  · simp [state, StateViolence, witness]
  · simp [state, witness]
  · simp [basic, witness]
  · simp [basic]
  · simp [StateBand]
  · simp [BasicBand]

end BihLaw.Findings.Bih3818CrossCheck
