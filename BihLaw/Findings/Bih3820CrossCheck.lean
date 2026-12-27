import BihLaw.Defeasible

/-!
# BIH-3820, second formalization (MH-2568)

Written from the claim and the articles alone. The question is the sentence a court may fix for one act: harassment at work on
the ground of sex that damages the victim's health. The court fixes it 'u granicama koje su zakonom propisane za to krivično
djelo' (RS Krivični zakonik čl. 52 st. 1; state Krivični zakon čl. 48 st. 1, which čl. 13 st. 1 extends to every offence laid
down in the laws of BiH, so also to čl. 29 of the Zakon o ravnopravnosti spolova). Each range is a permission (any sentence
inside it) and a duty (none outside it).

Both rules reach the act: the criminal law of RS applies to everyone who offends on its territory (čl. 10 st. 1), that of BiH
to everyone who offends on the territory of BiH (čl. 8 st. 1). Čl. 32 st. 2 of the state law ('Svi državni i entitetski zakoni …
uskladit će se') is an order to lawmakers, not a clause of priority.
-/

namespace BihLaw.Findings.Bih3820CrossCheck

/-- The description for whose offence the sentence is being fixed, where the act counts as two offences. -/
inductive Description where
  | rs
  | state
  deriving Repr, DecidableEq

structure Situation where
  /-- Where the act was done. -/
  inRS : Bool
  inBiH : Bool
  /-- An adult of sound mind who acts with intent and completes the act. -/
  ordinaryOffender : Bool
  /-- 'na radu ili u vezi s radom'. -/
  atWork : Bool
  /-- 'vrijeđa, ponižava, zlostavlja ili na drugi način uznemirava' another. -/
  harasses : Bool
  /-- 'i time naruši njegovo zdravlje'. -/
  healthDamaged : Bool
  /-- The victim's proposal to prosecute was made (čl. 210 st. 2). -/
  proposal : Bool
  /-- 'po osnovu spola' / 'na osnovu spola'. -/
  onSexGround : Bool
  /-- 'neželjeno ponašanje'. -/
  unwanted : Bool
  /-- 'kojim se želi povrijediti dostojanstvo …'. -/
  aimDignity : Bool
  /-- '… i stvoriti zastrašujuće, neprijateljsko, degradirajuće, ponižavajuće ili uvredljivo okruženje'. -/
  aimEnvironment : Bool
  /-- 'ili kojim se postiže takav učinak'. -/
  effect : Bool
  /-- Violence on the ground of sex (state čl. 6 st. 2) or sexual harassment (čl. 5 st. 2), the other two acts of čl. 29. -/
  violenceOrSexual : Bool
  /-- The three goods of čl. 29 are endangered. -/
  peace : Bool
  mind : Bool
  body : Bool
  /-- The court found a ground to go below the range or to a milder kind of penalty. -/
  mitigated : Bool
  /-- The two descriptions are of one offence. -/
  oneOffence : Bool
  /-- Where they are two offences: the one this sentence is for. -/
  sentenceFor : Description
  deriving Repr, DecidableEq

/-- The principal penalty fixed for the offence (RS čl. 44 st. 4: only one). A fine is one within the limits of the RS code.
Prison is counted in full months; the days that may be added below six months (čl. 46 st. 2) play no part here. -/
inductive Sentence where
  | fine
  | prison (months : Nat)
  deriving Repr, DecidableEq

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

def genderSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)"
    article := article }

def stateCodeSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

/-- State čl. 5 st. 1: 'Uznemiravanje je svako neželjeno ponašanje po osnovu spola kojim se želi povrijediti dostojanstvo osobe
ili grupe osoba i stvoriti zastrašujuće, neprijateljsko, degradirajuće, ponižavajuće ili uvredljivo okruženje ili kojim se
postiže takav učinak.' -/
def Harassment (s : Situation) : Prop :=
  s.unwanted = true ∧ s.onSexGround = true ∧ ((s.aimDignity = true ∧ s.aimEnvironment = true) ∨ s.effect = true)

/-- RS čl. 210 st. 1: 'Ko na radu ili u vezi s radom drugog vrijeđa, ponižava, zlostavlja ili na drugi način uznemirava i time
naruši njegovo zdravlje, kazniće se novčanom kaznom ili kaznom zatvora do dvije godine.' St. 2: 'Gonjenje … preduzima se po
prijedlogu.' Territory: čl. 10 st. 1. The article has no graver form. -/
def rsScope (s : Situation) : Prop :=
  s.inRS = true ∧ s.ordinaryOffender = true ∧ s.atWork = true ∧ s.harasses = true ∧ s.healthDamaged = true ∧
    s.proposal = true ∧ (s.oneOffence = true ∨ s.sentenceFor = .rs)

/-- State čl. 29: 'Ko na osnovu spola vrši nasilje, uznemiravanje ili seksualno uznemiravanje kojim se ugrozi mir, duševno
zdravlje i tjelesni integritet kaznit će se kaznom zatvora od 6 mjeseci do 5 godina.' The three goods are joined by 'i': all
three must be endangered. Territory: state Krivični zakon čl. 8 st. 1. -/
def stateScope (s : Situation) : Prop :=
  s.inBiH = true ∧ s.ordinaryOffender = true ∧
    (Harassment s ∨ (s.onSexGround = true ∧ s.violenceOrSexual = true)) ∧
    s.peace = true ∧ s.mind = true ∧ s.body = true ∧
    (s.oneOffence = true ∨ s.sentenceFor = .state)

