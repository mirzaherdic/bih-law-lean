import BihLaw.Defeasible

/-!
# BIH-2142: punishing the suspect who does not hand over a computer or telephone (rejected)

FBiH Zakon o krivičnom postupku.

* čl. 65 st. 2 (wording of 9/09 čl. 18): 'Osobe koje se koriste ovim uređajima dužne su omogućiti pristup, predati medij na kojem su pohranjeni podaci … Osoba
  koja odbije njihovu predaju može se kazniti prema odredbi člana 79. stav (5) ovog Zakona.'
* čl. 79 st. 5: 'Ko drži takve predmete, dužan ih je predati po naredbi suda. Osoba koja ih odbije predati može se kazniti do 50.000 KM, a u slučaju daljnjeg
  odbijanja - može se zatvoriti.' St. 6 extends st. 5 to 'podatke pohranjene u kompjuteru ili sličnim uređajima'.
* čl. 79 st. 9: 'Mjere iz st. 5. i 6. ovog člana ne mogu se primijeniti prema osumnjičenom, odnosno optuženom niti osobama koje su oslobođene dužnosti
  svjedočenja.'

**The decision: čl. 65 st. 2 takes the exemption over.** It has no penalty of its own: it names neither amount nor kind, and sends to 'odredba člana 79. stav (5)'.
What is imposed under it is therefore a 'mjera iz st. 5', and st. 9 says of those measures, without regard to the article that leads to them, against whom they
cannot be used. St. 5 is worded as widely ('Osoba koja ih odbije predati'), so the word 'osoba' in čl. 65 shows no wish to reach further than st. 5 does. The law
considered devices too: st. 9 also names st. 6, the data in a computer. St. 9 is written here as an exception to the power of čl. 65 st. 2.

If čl. 65 st. 2 were a power of its own beside čl. 79, the pair would be a genuine conflict (`conflict_if_own_power`): one binds every user of a device, the other
protects some persons whatever the object. No words of čl. 65 say so.
-/

namespace BihLaw.Findings.Bih2142

open BihLaw

inductive Person where
  | suspectOrAccused
  /-- 'osobe koje su oslobođene dužnosti svjedočenja' -/
  | freedFromTestifying
  | other
  deriving DecidableEq, Repr

/-- A refusal to hand something over. -/
structure Refusal where
  person : Person
  /-- What is refused is a device or medium of čl. 65 st. 2 (computer system, storage device, mobile telephone); otherwise another object of čl. 79. -/
  device : Bool
  /-- The refusal comes in a search, and the person uses the device ('Osobe koje se koriste ovim uređajima'). -/
  userInSearch : Bool
  deriving Repr

inductive Act where
  | punish
  | spare
  deriving DecidableEq, Repr

/-- The law of 35/03 as amended to 74/20 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

def Protected (s : Refusal) : Prop := s.person = .suspectOrAccused ∨ s.person = .freedFromTestifying

/-- čl. 79 st. 9 as the limit of the measures of st. 5, wherever they are used. -/
def st9 : Exception Refusal := { source := src "čl. 79 st. 9", holds := Protected }

/-- čl. 65 st. 2, third sentence, with the limit its reference brings. Conditions: a user of a device that is being searched refuses to hand it over. -/
def mayPunish : Norm Refusal Act :=
  { source := src "čl. 65 st. 2", enacted := 20030801
    scope := fun s => s.device = true ∧ s.userInSearch = true
    exceptions := [st9]
    deontic := .permission fun _ _ => True }

/-- čl. 79 st. 9: no measure of st. 5 or 6 against the suspect, the accused or those freed from testifying, for any object or data. -/
def noMeasure : Norm Refusal Act :=
  { source := src "čl. 79 st. 9", enacted := 20030801
    scope := Protected
    deontic := .duty fun _ a => a = .spare }

/-- Where st. 9 protects the person, the power of čl. 65 st. 2 does not reach. -/
theorem not_genuine : ¬ GenuineConflict mayPunish noMeasure := by
  intro ⟨s, hs⟩
  exact not_genuine_of_defeated (.inl ⟨st9, List.Mem.head _, hs.1.2.1.1⟩) hs

/-- Control: against another user of the device the power remains. -/
theorem other_user_punishable : mayPunish.applies ⟨.other, true, true⟩ := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [mayPunish, List.mem_singleton] at he
  subst he
  intro h
  rcases h with h | h <;> exact Person.noConfusion h

/-- Control, the reading not taken: as a power of its own, without st. 9, čl. 65 st. 2 would conflict with it. -/
theorem conflict_if_own_power : GenuineConflict { mayPunish with exceptions := [] } noMeasure :=
  ⟨⟨.suspectOrAccused, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (.inl rfl), .punish, trivial, fun h => Act.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.other, true, true⟩) ⟨rfl, rfl⟩ (fun h => h.elim (fun h => Person.noConfusion h) (fun h => Person.noConfusion h)))
      (not_moreSpecific_of (t := ⟨.suspectOrAccused, false, false⟩) (.inl rfl) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2142
