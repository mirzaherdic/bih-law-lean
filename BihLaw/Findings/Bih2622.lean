import BihLaw.Defeasible

/-!
# BIH-2622: a year of residence for foster care in Kanton Sarajevo

FBiH Zakon o hraniteljstvu (Službene novine Federacije BiH 19/17):

* čl. 38 st. 2: 'Dijete do treće godine smješta se u hraniteljsku porodicu.' St. 4: 'Izuzetno od st. (2) i (3) ovog člana, uz postojanje opravdanih
  razloga i ako je to u najboljem interesu djeteta, dijete se može smjestiti u ustanovu socijalne zaštite.'
* čl. 1 st. 2: 'Djeci i odraslim licima koja su privremeno ili trajno bez roditeljskog, odnosno porodičnog staranja omogućit će se zaštita u porodičnom
  okruženju.'
* čl. 30 st. 2: the centre 'prebivališta hranjenika' decides on the right and the placement.

Kanton Sarajevo Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 to 13/25):

* čl. 7 st. 1: 'Prava po osnovu ovog zakona mogu ostvariti osobe koje neposredno prije podnošenja zahtjeva imaju prebivalište najmanje godinu dana
  u Kantonu Sarajevo (…), ukoliko ovim zakonom nije drugačije propisano.'
* čl. 45: 'Hraniteljstvo je oblik zaštite izvan vlastite porodice kojim se djetetu ili odrasloj osobi u skladu sa Zakonom o hraniteljstvu Federacije
  Bosne i Hercegovine (…) osigurava odgovarajući porodični smještaj i zaštita u hraniteljskoj porodici.'

**The reading that decides** (one for BIH-2622 and BIH-2623). Is foster care a right 'po ovom zakonu', and does čl. 45 provide otherwise than čl. 7?
The theorem takes foster care as a right of the cantonal law to which čl. 7 applies: čl. 46 has the right recognised ('Rješenje o priznavanju prava na
smještaj') by the cantonal centre with the ministry's consent, čl. 170 counts foster care among the forms the canton pays for, and where the law
departs from čl. 7 it says so: čl. 25, 58b, 148a ('Izuzetno od člana 7. ovog zakona').
Against it: 'u skladu sa Zakonom o hraniteljstvu' names one law and may bring in its conditions as another rule 'ovim zakonom' (`no_collision_if_reference`),
or the right may rest on the federal law alone (`honoured_if_federal_right`). No clause decides.

**Priority.** Two legal orders and no clause by which the federal law yields; the cantons were to align their rules with it (čl. 60).
-/

namespace BihLaw.Findings.Bih2622

open BihLaw

/-- A child for whom foster care is asked. -/
structure Child where
  /-- Younger than three years. -/
  underThree : Bool
  /-- Temporarily or permanently without parental care, so that care outside the own family is needed (čl. 1 st. 2, čl. 9 a) of the federal law). -/
  withoutParentalCare : Bool
  /-- Residence ('prebivalište') in Kanton Sarajevo. -/
  residentInCanton : Bool
  /-- Full months of that residence immediately before the request. -/
  monthsResident : Nat
  /-- Had residence in the canton on 30. 4. 1992 and has the established status of a returnee (čl. 7 st. 2 of the cantonal law). -/
  returneeOf1992 : Bool

/-- What the centre decides. -/
structure Decision where
  /-- The right is recognised and the child is placed in a foster family. -/
  placed : Bool
  /-- The right is recognised as one of the cantonal law. -/
  asCantonalRight : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

/-- The exception of čl. 38 st. 4: reasons for an institution. -/
def institution : OpenTerm Child :=
  { term := "uz postojanje opravdanih razloga i ako je to u najboljem interesu djeteta"
    source := federal "čl. 38 st. 4"
    decidedBy := "the centre for social work, under review by the cantonal ministry and the court"
    why := "the law does not say which reasons justify an institution; the child's best interest is assessed case by case" }

/-- Čl. 38 st. 2 with čl. 1 st. 2 and 30 st. 2 (quoted above). Conditions: under three, without parental care, residence in the canton (so that its
centre decides). Neither a length of residence is among them. Exception: čl. 38 st. 4. -/
def placement : Norm Child Decision :=
  { source := federal "čl. 38 st. 2"
    scope := fun s => s.underThree = true ∧ s.withoutParentalCare = true ∧ s.residentInCanton = true
    exceptions := [ { source := federal "čl. 38 st. 4", holds := fun s => institution.Holds s } ]
    deontic := .duty fun _ d => d.placed = true }

/-- Čl. 7 st. 1 of the cantonal law (quoted above), applied to foster care with residence in the canton. Compliant: a placement only with a year of residence.
Exception: čl. 7 st. 2. Čl. 25, 58b and 148a except other rights. -/
def cantonalBar : Norm Child Decision :=
  { source := cantonal "čl. 7 st. 1"
    scope := fun s => s.residentInCanton = true
    exceptions :=
      [ { source := cantonal "čl. 7 st. 2", holds := fun s => s.returneeOf1992 = true } ]
    deontic := .duty fun s d => d.placed = true → 12 ≤ s.monthsResident }

/-- Witness: a citizen of two without parental care, whose residence was moved to Kanton Sarajevo six months ago; the guardian has asked for the placement. -/
def witness : Child :=
  { underThree := true, withoutParentalCare := true, residentInCanton := true, monthsResident := 6, returneeOf1992 := false }

theorem bar_applies : cantonalBar.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e h
  simp only [cantonalBar, List.mem_singleton] at h
  subst h
  simp [witness]

/-- No reason for an institution is found (the hypothesis), so the child has to be placed in a foster family; the canton refuses the right. -/
theorem conflict (h : ¬ institution.Holds witness) : GenuineConflict cantonalBar placement := by
  refine ⟨witness, ⟨bar_applies, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [placement, List.mem_singleton] at he
    subst he
    exact h
  · intro d hd
    exact absurd (hd.1 hd.2) (by decide)

/-- Control: with a year of residence nothing collides. -/
theorem no_collision_with_condition (s : Child) (h : 12 ≤ s.monthsResident) : ¬ Collide cantonalBar placement s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨fun _ => h, rfl⟩

/-- The bar if čl. 45 sends foster care to the conditions of the federal law. -/
def barWithReference : Norm Child Decision :=
  { cantonalBar with exceptions :=
    [ { source := cantonal "čl. 7 st. 2", holds := fun s => s.returneeOf1992 = true },
      { source := cantonal "čl. 45", holds := fun _ => True } ] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_reference (s : Child) : ¬ Collide barWithReference placement s :=
  not_collide_of_defeated_left ⟨_, by simp [barWithReference]; exact Or.inr rfl, trivial⟩

/-- The bar if it touches only rights that rest on the cantonal law, and foster care may be given as a right of the federal law. -/
def barOnOwnRights : Norm Child Decision :=
  { cantonalBar with deontic := .duty fun s d => d.placed = true ∧ d.asCantonalRight = true → 12 ≤ s.monthsResident }

/-- Control: on that reading a placement under the federal law honours both. -/
theorem honoured_if_federal_right (s : Child) : ¬ Collide barOnOwnRights placement s :=
  fun hc => hc.2.2 ⟨true, false⟩ ⟨fun h => absurd h.2 (by decide), rfl⟩

end BihLaw.Findings.Bih2622
