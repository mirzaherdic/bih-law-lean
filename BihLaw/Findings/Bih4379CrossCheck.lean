import BihLaw.Defeasible

/-!
# BIH-4379, cross-check (MH-3981)

Second formalization, written without reading `BihLaw.Findings.Bih4379` or the finding's explanation (`docs/method/cross-check.md`).

* Canton čl. 173 st. 1: "Za ostvarivanje prava na … smještaj u socijalnu ustanovu ili udomiteljsku porodicu, … korisnik ne može biti vlasnik
  pokretne ili nepokretne imovine kojom može steći određenu imovinsku korist ili koja svojom veličinom nadilazi potrebe njegova domaćinstva, a o
  čemu kriterije uputom propisuje resorno ministarstvo."
* Canton čl. 173 st. 3: for persons who "koriste pravo na smještaj u ustanovu ili u udomiteljsku porodicu …, koja su vlasnici … imovine, a nisu u
  mogućnosti plaćati troškove smještaja", the centre "troškove smještaja može podmiriti iz imovine korisnika". Čl. 45: the placed person pays
  first, the ministry the rest. Čl. 23 st. 1 tač. 3: foster care is a right of this law. Čl. 14: who is a child without parental care.
* Federation čl. 38 st. 2: "Dijete do treće godine smješta se u hraniteljsku porodicu." St. 4: "Izuzetno … uz postojanje opravdanih razloga i ako
  je to u najboljem interesu djeteta, dijete se može smjestiti u ustanovu socijalne zaštite." Čl. 1 st. 2: children without parental care
  "omogućit će se zaštita u porodičnom okruženju". Čl. 35 st. 4: the canton recovers the costs "iz imovine i prihoda smještenog lica".
  Čl. 30 st. 2: the centre of the child's residence decides. Čl. 60: the cantons align their rules.

**Readings.** The theorem takes čl. 173 st. 1 as a bar on recognising the placement at all, and čl. 38 st. 2 with čl. 1 st. 2 as an order to
place the child. Against it, each a control below:
* st. 1 may only keep an owner from a placement the canton pays for: st. 3 speaks of owners who already use the placement and takes the costs
  from their property (`no_collision_if_only_public_cost`);
* foster care may be given as a right of the federal law (`no_collision_if_federal_right`), the question of BIH-2622 and 2623;
* čl. 38 st. 2 may say only where a child is placed, not that it has the right (`no_collision_if_only_kind_of_care`).
No clause decides between them.

**Priority.** Two legal orders, and no clause by which either norm yields.
-/

namespace BihLaw.Findings.Bih4379CrossCheck

open BihLaw

/-- A child for whom care outside the own family is asked. -/
structure Child where
  underThree : Bool
  /-- without parental care (canton čl. 14; federal čl. 1 st. 2, 9 a) -/
  withoutParentalCare : Bool
  /-- residence in the canton, so that its centre decides under both laws -/
  residentInCanton : Bool
  /-- owns movable or immovable property -/
  owner : Bool

/-- What the centre decides. -/
structure Decision where
  /-- placed in a foster family -/
  fosterFamily : Bool
  /-- the placement is recognised as a right of the cantonal law -/
  cantonalRight : Bool
  /-- the canton bears costs that the child's property could cover -/
  publicCost : Bool

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article }

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article }

/-- The property criterion; the ministry's instruction is not in the corpus. -/
def beyondNeeds : OpenTerm Child :=
  { term := "imovine kojom može steći određenu imovinsku korist ili koja svojom veličinom nadilazi potrebe njegova domaćinstva"
    source := cantonLaw "čl. 173 st. 1"
    decidedBy := "the centre for social work, by the criteria of the competent cantonal ministry's instruction"
    why := "the law names no size or benefit and leaves the criteria to the ministry's instruction" }

/-- Reasons for an institution. -/
def institution : OpenTerm Child :=
  { term := "uz postojanje opravdanih razloga i ako je to u najboljem interesu djeteta"
    source := federalLaw "čl. 38 st. 4"
    decidedBy := "the centre for social work, on appeal the cantonal ministry"
    why := "the law does not list the reasons, and the interest of a child is assessed case by case" }

/-- Čl. 173 st. 1 for foster care. -/
def propertyBar : Norm Child Decision :=
  { source := cantonLaw "čl. 173 st. 1"
    scope := fun s => s.residentInCanton = true ∧ s.owner = true ∧ beyondNeeds.Holds s
    deontic := .duty fun _ d => d.fosterFamily = false }

/-- Čl. 38 st. 2 with čl. 1 st. 2 and 30 st. 2. Property is no condition; čl. 35 st. 4 takes it into account for the costs. -/
def placement : Norm Child Decision :=
  { source := federalLaw "čl. 38 st. 2"
    scope := fun s => s.underThree = true ∧ s.withoutParentalCare = true ∧ s.residentInCanton = true
    exceptions := [{ source := federalLaw "čl. 38 st. 4", holds := fun s => institution.Holds s }]
    deontic := .duty fun _ d => d.fosterFamily = true }

/-- An orphan of two with residence in Travnik who inherited the parents' two houses. -/
def witness : Child := { underThree := true, withoutParentalCare := true, residentInCanton := true, owner := true }

theorem placement_applies (h : ¬ institution.Holds witness) : placement.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [placement, List.mem_singleton] at he
  subst he
  exact h

/-- If the property is found to exceed the needs and no reason for an institution is found, the child must and may not be placed in a family. -/
theorem conflict (hp : beyondNeeds.Holds witness) (hi : ¬ institution.Holds witness) : GenuineConflict propertyBar placement :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hp⟩, placement_applies hi, fun d h => by
      have h1 : d.fosterFamily = false := h.1
      have h2 : d.fosterFamily = true := h.2
      rw [h1] at h2
      cases h2⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If st. 1 keeps the owner only from a placement at public cost, a placement paid from the child's property keeps both. -/
theorem no_collision_if_only_public_cost (s : Child) :
    ¬ Collide { propertyBar with deontic := .duty fun _ d => d.fosterFamily = true → d.publicCost = false } placement s :=
  fun h => h.2.2 ⟨true, true, false⟩ ⟨fun _ => rfl, rfl⟩

/-- If st. 1 reaches only rights of the cantonal law and the federal law gives one of its own, a placement under the latter keeps both. -/
theorem no_collision_if_federal_right (s : Child) :
    ¬ Collide { propertyBar with deontic := .duty fun _ d => d.fosterFamily = true → d.cantonalRight = false } placement s :=
  fun h => h.2.2 ⟨true, false, false⟩ ⟨fun _ => rfl, rfl⟩

/-- If čl. 38 st. 2 only says that a child placed in care goes to a family (conduct: placed in care, and in a family), refusing the care keeps
both. -/
theorem no_collision_if_only_kind_of_care (s : Child) :
    ¬ Collide
      ({ source := propertyBar.source, scope := propertyBar.scope, deontic := .duty fun _ c => c.1 = false } : Norm Child (Bool × Bool))
      { source := placement.source, scope := placement.scope, exceptions := placement.exceptions,
        deontic := .duty fun _ c => c.1 = true → c.2 = true } s :=
  fun h => h.2.2 (false, false) ⟨rfl, fun h => absurd h (by decide)⟩

end BihLaw.Findings.Bih4379CrossCheck
