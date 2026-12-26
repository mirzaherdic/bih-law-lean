import BihLaw.Defeasible

/-!
# BIH-2235, blind cross-check (MH-1961)

Independent second formalization, from the claim and the corpus text only. Čl. 177 st. 2 (an official commits the
discrimination of st. 1) and st. 3 (an official of an institution refuses a citizen the use of their language or script) both cover
the refusal made because of the citizen's nationality. The offender is an adult who acts with intent (čl. 35). Čl. 49 st. 1 binds
the court to the bands; mitigation (čl. 50, 51) lowers floors only, and the witness sentence breaks a ceiling.

The use of one's language is a right laid down by law, as st. 1 asks: Zakon o upravnom postupku (FBiH) čl. 168 st. 1, 'stranka ima
pravo da podnosi isprave na jeziku iz člana 16. ovog zakona'; Zakon o krivičnom postupku Federacije BiH čl. 9 st. 2, 'imaju pravo
služiti se maternjim jezikom'.
-/

namespace BihLaw.Findings.Bih2235CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- Who acts (čl. 2 st. 3, 6). -/
inductive Role where
  /-- 'službena ili odgovorna osoba u institucijama u Federaciji' (st. 3), who is also one 'u Federaciji' (st. 2) -/
  | inInstitution
  /-- a responsible person of a private company: 'u Federaciji' (st. 2), not in an institution -/
  | inCompany
  | anyoneElse
  deriving DecidableEq

/-- Why the person is treated so. -/
inductive Ground where
  /-- 'narodnosna ili etnička pripadnost' -/
  | nationality
  | language
  /-- race, colour, religion, belief, sex, sexual orientation, education, social position or origin -/
  | otherListed
  /-- another status, enough only for unjustified privileges ('kojeg drugog položaja') -/
  | otherStatus
  /-- no difference between people: convenience, haste, no interpreter at hand -/
  | none
  deriving DecidableEq

/-- What is denied or restricted. -/
inductive Denied where
  | languageUse
  | scriptUse
  /-- another civil right -/
  | otherRight
  /-- nothing is denied -/
  | nothing
  deriving DecidableEq

structure Situation where
  role : Role
  ground : Ground
  denied : Denied
  /-- the right is a civil right laid down by treaty, Constitution, law, other regulation or general act (st. 1) -/
  rightLaidDown : Bool
  /-- gives individuals 'neopravdane povlastice ili pogodnosti' (st. 1) -/
  privileges : Bool
  /-- 'građaninu' -/
  citizen : Bool
  /-- 'pri ostvarivanju svojih prava ili pri obraćanju organima vlasti i institucijama …, trgovačkim društvima i drugim pravnim
  osobama' -/
  exercisingRightsOrAddressing : Bool
  /-- 'suprotno propisima o ravnopravnoj upotrebi jezika i pisama' -/
  contraryToLanguageRules : Bool

/-- Two readings of 'na osnovu razlike u … jeziku' (st. 1) for a refused language. -/
inductive Reading where
  /-- the offender must refuse because of a listed difference -/
  | motive
  /-- refusing a language is by itself a distinction by language -/
  | refusalIsDistinction
  deriving DecidableEq

/-- A listed difference between people is the ground. -/
def ListedGround (r : Reading) (s : Situation) : Prop :=
  s.ground = .nationality ∨ s.ground = .language ∨ s.ground = .otherListed ∨
    (r = .refusalIsDistinction ∧ s.denied = .languageUse)

/-- St. 1: 'Ko na osnovu razlike u … narodnosnoj ili etničkoj pripadnosti, … jeziku, … uskrati ili ograniči građanska prava utvrđena
međunarodnim ugovorom, Ustavom, zakonom, …, ili ko na osnovu takve razlike ili pripadnosti ili kojeg drugog položaja daje
pojedincima neopravdane povlastice ili pogodnosti'. -/
def Discrimination (r : Reading) (s : Situation) : Prop :=
  (ListedGround r s ∧ s.denied ≠ .nothing ∧ s.rightLaidDown = true) ∨
    ((ListedGround r s ∨ s.ground = .otherStatus) ∧ s.privileges = true)

/-- St. 2: 'kaznom zatvora od jedne do osam godina'. -/
def DiscriminationBand : Penalty → Prop
  | .fine => False
  | .prison m => 12 ≤ m ∧ m ≤ 96

/-- St. 3: 'novčanom kaznom ili kaznom zatvora do jedne godine'. -/
def LanguageBand : Penalty → Prop
  | .fine => True
  | .prison m => m ≤ 12

