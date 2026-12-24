import BihLaw.Defeasible

/-!
# BIH-0926, cross-check (MH-1193)

Second formalization, written without reading `BihLaw.Findings.Bih0926` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1193 and the text in
`corpus/canton-hercegovacko-neretvanski/zakon-o-prostornom-uredjenju/` (Narodne novine Hercegovačko-neretvanske županije
4/04, 4/14, 16/25).

**The texts.**

* Čl. 20 st. 3: "Urbanistički plan iz članka 9., stavka 1., alineja 6. donosi predstavničko tijelo jedinice lokalne samouprave
  nakon pribavljene suglasnosti Ministarstva o njegovoj usklađenosti s Prostornim planom Županije."
* Čl. 9 st. 1, that indent: "za naselja gradskog tipa, za naselja od posebnog značenja za Županiju i za naselja čija je izgradnja
  predviđena dokumentom prostornog uređenja šireg područja - urbanistički plan". (The print breaks the municipal-plans indent in
  two; st. 2 and 3 count it as one. Any other count points at no urban plan for st. 3.)
* Čl. 20 st. 4: "Urbanistički plan i detaljni plan uređenja prostora iz članka 14., stavak 3. ovog Zakona čija je obveza donošenja
  utvrđena prostornim planom područja posebnih obilježja za Županiju donosi Skupština."
* Čl. 14 st. 3: the plan of a special-features area "po potrebi, utvrđuje obvezu izrade urbanističkih i detaljnih planova
  uređenja prostora za uža područja unutar obuhvata".
* Čl. 20 st. 5 pays for the plans of st. 4 from the canton's budget and those of st. 3 from the local one.

**Readings.**

