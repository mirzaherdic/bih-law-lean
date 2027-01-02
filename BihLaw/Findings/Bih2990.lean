import BihLaw.Defeasible

/-!
# BIH-2990: working hours of restaurants and bars in Hercegovačko-neretvanski kanton

Formalized in MH-2077.

FU: FBiH Zakon o ugostiteljskoj djelatnosti (32/09). HU: the law of Hercegovačko-neretvanski kanton with the same title (12/17).

* FU čl. 11 st. 2: 'Radno vrijeme i raspored dnevnog i sedmičnog radnog vremena u ugostiteljskim objektima, radno vrijeme u dane državnih praznika i
  neradnih dana u kojima je ugostitelj dužan poslovati utvrđuje nadležni organ.' The 'nadležni organ' is the municipal or city administrative body
  competent for catering (čl. 4 st. 3; HU čl. 5 st. 3 defines it alike).
* HU čl. 9 st. 1 a): establishments 'iz grupe „Restorani“ i „Barovi“' may work 'od 6.00 do 24.00 sata'. St. 2: 'Nadležni organ može najduže za 2 sata
  odlukom produžiti propisano radno vrijeme ugostiteljskih objekata iz stava 1. tačka a) ovog člana.' St. 4: 'Iznimno od stava 2. ovog člana, nadležni
  organ može za pojedine ugostiteljske objekte iz stava 1. tačka a) ovog člana rješenjem odrediti drugačije radno vrijeme.'

**No collision.** FU says who sets the hours and nothing on which hours; HU says how far that same body may go by a general decision. A decision of the
body that keeps to HU honours both (`compatible`, `not_genuine`). A general decision to 3.00 breaks HU alone.

An inference: 'utvrđuje' carries no words on a free choice, and an administrative body uses a power within the laws. Two signs for it: FU čl. 11 st. 1
item 2 and čl. 66 st. 1 items 2 and 4 speak of the 'propisano radno vrijeme' without saying by whom it is prescribed; and HU does not empty FU, since the body
still decides on the extension and, for a single establishment, on any other hours (`single_establishment_free`). Against it: FU names no limit and no
other source of the hours. Read as leave to choose any hours, it would allow what HU forbids: the control `conflict_if_free_choice`.

**Shared competence.** Tourism belongs to the Federation and the cantons (Ustav FBiH čl. III.2 g)), 'zajednički ili odvojeno' (čl. III.3 st. 1). Both may
regulate the matter, and no clause read says which law prevails. So the competence does not settle the control; on the reading taken nothing is left to settle.
-/

namespace BihLaw.Findings.Bih2990

open BihLaw

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ugostiteljskoj djelatnosti"
    gazette := "Službene novine Federacije BiH 32/09", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o ugostiteljskoj djelatnosti"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 12/17", article }

/-- The groups of HU čl. 8 st. 2 that matter for čl. 9. -/
inductive Group where
  | restaurants
  | bars
  | other
  deriving DecidableEq, Repr

/-- Catering establishments in Hercegovačko-neretvanski kanton whose hours are set. -/
structure Case where
  /-- the day of the act, `YYYYMMDD` -/
  day : Nat
  /-- kitchens of welfare, health, school, army and like institutions for their own people (FU čl. 5, HU čl. 6) -/
  ownInstitution : Bool
  group : Group
  /-- a bar that meets the conditions for night work (HU čl. 9 st. 1 b)) -/
  nightBar : Bool
  /-- outside a settlement (c)) -/
  outsideSettlement : Bool
  /-- in an airport, a station, a petrol station and the like (d)) -/
  inStation : Bool

inductive Body where
  /-- the municipal or city administrative body competent for catering -/
  | competent
  | other
  deriving DecidableEq, Repr

/-- An act that sets hours. Hours are counted from 0.00 of the working day, so 3.00 of the next morning is 27. -/
structure Setting where
  setBy : Body
  /-- a ruling for a single establishment (HU čl. 9 st. 4), not a general decision -/
  single : Bool
  opens : Nat
  closes : Nat

