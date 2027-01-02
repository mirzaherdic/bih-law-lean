import BihLaw.Defeasible

/-!
# BIH-2623: citizenship for foster care in Kanton Sarajevo

FBiH Zakon o hraniteljstvu (Službene novine Federacije BiH 19/17):

* čl. 38 st. 2: 'Dijete do treće godine smješta se u hraniteljsku porodicu.' St. 4: 'Izuzetno od st. (2) i (3) ovog člana, uz postojanje opravdanih
  razloga i ako je to u najboljem interesu djeteta, dijete se može smjestiti u ustanovu socijalne zaštite.'
* čl. 1 st. 2: 'Djeci i odraslim licima koja su privremeno ili trajno bez roditeljskog, odnosno porodičnog staranja omogućit će se zaštita u porodičnom
  okruženju.'
* čl. 30 st. 2: the centre 'prebivališta hranjenika' decides on the right and the placement.

Kanton Sarajevo Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 to 13/25):

* čl. 6: 'Prava po ovom zakonu ne mogu ostvariti osobe koje nisu državljani Bosne i Hercegovine, ukoliko ovim zakonom nije drugačije propisano.'
* čl. 45: 'Hraniteljstvo je oblik zaštite izvan vlastite porodice kojim se djetetu ili odrasloj osobi u skladu sa Zakonom o hraniteljstvu Federacije
  Bosne i Hercegovine (…) osigurava odgovarajući porodični smještaj i zaštita u hraniteljskoj porodici.'

**The reading that decides** (one for BIH-2622 and BIH-2623). Is foster care a right 'po ovom zakonu', and does čl. 45 provide otherwise than čl. 6?
The theorem takes foster care as a right of the cantonal law to which čl. 6 applies: čl. 46 has the right recognised ('Rješenje o priznavanju prava na
smještaj') by the cantonal centre with the ministry's consent, čl. 170 counts foster care among the forms the canton pays for, and where the law
departs from čl. 6 it says so: čl. 132 st. 3, 148a, 156 st. 2 ('Izuzetno od člana 6. ovog zakona').
Against it: 'u skladu sa Zakonom o hraniteljstvu' names one law and may bring in its conditions as another rule 'ovim zakonom' (`no_collision_if_reference`),
or the right may rest on the federal law alone (`honoured_if_federal_right`). No clause decides.

**Priority.** Two legal orders and no clause by which the federal law yields; the cantons were to align their rules with it (čl. 60).
-/

namespace BihLaw.Findings.Bih2623

open BihLaw

/-- A child for whom foster care is asked. -/
structure Child where
  /-- Younger than three years. -/
  underThree : Bool
  /-- Temporarily or permanently without parental care, so that care outside the own family is needed (čl. 1 st. 2, čl. 9 a) of the federal law). -/
  withoutParentalCare : Bool
  /-- Residence ('prebivalište') in Kanton Sarajevo. -/
  residentInCanton : Bool
  /-- A citizen of BiH. -/
  citizen : Bool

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
centre decides). Neither citizenship is among them. Exception: čl. 38 st. 4. -/
def placement : Norm Child Decision :=
  { source := federal "čl. 38 st. 2"
    scope := fun s => s.underThree = true ∧ s.withoutParentalCare = true ∧ s.residentInCanton = true
    exceptions := [ { source := federal "čl. 38 st. 4", holds := fun s => institution.Holds s } ]
    deontic := .duty fun _ d => d.placed = true }

/-- Čl. 6 of the cantonal law (quoted above), applied to foster care with residence in the canton. Compliant: a placement only with citizenship.
Čl. 132 st. 3, 148a and 156 st. 2 except other rights. -/
def cantonalBar : Norm Child Decision :=
  { source := cantonal "čl. 6"
    scope := fun s => s.residentInCanton = true
    exceptions := []
    deontic := .duty fun s d => d.placed = true → s.citizen = true }

/-- Witness: a foreign child of two without parental care, with residence in Kanton Sarajevo; the guardian has asked for the placement. -/
def witness : Child :=
  { underThree := true, withoutParentalCare := true, residentInCanton := true, citizen := false }

theorem bar_applies : cantonalBar.applies witness := by
  exact Norm.applies_of_no_exceptions rfl rfl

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

/-- Control: with citizenship nothing collides. -/
theorem no_collision_with_condition (s : Child) (h : s.citizen = true) : ¬ Collide cantonalBar placement s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨fun _ => h, rfl⟩

/-- The bar if čl. 45 sends foster care to the conditions of the federal law. -/
def barWithReference : Norm Child Decision :=
  { cantonalBar with exceptions :=
    [ { source := cantonal "čl. 45", holds := fun _ => True } ] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_reference (s : Child) : ¬ Collide barWithReference placement s :=
  not_collide_of_defeated_left ⟨_, by simp [barWithReference]; exact rfl, trivial⟩

/-- The bar if it touches only rights that rest on the cantonal law, and foster care may be given as a right of the federal law. -/
def barOnOwnRights : Norm Child Decision :=
  { cantonalBar with deontic := .duty fun s d => d.placed = true ∧ d.asCantonalRight = true → s.citizen = true }

/-- Control: on that reading a placement under the federal law honours both. -/
theorem honoured_if_federal_right (s : Child) : ¬ Collide barOnOwnRights placement s :=
  fun hc => hc.2.2 ⟨true, false⟩ ⟨fun h => absurd h.2 (by decide), rfl⟩

end BihLaw.Findings.Bih2623
