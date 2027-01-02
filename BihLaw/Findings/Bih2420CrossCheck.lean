import BihLaw.Defeasible

/-!
# BIH-2420, blind cross-check (MH-2270)

Seniority increase of the salary of a police officer of Bosansko-podrinjski kanton Goražde: 0,6 % for each completed
year (the canton's decree) against 0,5 % (the Federation's law, with which the canton's rule must be 'usklađen').

Written from the two acts alone, before the first formalization was opened. What 'usklađen' asks of the canton, the
figure or only the elements of čl. 7, is an open term: the theorem takes it as a hypothesis, and the other readings
are proved as controls.
-/

namespace BihLaw.Findings.Bih2420CrossCheck

open BihLaw

/-- One month's salary of one police officer. The conduct is a number: the total increase applied to the
salary, in hundredths of a percent (0,6 % is 60, 20 % is 2000). Both acts apply it to the same sum: basic salary with the supplements and the increases for overtime, night work and work on days off
(decree čl. 13 st. 1 and 4, law čl. 7 st. 2 and 3). -/
structure Situation where
  /-- a police officer of the Police Administration in the canton's ministry of the interior (decree čl. 1; law čl. 31 st. 1
  'policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova') -/
  cantonalPoliceOfficer : Bool
  /-- 'navršena' / 'puna' 'godina radnog staža': whole years only -/
  completedYears : Nat

def decreeSource : Source where
  jurisdiction := .canton "Bosansko-podrinjski"
  rank := .bylaw
  act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
  gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
  article := "čl. 13 st. 4"

def lawSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 45/10"
  article := "čl. 31 st. 1, čl. 7 st. 3"

/-- 'biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona'. `Holds` stands for the determination that the
cantonal rule must carry the figure of čl. 7 st. 3, not only its elements. -/
def aligned : OpenTerm Situation where
  term := "usklađen"
  source := lawSource
  decidedBy := "the Constitutional Court of the Federation or the court reviewing the decree or a salary claim"
  why := "the law does not say whether a cantonal rule is aligned only with the same figure; čl. 31 st. 1 leaves the canton the amount ('visina'), and čl. 33 lets it depart from the coefficients of čl. 9"

/-- Decree čl. 13 st. 4: 'Plaća policijskog službenika iz stava (1) ovog člana uvećava se za 0,6% za svaku navršenu godinu
radnog staža, s tim da ukupno povećanje ne može biti veće od 20%.' In force since 16. 7. 2022. -/
def decree : Norm Situation Nat where
  source := decreeSource
  enacted := 20220716
  scope s := s.cantonalPoliceOfficer = true ∧ 1 ≤ s.completedYears
  deontic := .duty fun s c => c = min (60 * s.completedYears) 2000

/-- Law čl. 31 st. 1: 'Visina i način ostvarivanja plaća … policijskih službenika u kantonalnim ministarstvima unutrašnjih
poslova … utvrdit će se kantonalnim propisom koji će … biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
Čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno
povećanje ne može biti veće od 20 %.' It reaches the canton's officer only through 'usklađen'. In force since 30. 7. 2010. -/
def law : Norm Situation Nat where
  source := lawSource
  enacted := 20100730
  scope s := s.cantonalPoliceOfficer = true ∧ 1 ≤ s.completedYears ∧ aligned.Holds s
  deontic := .duty fun s c => c = min (50 * s.completedYears) 2000

/-- A police officer of the canton with ten completed years of service. -/
def witness : Situation := ⟨true, 10⟩

/-- No rule settles the pair: a canton's bylaw and a law of the Federation differ in rank, and neither text gives way. -/
theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The officer with ten completed years falls under decree čl. 13 st. 4 (6 %) and, if the canton's rule must carry the
figure, under čl. 31 st. 1 with čl. 7 st. 3 of the law (5 %). One salary cannot be increased by both. -/
theorem conflict (h : Determined [aligned] witness) : GenuineConflict decree law := by
  refine ⟨witness, ⟨⟨⟨rfl, by decide⟩, ?_⟩, ⟨⟨rfl, by decide, h _ (by simp)⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c hc
    have h₁ : c = min (60 * 10) 2000 := hc.1
    have h₂ : c = min (50 * 10) 2000 := hc.2
    omega

/-- The collision is not special to ten years: it runs from the first completed year to the 39th. -/
theorem collide_every_year_below_forty (s : Situation) (hp : s.cantonalPoliceOfficer = true)
    (h₁ : 1 ≤ s.completedYears) (h₄₀ : s.completedYears < 40) (h : aligned.Holds s) : Collide decree law s := by
  refine ⟨⟨⟨hp, h₁⟩, ?_⟩, ⟨⟨hp, h₁, h⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c hc
    have a : c = min (60 * s.completedYears) 2000 := hc.1
    have b : c = min (50 * s.completedYears) 2000 := hc.2
    omega

/-- Control: from forty years on both give the ceiling of 20 %. -/
theorem no_collision_from_forty (s : Situation) (h₄₀ : 40 ≤ s.completedYears) : ¬ Collide decree law s := by
  intro hc
  refine hc.2.2 2000 ⟨?_, ?_⟩
  · show 2000 = min (60 * s.completedYears) 2000
    omega
  · show 2000 = min (50 * s.completedYears) 2000
    omega

/-- Control: if 'usklađen' does not bring in the figure (an increase by years with a ceiling is enough), nothing collides. -/
theorem no_collision_if_only_elements (s : Situation) (h : ¬ aligned.Holds s) : ¬ Collide decree law s :=
  fun hc => h hc.2.1.1.2.2

/-- The law read as a minimum for the cantons: the increase may be higher, never lower. -/
def lawAsMinimum : Norm Situation Nat :=
  { law with deontic := .duty fun s c => min (50 * s.completedYears) 2000 ≤ c }

/-- Control: if a rule more favourable to the officer is aligned too, the decree's 0,6 % honours both. -/
theorem no_collision_if_minimum (s : Situation) : ¬ Collide decree lawAsMinimum s := by
  intro hc
  refine hc.2.2 (min (60 * s.completedYears) 2000) ⟨rfl, ?_⟩
  show min (50 * s.completedYears) 2000 ≤ min (60 * s.completedYears) 2000
  omega

end BihLaw.Findings.Bih2420CrossCheck
