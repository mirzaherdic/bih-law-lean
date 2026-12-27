import BihLaw.Defeasible

/-!
# BIH-3581, blind cross-check (MH-2537)

Independent second formalization, from the claim and the corpus text only. Čl. 217 (taking a bribe) and čl. 218 (giving one) each
punish also 'ko posreduje pri ovakvom podmićivanju službene ili odgovorne osobe', with different ranges. The court must keep to the range
of the offence (čl. 48 st. 1). The sentences used lie above a ceiling, so mitigation (čl. 49, 50) does not matter.
-/

namespace BihLaw.Findings.Bih3581CrossCheck

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- The main punishment for the one offence (čl. 40, čl. 41 st. 3). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- A range of prison without a fine in its place, in months. Where the article names no maximum it is the general one of čl. 42 st. 1,
twenty years: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def FineOrPrison (hi : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- One act of mediation by one person, neither the official nor the giver, in one bribery. -/
structure Situation where
  /-- the person 'posreduje': carries demands, promises or the gift between the two -/
  mediates : Bool
  /-- the one to be bribed is an official or responsible person in the institutions of BiH, a foreign official, an international civil
  servant, an arbitrator or a lay judge -/
  coveredOfficial : Bool
  /-- that person 'zahtijeva ili primi dar ili kakvu drugu korist' or 'primi obećanje', for themselves or another -/
  officialDemandsOrTakes : Bool
  /-- someone 'učini ili obeća dar ili kakvu drugu korist' to that person, for them or another -/
  giverGivesOrPromises : Bool
  /-- the bribe is for a breach: to do 'što ne bi smjela izvršiti' or not to do 'što bi morala izvršiti' (st. 1 of both articles);
  otherwise for a due act or a due omission (st. 2 of both) -/
  forBreach : Bool

/-- The ranges of čl. 217: st. 1 'od jedne do deset godina', st. 2 'od šest mjeseci do pet godina'. -/
def TakingRange (s : Situation) : Penalty → Prop :=
  if s.forBreach = true then Prison 12 120 else Prison 6 60

/-- The ranges of čl. 218: st. 1 'od šest mjeseci do pet godina', st. 2 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def GivingRange (s : Situation) : Penalty → Prop :=
  if s.forBreach = true then Prison 6 60 else FineOrPrison 36

/-- Čl. 217 st. 1: the official 'zahtijeva ili primi dar ili kakvu drugu korist … ili … primi obećanje dara …, da u okviru svoje funkcije
izvrši što ne bi smjela izvršiti ili da ne izvrši što bi morala izvršiti ili ko posreduje pri ovakvom podmićivanju službenog ili odgovornog
lica'; st. 2 the same for a due act. 'Ovakvo podmićivanje' is the bribery the paragraph describes: the official demands or takes. -/
def mediatingTaking : Norm Situation Penalty where
  source := kz "čl. 217 st. 1 i 2, čl. 48 st. 1"
  scope s := s.mediates = true ∧ s.coveredOfficial = true ∧ s.officialDemandsOrTakes = true
  deontic := .permission fun s p => TakingRange s p

/-- Čl. 218 st. 1: 'Ko službenoj ili odgovornoj osobi … učini ili obeća dar ili kakvu drugu korist za njega ili drugo lice, da u okviru svoje
funkcije izvrši što ne bi smjela izvršiti ili da ne izvrši što bi morala izvršiti, ili ko posreduje pri ovakvom podmićivanju službene ili
odgovorne osobe'; st. 2 the same for a due act. Here someone gives or promises. St. 3 (release of one who gave the bribe on demand and
reported it) is for the giver ('koji je dao mito') and lets the court release, it moves no ceiling. -/
def mediatingGiving : Norm Situation Penalty where
  source := kz "čl. 218 st. 1 i 2, čl. 48 st. 1"
  scope s := s.mediates = true ∧ s.coveredOfficial = true ∧ s.giverGivesOrPromises = true
  deontic := .duty fun s p => GivingRange s p

/-- A go-between brings a foreign official's demand for money to a trader and takes the trader's money to the official, who is to let
something pass that must be stopped. The go-between serves both sides, so the case also meets a reading that gives čl. 217 to the
official's helper and čl. 218 to the giver's. A foreign official holds no office in a body paid from public funds of BiH, so čl. 219b,
which has its own go-between with the same ranges of prison (st. 1 to 4), is not in play. -/
def witness : Situation :=
  { mediates := true, coveredOfficial := true, officialDemandsOrTakes := true, giverGivesOrPromises := true, forBreach := true }

/-- The same, for an act the official had to do anyway. -/
def witnessDueAct : Situation := { witness with forBreach := false }

/-- Only čl. 217: the go-between carries the demand and nobody gives or promises anything. -/
def demandRefused : Situation := { witness with giverGivesOrPromises := false }

/-- Only čl. 218: the go-between carries the promise and the official will not hear of it. -/
def promiseRefused : Situation := { witness with officialDemandsOrTakes := false }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled mediatingTaking mediatingGiving ∧ ¬ Settled mediatingGiving mediatingTaking :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := demandRefused)
      (by simp [mediatingTaking, demandRefused, witness]) (by simp [mediatingGiving, demandRefused, witness]))
    (not_moreSpecific_of (t := promiseRefused)
      (by simp [mediatingGiving, promiseRefused, witness]) (by simp [mediatingTaking, promiseRefused, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The go-between mediates in a bribery in which the official demands and takes (čl. 217 st. 1) and the trader gives (čl. 218 st. 1).
Seven years of prison lie in the range of the first and above that of the second. -/
theorem conflict : GenuineConflict mediatingTaking mediatingGiving := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 84, ?_, ?_⟩, unsettled⟩
  · simp [mediatingTaking, witness]
  · simp [mediatingGiving, witness]
  · simp [TakingRange, witness, Prison]
  · simp [GivingRange, witness, Prison]

/-- The second pair of the claim: for a due act four years lie in the range of čl. 217 st. 2 and above that of čl. 218 st. 2. -/
theorem conflict_due_act : GenuineConflictAt mediatingTaking mediatingGiving witnessDueAct := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 48, ?_, ?_⟩, unsettled⟩
  · simp [mediatingTaking, witnessDueAct, witness]
  · simp [mediatingGiving, witnessDueAct, witness]
  · simp [TakingRange, witnessDueAct, witness, Prison]
  · simp [GivingRange, witnessDueAct, witness, FineOrPrison]

/-- Control: were the act two offences (čl. 53 st. 1), a sentence in each range would honour both. The finding reads it as one: the same
mediation of the same gift to the same official. -/
theorem no_collision_if_two : ∃ a b : Penalty, TakingRange witness a ∧ GivingRange witness b :=
  ⟨.prison 84, .prison 60, by simp [TakingRange, witness, Prison], by simp [GivingRange, witness, Prison]⟩

end BihLaw.Findings.Bih3581CrossCheck
