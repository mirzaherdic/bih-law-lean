import BihLaw.Defeasible

/-!
# BIH-2245, blind cross-check (MH-1963)

Independent second formalization, from the claim and the corpus text only. Čl. 293 st. 2 (damage to another's thing, graver form) and čl. 321 st. 1 (damage to a
cultural monument) both reach the person who damages a monument that stands in a public place and belongs to another. Čl. 49 st. 1 binds the
court to 'granicama koje su zakonom propisane za to krivično djelo'. The witness sentence breaks a ceiling, so mitigation (čl. 50, 51) plays no part.
-/

namespace BihLaw.Findings.Bih2245CrossCheck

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

/-- What is done to the thing. -/
inductive Harm where
  /-- 'ošteti' -/
  | damages
  /-- 'uništi' -/
  | destroys
  /-- 'izobliči' or 'učini neupotrebljivom' without damaging it; čl. 321 does not name these -/
  | disfiguresOrDisables
  deriving DecidableEq

structure Situation where
  harm : Harm
  /-- 'tuđa stvar' -/
  belongsToAnother : Bool
  /-- 'kulturno dobro' -/
  culturalGood : Bool
  /-- 'koje se nalazi na javnom mjestu' -/
  inPublicPlace : Bool
  /-- one of the other things of čl. 293 st. 2: for religious purposes, a specially protected natural object, a work of art, a thing of
  scientific or technical importance, in a public collection or on display, for public needs, or adorning squares, streets or parks -/
  otherListedThing : Bool
  /-- 'spomenik kulture' -/
  culturalMonument : Bool
  /-- 'zaštićeni objekt prirode' -/
  protectedNaturalObject : Bool
  /-- 'naročite vrijednosti' or 'prouzrokovana znatna šteta' (čl. 321 st. 2) -/
  specialValueOrGreatDamage : Bool

/-- What is compared for *lex specialis*. -/
inductive Division where
  /-- each paragraph with all its acts and objects -/
  | whole
  /-- the single alternatives met by the witness: 'ošteti', 'kulturno dobro … na javnom mjestu'; 'ošteti', 'spomenik kulture' -/
  | single
  deriving DecidableEq

/-- Čl. 293 st. 2: 'Ko ošteti, izobliči, uništi ili učini neupotrebljivom tuđu stvar koja služi za vjerske svrhe, kulturno dobro koje se nalazi
na javnom mjestu, … kaznit će se novčanom kaznom ili kaznom zatvora do jedne godine.' 'Tuđu' is read with the whole list (the article is
headed 'Oštećenje tuđe stvari'); every witness thing here is another's, so nothing rests on it. -/
def damageToAnothersThing (d : Division) : Norm Situation Penalty where
  source := kz "čl. 293 st. 2, čl. 49 st. 1"
  scope s := s.belongsToAnother = true ∧ (d = .whole ∨ s.harm = .damages) ∧
    ((s.culturalGood = true ∧ s.inPublicPlace = true) ∨ (d = .whole ∧ s.otherListedThing = true))
  deontic := .duty fun _ p => match p with
    | .fine => True
    | .prison m => m ≤ 12

/-- Čl. 321 st. 1: 'Ko ošteti ili uništi spomenik kulture ili zaštićeni objekt prirode, kaznit će se novčanom kaznom ili kaznom zatvora do tri
godine.' Whoever owns it and wherever it is. St. 2 has its own band for special value or considerable damage. -/
def damageToMonument (d : Division) : Norm Situation Penalty where
  source := kz "čl. 321 st. 1, čl. 49 st. 1"
  scope s := (s.harm = .damages ∨ (d = .whole ∧ s.harm = .destroys)) ∧
    (s.culturalMonument = true ∨ (d = .whole ∧ s.protectedNaturalObject = true))
  exceptions := [{ source := kz "čl. 321 st. 2", holds := fun s => s.specialValueOrGreatDamage = true }]
  deontic := .permission fun _ p => match p with
    | .fine => True
    | .prison m => m ≤ 36

/-- Someone chips a monument, of no special value, that stands in a town square and belongs to the municipality; the damage is not considerable. -/
def witness : Situation :=
  { harm := .damages, belongsToAnother := true, culturalGood := true, inPublicPlace := true, otherListedThing := false, culturalMonument := true
    protectedNaturalObject := false, specialValueOrGreatDamage := false }

/-- Only čl. 321: owners damage their own monument. -/
def ownMonument : Situation := { witness with belongsToAnother := false }

/-- Only čl. 293: a cultural good in a public place that is no monument, such as a new mural. -/
def mural : Situation := { witness with culturalMonument := false }

/-- The conditions cross on both divisions and one act holds both articles, with no clause on priority. -/
theorem unsettled (d : Division) : ¬ Settled (damageToMonument d) (damageToAnothersThing d) ∧
    ¬ Settled (damageToAnothersThing d) (damageToMonument d) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ownMonument) (by simp [damageToMonument, ownMonument, witness]) (by simp [damageToAnothersThing, ownMonument]))
    (not_moreSpecific_of (t := mural) (by simp [damageToAnothersThing, mural, witness]) (by simp [damageToMonument, mural, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict_on_each_division (d : Division) : GenuineConflict (damageToMonument d) (damageToAnothersThing d) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩, unsettled d⟩
  · simp [damageToMonument, witness]
  · simp [damageToMonument, witness]
  · simp [damageToAnothersThing, witness]
  · simp [damageToAnothersThing]
  · simp
  · simp

/-- Someone chips a monument in a town square that belongs to the municipality: another's cultural good in a public place (čl. 293 st. 2) and a
cultural monument (čl. 321 st. 1). Two years lie within čl. 321 st. 1 and above the one year of čl. 293 st. 2. -/
theorem conflict : GenuineConflict (damageToMonument .whole) (damageToAnothersThing .whole) := conflict_on_each_division .whole

/-- If 'kulturno dobro' and 'spomenik kulture' named the same things, compared one alternative at a time. -/
def damageIfSameThings : Norm Situation Penalty :=
  { damageToAnothersThing .single with scope := fun s => (damageToAnothersThing .single).scope s ∧ s.culturalMonument = true }

/-- Control: on that premise čl. 293 st. 2 would be the special rule and prevail. The law uses two terms and defines neither, and the words
'kulturno dobro' reach things without the standing of a monument, so the premise is not taken. -/
theorem settled_if_good_means_monument : Settled damageIfSameThings (damageToMonument .single) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t ⟨⟨_, hh, _⟩, hm⟩
      refine ⟨Or.inl ?_, Or.inl hm⟩
      rcases hh with hh | hh
      · exact absurd hh (by decide)
      · exact hh,
     ownMonument, by simp [damageToMonument, ownMonument, witness], by simp [damageIfSameThings, damageToAnothersThing, ownMonument]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Without reading the two terms apart: compared whole, making a monument unusable without damaging it falls under čl. 293 st. 2 only. -/
theorem still_not_narrower_when_whole :
    ∃ s, s.culturalMonument = true ∧ (damageToAnothersThing .whole).scope s ∧ ¬ (damageToMonument .whole).scope s :=
  ⟨{ witness with harm := .disfiguresOrDisables }, rfl, by simp [damageToAnothersThing, witness], by simp [damageToMonument]⟩

/-- Control: were the one act two offences (čl. 54 st. 1), each would get a sentence in its own band. -/
theorem no_collision_if_two : ∃ a b : Nat, a ≤ 36 ∧ b ≤ 12 := ⟨24, 12, by decide⟩

end BihLaw.Findings.Bih2245CrossCheck
