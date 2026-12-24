import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1501 (rejected): supplement for special powers and responsibilities in the interior ministry of Tuzlanski kanton (Zakon o unutarnjim poslovima čl. 63 st. 1) and supplement for special conditions of work (pay law čl. 25 st. 1 tač. b)

Read in MH-1050. The two provisions name two grounds, so a supplement set under the first is not measured by the second.

* Interior law (4/10 … 14/18) čl. 63 st. 1: 'Državnim službenicima i namještenicima, koji sukladno Pravilniku o unutarnjoj organizaciji
  Ministarstva imaju posebna ovlaštenja i odgovornosti, može se utvrditi dodatak na plaću, u visini do 30% od osnovne plaće.' The ground is
  what the post may decide and answers for, as the organisation rulebook writes it (čl. 14 st. 3 tač. f: 'ovlaštenja i odgovornosti').
  Nowhere does the law speak of special conditions of work of civil servants and employees.
* Pay law (2/25) čl. 25, 'Uvećanje osnovne plaće po osnovu posebnih uvjeta rada', st. 1: 'Uvećanje plaće po osnovu posebnih uvjeta rada iznosi:
  … b) za ostale poslove koji se vrše pod posebnim uvjetima određenim posebnim zakonom, uredbom Vlade Kantona i Kolektivnom ugovoru …
  uvećanje plaće može se odrediti u visini od 10% do 20% od osnovne plaće.' St. 3 leaves the criteria for the amount to the special law, the
  collective agreement or another regulation.
* Pay law čl. 42 tač. b fines the head 'ako odredi dodatak na plaću po osnovu posebnih uvjeta rada suprotno odredbama članka 25.': only a
  supplement on that ground. The law has no clause that the increases of čl. 24 and 25 are the only ones (the federal law has one, 45/10
  čl. 22 st. 1), and its čl. 45 leaves the interior law in force.

A post can have both features; then each supplement has its own rule. Conduct: one supplement, with its ground and percentage.
`conflict_if_one_ground` shows what the pair would be if special powers were a case of special conditions of work: an earlier special law
against a later general one, which nothing settles.
-/

namespace BihLaw.Findings.Bih1501

/-- A post of a civil servant or employee of a cantonal body. -/
structure Post where
  /-- In the Ministry of the Interior, the Police Administration included (interior law čl. 62 st. 3, 63 st. 2). -/
  interiorMinistry : Bool
  /-- 'posebna ovlaštenja i odgovornosti' by the organisation rulebook. -/
  specialPowers : Bool
  /-- 'glavni kantonalni inspektori i kantonalni inspektori' (čl. 25 st. 1 tač. a). -/
  inspector : Bool
  /-- 'pod posebnim uvjetima određenim posebnim zakonom, uredbom Vlade … i Kolektivnom ugovoru'. -/
  specialConditions : Bool
  deriving Repr

inductive Ground where
  /-- 'posebna ovlaštenja i odgovornosti' -/
  | powers
  /-- 'posebni uvjeti rada' -/
  | conditions
  deriving DecidableEq, Repr

/-- One supplement set for the post. -/
structure Supplement where
  ground : Ground
  /-- Percent of the basic salary. -/
  percent : Nat
  deriving DecidableEq, Repr

def interiorSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o unutarnjim poslovima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18",
    article := "čl. 63 st. 1" }

def paySource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 2/25", article := "čl. 25 st. 1 tač. b" }

/-- Interior law čl. 63 st. 1 (quoted above). Conditions: a post in the ministry with special powers and responsibilities. Allowed: a
supplement on that ground of up to 30 %. The date is the publication of 4/10, which orders the two laws. -/
def interior : Norm Post Supplement :=
  { source := interiorSource
    enacted := 20100412
    scope := fun p => p.interiorMinistry = true ∧ p.specialPowers = true
    deontic := .permission fun _ s => s.ground = .powers ∧ s.percent ≤ 30 }

/-- Pay law čl. 25 st. 1 tač. b (quoted above). Conditions: a post other than an inspector's, whose work is done under special conditions
set by one of the sources named. A supplement on that ground is between 10 and 20 %. -/
def pay : Norm Post Supplement :=
  { source := paySource
    enacted := 20250130
    scope := fun p => p.inspector = false ∧ p.specialConditions = true
    deontic := .duty fun _ s => s.ground = .conditions → 10 ≤ s.percent ∧ s.percent ≤ 20 }

/-- No post brings the two into collision, also not one that has both features. -/
theorem no_conflict : ¬ GenuineConflict interior pay := by
  intro ⟨_, ⟨_, _, s, hs, hn⟩, _⟩
  exact hn fun hg => Ground.noConfusion (hs.1.symm.trans hg)

/-! ## The reading not followed: special powers are special conditions of work -/

/-- Čl. 63 st. 1 if its supplement were one for special conditions of work. -/
def interiorOneGround : Norm Post Supplement :=
  { interior with
    scope := fun p => p.interiorMinistry = true ∧ p.specialPowers = true ∧ p.inspector = false ∧ p.specialConditions = true
    deontic := .permission fun _ s => s.ground = .conditions ∧ s.percent ≤ 30 }

/-- Then a supplement of 25 % would be allowed by one law and outside the range of the other, the earlier law being the special one. -/
theorem conflict_if_one_ground : GenuineConflict interiorOneGround pay := by
  refine ⟨⟨true, true, false, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨.conditions, 25⟩, ⟨rfl, by decide⟩, fun h => ?_⟩, ?_⟩
  · exact absurd (h rfl).2 (by decide)
  · refine unsettled_specialis_posterior ⟨rfl, rfl, fun _ h => h.2.2, ⟨false, true, false, true⟩, ⟨rfl, rfl⟩, ?_⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩
    exact fun h => Bool.noConfusion h.1

end BihLaw.Findings.Bih1501
