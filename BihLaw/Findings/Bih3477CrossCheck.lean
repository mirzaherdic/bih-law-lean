import BihLaw.Defeasible

/-!
# BIH-3477: second, independent formalization (MH-2550)

Čl. 214 st. 1 (offences against labour rights) and čl. 396 st. 2 (offences against general safety) both punish the person responsible for
safety at work who does not follow the rules on it and so endangers life. The same person, the same omission and the same danger to the same
worker: read as one offence, sentenced within one range (čl. 52 st. 1).
-/

namespace BihLaw.Findings.Bih3477CrossCheck

open BihLaw

/-- Krivični zakonik Republike Srpske, consolidated text. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- A main sentence (čl. 44 st. 4: only one of the penalties laid down may be the main one): a fine, or prison in months. -/
inductive Penalty where
  | fine
  | prison (months : Nat)
  deriving Repr, DecidableEq

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from three months (čl. 46 st. 1) to `hi` months. -/
def FineOrPrison (hi : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- 'Kaznom zatvora od … do …', in months. -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- One omission of one person. -/
structure Situation where
  /-- 'lice odgovorno za preduzimanje mjera zaštite na radu' -/
  responsibleForSafety : Bool
  /-- 'u rudnicima, tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi' -/
  placeOfWork : Bool
  /-- He breaks a law or another rule on safety at work. -/
  breaksSafetyRules : Bool
  /-- 'svjesno' -/
  knowingly : Bool
  /-- 'ne postavi zaštitne uređaje ili ih ne održava u ispravnom stanju, ili ih u slučaju potrebe ne stavi u funkciju' -/
  deviceOmitted : Bool
  /-- He follows none of the rules at all: the strict sense of 'uopšte ne postupa po propisima'. -/
  followsNoRule : Bool
  /-- Danger to the life of a worker. -/
  workerLife : Bool
  /-- Danger to the health, not the life, of a worker. -/
  workerHealth : Bool
  /-- Danger to the life of other people. -/
  othersLife : Bool
  /-- 'imovinu većih razmjera' -/
  largeProperty : Bool
  /-- The danger is intended or accepted (čl. 32; čl. 28 st. 2). -/
  dangerIntended : Bool
  /-- A continued offence, whose ceiling is half higher (čl. 57 st. 5). -/
  continued : Bool

/-- The ceiling in months, half higher for a continued offence. -/
def ceiling (s : Situation) (m : Nat) : Nat := if s.continued then m + m / 2 else m

/-- Čl. 214 st. 1: 'Lice odgovorno za preduzimanje mjera zaštite na radu koje se svjesno ne pridržava zakona ili drugih propisa o mjerama
zaštite na radu usljed čega nastupi opasnost za život ili zdravlje radnika, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine.'
Whether the danger too must be intended is not asked here: the witness meets both answers. -/
def labour : Norm Situation Penalty where
  source := kz "čl. 214 st. 1, čl. 52 st. 1"
  scope s := s.responsibleForSafety = true ∧ s.breaksSafetyRules = true ∧ s.knowingly = true ∧
    (s.workerLife = true ∨ s.workerHealth = true)
  deontic := .duty fun s p => FineOrPrison (ceiling s 12) p

/-- Čl. 396 st. 2: 'Kaznom iz stava 1. ovog člana kazniće se i lice koje je odgovorno za preduzimanje mjera zaštite na radu u rudnicima,
tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi, koje ne postavi zaštitne uređaje ili ih ne održava u ispravnom stanju,
ili ih u slučaju potrebe ne stavi u funkciju, ili uopšte ne postupa po propisima o mjerama zaštite na radu i tako prouzrokuje opasnost za život
ljudi ili imovinu većih razmjera.' St. 1: 'kaznom zatvora od jedne do pet godina'. Negligence falls under st. 3. -/
def generalSafety : Norm Situation Penalty where
  source := kz "čl. 396 st. 2 i 1, čl. 52 st. 1"
  scope s := s.responsibleForSafety = true ∧ s.placeOfWork = true ∧ (s.deviceOmitted = true ∨ s.breaksSafetyRules = true) ∧
    (s.workerLife = true ∨ s.othersLife = true ∨ s.largeProperty = true) ∧ s.dangerIntended = true
  deontic := .permission fun s p => Prison 12 (ceiling s 60) p

/-- The safety officer of a factory knowingly does not have the guard the rules demand put on a press, and accepts that the worker at it may
be killed. -/
def witness : Situation :=
  { responsibleForSafety := true, placeOfWork := true, breaksSafetyRules := true, knowingly := true, deviceOmitted := true
    followsNoRule := false, workerLife := true, workerHealth := false, othersLife := false, largeProperty := false
    dangerIntended := true, continued := false }

/-- Only čl. 214: the omission endangers the workers' health alone. -/
def healthOnly : Situation := { witness with workerLife := false, workerHealth := true }

/-- Only čl. 396: the omission endangers visitors, no worker. -/
def visitors : Situation := { witness with workerLife := false, othersLife := true }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled generalSafety labour ∧ ¬ Settled labour generalSafety :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := visitors)
      (by simp [generalSafety, visitors, witness]) (by simp [labour, visitors, witness]))
    (not_moreSpecific_of (t := healthOnly)
      (by simp [labour, healthOnly, witness]) (by simp [generalSafety, healthOnly, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- `witness` meets both articles, on the first limb of čl. 396 st. 2, so the sense of 'uopšte' does not matter. Three years of prison lie in
the range of čl. 396 st. 2 and above that of čl. 214 st. 1; no mitigation lifts a ceiling. -/
theorem conflict : GenuineConflict generalSafety labour := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 36, ?_, ?_⟩, unsettled⟩
  · simp [generalSafety, witness]
  · simp [labour, witness]
  · simp [ceiling, witness, Prison]
  · simp [ceiling, witness, FineOrPrison]

/-- Čl. 214 for a danger to life alone, and with the danger intended: its narrowest reading. -/
def labourLife : Norm Situation Penalty :=
  { labour with scope := fun s => s.responsibleForSafety = true ∧ s.placeOfWork = true ∧ s.breaksSafetyRules = true ∧
      s.knowingly = true ∧ s.workerLife = true ∧ s.dangerIntended = true }

/-- Control: were 'život' and 'zdravlje' compared one by one, the danger in čl. 214 always intended, and any breach enough for čl. 396 st. 2,
čl. 214 would be the narrower rule for a worker's life and prevail. The finding compares the class whole. -/
theorem settled_if_life_compared_alone : Settled labourLife generalSafety := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, visitors, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s ⟨h1, h2, h3, _, h5, h6⟩
    exact ⟨h1, h2, Or.inr h3, Or.inl h5, h6⟩
  · simp [generalSafety, visitors, witness]
  · simp [labourLife, visitors, witness]

/-- Čl. 396 st. 2 with 'uopšte ne postupa' in its strict sense: none of the rules is followed. -/
def generalSafetyStrict : Norm Situation Penalty :=
  { generalSafety with scope := fun s => s.responsibleForSafety = true ∧ s.placeOfWork = true ∧
      (s.deviceOmitted = true ∨ s.followsNoRule = true) ∧
      (s.workerLife = true ∨ s.othersLife = true ∨ s.largeProperty = true) ∧ s.dangerIntended = true }

/-- With that sense even a danger to life compared alone leaves the conditions crossing: a man sent, against the rules, into a pit without
training, where all devices are in place, falls under čl. 214 only. -/
theorem crosses_if_strict : ¬ MoreSpecific labourLife generalSafetyStrict ∧ ¬ MoreSpecific generalSafetyStrict labourLife :=
  ⟨not_moreSpecific_of (t := { witness with deviceOmitted := false })
      (by simp [labourLife, witness]) (by simp [generalSafetyStrict, witness]),
    not_moreSpecific_of (t := visitors)
      (by simp [generalSafetyStrict, visitors, witness]) (by simp [labourLife, visitors, witness])⟩

/-- Control: were the omission two offences (čl. 56 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 12 60 a ∧ FineOrPrison 12 b :=
  ⟨.prison 36, .prison 12, by simp [Prison], by simp [FineOrPrison]⟩

end BihLaw.Findings.Bih3477CrossCheck
