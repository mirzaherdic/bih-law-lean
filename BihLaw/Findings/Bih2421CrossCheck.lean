import BihLaw.Defeasible

/-!
# BIH-2421, blind cross-check (MH-2270)

Basic salary of a police officer of Bosansko-podrinjski kanton Goražde where base times coefficient gives little: 50 % of
the average net salary in the Federation (the canton's decree) against 70 % (the Federation's law, with which the
canton's rule must be 'usklađen').

Written from the two acts alone, before the first formalization was opened. What 'usklađen' asks of the canton is an
open term, taken as a hypothesis; the other readings are proved as controls.
-/

namespace BihLaw.Findings.Bih2421CrossCheck

open BihLaw

/-- One month's basic salary of one police officer. Amounts are in fening. The conduct is a
number too: the basic salary paid. -/
structure Situation where
  /-- a police officer of the Police Administration in the canton's ministry of the interior (decree čl. 1, law čl. 31 st. 1) -/
  cantonalPoliceOfficer : Bool
  /-- the basic salary is stated for full working time (decree čl. 7 st. 4, law čl. 6 st. 2 and 5) -/
  fullTime : Bool
  /-- base (with the decree's point, čl. 7 st. 1) times the coefficient of the pay grade that belongs to the officer; no
  increase for years of service is in it, in either act ('množenjem utvrđene osnovice i pripadajućeg koeficijenta') -/
  product : Nat
  /-- the average net salary paid in the Federation by the last published figure -/
  averageNet : Nat
  /-- the salary for the same or a similar post at the federal level (law čl. 33 st. 1) -/
  federalSalary : Nat
  /-- a single payout coefficient was set to keep macroeconomic stability (law čl. 3 st. 2) -/
  payoutCoefficientSet : Bool

def decreeSource (article : String) : Source where
  jurisdiction := .canton "Bosansko-podrinjski"
  rank := .bylaw
  act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
  gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
  article := article

def lawSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 45/10"
  article := article

/-- 'biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona'. `Holds` stands for the determination that the
cantonal rule must secure the floor of čl. 6 st. 3 at its figure, not only have some floor. -/
def aligned : OpenTerm Situation where
  term := "usklađen"
  source := lawSource "čl. 31 st. 1"
  decidedBy := "the Constitutional Court of the Federation or the court reviewing the decree or a salary claim"
  why := "the law does not say whether a cantonal rule is aligned only with the same figure; čl. 31 st. 1 leaves the canton the amount ('visina'), and čl. 33 lets it depart from the coefficients of čl. 9"

/-- Decree čl. 7 st. 3 with st. 2: 'U slučaju da množenjem utvrđene osnovice za obračun plaće i pripadajućeg koeficijenta
platnog razreda osnovna plaća iznosi manje od 50% prosječne plaće iz stava (2) ovog člana, policijskom službeniku se
isplaćuje plaća u skladu sa osnovnom plaćom utvrđenom u navedenom postotku.' In force since 16. 7. 2022. -/
def decreeFloor : Norm Situation Nat where
  source := decreeSource "čl. 7 st. 2, 3"
  enacted := 20220716
  scope s := s.cantonalPoliceOfficer = true ∧ s.fullTime = true ∧ 100 * s.product < 50 * s.averageNet
  deontic := .duty fun s c => 100 * c = 50 * s.averageNet

/-- Decree čl. 7 st. 1, where st. 3 does not step in: 'Osnovna plaća … utvrđuje se množenjem osnovice za obračun plaće i
boda za obračun plaće iz člana 6. ove Uredbe sa vrijednosti koeficijenta platnog razreda …'. -/
def decreeProduct : Norm Situation Nat where
  source := decreeSource "čl. 7 st. 1"
  enacted := 20220716
  scope s := s.cantonalPoliceOfficer = true ∧ s.fullTime = true ∧ 50 * s.averageNet ≤ 100 * s.product
  deontic := .duty fun s c => c = s.product

/-- Law čl. 3 st. 2, which čl. 31 st. 1 also brings in: 'utvrditi jedinstveni isplatni koeficijent za obračun plaća u
određenom postotku'. Where one is set, the amount paid may be lower. -/
def payoutCoefficient : Exception Situation where
  source := lawSource "čl. 3 st. 2"
  holds s := s.payoutCoefficientSet = true

/-- Law čl. 33 st. 1: 'osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna
mjesta na federalnom nivou'. Where that ceiling lies below 70 % of the average, the canton cannot pay the floor. Taken
as an exception, in favour of the decree. -/
def ceiling : Exception Situation where
  source := lawSource "čl. 33 st. 1"
  holds s := 90 * s.federalSalary < 70 * s.averageNet

/-- Law čl. 31 st. 1 ('utvrdit će se kantonalnim propisom koji će … biti usklađen sa … čl. 6., 7. i 9. ovog zakona') with
čl. 6 st. 3 'Osnovna plaća ne može biti manja od 70 % od prosječne netoplaće isplaćene u Federaciji' and st. 4 'U slučaju da
množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plaća iznosi manje od 70 % od prosječne plaće, policijskom
službeniku će se isplatiti plaća u navedenom postotku.' 'Prosječne plaće' in st. 4 is read as the 'prosječne netoplaće' of
st. 3. In force since 30. 7. 2010. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 31 st. 1, čl. 6 st. 3, 4"
  enacted := 20100730
  scope s := s.cantonalPoliceOfficer = true ∧ s.fullTime = true ∧ 100 * s.product < 70 * s.averageNet ∧ aligned.Holds s
  exceptions := [payoutCoefficient, ceiling]
  deontic := .duty fun s c => 100 * c = 70 * s.averageNet

/-- Average 1.600,00 KM, base times coefficient 700,00 KM, federal salary for the post 1.500,00 KM. -/
def witness : Situation := ⟨true, true, 70000, 160000, 150000, false⟩

/-- The same with base times coefficient 1.000,00 KM, between 50 % and 70 % of the average. -/
def witnessBetween : Situation := ⟨true, true, 100000, 160000, 150000, false⟩

theorem no_exception {s : Situation} (h₁ : s.payoutCoefficientSet = false)
    (h₂ : 70 * s.averageNet ≤ 90 * s.federalSalary) : ∀ e ∈ law.exceptions, ¬ e.holds s := by
  intro e he
  have he' : e = payoutCoefficient ∨ e = ceiling := by simpa [law] using he
  rcases he' with rfl | rfl
  · intro h
    have h' : s.payoutCoefficientSet = true := h
    rw [h₁] at h'
    cases h'
  · intro h
    have h' : 90 * s.federalSalary < 70 * s.averageNet := h
    omega

/-- No rule settles the pair: a canton's bylaw and a law of the Federation differ in rank, and neither text gives way. -/
theorem unsettled : ¬ Settled decreeFloor law ∧ ¬ Settled law decreeFloor :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Base times coefficient gives 700 KM, less than half of the average of 1.600 KM. By decree čl. 7 st. 3 the officer is paid
50 % of the average, 800 KM; by the law, if the canton must secure its floor, 70 %, 1.120 KM. The federal salary for the
post leaves room for it (90 % of 1.500 KM is 1.350 KM), and no payout coefficient is set. -/
theorem conflict (h : Determined [aligned] witness) : GenuineConflict decreeFloor law := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨rfl, rfl, by decide, h _ (by simp)⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he; cases he
  · exact no_exception rfl (by decide)
  · intro c hc
    have h₁ : 100 * c = 50 * 160000 := hc.1
    have h₂ : 100 * c = 70 * 160000 := hc.2
    omega

/-- The same clash where st. 3 of the decree does not step in: base times coefficient gives 1.000 KM, more than 50 % and less
than 70 % of the average. The decree pays the 1.000 KM (čl. 7 st. 1), the law 1.120 KM. -/
theorem conflict_between (h : Determined [aligned] witnessBetween) : GenuineConflict decreeProduct law := by
  refine ⟨witnessBetween, ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨rfl, rfl, by decide, h _ (by simp)⟩, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he; cases he
  · exact no_exception rfl (by decide)
  · intro c hc
    have h₁ : c = 100000 := hc.1
    have h₂ : 100 * c = 70 * 160000 := hc.2
    omega

/-- The law read as a minimum for the cantons: at least 70 %. -/
def lawAsMinimum : Norm Situation Nat :=
  { law with deontic := .duty fun s c => 70 * s.averageNet ≤ 100 * c }

/-- Unlike a higher rate, a lower floor does not pass if the law is only a minimum: the conflict stays. -/
theorem conflict_if_minimum (h : Determined [aligned] witness) : GenuineConflict decreeFloor lawAsMinimum := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨rfl, rfl, by decide, h _ (by simp)⟩, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he; cases he
  · exact no_exception rfl (by decide)
  · intro c hc
    have h₁ : 100 * c = 50 * 160000 := hc.1
    have h₂ : 70 * 160000 ≤ 100 * c := hc.2
    omega

/-- Control: if 'usklađen' asks only that the canton have some floor tied to the average, nothing collides. -/
theorem no_collision_if_only_elements (s : Situation) (h : ¬ aligned.Holds s) : ¬ Collide decreeFloor law s :=
  fun hc => h hc.2.1.1.2.2.2

/-- Control: where the ceiling of čl. 33 st. 1 lies below 70 % of the average, the law does not ask for the floor. -/
theorem no_collision_under_ceiling (s : Situation) (h : 90 * s.federalSalary < 70 * s.averageNet) :
    ¬ Collide decreeFloor law s :=
  not_collide_of_defeated_right ⟨ceiling, by simp [law], h⟩

end BihLaw.Findings.Bih2421CrossCheck
