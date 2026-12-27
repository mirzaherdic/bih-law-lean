import BihLaw.Defeasible

/-!
# BIH-3480, blind cross-check (MH-2553)

Independent second formalization, from the claim and the corpus text only. Čl. 244 st. 2 (offences against property) and čl. 375 st. 1
(offences against the environment) both punish the person who destroys a protected natural object, in different ranges. Čl. 52 st. 1
binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. One act, so no continued offence (čl. 57 st. 5). The
witness sentence lies above a ceiling, so mitigation (čl. 53, 54) does not matter.
-/

namespace BihLaw.Findings.Bih3480CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence. -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in full months (čl. 46: at least three) -/
  | prison (months : Nat)
  deriving DecidableEq

/-- What the person does. -/
inductive Act where
  /-- 'uništi' (both articles) -/
  | destroys
  /-- 'ošteti' (čl. 244 st. 2 only; čl. 375 names damage only in st. 3) -/
  | damages
  /-- 'hvata, uzima ili posjeduje' (čl. 375 st. 1 only) -/
  | catchesTakesOrPossesses
  deriving DecidableEq

/-- What the act is directed at. -/
inductive Thing where
  /-- 'spomenik kulture' or another object 'od posebnog kulturnog ili istorijskog značaja' -/
  | cultural
  /-- 'stvar koja predstavlja javno dobro', not protected as nature -/
  | publicGood
  /-- 'zaštićeni objekat prirode': a protected cave, spring or tree -/
  | natureObject
  /-- an animal or plant of 'zaštićene vrste', not an object of nature protected by itself -/
  | protectedSpecies
  /-- a thing neither article protects -/
  | unprotected
  deriving DecidableEq

/-- One person's act on one thing. -/
structure Situation where
  act : Act
  thing : Thing
  /-- 'protivpravno' (čl. 244 st. 2) -/
  unlawful : Bool
  /-- 'suprotno propisima' (čl. 375 st. 1) -/
  contraryToRegulations : Bool
  /-- 'učinjena nehatno' (čl. 375 st. 4); čl. 244 punishes intent only -/
  negligent : Bool
  /-- the grounds of čl. 244 st. 4: special historical or cultural significance, or great damage -/
  graver244 : Bool
  /-- 'strogo zaštićena divlja vrsta' (čl. 375 st. 2) -/
  strictlyProtected : Bool
  /-- 'od izuzetnog značaja' (čl. 375 st. 3) -/
  exceptional : Bool

/-- Čl. 244 st. 2 with st. 1: 'kaznom zatvora od šest mjeseci do pet godina'. -/
def PropertyBand : Penalty → Prop
  | .fine => False
  | .prison m => 6 ≤ m ∧ m ≤ 60

/-- Čl. 375 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine'; the least prison is three months (čl. 46 st. 1). -/
def NatureBand : Penalty → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ 36

/-- Čl. 244 st. 2: 'ko protivpravno uništi ili ošteti spomenik kulture, zaštićeni objekat prirode ili drugi predmet koji je od
posebnog kulturnog ili istorijskog značaja, ili stvar koja predstavlja javno dobro'. The graver form of st. 4 has its own range. -/
def property : Norm Situation Penalty where
  source := kz "čl. 244 st. 2, čl. 244 st. 1, čl. 52 st. 1"
  scope s := (s.act = .destroys ∨ s.act = .damages) ∧ s.unlawful = true ∧ s.negligent = false ∧
    (s.thing = .cultural ∨ s.thing = .publicGood ∨ s.thing = .natureObject)
  exceptions := [{ source := kz "čl. 244 st. 4", holds := fun s => s.graver244 = true }]
  deontic := .permission fun _ p => PropertyBand p

/-- Čl. 375 st. 1: 'Ko suprotno propisima uništi, hvata, uzima ili posjeduje zaštićene vrste životinja, biljaka ili neku drugu
zaštićenu prirodnu vrijednost ili zaštićeno dobro'. 'Zaštićeno dobro' is read by the heading ('zaštićenih prirodnih vrijednosti ili
dobara') as a natural good. A protected object of nature is a protected natural value. St. 2 to 4 have their own ranges. -/
def nature : Norm Situation Penalty where
  source := kz "čl. 375 st. 1, čl. 52 st. 1"
  scope s := (s.act = .destroys ∨ s.act = .catchesTakesOrPossesses) ∧ s.contraryToRegulations = true ∧
    (s.thing = .natureObject ∨ s.thing = .protectedSpecies)
  exceptions :=
    [{ source := kz "čl. 375 st. 2", holds := fun s => s.strictlyProtected = true },
     { source := kz "čl. 375 st. 3", holds := fun s => s.exceptional = true },
     { source := kz "čl. 375 st. 4", holds := fun s => s.negligent = true }]
  deontic := .duty fun _ p => NatureBand p

/-- A person fells a protected tree. -/
def witness : Situation :=
  { act := .destroys, thing := .natureObject, unlawful := true, contraryToRegulations := true, negligent := false
    graver244 := false, strictlyProtected := false, exceptional := false }

/-- Only čl. 244: the tree is damaged and lives on. -/
def damagedTree : Situation := { witness with act := .damages }

/-- Only čl. 375: an animal of a protected species is caught. -/
def caughtAnimal : Situation := { witness with act := .catchesTakesOrPossesses, thing := .protectedSpecies }

/-- The conditions cross and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled property nature ∧ ¬ Settled nature property :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := damagedTree)
      (by simp [property, damagedTree, witness]) (by simp [nature, damagedTree]))
    (not_moreSpecific_of (t := caughtAnimal)
      (by simp [nature, caughtAnimal, witness]) (by simp [property, caughtAnimal]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A person knowingly fells, against the law and the rules on its protection, a tree protected as an object of nature. It has no
special historical, cultural or exceptional significance, and there is no great damage. Čl. 244 st. 2 covers it as 'zaštićeni objekat
prirode', čl. 375 st. 1 as another 'zaštićenu prirodnu vrijednost'. Four years lie in the range of čl. 244 st. 2 and above the ceiling
of čl. 375 st. 1. -/
theorem conflict : GenuineConflict property nature := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled⟩
  · simp [property, witness]
  · simp [property, witness]
  · simp [nature, witness]
  · simp [nature, witness]
  · simp [PropertyBand]
  · simp [NatureBand]

/-- Čl. 244 st. 2 for one combination only: destroying an object of nature, against the rules on its protection. -/
def destroyedNatureObject : Norm Situation Penalty :=
  { property with scope := fun s => property.scope s ∧ s.act = .destroys ∧ s.thing = .natureObject ∧ s.contraryToRegulations = true }

/-- Control: if only that combination were compared with the whole of čl. 375 st. 1, čl. 244 would be the special rule and prevail. Its
other acts and objects keep the conditions crossing. -/
theorem settled_if_one_combination_compared : Settled destroyedNatureObject nature :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.2.1, h.2.2.2, Or.inl h.2.2.1⟩,
      caughtAnimal, by simp [nature, caughtAnimal, witness], by simp [destroyedNatureObject, caughtAnimal]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences ('više krivičnih djela', čl. 56 st. 1), the court would fix a sentence for each in its own
range, and a pair of sentences honours both. The finding rests on their being one offence described twice: the same person, the same
act, the same tree and the same harm, its loss. -/
theorem no_collision_if_two : ∃ a b : Penalty, PropertyBand a ∧ NatureBand b :=
  ⟨.prison 48, .prison 12, by simp [PropertyBand], by simp [NatureBand]⟩

end BihLaw.Findings.Bih3480CrossCheck
