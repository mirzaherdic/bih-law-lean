import BihLaw.Defeasible

/-!
# BIH-3819, second formalization (MH-2568)

Written from the claim and the articles alone. The question is the sentence a court may fix for one act: violence in the
family done on the ground of sex. The court fixes it 'u granicama koje su zakonom propisane za to krivično djelo' (Brčko
Krivični zakon čl. 49 st. 1; state Krivični zakon čl. 48 st. 1, which čl. 13 st. 1 extends to every offence laid down in the
laws of BiH, so also to čl. 29 of the Zakon o ravnopravnosti spolova). Each range is a permission (any sentence inside it) and
a duty (none outside it).

Both rules reach the act: the criminal law of the District applies to everyone who offends on its territory (čl. 12 st. 1),
that of BiH to everyone who offends on the territory of BiH (čl. 8 st. 1). Čl. 32 st. 2 of the state law ('Svi državni i
entitetski zakoni … uskladit će se') is an order to lawmakers, not a clause of priority.
-/

namespace BihLaw.Findings.Bih3819CrossCheck

/-- The description for whose offence the sentence is being fixed, where the act counts as two offences. -/
inductive Description where
  | brcko
  | state
  deriving Repr, DecidableEq

structure Situation where
  /-- Where the act was done. -/
  inBrcko : Bool
  inBiH : Bool
  /-- An adult of sound mind who acts with intent and completes the act. -/
  ordinaryOffender : Bool
  /-- 'nasiljem'. -/
  violence : Bool
  /-- 'drskim ili bezobzirnim ponašanjem'. -/
  insolent : Bool
  /-- 'mir' is endangered. -/
  peace : Bool
  /-- 'tjelesna cjelovitost' / 'tjelesni integritet' is endangered. -/
  body : Bool
  /-- 'duševno zdravlje' is endangered. -/
  mind : Bool
  /-- 'nanosi ekonomsku štetu'. -/
  economicHarm : Bool
  /-- The victim is a member of the offender's family (Brčko čl. 2 st. 26). -/
  familyMember : Bool
  /-- 's kojime živi u zajedničkom domaćinstvu' (čl. 218 st. 2). -/
  sharedHousehold : Bool
  /-- 'na osnovu spola'. -/
  onSexGround : Bool
  /-- The act inflicts, can inflict or threatens physical, mental, sexual or economic harm or suffering (state čl. 6 st. 2). -/
  harmOrThreat : Bool
  /-- It 'sputava' the person in enjoying human rights and freedoms (state čl. 6 st. 2). -/
  hampersRights : Bool
  /-- Harassment or sexual harassment as state čl. 5 st. 1 and 2 define them, the other two acts of čl. 29. -/
  harassment : Bool
  /-- A weapon or dangerous tool was used, or a child was present (Brčko čl. 218 st. 3). -/
  weaponOrBeforeChild : Bool
  /-- Severe injury or severe damage to health, or a child victim (čl. 218 st. 4). -/
  severeOrChildVictim : Bool
  /-- The victim died or was killed (čl. 218 st. 5 and 6). -/
  death : Bool
  /-- The court found a ground to go below the range or to a milder kind of penalty. -/
  mitigated : Bool
  /-- The two descriptions are of one offence. -/
  oneOffence : Bool
  /-- Where they are two offences: the one this sentence is for. -/
  sentenceFor : Description
  deriving Repr, DecidableEq

/-- The principal penalty fixed for the offence. A fine is one within the limits of Brčko čl. 47. Prison is counted in full
months; the days that may be added to a sentence below six months (čl. 43 st. 2) play no part here. -/
inductive Sentence where
  | fine
  | prison (months : Nat)
  deriving Repr, DecidableEq

def brckoSrc (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article := article }

def genderSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)"
    article := article }

def stateCodeSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

/-- State čl. 6 st. 2: 'svako djelovanje kojim se nanosi ili može biti nanijeta fizička, psihička, seksualna ili ekonomska šteta
ili patnja, kao i prijetnja takvim djelovanjem koje sputavaju osobu ili grupu osoba da uživa u svojim ljudskim pravima i
slobodama u javnoj i privatnoj sferi života'. St. 3 tač. a names violence 'koje se dešava u porodici ili domaćinstvu'. -/
def GenderViolence (s : Situation) : Prop :=
  s.onSexGround = true ∧ s.harmOrThreat = true ∧ s.hampersRights = true

