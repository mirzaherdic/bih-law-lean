import BihLaw.Defeasible

/-!
# BIH-3236, cross-check (MH-2218)

Second formalization, made from the claim and the articles alone. Which act sets the pay coefficients and
the travel allowance of the police officers of Bosansko-podrinjski kanton Goražde: a special law, or the
Government's decree.
-/

namespace BihLaw.Findings.Bih3236CrossCheck

/-- The act that lays a figure down. -/
inductive Act where
  /-- a 'poseban zakon' of the Assembly -/
  | specialLaw
  /-- the Government's Uredba 6/22, 16/23 -/
  | decree
  deriving DecidableEq

/-- The figure to be set for a police officer. -/
inductive Matter where
  /-- the coefficient of a pay grade (1 to 10) of čl. 97 -/
  | coefficient (grade : Nat)
  /-- the allowance for travel to and from work of čl. 106 st. 1 tač. a; distance in km -/
  | travel (distance : Nat) (officialTransport : Bool) (daily : Bool)
  /-- another allowance of čl. 103 and 106 -/
  | otherAllowance
  deriving DecidableEq

structure Case where
  /-- police officer of the Uprava policije of the canton (law čl. 2, decree čl. 1) -/
  cantonalPolice : Bool
  matter : Matter

/-- What is done: the act the figure rests on, and the figure (a coefficient in hundredths, an allowance in
percent of the monthly ticket). -/
structure Fixing where
  act : Act
  figure : Nat

def lawSource (art : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article := art }

def decreeSource (art : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
    article := art }

/-- Čl. 107 st. 1 of the law: 'Posebnim zakonom utvrđuje se vrijednost koeficijenata za platne razrede iz
člana 97. ovog Zakona, te kriteriji, uvjeti i iznosi naknada iz članova 103. i 106. ovog Zakona.' -/
def byLaw : Norm Case Fixing :=
  { source := lawSource "čl. 107 st. 1", enacted := 20191113
    scope := fun s => s.cantonalPolice = true
    deontic := .duty fun _ c => c.act = .specialLaw }

/-- The table of čl. 8, in hundredths. -/
def table : Nat → Nat
  | 1 => 695 | 2 => 590 | 3 => 490 | 4 => 430 | 5 => 400
  | 6 => 360 | 7 => 330 | 8 => 310 | 9 => 290 | _ => 270

/-- Čl. 8 of the decree: 'Vrijednost koeficijenta za obračun plaće policijskog službenika utvrđuje se prema
platnom razredu koji je vezan za čin i to: …' (ten grades, 6,95 to 2,70). The decree itself sets the figure. -/
def decreeCoefficient : Norm Case Fixing :=
  { source := decreeSource "čl. 8", enacted := 20220716
    scope := fun s => s.cantonalPolice = true ∧ ∃ g, 1 ≤ g ∧ g ≤ 10 ∧ s.matter = .coefficient g
    deontic := .duty fun s c => c.act = .decree ∧ ∀ g, s.matter = .coefficient g → c.figure = table g }

/-- Čl. 17 st. 2 of the decree: 'Naknada za prevoz utvrđuje se u visini od 50% cijene mjesečne karte …', for
the officer of st. 1: no official transport, 2 to 70 km, travelling every day. -/
def decreeTravel : Norm Case Fixing :=
  { source := decreeSource "čl. 17 st. 2", enacted := 20220716
    scope := fun s => s.cantonalPolice = true ∧ ∃ d, 2 ≤ d ∧ d ≤ 70 ∧ s.matter = .travel d false true
    deontic := .duty fun _ c => c.act = .decree ∧ c.figure = 50 }