/-- RS čl. 53: when a court may impose a penalty milder than the one laid down, or of a milder kind. -/
def exMitRS : Exception Situation := ⟨rsSrc "čl. 53", fun s => s.mitigated = true⟩
/-- State Krivični zakon čl. 49: 'Sud može učiniocu odmjeriti kaznu ispod granice propisane zakonom ili izreći blažu vrstu
kazne'. -/
def exMitState : Exception Situation := ⟨stateCodeSrc "čl. 49", fun s => s.mitigated = true⟩

/-- 'novčanom kaznom ili kaznom zatvora do dvije godine'; prison is at least three months (čl. 46 st. 1). -/
def InRS : Sentence → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ 24

/-- 'kaznom zatvora od 6 mjeseci do 5 godina'. No fine. -/
def InState : Sentence → Prop
  | .fine => False
  | .prison m => 6 ≤ m ∧ m ≤ 60

/-- What čl. 210 st. 1 lets the court impose. -/
def rsBand : Norm Situation Sentence :=
  { source := rsSrc "čl. 210 st. 1", scope := rsScope, exceptions := [exMitRS]
    deontic := .permission fun _ c => InRS c }

/-- What čl. 29 binds the court to. -/
def stateBand : Norm Situation Sentence :=
  { source := genderSrc "čl. 29", scope := stateScope, exceptions := [exMitState]
    deontic := .duty fun _ c => InState c }

/-- In a firm in RS a foreman insults and humiliates a worker for months because she is a woman, and pushes her about at the
machine, to drive her out. She lives in fear and falls ill with anxiety; her peace, mental health and bodily integrity are
endangered. The conduct is not of a sexual nature. She has proposed prosecution, and there is no mitigating ground. -/
def witness : Situation :=
  { inRS := true, inBiH := true, ordinaryOffender := true, atWork := true, harasses := true, healthDamaged := true
    proposal := true, onSexGround := true, unwanted := true, aimDignity := true, aimEnvironment := true, effect := true
    violenceOrSexual := false, peace := true, mind := true, body := true, mitigated := false
    oneOffence := true, sentenceFor := .rs }

theorem rs_applies : rsBand.applies witness :=
  ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩, by simp [rsBand, exMitRS, witness]⟩

theorem state_applies : stateBand.applies witness :=
  ⟨⟨rfl, rfl, Or.inl ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩, rfl, rfl, rfl, Or.inl rfl⟩,
    by simp [stateBand, exMitState, witness]⟩

/-- **BIH-3820.** For the foreman of `witness` čl. 210 st. 1 lets the court impose a fine; čl. 29 knows only prison, of six months
at least. The rules belong to different legal orders and neither yields, so nothing settles the pair. -/
theorem conflict : GenuineConflict rsBand stateBand :=
  ⟨witness, ⟨rs_applies, state_applies, .fine, trivial, fun h => h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The other end of the ranges -/

/-- The same norms with the roles changed: what čl. 29 lets the court impose, what čl. 210 binds it to. -/
def stateMay : Norm Situation Sentence := { stateBand with deontic := .permission fun _ c => InState c }
def rsMust : Norm Situation Sentence := { rsBand with deontic := .duty fun _ c => InRS c }

/-- Three years are within čl. 29 and above the ceiling of čl. 210 st. 1; mitigation never lifts a ceiling. -/
theorem conflict_ceiling : GenuineConflict stateMay rsMust :=
  ⟨witness, ⟨state_applies, rs_applies, .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If the act were two offences, each range would bound its own sentence (RS čl. 56 st. 1, state čl. 53 st. 1). -/
theorem no_collision_if_two (s : Situation) (h : s.oneOffence = false) : ¬ Collide rsBand stateBand s := by
  rintro ⟨⟨⟨_, _, _, _, _, _, h1⟩, _⟩, ⟨⟨_, _, _, _, _, _, h2⟩, _⟩, _⟩
  rw [h] at h1 h2
  rcases h1 with h1 | h1
  · cases h1
  · rcases h2 with h2 | h2
    · cases h2
    · rw [h1] at h2; cases h2

/-- If a court applied only the rules of its own legal order (`own` says which court tries the case), nothing would collide. -/
theorem no_collision_if_own_law_only (own : Situation → Description) (s : Situation) :
    ¬ Collide { rsBand with scope := fun t => rsScope t ∧ own t = .rs }
      { stateBand with scope := fun t => stateScope t ∧ own t = .state } s := by
  rintro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, h2⟩, _⟩, _⟩
  rw [h1] at h2; cases h2

/-- Neither rule is the special one, even if they stood in one legal order: čl. 210 also covers harassment for another reason,
čl. 29 also harassment outside work. -/
theorem conditions_cross : ¬ MoreSpecific rsBand stateBand ∧ ¬ MoreSpecific stateBand rsBand := by
  constructor
  · refine not_moreSpecific_of (t := { witness with onSexGround := false }) ?_ ?_
    · exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩
    · rintro ⟨_, _, h | h, _⟩
      · exact absurd h.2.1 (by decide)
      · exact absurd h.1 (by decide)
  · refine not_moreSpecific_of (t := { witness with atWork := false }) ?_ ?_
    · exact ⟨rfl, rfl, Or.inl ⟨rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩, rfl, rfl, rfl, Or.inl rfl⟩
    · rintro ⟨_, _, h, _⟩
      exact absurd h (by decide)

end BihLaw.Findings.Bih3820CrossCheck