/-- Brčko čl. 218 st. 1: 'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje
člana svoje porodice, ili mu nanosi ekonomsku štetu, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' St. 2 lays
down the same penalties where the victim is 'član porodice s kojime živi u zajedničkom domaćinstvu', so the shared household
changes nothing. Territory: čl. 12 st. 1. -/
def brckoScope (s : Situation) : Prop :=
  s.inBrcko = true ∧ s.ordinaryOffender = true ∧ s.familyMember = true ∧
    (((s.violence = true ∨ s.insolent = true) ∧ (s.peace = true ∨ s.body = true ∨ s.mind = true)) ∨
      s.economicHarm = true) ∧
    (s.oneOffence = true ∨ s.sentenceFor = .brcko)

/-- State čl. 29: 'Ko na osnovu spola vrši nasilje, uznemiravanje ili seksualno uznemiravanje kojim se ugrozi mir, duševno
zdravlje i tjelesni integritet kaznit će se kaznom zatvora od 6 mjeseci do 5 godina.' The three goods are joined by 'i': all
three must be endangered. Territory: state Krivični zakon čl. 8 st. 1. -/
def stateScope (s : Situation) : Prop :=
  s.inBiH = true ∧ s.ordinaryOffender = true ∧
    (GenderViolence s ∨ (s.onSexGround = true ∧ s.harassment = true)) ∧
    s.peace = true ∧ s.mind = true ∧ s.body = true ∧
    (s.oneOffence = true ∨ s.sentenceFor = .state)

/-- Čl. 218 st. 3: a weapon or dangerous tool, or the act done 'pred djetetom'. -/
def exWeapon : Exception Situation := ⟨brckoSrc "čl. 218 st. 3", fun s => s.weaponOrBeforeChild = true⟩
/-- Čl. 218 st. 4: severe injury or damage to health, or an offence against a child. -/
def exSevere : Exception Situation := ⟨brckoSrc "čl. 218 st. 4", fun s => s.severeOrChildVictim = true⟩
/-- Čl. 218 st. 5 and 6: the death of the family member. -/
def exDeath : Exception Situation := ⟨brckoSrc "čl. 218 st. 5, 6", fun s => s.death = true⟩
/-- Brčko čl. 50: 'Sud može učiniocu odmjeriti kaznu ispod granice propisane zakonom ili izreći blažu vrstu kazne'. -/
def exMitBrcko : Exception Situation := ⟨brckoSrc "čl. 50", fun s => s.mitigated = true⟩
/-- State Krivični zakon čl. 49, the same words. -/
def exMitState : Exception Situation := ⟨stateCodeSrc "čl. 49", fun s => s.mitigated = true⟩

/-- 'novčanom kaznom ili kaznom zatvora do tri godine'; prison is at least 30 days (čl. 43 st. 1). -/
def InBrcko : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ 36

/-- 'kaznom zatvora od 6 mjeseci do 5 godina'. No fine. -/
def InState : Sentence → Prop
  | .fine => False
  | .prison m => 6 ≤ m ∧ m ≤ 60

/-- What čl. 218 st. 1 and 2 let the court impose. -/
def brckoBand : Norm Situation Sentence :=
  { source := brckoSrc "čl. 218 st. 1, 2", scope := brckoScope
    exceptions := [exWeapon, exSevere, exDeath, exMitBrcko]
    deontic := .permission fun _ c => InBrcko c }

/-- What čl. 29 binds the court to. -/
def stateBand : Norm Situation Sentence :=
  { source := genderSrc "čl. 29", scope := stateScope, exceptions := [exMitState]
    deontic := .duty fun _ c => InState c }