/-- A policajac (tenth pay grade), whose coefficient the decree sets at 2,70 while the law keeps the setting
for a special law. A law against a bylaw, neither with words that it gives way: the decree is unlawful there. -/
theorem conflict : GenuineConflict byLaw decreeCoefficient := by
  refine ⟨⟨true, .coefficient 10⟩, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, 10, by decide, by decide, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨h1, h2, _⟩
  have h1' : c.act = .specialLaw := h1
  rw [h1'] at h2
  cases h2

/-- The same for the travel allowance of an officer who lives 20 km away. -/
theorem conflict_travel : GenuineConflict byLaw decreeTravel := by
  refine ⟨⟨true, .travel 20 false true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, 20, by decide, by decide, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  intro c ⟨h1, h2, _⟩
  have h1' : c.act = .specialLaw := h1
  rw [h1'] at h2
  cases h2

/-! ## Controls: the law's own words for a decree -/

/-- Reading A. Čl. 141 tač. f): 'Vlada Kantona donijet će uredbe o: … plaćama, naknadama i platnoj listi (član
107)', and čl. 97 st. 3: the values are set by 'nadležni organ propisom iz člana 107'. Read as empowering the
Government to set these very figures, they take them out of čl. 107 st. 1. -/
def byLawUnlessDecree : Norm Case Fixing :=
  { byLaw with exceptions := [{ source := lawSource "čl. 141 tač. f, čl. 97 st. 3", holds := fun _ => True }] }

/-- On reading A the decree has its basis in the law and nothing collides. -/
theorem compatible_if_law_empowers_government :
    ¬ GenuineConflict byLawUnlessDecree decreeCoefficient ∧
    ¬ GenuineConflict byLawUnlessDecree decreeTravel :=
  ⟨fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_singleton.mpr rfl) trivial,
   fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_singleton.mpr rfl) trivial⟩

/-- But reading A leaves 'Posebnim zakonom' no case at all. -/
theorem reading_A_empties_the_rule (s : Case) : ¬ byLawUnlessDecree.applies s :=
  fun h => h.2 _ (List.mem_singleton.mpr rfl) trivial

/-- Reading B: 'zakonom' in čl. 107 st. 1 stands for any regulation ('propisom', as čl. 97 st. 3 and the heading
of čl. 107 say). -/
def byAnyRegulation : Norm Case Fixing :=
  { byLaw with deontic := .duty fun _ c => c.act = .specialLaw ∨ c.act = .decree }

theorem compatible_if_any_regulation : ¬ GenuineConflict byAnyRegulation decreeCoefficient := by
  intro ⟨s, h⟩
  obtain ⟨_, g, _, _, hg⟩ := h.1.2.1.1
  refine h.1.2.2 ⟨.decree, table g⟩ ⟨Or.inr rfl, rfl, ?_⟩
  intro g' hg'
  rw [hg] at hg'
  injection hg' with e
  rw [e]

/-- Reading C, for the allowances only: FBiH Zakon o plaćama i naknadama policijskih službenika (45/10) čl. 34 has
the cantonal government set the amount of the allowances of that law, travel among them (čl. 22). Written as an
exception, it takes the allowances out of čl. 107 st. 1. -/
def byLawBesideFederalLaw : Norm Case Fixing :=
  { byLaw with
    exceptions := [{ source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 45/10", article := "čl. 34" }
                     holds := fun s => ∀ g, s.matter ≠ .coefficient g }] }

theorem travel_compatible_under_federal_law : ¬ GenuineConflict byLawBesideFederalLaw decreeTravel := by
  intro ⟨s, h⟩
  obtain ⟨_, d, _, _, hd⟩ := h.1.2.1.1
  refine h.1.1.2 _ (List.mem_singleton.mpr rfl) ?_
  intro g hg
  rw [hd] at hg
  cases hg

/-- The coefficients stay: čl. 31 and 33 of the federal law leave them to a 'kantonalni propis' without saying
which, and the conflict on čl. 8 of the decree does not depend on čl. 34. -/
theorem coefficient_conflict_remains : GenuineConflict byLawBesideFederalLaw decreeCoefficient := by
  refine ⟨⟨true, .coefficient 10⟩, ⟨⟨rfl, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, 10, by decide, by decide, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  · intro e he h
    have : e = _ := List.mem_singleton.mp he
    subst this
    exact h 10 rfl
  · intro c ⟨h1, h2, _⟩
    have h1' : c.act = .specialLaw := h1
    rw [h1'] at h2
    cases h2

end BihLaw.Findings.Bih3236CrossCheck
