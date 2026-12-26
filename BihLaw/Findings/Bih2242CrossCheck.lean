import BihLaw.Defeasible

/-!
# BIH-2242, blind cross-check (MH-1963)

Independent second formalization, from the claim and the corpus text only. Čl. 247 st. 1 (abuse of powers in business) and čl. 383 st. 3 (abuse of position,
benefit over 50,000 KM) both reach the manager who breaks their powers over a company's property for the company's gain. Čl. 49 st. 1 binds
the court to 'granicama koje su zakonom propisane za to krivično djelo'. Mitigation (čl. 50, 51) lowers floors only: the witness
sentence breaks a ceiling, so it plays no part.
-/

namespace BihLaw.Findings.Bih2242CrossCheck

/-- The main punishment for the one offence. -/
inductive Penalty where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- Čl. 2 st. 3 and 6. A person who is both an official and a manager counts as `official` here. -/
inductive Capacity where
  /-- 'službena osoba' (čl. 2 st. 3) -/
  | official
  /-- 'odgovorna osoba' in a company or another legal person (čl. 2 st. 6, first sentence) -/
  | responsible
  | neither
  deriving DecidableEq

/-- The points of čl. 247 st. 1. -/
inductive Act where
  /-- tač. a: 'stvara ili drži nedozvoljene fondove' -/
  | illicitFunds
  /-- tač. b: false documents that mislead the management -/
  | falseAccounts
  /-- tač. c: 'uskrati plaćanje poreznih i drugih fiskalnih obaveza' -/
  | withholdsTax
  /-- tač. d: 'sredstva kojima raspolaže koristi protivno njihovoj namjeni' -/
  | misdirectsFunds
  /-- tač. e: breaks 'na drugi način' the powers to dispose of, use or manage the legal person's property -/
  | breaksPropertyPowers
  /-- anything else -/
  | other
  deriving DecidableEq

structure Situation where
  capacity : Capacity
  /-- 'u Federaciji' (čl. 383 st. 1) -/
  inFederation : Bool
  act : Act
  /-- 's ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu' -/
  aimsAtUnlawfulGainForEntity : Bool
  /-- 'iskorišćavanjem svog službenog položaja ili ovlašćenja' -/
  exploitsPosition : Bool
  /-- 'prekoračivši granice svoje službene ovlasti' -/
  exceedsPowers : Bool
  /-- 'ne obavivši svoje službene dužnosti' -/
  omitsDuty : Bool
  /-- 'pribavljena imovinska korist', in KM, for the offender or for another, the company included; 0 when none was gained -/
  gain : Nat

/-- 'grubo' in čl. 247 st. 1 tač. e. -/
def gross : OpenTerm Situation where
  term := "grubo povrijedi ovlasti raspolaganja, korištenja ili upravljanja imovinom pravne osobe"
  source := kz "čl. 247 st. 1 tač. e"
  decidedBy := "the criminal court"
  why := "The law gives no measure of when a breach of the powers over the property is gross."

/-- Čl. 247 st. 1: 'Odgovorna osoba u pravnoj osobi koja s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu: a) … e) na
drugi način grubo povrijedi ovlasti raspolaganja, korištenja ili upravljanja imovinom pravne osobe, kaznit će se kaznom zatvora od šest
mjeseci do pet godina.' The gain need only be aimed at. An official is no 'odgovorna osoba' for acts that the chapter on official duty
punishes (čl. 2 st. 6, second sentence), so only `responsible` is let in. Over 200.000 KM gained, st. 2 has its own band. -/
def businessAbuse : Norm Situation Penalty where
  source := kz "čl. 247 st. 1, čl. 49 st. 1"
  scope s := s.capacity = .responsible ∧ s.aimsAtUnlawfulGainForEntity = true ∧
    (s.act = .illicitFunds ∨ s.act = .falseAccounts ∨ s.act = .withholdsTax ∨ s.act = .misdirectsFunds ∨
      (s.act = .breaksPropertyPowers ∧ gross.Holds s))
  exceptions := [{ source := kz "čl. 247 st. 2", holds := fun s => 200000 < s.gain }]
  deontic := .duty fun _ p => match p with
    | .fine => False
    | .prison m => 6 ≤ m ∧ m ≤ 60

/-- Tač. e alone. -/
def businessAbusePointE : Norm Situation Penalty :=
  { businessAbuse with
    source := kz "čl. 247 st. 1 tač. e, čl. 49 st. 1"
    scope := fun s => s.capacity = .responsible ∧ s.aimsAtUnlawfulGainForEntity = true ∧ s.act = .breaksPropertyPowers ∧ gross.Holds s }

