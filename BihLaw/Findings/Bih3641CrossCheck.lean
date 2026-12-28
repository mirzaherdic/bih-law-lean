import BihLaw.Defeasible

/-!
# BIH-3641, blind cross-check (MH-2722)

Independent second formalization, from the claim and the corpus text only. Čl. 183 st. 4 punishes the official who, in service, commits the act of
st. 2 (breaking into a computer database of personal data, using the data without authority or making them available to another); čl. 190
punishes the official or responsible person who unlawfully collects, processes or uses personal data without the person's consent.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo': each provision allows every sentence of its
range and forbids every other. Prison lasts from 30 days to 20 years (čl. 43 st. 1); 30 days are written as one month. Čl. 50 and 51 lower
a minimum and never lift a maximum.
-/

namespace BihLaw.Findings.Bih3641CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least prison sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three
years to one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- What the court imposes: a fine in daily amounts (čl. 47) or prison in months. -/
inductive Sentence where
  | fine (days : Nat)
  | prison (months : Nat)

/-- The sentence lies in the range of the provision: a fine of 5 to 360 daily amounts (čl. 47 st. 2) only where `fine` says that the provision
lays one down, prison from `lo` to `hi` months, with the minimum lowered where čl. 50 is met. Čl. 51 st. 1 puts a fine in the place of
prison only where no minimum is laid down (f), so never where a provision asks for prison 'od …'. -/
def InRange (mitigating fine : Bool) (lo hi : Nat) : Sentence → Prop
  | .fine d => fine = true ∧ 5 ≤ d ∧ d ≤ 360
  | .prison p => (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- Who acts. -/
inductive Offender where
  /-- 'službeno lice' (čl. 2 st. 3) -/
  | official
  /-- 'odgovorno lice' (čl. 2 st. 5) who is no official -/
  | responsible
  | other
  deriving DecidableEq

/-- One person's dealing with the personal data of one individual. -/
structure Situation where
  offender : Offender
  /-- 'u obavljanju službe' -/
  inService : Bool
  /-- the data are in a 'kompjuterska baza ličnih podataka' -/
  inComputerBase : Bool
  /-- 'neovlašteno prodre' into the base -/
  breaksIn : Bool
  /-- uses the data -/
  uses : Bool
  /-- makes them available to another person -/
  discloses : Bool
  /-- 'prikuplja, obrađuje' -/
  collectsOrProcesses : Bool
  /-- 'neovlašteno': without authority to do so -/
  unauthorized : Bool
  /-- 'pristanak pojedinca' -/
  consent : Bool
  /-- 'protivno zakonskim uslovima' -/
  againstLegalConditions : Bool
  /-- 'suprotno zakonu dozvoljenoj svrsi njihova prikupljanja' -/
  againstPurpose : Bool
  /-- 's ciljem da sebi ili drugom pribavi kakvu korist ili da drugom nanese kakvu štetu' (čl. 183 st. 3) -/
  forGainOrHarm : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 183 st. 4: 'Službeno lice koje učini krivično djelo iz stavova 1, 2 i 3 ovog člana u obavljanju službe, kaznit će se za djelo iz stavova 1
i 2 ovog člana zatvorom od tri mjeseca do tri godine'; st. 2: 'Ko neovlašteno prodre u kompjutersku bazu ličnih podataka ili te podatke
neovlašteno koristi ili ih učini dostupnim drugom licu'. With the aim of st. 3 the range is six months to five years. -/
def database : Norm Situation Sentence where
  source := kz "čl. 183 st. 4 u vezi sa st. 2, čl. 2 st. 3, čl. 49 st. 1"
  scope s := s.offender = .official ∧ s.inService = true ∧ s.inComputerBase = true ∧ s.unauthorized = true ∧
    (s.breaksIn = true ∨ s.uses = true ∨ s.discloses = true)
  exceptions := [{ source := kz "čl. 183 st. 4 u vezi sa st. 3", holds := fun s => s.forGainOrHarm = true }]
  deontic := .duty fun s => InRange s.mitigating false 3 36

/-- Čl. 190: 'Službeno ili odgovorno lice u Brčko distriktu koje bez pristanka pojedinca protivno zakonskim uslovima prikuplja, obrađuje ili
koristi njegove lične podatke ili te podatke koristi suprotno zakonu dozvoljenoj svrsi njihova prikupljanja, kaznit će se novčanom kaznom ili
kaznom zatvora do šest mjeseci.' 'Bez pristanka' is read as a condition of both acts. -/
def personalData : Norm Situation Sentence where
  source := kz "čl. 190, čl. 2 st. 3 i 5, čl. 47 st. 2, čl. 49 st. 1"
  scope s := s.offender ≠ .other ∧ s.consent = false ∧
    (((s.collectsOrProcesses = true ∨ s.uses = true) ∧ s.againstLegalConditions = true) ∨ (s.uses = true ∧ s.againstPurpose = true))
  deontic := .permission fun s => InRange s.mitigating true 1 6

/-- An official of the register with access to its database looks up, at work, a neighbour's data and uses them for a private curiosity, without
authority, without the neighbour's consent and against the law. She seeks no gain and no harm. -/
def witness : Situation :=
  { offender := .official, inService := true, inComputerBase := true, breaksIn := false, uses := true, discloses := false
    collectsOrProcesses := false, unauthorized := true, consent := false, againstLegalConditions := true, againstPurpose := true
    forGainOrHarm := false, mitigating := false }

/-- Only čl. 183: she does it at the neighbour's own wish, still without authority to use the base. -/
def withConsent : Situation := { witness with consent := true }

/-- Only čl. 190: the data are in a paper file. -/
def paperFile : Situation := { witness with inComputerBase := false }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled personalData database ∧ ¬ Settled database personalData :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := paperFile) (by simp [personalData, paperFile, witness]) (by simp [database, paperFile, witness]))
    (not_moreSpecific_of (t := withConsent) (by simp [database, withConsent, witness]) (by simp [personalData, withConsent, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The official who uses the neighbour's data: čl. 190 lets the court impose a fine, čl. 183 st. 4 asks for prison of at least three months.
Mitigating circumstances (`m`) lower that to 30 days and never to a fine. -/
theorem genuine_at (m : Bool) : GenuineConflictAt personalData database { witness with mitigating := m } :=
  ⟨⟨by simp [Norm.applies, personalData, witness], by simp [Norm.applies, database, witness], .fine 60,
    by simp [InRange], by simp [InRange]⟩, unsettled⟩

theorem conflict : GenuineConflict personalData database := ⟨_, genuine_at false⟩

/-! ## The use of data compared alone

Breaking in, using and disclosing are different acts, so čl. 183 may also be compared by the use alone. -/

def databaseUse : Norm Situation Sentence :=
  { database with scope := fun s => s.offender = .official ∧ s.inService = true ∧ s.inComputerBase = true ∧ s.unauthorized = true ∧ s.uses = true }

/-- The conditions still cross: čl. 190 names the person's consent and čl. 183 asks only for the missing authority. -/
theorem conflict_by_use : GenuineConflict personalData databaseUse :=
  ⟨witness, ⟨by simp [Norm.applies, personalData, witness], by simp [Norm.applies, databaseUse, database, witness], .fine 60,
    by simp [InRange], by simp [InRange]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := paperFile) (by simp [personalData, paperFile, witness]) (by simp [databaseUse, paperFile, witness]))
      (not_moreSpecific_of (t := withConsent) (by simp [databaseUse, withConsent, witness]) (by simp [personalData, withConsent, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The use of data 'neovlašteno' if that word meant: without the person's consent and against the legal conditions. -/
def databaseUseAsUnlawful : Norm Situation Sentence :=
  { databaseUse with scope := fun s => databaseUse.scope s ∧ s.consent = false ∧ s.againstLegalConditions = true }

/-- Control: on that meaning, and by the use alone, čl. 183 st. 4 is the narrower rule and prevails. -/
theorem settled_if_unauthorized_is_unlawful : Settled databaseUseAsUnlawful personalData :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s h => by
        simp only [databaseUseAsUnlawful, databaseUse] at h
        simp [personalData, h],
      paperFile, by simp [personalData, paperFile, witness], by simp [databaseUseAsUnlawful, databaseUse, paperFile, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false true 1 6 a ∧ InRange false false 3 36 b :=
  ⟨.fine 60, .prison 12, by simp [InRange]⟩

end BihLaw.Findings.Bih3641CrossCheck
