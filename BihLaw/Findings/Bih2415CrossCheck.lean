import BihLaw.Defeasible

/-!
# BIH-2415, cross-check (MH-2267)

Second formalization, written without reading `BihLaw.Findings.Bih2415` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2267 and the texts in `corpus/`.

**The texts.**
* USK police agreement 13/24 čl. 21 st. 1: "Prekobrojnost policijskih službenika nastaje u slučajevima: a) smanjenja obima posla …;
  b) reorganizacije …; c) kada je konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje za pristup tajnim
  podacima". St. 2: the director "može rješenjem proglasiti policijskog službenika prekobrojnim u slučajevima iz stava (1) ovog člana
  samo onda kada taj policijski službenik ne može biti interno premješten".
* USK law on police officers (27/24) čl. 68 st. 1: "Višak policijskih službenika može se pojaviti isključivo u slučaju
  reorganizacije ili smanjenja obima posla policijskog organa." St. 2: only who cannot be moved internally may be declared surplus.
  Čl. 122 st. 1 tač. i: the employment ends for persons with such a finally established obstacle.

**Priority.** The agreement stands below the law (FBiH Zakon o radu čl. 141 st. 1). Čl. 97 st. 1 of the law applies collective
agreements "ukoliko nije drugačije određeno ovim Zakonom": it names the law, as the rank does.

**Open.** Čl. 97 st. 2 of the same law: "Ukoliko je neko pravo iz radnog odnosa drugačije uređeno ovim Zakonom, kolektivnim ugovorom
ili Zakonom o radu primjenjuje se za policijskog službenika najpovoljnije pravo." Surplus brings a possible move and severance
(čl. 68 st. 3, 92; agreement čl. 21 st. 3, 35), where čl. 122 tač. i ends the employment with neither. If these rights make the
ground of surplus a 'pravo iz radnog odnosa', the law itself gives way and the pair is settled (`settled_if_right`). If the
ground is only a power of the director, the clause does not reach it. No clause says which.
-/

namespace BihLaw.Findings.Bih2415CrossCheck

open BihLaw

/-- An officer whose status is decided. -/
structure Situation where
  /-- a police officer of the Uprava policije of Unsko-sanski kanton -/
  officer : Bool
  /-- the agreement is applied: from 2. 4. 2024 for three years (čl. 73), at most three months longer (čl. 70) -/
  agreementApplied : Bool
  /-- a final decision found a security obstacle to access to secret data -/
  obstacle : Bool
  reorganisation : Bool
  lessWork : Bool
  /-- the officer can be moved internally (law čl. 64, 68 st. 2; agreement čl. 21 st. 2) -/
  movable : Bool
  deriving DecidableEq, Repr

/-- What the director does. -/
inductive Act where
  | declareSurplus
  | endEmployment
  | nothing
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24"
    article := article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
    article := article }

/-- Agreement čl. 21 st. 1 and 2. -/
def agreement : Norm Situation Act where
  source := kuSource "čl. 21 st. 1 tač. c, st. 2"
  scope s := s.officer = true ∧ s.agreementApplied = true ∧
    (s.lessWork = true ∨ s.reorganisation = true ∨ s.obstacle = true) ∧ s.movable = false
  deontic := .permission fun _ a => a = .declareSurplus

/-- Law čl. 68 st. 1 and 2: a declaration of surplus is lawful only on the two grounds. -/
def onlyGrounds : Norm Situation Act where
  source := lawSource "čl. 68 st. 1, 2"
  scope s := s.officer = true
  deontic := .duty fun s a => a = .declareSurplus → (s.reorganisation = true ∨ s.lessWork = true) ∧ s.movable = false

/-- Law čl. 122 st. 1 tač. i: the employment ends. -/
def ends : Norm Situation Act where
  source := lawSource "čl. 122 st. 1 tač. i"
  scope s := s.officer = true ∧ s.obstacle = true
  deontic := .duty fun _ a => a = .endEmployment

/-- An officer with the obstacle who cannot be moved, with no reorganisation and no less work. -/
def witness : Situation := ⟨true, true, true, false, false, false⟩

theorem agreement_applies : agreement.applies witness :=
  ⟨⟨rfl, rfl, Or.inr (Or.inr rfl), rfl⟩, fun _ he => by cases he⟩

theorem collide : Collide agreement onlyGrounds witness :=
  ⟨agreement_applies, ⟨rfl, fun _ he => by cases he⟩, .declareSurplus, rfl, fun h =>
    (h rfl).1.elim (fun h => absurd h (by decide)) (fun h => absurd h (by decide))⟩

/-- The agreement lets the director declare the officer surplus; the law allows no surplus on that ground. -/
theorem conflict : GenuineConflict agreement onlyGrounds :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) id id⟩

/-- The same act against the end of the employment. -/
theorem conflict_ends : GenuineConflict agreement ends :=
  ⟨witness, ⟨agreement_applies, ⟨⟨rfl, rfl⟩, fun _ he => by cases he⟩, .declareSurplus, rfl, fun h => by cases h⟩,
    unsettled_of_rank_ne (by decide) id id⟩

/-- Control: the law read as giving way to the more favourable right of the agreement (čl. 97 st. 2). -/
def yielding (n : Norm Situation Act) : Norm Situation Act :=
  { n with yields := fun src => src = agreement.source }

theorem settled_if_right : Settled agreement (yielding onlyGrounds) ∧ Settled agreement (yielding ends) := by
  have key : ∀ n : Norm Situation Act, n.source.rank = .law → Settled agreement (yielding n) := by
    intro n hn
    have hne : (yielding n).source.rank ≠ agreement.source.rank := by
      show n.source.rank ≠ Rank.bylaw
      rw [hn]; decide
    refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
    intro β hp
    cases β with
    | specialis => exact hne hp.2.1
    | posterior => exact hne hp.2.1
    | superior => exact hp.2 rfl
    | express =>
      cases hp with
      | inl h => exact h
      | inr h => exact hne h.2.2
  exact ⟨key _ rfl, key _ rfl⟩

/-- Control: where the work is also reduced, a declaration of surplus keeps čl. 68. -/
theorem compatible_with_ground (s : Situation) (hm : s.movable = false) (hw : s.lessWork = true) :
    Act.declareSurplus = .declareSurplus → (s.reorganisation = true ∨ s.lessWork = true) ∧ s.movable = false :=
  fun _ => ⟨Or.inr hw, hm⟩

end BihLaw.Findings.Bih2415CrossCheck