* 'Donosi' names the one body that adopts the plan; there is no joint or double adoption in the act.
* St. 3 has no exception for the plans of st. 4, although čl. 21 st. 4 and čl. 22 st. 5 write that exception ('osim u slučajevim[a]
  utvrđenim člankom 14., stavak 3.') for the two detailed plans.
* The conditions cross. A plan ordered under čl. 14 st. 3 is for 'uža područja', which need not be settlements: čl. 14 st. 2 counts
  recreation areas, spas and mineral fields among the special areas. So st. 4 is not a special case of st. 3, nor the reverse.
  Were every such area a settlement of čl. 9, st. 4 would be narrower and would settle the pair
  (`settled_if_only_settlements`): the conflict rests on this reading.
* The plan of a special area of local importance (čl. 16) is not one 'za Županiju'; st. 4 does not reach its urban plans.
-/

namespace BihLaw.Findings.Bih0926CrossCheck

open BihLaw

/-- The area an urban plan is made for, as čl. 9 st. 1 and čl. 14 divide them. -/
inductive Area where
  /-- urban area with the canton's seat (čl. 9, indent 5 as the act counts) -/
  | cantonSeat
  /-- 'naselje gradskog tipa' -/
  | townSettlement
  /-- 'naselje od posebnog značenja za Županiju' -/
  | settlementOfCantonalImportance
  /-- 'naselje čija je izgradnja predviđena dokumentom prostornog uređenja šireg područja' -/
  | settlementPlannedByWiderPlan
  /-- a narrower area that is no such settlement: a recreation area, a spa, a mineral field -/
  | notSettlement
  deriving DecidableEq, Repr

/-- The document that sets the obligation to make the urban plan. -/
inductive OrderedBy where
  /-- plan of a special-features area for the canton (čl. 14, čl. 15) -/
  | cantonalSpecialAreaPlan
  /-- plan of a special-features area of local importance (čl. 16) -/
  | localSpecialAreaPlan
  /-- any other plan, or čl. 9 alone -/
  | other
  deriving DecidableEq, Repr

/-- An urban plan ('urbanistički plan') is to be adopted. -/
structure UrbanPlan where
  area : Area
  orderedBy : OrderedBy
  deriving DecidableEq, Repr

inductive Body where
  /-- 'Skupština', the canton's assembly (čl. 7 st. 1) -/
  | assembly
  /-- 'predstavničko tijelo jedinice lokalne samouprave' -/
  | localRepresentativeBody
  deriving DecidableEq, Repr

structure Adoption where
  adoptedBy : Body
  /-- the Ministry's prior consent on conformity with the canton's spatial plan -/
  ministryConsent : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

/-- The three kinds of settlement of čl. 9 st. 1, indent 6 as the act counts. -/
def Settlement (a : Area) : Prop :=
  a = .townSettlement ∨ a = .settlementOfCantonalImportance ∨ a = .settlementPlannedByWiderPlan

/-- Čl. 20 st. 3: the local representative body adopts it, after the Ministry's consent. -/
def localAdopts : Norm UrbanPlan Adoption where
  source := src "čl. 20 st. 3"
  enacted := 20040616
  scope p := Settlement p.area
  deontic := .duty fun _ c => c.adoptedBy = .localRepresentativeBody ∧ c.ministryConsent = true

/-- Čl. 20 st. 4: the Assembly adopts an urban plan ordered by the plan of a special-features area for the canton. -/
def assemblyAdopts : Norm UrbanPlan Adoption where
  source := src "čl. 20 st. 4"
  enacted := 20040616
  scope p := p.orderedBy = .cantonalSpecialAreaPlan
  deontic := .duty fun _ c => c.adoptedBy = .assembly

/-- A town whose urban plan is ordered by the canton's plan of the special-features area it lies in. -/
def townInSpecialArea : UrbanPlan := { area := .townSettlement, orderedBy := .cantonalSpecialAreaPlan }

/-- The two collide on every settlement plan so ordered. -/
theorem collide_of {p : UrbanPlan} (ha : Settlement p.area) (ho : p.orderedBy = .cantonalSpecialAreaPlan) :
    Collide localAdopts assemblyAdopts p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl ho, ?_⟩
  intro c ⟨h1, h2⟩
  have h3 : c.adoptedBy = .localRepresentativeBody := h1.1
  have h4 : c.adoptedBy = .assembly := h2
  rw [h3] at h4
  cases h4

/-- **Witness**: a town inside a special-features area of the canton, whose urban plan the plan of that area orders. As the
plan of a town it is adopted by the municipal council (st. 3), as a plan ordered under čl. 14 st. 3 by the cantonal Assembly
(st. 4). An ordinary town falls only under st. 3 and a spa zone only under st. 4, so neither paragraph is the special one. -/
theorem conflict : GenuineConflict localAdopts assemblyAdopts := by
  refine ⟨townInSpecialArea, collide_of (Or.inl rfl) rfl, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.townSettlement, .other⟩) (Or.inl rfl) ?_)
    (not_moreSpecific_of (t := ⟨.notSettlement, .cantonalSpecialAreaPlan⟩) rfl ?_)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro h
    cases h
  · intro h
    rcases h with h | h | h <;> cases h

/-- What the reading decides: if st. 4 is limited to the settlements of čl. 9, it is the narrower paragraph and settles the pair. -/
theorem settled_if_only_settlements :
    Settled { assemblyAdopts with
      scope := fun p => p.orderedBy = .cantonalSpecialAreaPlan ∧ Settlement p.area } localAdopts := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, ⟨.townSettlement, .other⟩, Or.inl rfl, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro h
  cases h.1

/-- Control: an urban plan ordered by a special-area plan of local importance is no collision. -/
theorem no_collision_local_importance {p : UrbanPlan} (h : p.orderedBy = .localSpecialAreaPlan) :
    ¬ Collide localAdopts assemblyAdopts p := by
  intro hc
  have h2 : p.orderedBy = .cantonalSpecialAreaPlan := hc.2.1.1
  rw [h] at h2
  cases h2

end BihLaw.Findings.Bih0926CrossCheck