/-- Čl. 383 st. 1: 'Službena ili odgovorna osoba u Federaciji koja iskorišćavanjem svog službenog položaja ili ovlašćenja, prekoračivši
granice svoje službene ovlasti ili ne obavivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist, drugome nanese kakvu štetu ili
teže povrijedi prava drugog'; st. 3: 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM …
kaznom zatvora najmanje tri godine'. A gain over 50.000 KM is itself the 'korist' of st. 1. Čl. 43 st. 1 caps prison at 20 years. 'Službeni'
is read of the position of both persons the article names; otherwise 'odgovorna osoba' would stand there for nothing. -/
def positionAbuse : Norm Situation Penalty where
  source := kz "čl. 383 st. 3, čl. 383 st. 1, čl. 43 st. 1, čl. 49 st. 1"
  scope s := (s.capacity = .official ∨ s.capacity = .responsible) ∧ s.inFederation = true ∧ s.exploitsPosition = true ∧
    (s.exceedsPowers = true ∨ s.omitsDuty = true) ∧ 50000 < s.gain
  deontic := .permission fun _ p => match p with
    | .fine => False
    | .prison m => 36 ≤ m ∧ m ≤ 240

/-- The director of a private company in the Federation, going beyond their powers, disposes of its property so that the company unlawfully gains 100.000 KM. -/
def witness : Situation :=
  { capacity := .responsible, inFederation := true, act := .breaksPropertyPowers, aimsAtUnlawfulGainForEntity := true
    exploitsPosition := true, exceedsPowers := true, omitsDuty := false, gain := 100000 }

/-- Only čl. 247: funds used against their purpose, and nothing gained yet. -/
def purposeOnly : Situation := { witness with act := .misdirectsFunds, gain := 0 }

/-- Only čl. 247 st. 1 tač. e: the same breach as the witness's, and nothing gained yet. -/
def breachWithoutGain : Situation := { witness with gain := 0 }

/-- Only čl. 383: the director takes the gain for themselves. -/
def ownPocket : Situation := { witness with aimsAtUnlawfulGainForEntity := false }

/-- The conditions cross and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled positionAbuse businessAbuse ∧ ¬ Settled businessAbuse positionAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ownPocket) (by simp [positionAbuse, ownPocket, witness]) (by simp [businessAbuse, ownPocket]))
    (not_moreSpecific_of (t := purposeOnly) (by simp [businessAbuse, purposeOnly, witness]) (by simp [positionAbuse, purposeOnly]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director of `witness`: a responsible person who exceeds their powers over the company's property for its unlawful gain (čl. 247 st. 1
tač. e, if the court finds the breach gross), and who by that abuse gains another, the company, more than 50.000 KM (čl. 383 st. 3). Ten
years lie within čl. 383 st. 3 and above the five years of čl. 247 st. 1. -/
theorem conflict (h : Determined [gross] witness) : GenuineConflict positionAbuse businessAbuse := by
  have hg : gross.Holds witness := h gross (by simp)
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 120, ?_, ?_⟩, unsettled⟩
  · simp [positionAbuse, witness]
  · simp [positionAbuse]
  · exact ⟨rfl, rfl, Or.inr (Or.inr (Or.inr (Or.inr ⟨rfl, hg⟩)))⟩
  · simp [businessAbuse, witness]
  · simp
  · simp

/-- The same with tač. e compared alone, if a breach that has brought no gain can be gross too. -/
theorem conflict_point_e (h : Determined [gross] witness) (h' : Determined [gross] breachWithoutGain) :
    GenuineConflict positionAbuse businessAbusePointE := by
  have hg : gross.Holds witness := h gross (by simp)
  have hg' : gross.Holds breachWithoutGain := h' gross (by simp)
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨⟨rfl, rfl, rfl, hg⟩, ?_⟩, .prison 120, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ownPocket) (by simp [positionAbuse, ownPocket, witness]) (by simp [businessAbusePointE, ownPocket]))
      (not_moreSpecific_of (t := breachWithoutGain) ⟨rfl, rfl, rfl, hg'⟩ (by simp [positionAbuse, breachWithoutGain]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [positionAbuse, witness]
  · simp [positionAbuse]
  · simp [businessAbusePointE, businessAbuse, witness]
  · simp
  · simp [businessAbuse]

/-- Control: were the one act two offences (čl. 54 st. 1), each would get a sentence in its own band. -/
theorem no_collision_if_two : ∃ a b : Nat, (36 ≤ a ∧ a ≤ 240) ∧ (6 ≤ b ∧ b ≤ 60) := ⟨120, 48, by decide⟩

end BihLaw.Findings.Bih2242CrossCheck
