import BihLaw.Defeasible

/-!
# BIH-3494, blind cross-check (MH-2552)

Independent second formalization, from the claim and the corpus text only. Čl. 238 st. 3 (unlawful occupation of land with a special purpose) and čl. 391
st. 1 (occupying real estate declared a good of general importance or natural wealth) both punish whoever takes land in a national park. Čl. 52
st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'.
-/

namespace BihLaw.Findings.Bih3494CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for one offence: 'kazna zatvora' in full months, and whether a 'novčana kazna' is imposed beside it. A fine
as the only punishment is lawful under neither article. -/
structure Sentence where
  months : Nat
  fine : Bool
  deriving DecidableEq

/-- Prison between two limits. A band that lays down no fine leaves `fine` open, because čl. 44 st. 5 allows one for offences 'iz
koristoljublja'. A missing lower limit is three months (čl. 46 st. 1). -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := lo ≤ p.months ∧ p.months ≤ hi

/-- '… i novčanom kaznom': both punishments. -/
def PrisonAndFine (lo hi : Nat) (p : Sentence) : Prop := Prison lo hi p ∧ p.fine = true

/-- The real estate occupied. -/
inductive Estate where
  | land
  | building
  deriving DecidableEq

/-- One person's occupation of one piece of real estate. Cases in which the punishment may be mitigated (čl. 53, čl. 246) are left out. -/
structure Situation where
  estate : Estate
  /-- 'tuđe' -/
  anothers : Bool
  /-- 'protivpravno'. Čl. 391 does not write it (only its heading says 'Protivzakonito'), and is given the same condition here. -/
  unlawful : Bool
  /-- part of a 'zaštitne šume, nacionalnog parka ili drugog zemljišta sa posebnom namjenom' (čl. 238 st. 3) -/
  specialPurpose : Bool
  /-- 'proglašena kao dobro od opšteg značaja, spomenik kulture, prirodna rijetkost ili drugo prirodno bogatstvo' (čl. 391 st. 1) -/
  declaredGood : Bool
  /-- 'u namjeri posjedovanja i korištenja' -/
  aimsToPossessAndUse : Bool

/-- Čl. 391 st. 1: 'Ko u namjeri posjedovanja i korištenja zauzme nekretninu koja je proglašena kao dobro od opšteg značaja, spomenik kulture,
prirodna rijetkost ili drugo prirodno bogatstvo, kazniće se kaznom zatvora od šest mjeseci do pet godina i novčanom kaznom.' -/
def naturalWealth : Norm Situation Sentence where
  source := kz "čl. 391 st. 1, čl. 52 st. 1"
  scope s := s.unlawful = true ∧ s.declaredGood = true ∧ s.aimsToPossessAndUse = true
  deontic := .permission fun _ => PrisonAndFine 6 60

/-- Čl. 238 st. 1: 'Ko protivpravno zauzme tuđe zemljište'; st. 3: 'Ako je zauzeto zemljište dio zaštitne šume, nacionalnog parka ili drugog
zemljišta sa posebnom namjenom, učinilac će se kazniti kaznom zatvora od jedne do pet godina.' -/
def specialLand : Norm Situation Sentence where
  source := kz "čl. 238 st. 1, 3, čl. 52 st. 1"
  scope s := s.estate = .land ∧ s.anothers = true ∧ s.unlawful = true ∧ s.specialPurpose = true
  deontic := .duty fun _ => Prison 12 60

/-- A person fences in a state-owned meadow in a national park, to keep and mow it as their own. The meadow is agricultural land, which the RS
Zakon o poljoprivrednom zemljištu čl. 1 st. 2 declares 'природно богатство и добро од општег интереса'. -/
def witness : Situation :=
  { estate := .land, anothers := true, unlawful := true, specialPurpose := true, declaredGood := true, aimsToPossessAndUse := true }

/-- Only čl. 391: a building that is a declared cultural monument. -/
def monument : Situation := { witness with estate := .building, specialPurpose := false }

/-- Only čl. 238 st. 3: land with a special purpose that nothing declares a good of general importance or natural wealth. -/
def undeclaredLand : Situation := { witness with declaredGood := false }

/-- The conditions cross, and no clause on priority orders the two articles. -/
theorem unsettled : ¬ Settled naturalWealth specialLand ∧ ¬ Settled specialLand naturalWealth :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := monument)
      (by simp [naturalWealth, monument, witness]) (by simp [specialLand, monument]))
    (not_moreSpecific_of (t := undeclaredLand)
      (by simp [specialLand, undeclaredLand, witness]) (by simp [naturalWealth, undeclaredLand]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The person of `witness` occupies another's land that is part of a national park (čl. 238 st. 3) and, with the aim to possess and use it, real
estate a law declares natural wealth and a good of general interest (čl. 391 st. 1). Eight months of prison and a fine is within čl. 391 and below
the one year of čl. 238 st. 3. -/
theorem conflict : GenuineConflict naturalWealth specialLand := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨8, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [naturalWealth, witness]
  · simp [naturalWealth]
  · simp [specialLand, witness]
  · simp [specialLand]
  · simp [PrisonAndFine, Prison]
  · simp [Prison]

/-- Čl. 391 st. 1 for land only. -/
def declaredLandOnly : Norm Situation Sentence :=
  { naturalWealth with scope := fun s => naturalWealth.scope s ∧ s.estate = .land }

/-- Čl. 238 st. 3 for land that is also declared a good or natural wealth. -/
def parkLandOnly : Norm Situation Sentence :=
  { specialLand with scope := fun s => specialLand.scope s ∧ s.declaredGood = true }

/-- Control: the conditions still cross if only declared land is compared. Čl. 238 st. 3 asks for no aim to possess and use, and čl. 391 reaches
natural wealth without a special purpose. -/
theorem unsettled_declared_land_only :
    ¬ Settled declaredLandOnly parkLandOnly ∧ ¬ Settled parkLandOnly declaredLandOnly :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with specialPurpose := false })
      (by simp [declaredLandOnly, naturalWealth, witness]) (by simp [parkLandOnly, specialLand]))
    (not_moreSpecific_of (t := { witness with aimsToPossessAndUse := false })
      (by simp [parkLandOnly, specialLand, witness]) (by simp [declaredLandOnly, naturalWealth]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 56 st. 1), one against property and one against the environment, each
would have its own sentence. -/
theorem no_collision_if_two : ∃ a b : Sentence, PrisonAndFine 6 60 a ∧ Prison 12 60 b :=
  ⟨⟨8, true⟩, ⟨18, false⟩, by simp [PrisonAndFine, Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3494CrossCheck
