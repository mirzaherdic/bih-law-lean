import BihLaw.Defeasible

/-!
# BIH-4322: the grown-up child of a killed veteran, Posavina Canton

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26):

* čl. 20a (added by 29/22 of 14. 4. 2022): 'Djeca šehida i poginulih branilaca, rođena u braku ili u vanbračnoj zajednici, i nakon prestanka prava na porodičnu invalidninu
  imaju status člana porodice poginulog branioca i ostvaruju sva druga prava propisana zakonima o dopunskim pravima branilaca i članova njihovih porodica kantona,
  propisima općina/gradova ili drugim propisima.'
* čl. 20 st. 1 tač. 2: the family benefit lasts to 15, in schooling to 25 at the latest, longer only for the incapable. Čl. 36: persons who cannot have the rights.

Posavina Canton, Zakon o dopunskim pravima branitelja (7/09 to 14/23):

* čl. 5 st. 1: 'Da bi osobe iz članka 1. ovog Zakona mogle ostvariti prava iz ovog Zakona, moraju ispunjavati slijedeće opće uvjete: … e) Djeca, da nisu starija od 18 godina,
  odnosno 25 godina, ako se nalaze na redovnom školovanju, ako nije drugačije propisano odredbama ovog Zakona'.
* čl. 5 st. 2: children without legal capacity 'mogu koristiti sva prava iz ovog Zakona, kao i djeca do 18 godina života.'

**The reading that decides.** 'Ostvaruju sva druga prava propisana zakonima … kantona': (A) the rights themselves, so that the age that ended the benefit ends none of them;
(B) the rights as the canton prescribes them, its age limit included. No clause decides. Both are proved: `conflict` (A), `no_collision_if_as_prescribed` (B).

For A: the article speaks of the time after the age limits of čl. 20, and of 'sva' rights. A veteran of čl. 2 and 4 was killed by 23. 12. 1996, so his youngest child was born in
1997 and was at least 24 when 29/22 entered into force: a limit at 18 or 25 would have left almost nobody, and leaves nobody today but the incapable of st. 2.
For B: 'propisana zakonima' names the source of the rights and with it their conditions, the article repeals no cantonal condition, and it keeps a use where a canton sets no age.

**Priority.** Two legal orders, no clause by which the federal law yields.
-/

namespace BihLaw.Findings.Bih4322

open BihLaw

/-- A child of a veteran who asks for a right of the cantonal law (help with housing, čl. 17). -/
structure Child where
  /-- The parent was killed in the war (federal čl. 4), and the child was born in or out of wedlock. -/
  ofKilled : Bool
  /-- The right to the family benefit has ended. -/
  benefitEnded : Bool
  /-- A ground of federal čl. 36 excludes the family. -/
  excluded : Bool
  /-- The other conditions of the cantonal law for the right are met (residence, status, not used before). -/
  otherConditions : Bool
  /-- Completed years. -/
  age : Nat
  regularSchooling : Bool
  /-- Never gained legal capacity or was deprived of it (čl. 5 st. 2). -/
  withoutCapacity : Bool
  /-- The law provides otherwise for this right (čl. 5 st. 1 tač. e, last words), as perhaps čl. 14 on hiring. -/
  otherwiseProvided : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o dopunskim pravima branitelja u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := article }

/-- The age limit of čl. 5 st. 1 tač. e. -/
def Child.withinAge (s : Child) : Prop := s.age ≤ 18 ∨ (s.regularSchooling = true ∧ s.age ≤ 25)

/-- Čl. 20a on reading A. The conduct is whether the right is granted. -/
def keepsRights : Norm Child Bool :=
  { source := federal "čl. 20a"
    scope := fun s => s.ofKilled = true ∧ s.benefitEnded = true ∧ s.otherConditions = true
    exceptions := [ { source := federal "čl. 36", holds := fun s => s.excluded = true } ]
    deontic := .permission fun _ granted => granted = true }

/-- Čl. 5 st. 1 tač. e: granted only within the age limit. Exceptions: st. 2 and what the law provides otherwise. -/
def ageLimit : Norm Child Bool :=
  { source := cantonal "čl. 5 st. 1 tač. e"
    scope := fun _ => True
    exceptions :=
      [ { source := cantonal "čl. 5 st. 2", holds := fun s => s.withoutCapacity = true },
        { source := cantonal "čl. 5 st. 1 tač. e ('ako nije drugačije propisano')", holds := fun s => s.otherwiseProvided = true } ]
    deontic := .duty fun s granted => granted = true → s.withinAge }

/-- Witness: 32 years old, father killed in 1994, asks for help with housing; čl. 17 has no rule on age. -/
def witness : Child :=
  { ofKilled := true, benefitEnded := true, excluded := false, otherConditions := true, age := 32, regularSchooling := false
    withoutCapacity := false, otherwiseProvided := false }

theorem keeps_applies : keepsRights.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [keepsRights, List.mem_singleton] at he
  subst he
  simp [witness]

theorem limit_applies : ageLimit.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [ageLimit, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with h | h <;> subst h <;> simp [witness]

/-- On reading A the child has the right after the benefit ended; the canton refuses it for the age alone. -/
theorem conflict : GenuineConflict keepsRights ageLimit := by
  refine ⟨witness, ⟨keeps_applies, limit_applies, true, rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro h
  rcases h rfl with h | h
  · exact absurd h (by decide)
  · exact absurd h.1 (by decide)

/-- Control: within the age limit nothing collides. -/
theorem no_collision_within_age (s : Child) (h : s.withinAge) : ¬ Collide keepsRights ageLimit s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Čl. 20a on reading B: the rights with the conditions the canton sets. -/
def rightsAsPrescribed : Norm Child Bool :=
  { keepsRights with deontic := .permission fun s granted => granted = true ∧ s.withinAge }

/-- Control: on reading B nothing collides. -/
theorem no_collision_if_as_prescribed (s : Child) : ¬ Collide rightsAsPrescribed ageLimit s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun _ => hp.2

end BihLaw.Findings.Bih4322