/-- FU čl. 11 st. 2 with čl. 4 st. 3 and 5: the competent municipal or city body sets the hours. Which hours is left unsaid. -/
def setByMunicipalBody : Norm Case Setting :=
  { source := federal "čl. 11 st. 2"
    enacted := 20090519
    scope := fun c => 20090519 ≤ c.day ∧ c.ownInstitution = false
    deontic := .duty fun _ d => d.setBy = .competent }

/-- HU čl. 9 st. 1 a), 2, 4 with čl. 6 and 77: for restaurants and bars that do not fall under b), c) or d), a general decision of the competent body keeps
at least 6.00 to 24.00 and adds two hours at most; a ruling for a single establishment may set other hours. -/
def twoHoursMore : Norm Case Setting :=
  { source := cantonal "čl. 9 st. 1 tač. a, st. 2, 4"
    enacted := 20171229
    scope := fun c => 20171229 ≤ c.day ∧ c.ownInstitution = false ∧ (c.group = .restaurants ∨ c.group = .bars) ∧
      c.nightBar = false ∧ c.outsideSettlement = false ∧ c.inStation = false
    deontic := .duty fun _ d => d.setBy = .competent ∧
      (d.single = true ∨ (d.opens ≤ 6 ∧ 24 ≤ d.closes ∧ (6 - d.opens) + (d.closes - 24) ≤ 2)) }

/-- A general decision of the competent body, 6.00 to 2.00, honours both. -/
theorem compatible : ∃ d : Setting, d.single = false ∧ d.closes = 26 ∧
    (d.setBy = .competent) ∧
    (d.setBy = .competent ∧ (d.single = true ∨ (d.opens ≤ 6 ∧ 24 ≤ d.closes ∧ (6 - d.opens) + (d.closes - 24) ≤ 2))) :=
  ⟨⟨.competent, false, 6, 26⟩, rfl, rfl, rfl, rfl, Or.inr (by decide)⟩

/-- The rejection: in no case do the two articles collide. -/
theorem not_genuine : ¬ GenuineConflict setByMunicipalBody twoHoursMore := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  obtain ⟨d, _, _, hf, hk⟩ := compatible
  exact h d ⟨hf, hk⟩

/-- HU leaves the body any hours for a single establishment, also to 3.00 and later. -/
theorem single_establishment_free (opens closes : Nat) :
    (⟨.competent, true, opens, closes⟩ : Setting).setBy = .competent ∧
      ((⟨.competent, true, opens, closes⟩ : Setting).single = true ∨
        (opens ≤ 6 ∧ 24 ≤ closes ∧ (6 - opens) + (closes - 24) ≤ 2)) :=
  ⟨rfl, Or.inl rfl⟩

/-- The reading not taken: the body may set whatever hours it likes, also by a general decision. -/
def freeChoice : Norm Case Setting :=
  { setByMunicipalBody with deontic := .permission fun _ d => d.setBy = .competent }

/-- Control: then the federal law allows a general decision of 1 July 2026 that keeps the bars of a town open from 6.00 to 3.00, and the cantonal law
forbids it. Two legal orders and no clause on priority: nothing settles the pair. -/
theorem conflict_if_free_choice : GenuineConflict freeChoice twoHoursMore :=
  ⟨⟨20260701, false, .bars, false, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨(by decide : 20090519 ≤ 20260701), rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨(by decide : 20171229 ≤ 20260701), rfl, Or.inr rfl, rfl, rfl, rfl⟩,
      ⟨.competent, false, 6, 27⟩, rfl, fun h => h.2.elim (fun h => Bool.noConfusion h)
        (by decide : ¬ (6 ≤ 6 ∧ 24 ≤ 27 ∧ (6 - 6) + (27 - 24) ≤ 2))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2990