/-- Čl. 177 st. 2: 'Službena ili odgovorna osoba u Federaciji koja učini krivično djelo iz stava 1. ovog člana'. -/
def discrimination (r : Reading) : Norm Situation Penalty where
  source := kz "čl. 177 st. 2, st. 1, čl. 49 st. 1"
  scope s := s.role ≠ .anyoneElse ∧ Discrimination r s
  deontic := .permission fun _ p => DiscriminationBand p

/-- Čl. 177 st. 3: 'Službena ili odgovorna osoba u institucijama u Federaciji koja suprotno propisima o ravnopravnoj upotrebi jezika
i pisama … uskrati ili ograniči građaninu da pri ostvarivanju svojih prava ili pri obraćanju … upotrijebi svoj jezik ili pismo'.
No ground is asked for. -/
def languageRefusal : Norm Situation Penalty where
  source := kz "čl. 177 st. 3, čl. 49 st. 1"
  scope s := s.role = .inInstitution ∧ s.contraryToLanguageRules = true ∧ s.citizen = true ∧
    s.exercisingRightsOrAddressing = true ∧ (s.denied = .languageUse ∨ s.denied = .scriptUse)
  deontic := .duty fun _ p => LanguageBand p

/-- An official in an administrative procedure refuses a party's documents in the party's language because of the party's
nationality. -/
def witness : Situation :=
  { role := .inInstitution, ground := .nationality, denied := .languageUse, rightLaidDown := true, privileges := false
    citizen := true, exercisingRightsOrAddressing := true, contraryToLanguageRules := true }

/-- Only st. 2: another right is denied because of nationality. -/
def otherRightDenied : Situation := { witness with denied := .otherRight }

/-- Only st. 3, on both readings: a submission in Cyrillic is refused because nobody at hand reads it easily. A script is not
among the differences of st. 1. -/
def scriptRefused : Situation := { witness with denied := .scriptUse, ground := .none }

/-- The conditions cross on both readings, and neither paragraph speaks of the other. -/
theorem unsettled (r : Reading) :
    ¬ Settled (discrimination r) languageRefusal ∧ ¬ Settled languageRefusal (discrimination r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := otherRightDenied)
      (by simp [discrimination, Discrimination, ListedGround, otherRightDenied, witness])
      (by simp [languageRefusal, otherRightDenied]))
    (not_moreSpecific_of (t := scriptRefused)
      (by simp [languageRefusal, scriptRefused, witness])
      (by simp [discrimination, Discrimination, ListedGround, scriptRefused, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict_on_each_reading (r : Reading) : GenuineConflict (discrimination r) languageRefusal := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 60, ?_, ?_⟩, unsettled r⟩
  · simp [discrimination, Discrimination, ListedGround, witness]
  · simp [discrimination]
  · simp [languageRefusal, witness]
  · simp [languageRefusal]
  · simp [DiscriminationBand]
  · simp [LanguageBand]

/-- The witness: an official in an administrative procedure refuses a citizen's documents in the citizen's own language because of
the citizen's nationality. The official denies a right laid down by law because of 'narodnosna pripadnost' (st. 1, so st. 2), and
does it contrary to the rules on the equal use of languages while the citizen exercises their rights (st. 3). Five years are
within st. 2 and above the ceiling of st. 3. -/
theorem conflict : GenuineConflict (discrimination .motive) languageRefusal := conflict_on_each_reading .motive

/-- St. 3 without the script and only for rights laid down by law. -/
def languageOnly : Norm Situation Penalty :=
  { languageRefusal with
      scope := fun s => languageRefusal.scope s ∧ s.denied = .languageUse ∧ s.rightLaidDown = true }

/-- Control: if every refusal of a language were a distinction by language and st. 3 did not reach the script, st. 3 would be the
special rule and prevail. Its words 'jezik ili pismo' are what keep the conditions crossing on that reading. -/
theorem settled_if_refusal_is_distinction_and_no_script : Settled languageOnly (discrimination .refusalIsDistinction) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨hr, _⟩, hd, hl⟩ := h
      exact ⟨by rw [hr]; decide, Or.inl ⟨Or.inr (Or.inr (Or.inr ⟨rfl, hd⟩)), by rw [hd]; decide, hl⟩⟩,
     otherRightDenied,
     by simp [discrimination, Discrimination, ListedGround, otherRightDenied, witness],
     by simp [languageOnly, otherRightDenied]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2235CrossCheck
