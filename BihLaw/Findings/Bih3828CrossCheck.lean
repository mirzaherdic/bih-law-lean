import BihLaw.Defeasible

/-!
# BIH-3828, blind cross-check (MH-2546)

Independent second formalization, from the claim and the corpus text only. Čl. 180 st. 1 and čl. 146 st. 1 both punish the person who for gain
recruits a child for prostitution. The court must keep to the range of the offence (čl. 52 st. 1). The sentence used lies above a ceiling, so
mitigation (čl. 53, 54) does not matter; it is also above twelve years, the most a continued offence of čl. 180 st. 1 could give (čl. 57
st. 5).
-/

namespace BihLaw.Findings.Bih3828CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The punishment for the one offence: prison as the main one, in months, with or without a fine beside it (čl. 44 st. 2 and 4). Neither
article lets a fine take the place of prison. -/
structure Penalty where
  months : Nat
  fine : Bool
  deriving DecidableEq

/-- What is done with the child. -/
inductive Act where
  /-- the child is recruited by persuasion: 'vrbuje' (čl. 146), 'navodi, podstiče ili namamljuje' (čl. 180) -/
  | recruits
  /-- another act of čl. 146 st. 1 that hands the child over: 'preda, proda, …', for čl. 180 'omogući njegovu predaju drugome' -/
  | handsOver
  /-- the child is bought, moved, hidden, held or received, and nothing of čl. 180 st. 1 is done -/
  | movesOrHolds
  /-- part in organising or running the services, with no act of čl. 146 st. 1 -/
  | organises
  deriving DecidableEq

/-- One child (so not čl. 180 st. 3), and none of the graver forms of čl. 146 st. 2 and 5 to 7: no force, threat, deceit or abuse of a
position, no organised group, no official, no grave injury or death. -/
structure Situation where
  /-- the person is under eighteen (čl. 123 st. 1 tač. 7) -/
  child : Bool
  act : Act
  /-- the aim is that the child gives sexual services ('prostitucija', 'pružanje seksualnih usluga'); if not, another exploitation of
  čl. 146 st. 1 -/
  forProstitution : Bool
  /-- 'radi zarade ili druge koristi': an offence 'iz koristoljublja' (čl. 44 st. 5) -/
  forGain : Bool
  /-- the offender knows that it is a child -/
  knows : Bool
  /-- the offender had to and could know it -/
  couldKnow : Bool

/-- Čl. 180 st. 1: 'Ko, radi zarade ili druge koristi, dijete navodi, podstiče ili namamljuje na pružanje seksualnih usluga ili na drugi način
omogući njegovu predaju drugome radi pružanja seksualnih usluga, ili na bilo koji način učestvuje u organizovanju ili vođenju pružanja
seksualnih usluga, a znao je ili je morao i mogao znati da se radi o djetetu, kazniće se kaznom zatvora od jedne do osam godina i novčanom
kaznom.' -/
def childProstitution : Norm Situation Penalty where
  source := kz "čl. 180 st. 1, čl. 52 st. 1"
  scope s := s.child = true ∧ s.forGain = true ∧ s.act ≠ .movesOrHolds ∧ s.forProstitution = true ∧
    (s.knows = true ∨ s.couldKnow = true)
  deontic := .duty fun _ p => 12 ≤ p.months ∧ p.months ≤ 96 ∧ p.fine = true

/-- Čl. 146 st. 1: 'Ko vrbuje, preveze, prebaci, preda, proda, kupi, posreduje u prodaji, sakriva, drži ili prihvati dijete radi iskorištavanja
ili eksploatacije njegovog rada, vršenja krivičnog djela, prostitucije ili drugih oblika seksualnog iskorištavanja, …, kazniće se kaznom
zatvora od pet do dvadeset godina.' It says nothing of negligence, so intent covers the age (čl. 28 st. 2). A fine beside prison is allowed
only for an offence for gain: 'Za krivična djela učinjena iz koristoljublja novčana kazna kao sporedna kazna može se izreći i kad nije
propisana zakonom' (čl. 44 st. 5). -/
def childTrafficking : Norm Situation Penalty where
  source := kz "čl. 146 st. 1, čl. 44 st. 5, čl. 52 st. 1"
  scope s := s.child = true ∧ s.act ≠ .organises ∧ s.knows = true
  deontic := .permission fun s p => 60 ≤ p.months ∧ p.months ≤ 240 ∧ (p.fine = true → s.forGain = true)

/-- A man persuades a girl he knows to be sixteen to give sexual services to clients he finds, and keeps part of the money. -/
def witness : Situation :=
  { child := true, act := .recruits, forProstitution := true, forGain := true, knows := true, couldKnow := true }

/-- Only čl. 146: the child is recruited for forced work. -/
def forLabour : Situation := { witness with forProstitution := false }

/-- Only čl. 180: someone keeps the accounts of the services and recruits nobody. -/
def runsBusiness : Situation := { witness with act := .organises }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled childTrafficking childProstitution ∧ ¬ Settled childProstitution childTrafficking :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := forLabour)
      (by simp [childTrafficking, forLabour, witness]) (by simp [childProstitution, forLabour, witness]))
    (not_moreSpecific_of (t := runsBusiness)
      (by simp [childProstitution, runsBusiness, witness]) (by simp [childTrafficking, runsBusiness, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The girl is persuaded for gain to give sexual services (čl. 180 st. 1), and so recruited for prostitution (čl. 146 st. 1). Fifteen years of
prison and a fine are allowed by čl. 146 st. 1 with čl. 44 st. 5 and lie above the range of čl. 180 st. 1. -/
theorem conflict : GenuineConflict childTrafficking childProstitution := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ⟨180, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [childTrafficking, witness]
  · simp [childProstitution, witness]
  · simp [witness]
  · simp [witness]

/-- Prison without a fine is another sentence čl. 146 st. 1 allows and čl. 180 st. 1 does not, also inside the common part of the ranges. -/
theorem no_fine_collides :
    (60 ≤ 72 ∧ 72 ≤ 240) ∧ ¬ (12 ≤ (Penalty.mk 72 false).months ∧ (Penalty.mk 72 false).months ≤ 96 ∧ (Penalty.mk 72 false).fine = true) := by
  simp

/-- Čl. 180 st. 1 cut down to recruiting and handing over a child whose age is known. -/
def recruitingAlone : Norm Situation Penalty :=
  { childProstitution with scope := fun s => childProstitution.scope s ∧ s.act ≠ .organises ∧ s.knows = true }

/-- Control: compared on that part alone, čl. 180 st. 1 would be the special rule and prevail. The paragraph has one range for all its ways of
acting and the articles are compared whole, so the finding does not take this reading. -/
theorem settled_if_recruiting_alone : Settled recruitingAlone childTrafficking :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2.1, h.2.2⟩, forLabour,
      by simp [childTrafficking, forLabour, witness], by simp [recruitingAlone, childProstitution, forLabour, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 56 st. 1), a sentence in each range would honour both. The finding reads it as one: the same
recruiting of the same child for the same prostitution. -/
theorem no_collision_if_two : (∃ m, 60 ≤ m ∧ m ≤ 240) ∧ ∃ m, 12 ≤ m ∧ m ≤ 96 :=
  ⟨⟨180, by omega⟩, ⟨96, by omega⟩⟩

end BihLaw.Findings.Bih3828CrossCheck