/-- In Brčko a man beats and threatens his wife, with whom he lives, because she is a woman and is to obey him. Her peace, bodily
integrity and mental health are endangered. No weapon, no child present, no severe injury, no mitigating ground. -/
def witness : Situation :=
  { inBrcko := true, inBiH := true, ordinaryOffender := true, violence := true, insolent := true
    peace := true, body := true, mind := true, economicHarm := false, familyMember := true, sharedHousehold := true
    onSexGround := true, harmOrThreat := true, hampersRights := true, harassment := false
    weaponOrBeforeChild := false, severeOrChildVictim := false, death := false, mitigated := false
    oneOffence := true, sentenceFor := .brcko }

theorem brcko_applies : brckoBand.applies witness :=
  ⟨⟨rfl, rfl, rfl, Or.inl ⟨Or.inl rfl, Or.inl rfl⟩, Or.inl rfl⟩,
    by simp [brckoBand, exWeapon, exSevere, exDeath, exMitBrcko, witness]⟩

theorem state_applies : stateBand.applies witness :=
  ⟨⟨rfl, rfl, Or.inl ⟨rfl, rfl, rfl⟩, rfl, rfl, rfl, Or.inl rfl⟩, by simp [stateBand, exMitState, witness]⟩

/-- **BIH-3819.** For the husband of `witness` čl. 218 st. 1 and 2 let the court impose a fine; čl. 29 knows only prison, of six
months at least. The rules belong to different legal orders and neither yields, so nothing settles the pair. -/
theorem conflict : GenuineConflict brckoBand stateBand :=
  ⟨witness, ⟨brcko_applies, state_applies, .fine, trivial, fun h => h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The other end of the ranges -/

/-- The same norms with the roles changed: what čl. 29 lets the court impose, what čl. 218 binds it to. -/
def stateMay : Norm Situation Sentence := { stateBand with deontic := .permission fun _ c => InState c }
def brckoMust : Norm Situation Sentence := { brckoBand with deontic := .duty fun _ c => InBrcko c }

/-- Four years are within čl. 29 and above the ceiling of čl. 218 st. 1 and 2; mitigation never lifts a ceiling. -/
theorem conflict_ceiling : GenuineConflict stateMay brckoMust :=
  ⟨witness, ⟨state_applies, brcko_applies, .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If the act were two offences, each range would bound its own sentence (Brčko čl. 54 st. 1, state čl. 53 st. 1). -/
theorem no_collision_if_two (s : Situation) (h : s.oneOffence = false) : ¬ Collide brckoBand stateBand s := by
  rintro ⟨⟨⟨_, _, _, _, h1⟩, _⟩, ⟨⟨_, _, _, _, _, _, h2⟩, _⟩, _⟩
  rw [h] at h1 h2
  rcases h1 with h1 | h1
  · cases h1
  · rcases h2 with h2 | h2
    · cases h2
    · rw [h1] at h2; cases h2

/-- If a court applied only the rules of its own legal order (`own` says which court tries the case), nothing would collide. -/
theorem no_collision_if_own_law_only (own : Situation → Description) (s : Situation) :
    ¬ Collide { brckoBand with scope := fun t => brckoScope t ∧ own t = .brcko }
      { stateBand with scope := fun t => stateScope t ∧ own t = .state } s := by
  rintro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, h2⟩, _⟩, _⟩
  rw [h1] at h2; cases h2

/-- Neither rule is the special one, even if they stood in one legal order: čl. 218 also covers violence for another reason,
čl. 29 also violence outside the family. -/
theorem conditions_cross : ¬ MoreSpecific brckoBand stateBand ∧ ¬ MoreSpecific stateBand brckoBand := by
  constructor
  · refine not_moreSpecific_of (t := { witness with onSexGround := false }) ?_ ?_
    · exact ⟨rfl, rfl, rfl, Or.inl ⟨Or.inl rfl, Or.inl rfl⟩, Or.inl rfl⟩
    · rintro ⟨_, _, h | h, _⟩
      · exact absurd h.1 (by decide)
      · exact absurd h.1 (by decide)
  · refine not_moreSpecific_of (t := { witness with familyMember := false }) ?_ ?_
    · exact ⟨rfl, rfl, Or.inl ⟨rfl, rfl, rfl⟩, rfl, rfl, rfl, Or.inl rfl⟩
    · rintro ⟨_, _, h, _⟩
      exact absurd h (by decide)

end BihLaw.Findings.Bih3819CrossCheck
