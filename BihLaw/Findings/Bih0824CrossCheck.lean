import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0824, cross-check (MH-1145)

Second formalization, written without reading `BihLaw.Findings.Bih0824` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1145 and the two laws in `corpus/`.

**State framework law** (18/03):

* čl. 16 st. 1: "Osnovno obrazovanje obavezno je za svu djecu."
* čl. 16 st. 5: "Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj djeci."
* čl. 16 st. 6: "Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života."
* čl. 1 (its 16th paragraph) binds the cantonal authorities and the schools; the 17th: the law's principles and
  standards "ne mogu se smanjivati".

No provision limits 'sva djeca' by citizenship or residence.

**Kanton Sarajevo** (27/24):

* čl. 129 st. 1: "Redovno obrazovanje učenika u školi, kao javnoj ustanovi, je besplatno dok je plaćanje školarine u
  privatnim školama regulirano odlukom osnivača …"
* čl. 129 st. 2: "Učenici strani državljani, koji nemaju prebivalište na teritoriji Kantona, obavezni su
  sufinansirati troškove obrazovanja u školi kao javnoj ustanovi u skladu sa odlukom Vlade Kantona."

'Škola' is the primary and the secondary school (čl. 1 st. 1 tač. a).

**Reading.** The conduct is what the pupil's side pays towards the cost of the pupil's schooling. The Government's
decision sets the amount; the law itself makes co-financing a duty, so an amount of zero is not co-financing. The
decision is not in the corpus; the norm is taken to bind once there is one (`governmentDecision`). The state duty is
modelled for public schools only, since the law allows private ones.

**Changed after the comparison** (the blind version is commit 6784e8f13, which proved the same conflict): `primary` is
the regular primary school (čl. 22 st. 1 tač. a), not the parallel music or ballet school, which is not the compulsory
education; and a convention or agreement that gives the pupil free schooling is an exception (čl. 9 st. 5: foreigners
have the right to education "u skladu sa konvencijama i sporazumima koje je BiH zaključila"). Both are the first
module's, and right.
-/

namespace BihLaw.Findings.Bih0824CrossCheck

open BihLaw

inductive Level where
  /-- regular primary school (čl. 22 st. 1 tač. a) -/
  | primary
  /-- parallel primary (music, ballet) school (čl. 22 st. 1 tač. b) -/
  | parallelPrimary
  | secondary
  deriving DecidableEq

/-- A pupil of a school in Kanton Sarajevo. -/
structure Situation where
  level : Level
  /-- completed years of age -/
  age : Nat
  /-- the school is a 'javna ustanova' -/
  publicSchool : Bool
  /-- 'strani državljanin' -/
  foreignCitizen : Bool
  /-- 'prebivalište na teritoriji Kantona' -/
  residenceInCanton : Bool
  /-- the Government's decision of čl. 129 st. 2 is in force -/
  governmentDecision : Bool
  /-- a convention or agreement concluded by BiH gives the pupil free schooling -/
  treatyFree : Bool

/-- What the pupil's side is charged for the cost of schooling, in fening. -/
abbrev Charge := Nat

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- čl. 16 st. 5, 6: primary education of a child (under eighteen) in a public school is free. -/
def freePrimary : Norm Situation Charge :=
  { source := okvirni "čl. 16 st. 5, 6"
    enacted := 20030701
    scope := fun s => s.level = .primary ∧ s.age < 18 ∧ s.publicSchool = true
    deontic := .duty fun _ c => c = 0 }

/-- čl. 9 st. 5. -/
def treaty : Exception Situation :=
  { source := ks "čl. 9 st. 5", holds := fun s => s.treatyFree = true }

/-- čl. 129 st. 2: a foreign pupil without residence in the canton, in a public school of either level, co-finances
the cost, under the Government's decision. -/
def coFinancing : Norm Situation Charge :=
  { source := ks "čl. 129 st. 2"
    enacted := 20240719
    scope := fun s => s.foreignCitizen = true ∧ s.residenceInCanton = false ∧ s.publicSchool = true ∧
      s.governmentDecision = true
    exceptions := [treaty]
    deontic := .duty fun _ c => 0 < c }

def witness : Situation :=
  { level := .primary, age := 10, publicSchool := true, foreignCitizen := true, residenceInCanton := false
    governmentDecision := true, treatyFree := false }

/-- They collide on every foreign child without residence in the canton who attends a public primary school,
unless a treaty makes the schooling free. -/
theorem collide_of (s : Situation) (hl : s.level = .primary) (ha : s.age < 18) (hp : s.publicSchool = true)
    (hf : s.foreignCitizen = true) (hr : s.residenceInCanton = false) (hd : s.governmentDecision = true)
    (ht : s.treatyFree = false) :
    Collide freePrimary coFinancing s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hl, ha, hp⟩, ⟨⟨hf, hr, hp, hd⟩, ?_⟩, ?_⟩
  · intro e he
    simp [coFinancing] at he
    subst he
    simp [treaty, ht]
  · intro c ⟨h0, h1⟩
    have h0' : c = 0 := h0
    subst h0'
    exact Nat.lt_irrefl 0 h1

/-- **Witness**: a ten-year-old foreign citizen without residence in Kanton Sarajevo attends a public primary school
there. The state law makes the schooling free; the canton obliges the pupil to pay part of its cost. No charge is
both nothing and something. The orders differ, and no clause of either law yields. -/
theorem conflict : GenuineConflict freePrimary coFinancing :=
  ⟨witness, collide_of witness rfl (by decide) rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (by simp [freePrimary, coFinancing, ks, okvirni]) (fun h => h) (fun h => h)⟩

/-- Outside primary education this state norm does not reach the pupil. -/
theorem no_conflict_secondary (s : Situation) (h : s.level = .secondary) :
    ¬ GenuineConflictAt freePrimary coFinancing s := by
  intro hg
  have h' : s.level = .primary := hg.1.1.1.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih0824CrossCheck
