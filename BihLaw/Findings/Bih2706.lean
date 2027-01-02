import BihLaw.Defeasible

/-!
# BIH-2706 (rejected): the care allowance under the veterans' law or under the law on civilian victims of war (FBiH Zakon o pravima branilaca čl. 33 st. 2 vs Zakon o zaštiti civilnih žrtava rata 60/23 čl. 6 st. 1)

Formalized in MH-3075. The veterans' law is the project's consolidation of 33/04 to 6/26 (čl. 33 unchanged since 33/04); 60/23 was read in its gazette pages.

Modelling choices.
* **The conditions cross.** Čl. 33 st. 2 lets a disabled veteran choose between the allowance of that law and one under any 'drugi propis', on the same or another ground. Čl. 6 st. 1 bars from the rights of
  60/23 whoever has or can have the same right under other regulations, veteran or not. Neither is narrower, so the later law of the same order and rank prevails (`settled`): no choice of the 60/23 allowance.
* **The later law had the choice in view**: its čl. 6 st. 2 gives a 'pravo izbora povoljnijeg prava' in two cases, as exceptions. The allowance is in neither, except for damage from leftover explosives (item b).
* **Čl. 6 st. 1 is not read as one of the 'uvjeti' of 60/23**, which would take the case out of čl. 33 st. 2 (`no_collision_if_bar_is_a_condition`): čl. 6 st. 2 says of persons whom st. 1 would bar that they
  'ispunjavaju uslove'. The result would be the same.
* **The reading not taken**: čl. 33 st. 2 compared only for the allowance of 60/23. Then it is the narrower and earlier rule and the conflict is genuine (`genuine_if_compared_for_this_allowance`). The paragraph
  does not name civilian victims or their law, so the whole rule is compared, as in BIH-3619.
-/

namespace BihLaw.Findings.Bih2706

open BihLaw

/-- The regulation beside the veterans' law under which the allowance is sought. -/
inductive OtherLaw where
  | civilianVictims
  | another
  deriving DecidableEq, Repr

/-- A person who seeks the allowance for care and help. -/
structure Person where
  /-- 'ratni vojni invalid i mirnodopski vojni invalid iz člana 3.' with a right to the allowance under the veterans' law -/
  veteranEntitled : Bool
  /-- The same right is open under a third regulation. -/
  thirdLawEntitled : Bool
  other : OtherLaw
  /-- 'ispunjavaju uvjete za ostvarivanje prava na ovaj dodatak … po drugim propisima': the conditions of `other` -/
  meetsOther : Bool
  /-- 'po osnovu tjelesnog oštećenja usljed eksplozije zaostalog ratnog materijala' (60/23 čl. 6 st. 2 b) -/
  leftoverExplosives : Bool
  deriving Repr

inductive Act where
  | useVeterans
  | useOther
  deriving DecidableEq, Repr

/-- Čl. 33 st. 2: 'Ratni vojni invalid i mirnodopski vojni invalid … koji, prema ovom Zakonu, imaju pravo na dodatak za njegu i pomoć od drugog lica i ispunjavaju uvjete za ostvarivanje prava na ovaj dodatak ili
drugo lično pravo po istom ili drugom osnovu po drugim propisima, mogu po sopstvenom izboru koristiti pravo na taj dodatak samo prema ovom Zakonu ili prema drugom propisu.' -/
def choice : Norm Person Act :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
                gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26"
                article := "čl. 33 st. 2" }
    enacted := 20040620
    scope := fun s => s.veteranEntitled = true ∧ s.meetsOther = true
    deontic := .permission fun _ a => a = .useVeterans ∨ a = .useOther }

def victimsSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- Čl. 6 st. 2 b: whoever gains a more favourable right through damage from leftover explosives may choose. Item a is on the monthly benefit of survivors of sexual violence, not on the allowance. -/
def explosives : Exception Person :=
  { source := victimsSource "čl. 6 st. 2 tač. b", holds := fun s => s.leftoverExplosives = true }

/-- Čl. 6 st. 1: 'Pravo utvrđeno ovim zakonom ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa.' In force 17. 8. 2023, applied from 1. 1. 2024 (čl. 58). -/
def bar : Norm Person Act :=
  { source := victimsSource "čl. 6 st. 1"
    enacted := 20230817
    scope := fun s => s.other = .civilianVictims ∧ (s.veteranEntitled = true ∨ s.thirdLawEntitled = true)
    exceptions := [explosives]
    deontic := .duty fun _ a => a ≠ .useOther }

/-- Wounded as a civilian by a shell in 1992 and as a soldier in 1994; the allowance is open on both grounds. -/
def both : Person :=
  { veteranEntitled := true, thirdLawEntitled := false, other := .civilianVictims, meetsOther := true, leftoverExplosives := false }

theorem bar_applies : bar.applies both := by
  refine ⟨⟨rfl, Or.inl rfl⟩, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- The two rules collide on that person. -/
theorem collide : Collide choice bar both :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, bar_applies, .useOther, Or.inr rfl, fun h => h rfl⟩

/-- The conditions cross: a veteran with a right under another law; a civilian victim who is no veteran and has the right elsewhere. -/
theorem conditions_cross : ¬ MoreSpecific choice bar ∧ ¬ MoreSpecific bar choice :=
  ⟨not_moreSpecific_of (t := { both with other := .another }) ⟨rfl, rfl⟩ (fun h => OtherLaw.noConfusion h.1),
    not_moreSpecific_of (t := { both with veteranEntitled := false, thirdLawEntitled := true }) ⟨rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.1)⟩

/-- *Lex posterior*: the allowance of 60/23 cannot be chosen. -/
theorem settled : Settled bar choice := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict choice bar :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## Other readings -/

/-- Čl. 33 st. 2 where not having the right elsewhere is one of the conditions of 60/23. -/
def choiceIfNotBarred : Norm Person Act :=
  { choice with scope := fun s => choice.scope s ∧ ¬ bar.applies s }

theorem no_collision_if_bar_is_a_condition (s : Person) : ¬ Collide choiceIfNotBarred bar s :=
  fun h => h.1.1.2 h.2.1

/-- Čl. 33 st. 2 compared only for the allowance of 60/23. -/
def choiceOfVictimsAllowance : Norm Person Act :=
  { choice with scope := fun s => choice.scope s ∧ s.other = .civilianVictims }

/-- Control, the reading not taken: an earlier special rule against a later general one. -/
theorem genuine_if_compared_for_this_allowance : GenuineConflict choiceOfVictimsAllowance bar :=
  ⟨both,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩, bar_applies, .useOther, Or.inr rfl, fun h => h rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨h.2, Or.inl h.1.1⟩,
        { both with veteranEntitled := false, thirdLawEntitled := true }, ⟨rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.1.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2706
