import BihLaw.Defeasible

/-!
# BIH-3652, blind cross-check (MH-2720)

Independent second formalization, from the claim and the corpus text only. Čl. 287 st. 2 and čl. 315 both punish the
person who damages a monument that stands in a public place and belongs to another.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days (čl. 43 st. 1);
sentences are counted in full months and 30 days are written as one month. Mitigation (čl. 50, 51) lowers a minimum or gives a milder
kind of penalty; it never lifts a maximum.
-/

namespace BihLaw.Findings.Bih3652CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The sentence for the act: a fine, or prison in months. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, and a fine instead where `fineToo`. -/
def InRange (fineToo : Prop) (lo hi : Nat) : Sentence → Prop
  | .fine => fineToo
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- One person and one damaged object. -/
structure Situation where
  /-- 'tuđu stvar' -/
  belongsToAnother : Bool
  /-- 'kulturno dobro' -/
  culturalGood : Bool
  /-- 'na javnom mjestu' -/
  publicPlace : Bool
  /-- another object of čl. 287 st. 2: for worship, a specially protected natural object, a work of art, a thing of scientific or technical
  meaning, in a public collection or on show, for public needs or adorning squares, streets or parks -/
  otherListedObject : Bool
  /-- 'spomenik kulture' (čl. 315) -/
  monument : Bool
  /-- 'zaštićeni objekat prirode' (čl. 315) -/
  protectedNature : Bool
  /-- 'ošteti' or 'uništi', in both articles -/
  damagesOrDestroys : Bool
  /-- 'izobliči … ili učini neupotrebljivom', in čl. 287 only -/
  disfiguresOrDisables : Bool
  /-- 'iz mržnje' (čl. 287 st. 3) -/
  outOfHatred : Bool
  /-- the court finds 'naročite vrijednosti' or 'znatna šteta' (čl. 315 st. 2) -/
  graverForm : Bool

/-- Čl. 287 st. 2: 'Ko ošteti, izobliči, uništi ili učini neupotrebljivom tuđu stvar koja služi za vjerske svrhe, kulturno dobro koje se nalazi na
javnom mjestu, posebno zaštićeni objekat prirode, … kaznit će se novčanom kaznom ili kaznom zatvora do jedne godine.' St. 3 takes the acts out of
hatred. -/
def damageToProperty : Norm Situation Sentence where
  source := kz "čl. 287 st. 2, čl. 49 st. 1"
  scope s := s.belongsToAnother = true ∧ ((s.culturalGood = true ∧ s.publicPlace = true) ∨ s.otherListedObject = true) ∧
    (s.damagesOrDestroys = true ∨ s.disfiguresOrDisables = true)
  exceptions := [{ source := kz "čl. 287 st. 3", holds := fun s => s.outOfHatred = true }]
  deontic := .duty fun _ c => InRange True 1 12 c

/-- Čl. 315 st. 1: 'Ko ošteti ili uništi spomenik kulture ili zaštićeni objekat prirode, kaznit će se novčanom kaznom ili kaznom zatvora do tri
godine.' St. 2, for a monument 'naročite vrijednosti' or 'znatna šteta': 'od šest mjeseci do pet godina'. The act gives no measure for these
words, so both ranges are written and the collision is proved for both answers. -/
def damageToMonument : Norm Situation Sentence where
  source := kz "čl. 315 st. 1, čl. 315 st. 2, čl. 49 st. 1"
  scope s := (s.monument = true ∨ s.protectedNature = true) ∧ s.damagesOrDestroys = true
  deontic := .permission fun s c => if s.graverForm then InRange False 6 60 c else InRange True 1 36 c

/-- A man breaks off part of a stone monument, a protected cultural monument owned by the District, on a town square. No hatred. -/
def witness (graver : Bool) : Situation :=
  { belongsToAnother := true, culturalGood := true, publicPlace := true, otherListedObject := false, monument := true
    protectedNature := false, damagesOrDestroys := true, disfiguresOrDisables := false, outOfHatred := false, graverForm := graver }

/-- Only čl. 287: a cultural good on the square that is no monument of culture. -/
def notMonument : Situation := { witness false with monument := false }
/-- Only čl. 315: the owner damages the monument that is their own. -/
def ownMonument : Situation := { witness false with belongsToAnother := false }

theorem unsettled : ¬ Settled damageToMonument damageToProperty ∧ ¬ Settled damageToProperty damageToMonument :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ownMonument) (by simp [damageToMonument, ownMonument, witness]) (by simp [damageToProperty, ownMonument]))
    (not_moreSpecific_of (t := notMonument) (by simp [damageToProperty, notMonument, witness]) (by simp [damageToMonument, notMonument, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Two years of prison lie in both ranges of čl. 315 and above the maximum of čl. 287 st. 2, whatever the court finds under čl. 315 st. 2. -/
theorem genuine_at (graver : Bool) : GenuineConflictAt damageToMonument damageToProperty (witness graver) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩, unsettled⟩ <;> cases graver <;>
    simp [damageToMonument, damageToProperty, witness, InRange]

/-- The monument on the square. One offence is described twice: the same person, act, object and harm to the cultural good; the other's
ownership is only something čl. 287 adds. The conditions cross, also when only cultural goods are compared (`notMonument`, `ownMonument`), and
no clause gives either priority. -/
theorem conflict : GenuineConflict damageToMonument damageToProperty := ⟨witness false, genuine_at false⟩

/-- Čl. 287 st. 2 for its cultural goods, if each were a 'spomenik kulture' and disfiguring were damaging. -/
def publicMonument : Norm Situation Sentence :=
  { damageToProperty with
    scope := fun s => s.belongsToAnother = true ∧ s.culturalGood = true ∧ s.publicPlace = true ∧ s.monument = true ∧ s.damagesOrDestroys = true }

/-- Control: on that reading čl. 287 st. 2 would be the special rule and prevail. The act uses the two terms apart (čl. 281 st. 2, 286 st. 2). -/
theorem settled_if_same_term : Settled publicMonument damageToMonument :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.2.2.2.1, h.2.2.2.2⟩, ownMonument, by simp [damageToMonument, ownMonument, witness],
     by simp [publicMonument, ownMonument]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange True 1 36 a ∧ InRange True 1 12 b := ⟨.prison 24, .prison 6, by simp [InRange]⟩

end BihLaw.Findings.Bih3652CrossCheck
