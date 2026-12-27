import BihLaw.Defeasible

/-!
# BIH-3544: second, independent formalization (MH-2550)

Čl. 395 st. 1 (unlawful building works) and čl. 396 st. 2 (safety devices and rules at work) stand in one chapter, on general safety. Both
punish the person in charge of a building site who breaks the rules on safety at work and so endangers lives. The same person, the same breach
and the same danger: read as one offence, sentenced within one range (čl. 52 st. 1). The ranges differ only in the least penalty.
-/

namespace BihLaw.Findings.Bih3544CrossCheck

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

/-- One breach by one person. -/
structure Situation where
  /-- 'odgovorno lice' (čl. 123 st. 1 tač. 6) -/
  responsiblePerson : Bool
  /-- 'pri projektovanju, rukovođenju, nadzoru ili izvođenju građevinskih radova, gradnji mostova ili puteva ili kakvoj drugoj gradnji' -/
  building : Bool
  /-- 'postupi suprotno propisima ili opštepriznatim tehničkim pravilima': any rule. -/
  breaksAnyRule : Bool
  /-- 'lice koje je odgovorno za preduzimanje mjera zaštite na radu' -/
  responsibleForSafety : Bool
  /-- 'u rudnicima, tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi' -/
  placeOfWork : Bool
  /-- One of the omissions of čl. 396 st. 2: the protective devices, or 'uopšte ne postupa po propisima o mjerama zaštite na radu'. -/
  safetyOmission : Bool
  /-- Danger to the life of people. -/
  life : Bool
  /-- Danger to the body, not the life, of people. -/
  body : Bool
  /-- Danger to property 'većeg obima' or 'većih razmjera'. -/
  largeProperty : Bool
  /-- With intent, the danger included (čl. 28 st. 2; negligence has its own paragraphs, čl. 395 st. 2 and čl. 396 st. 3). -/
  intent : Bool
  /-- A ground for a penalty milder than the one laid down (čl. 53). -/
  mitigation : Bool

/-- Čl. 395 st. 1: 'Odgovorno lice koje pri projektovanju, rukovođenju, nadzoru ili izvođenju građevinskih radova, gradnji mostova ili puteva
ili kakvoj drugoj gradnji, postupi suprotno propisima ili opštepriznatim tehničkim pravilima i time izazove opasnost za život ili tijelo ljudi
ili za imovinu većeg obima, kazniće se kaznom zatvora od šest mjeseci do pet godina.' -/
def buildingWorks : Norm Situation Penalty where
  source := kz "čl. 395 st. 1, čl. 52 st. 1"
  scope s := s.responsiblePerson = true ∧ s.building = true ∧ s.breaksAnyRule = true ∧
    (s.life = true ∨ s.body = true ∨ s.largeProperty = true) ∧ s.intent = true
  deontic := .permission fun _ p => Prison 6 60 p

/-- Čl. 396 st. 2: 'Kaznom iz stava 1. ovog člana kazniće se i lice koje je odgovorno za preduzimanje mjera zaštite na radu u rudnicima,
tvornicama, gradilištima ili drugim mjestima gdje se obavljaju radovi, koje ne postavi zaštitne uređaje ili ih ne održava u ispravnom stanju,
ili ih u slučaju potrebe ne stavi u funkciju, ili uopšte ne postupa po propisima o mjerama zaštite na radu i tako prouzrokuje opasnost za život
ljudi ili imovinu većih razmjera.' St. 1: 'kaznom zatvora od jedne do pet godina'. Negligence falls under st. 3. With a ground of čl. 53 the least penalty goes
down to three months (čl. 54 st. 1 tač. 6). -/
def safetyAtWork : Norm Situation Penalty where
  source := kz "čl. 396 st. 2 i 1, čl. 52 st. 1, čl. 53, čl. 54 st. 1 tač. 6"
  scope s := s.responsibleForSafety = true ∧ s.placeOfWork = true ∧ s.safetyOmission = true ∧
    (s.life = true ∨ s.largeProperty = true) ∧ s.intent = true
  deontic := .duty fun s p => Prison (if s.mitigation then 3 else 12) 60 p

/-- The site manager of a building firm, also responsible for safety at work there, does not have the guard rails the rules demand put up on a
scaffold and accepts that workers may fall to their death. No ground of čl. 53 is present. -/
def witness : Situation :=
  { responsiblePerson := true, building := true, breaksAnyRule := true, responsibleForSafety := true, placeOfWork := true
    safetyOmission := true, life := true, body := false, largeProperty := false, intent := true, mitigation := false }

/-- Only čl. 395: a designer breaks technical rules on the load of a bridge. -/
def designer : Situation := { witness with responsibleForSafety := false, safetyOmission := false }

/-- Only čl. 396: the same omission in a mine. -/
def mine : Situation := { witness with building := false }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled buildingWorks safetyAtWork ∧ ¬ Settled safetyAtWork buildingWorks :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := designer)
      (by simp [buildingWorks, designer, witness]) (by simp [safetyAtWork, designer, witness]))
    (not_moreSpecific_of (t := mine)
      (by simp [safetyAtWork, mine, witness]) (by simp [buildingWorks, mine, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- `witness` meets both articles. Eight months of prison lie in the range of čl. 395 st. 1 and below the least penalty of čl. 396 st. 2. -/
theorem conflict : GenuineConflict buildingWorks safetyAtWork := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 8, ?_, ?_⟩, unsettled⟩
  · simp [buildingWorks, witness]
  · simp [safetyAtWork, witness]
  · simp [Prison]
  · simp [witness, Prison]

/-- Control: with a ground of čl. 53 every sentence čl. 395 st. 1 lays down is open to the court under čl. 396 st. 2 too. -/
theorem no_collision_if_mitigated (s : Situation) (h : s.mitigation = true) : ¬ Collide buildingWorks safetyAtWork s := by
  intro ⟨_, _, p, hp, hn⟩
  cases p with
  | fine => exact hp
  | prison m =>
    simp only [Prison] at hp
    simp only [h, Prison, if_true] at hn
    omega

/-- Čl. 396 st. 2 for building sites alone, whose safety person is always an 'odgovorno lice' engaged in the building. -/
def safetyOnSite : Norm Situation Penalty :=
  { safetyAtWork with scope := fun s => safetyAtWork.scope s ∧ s.responsiblePerson = true ∧ s.building = true ∧ s.breaksAnyRule = true }

/-- Control: were the places of čl. 396 st. 2 compared one by one, it would be the narrower rule on a building site and prevail. The finding
compares them whole: the list ends 'ili drugim mjestima gdje se obavljaju radovi', so it names one class, places of work. -/
theorem settled_if_sites_compared_alone : Settled safetyOnSite buildingWorks := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, designer, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro s ⟨⟨_, _, _, hd, hi⟩, h1, h2, h3⟩
    exact ⟨h1, h2, h3, hd.elim Or.inl (fun h => Or.inr (Or.inr h)), hi⟩
  · simp [buildingWorks, designer, witness]
  · simp [safetyOnSite, safetyAtWork, designer, witness]

/-- Control: were the breach two offences (čl. 56 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 6 60 a ∧ Prison 12 60 b :=
  ⟨.prison 8, .prison 12, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3544CrossCheck
