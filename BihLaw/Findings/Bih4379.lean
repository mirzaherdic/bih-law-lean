import BihLaw.Defeasible

/-!
# BIH-4379: a child under three who owns a house, Srednjobosanski kanton

Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom ("SOC"):

* čl. 173 st. 1: 'Za ostvarivanje prava na … smještaj u socijalnu ustanovu ili udomiteljsku porodicu … korisnik ne može biti vlasnik pokretne ili nepokretne
  imovine kojom može steći određenu imovinsku korist ili koja svojom veličinom nadilazi potrebe njegova domaćinstva, a o čemu kriterije uputom propisuje
  resorno ministarstvo.' The word 'udomiteljsku' is of 3/18, later than the federal law.
* čl. 173 st. 3: for persons who use placement and own property, 'a nisu u mogućnosti plaćati troškove smještaja', or where they or their relatives
  refuse to pay, the centre may meet the costs from the property.
* čl. 23 tač. 3 and 4: placement in a foster family and in an institution are rights under SOC; čl. 13, 14: a child without parental care is a beneficiary.

FBiH Zakon o hraniteljstvu (19/17):

* čl. 38 st. 2: 'Dijete do treće godine smješta se u hraniteljsku porodicu.' St. 4: 'Izuzetno od st. (2) i (3) ovog člana, uz postojanje opravdanih razloga
  i ako je to u najboljem interesu djeteta, dijete se može smjestiti u ustanovu socijalne zaštite.'
* čl. 1 st. 2: children without parental care are to have protection in a family. Čl. 30 st. 2: the centre of the child's residence decides.
* čl. 35 st. 1 and 4: the placed person pays the costs, and the ministry may recover them from that person's property: property is a source, not a bar.

**Both placements.** The federal law puts the child in a foster family or, under st. 4, in an institution. SOC bars the owner from both. So the theorem needs no
answer to the open words of st. 4.

**Open words.** Whether a property is one of those of čl. 173 st. 1 follows criteria of the ministry, in an instruction that is not in the corpus.

**The readings that undo it.** (1) St. 3 as an exception of st. 1: it would save a child who cannot pay. The witness pays from the rent, so the conflict stays
(`conflict_despite_st3`); a child who cannot pay would be out of it (`no_collision_if_st3_exception`). (2) The bar as a limit on placement at the canton's
expense only, or (3) as a limit on the right of the cantonal law only: a placement paid by the child, or under the federal law, honours both
(`honoured_if_only_subsidy`, `honoured_if_federal_right`). Against (2) and (3): the words name the right to placement, not its payment, and čl. 178 st. 1 speaks of a right
used 'i pored kriterija regulisanih članom 173', so the law itself sees the owner as someone who should not have it. No clause decides.

**Priority.** Two legal orders and no clause by which the federal law yields; its čl. 35 st. 5 sends to the cantonal rules only for counting income and property in the costs.
-/

namespace BihLaw.Findings.Bih4379

open BihLaw

/-- A child for whom care outside the own family is needed. -/
structure Child where
  underThree : Bool
  /-- Without parental care (čl. 1 st. 2 of the federal law; SOC čl. 14). -/
  withoutParentalCare : Bool
  /-- Residence in Srednjobosanski kanton, so that its centre decides and SOC applies. -/
  residentInCanton : Bool
  /-- Owns movable or immovable property. -/
  ownsProperty : Bool
  /-- Cannot pay the costs of placement, or the payment is refused or not made (SOC čl. 173 st. 3). -/
  costsUnpaid : Bool

/-- What the centre decides. -/
structure Decision where
  /-- Placed in a foster family. -/
  foster : Bool
  /-- Placed in an institution. -/
  institution : Bool
  /-- The canton pays at least a part. -/
  cantonPays : Bool
  /-- The right is recognised as one of the cantonal law. -/
  asCantonalRight : Bool

/-- Placed in either form. -/
def Decision.Placed (d : Decision) : Prop := d.foster = true ∨ d.institution = true

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

/-- The property that bars the right. -/
def barringProperty : OpenTerm Child :=
  { term := "kojom može steći određenu imovinsku korist ili koja svojom veličinom nadilazi potrebe njegova domaćinstva"
    source := cantonal "čl. 173 st. 1"
    decidedBy := "the centre for social work, by the criteria of the competent cantonal ministry's instruction"
    why := "the law leaves the criteria to an instruction of the ministry, which is not in the corpus" }

/-- Reasons for an institution (čl. 38 st. 4). -/
def reasonsForInstitution : OpenTerm Child :=
  { term := "uz postojanje opravdanih razloga i ako je to u najboljem interesu djeteta"
    source := federal "čl. 38 st. 4"
    decidedBy := "the centre for social work, under review by the cantonal ministry and the court"
    why := "the law does not say which reasons justify an institution; the child's best interest is assessed case by case" }

/-- Čl. 38 st. 2 with st. 4, čl. 1 st. 2 and čl. 30 st. 2 (quoted above): a foster family, or an institution where st. 4 allows it. -/
def placement : Norm Child Decision :=
  { source := federal "čl. 38 st. 2"
    scope := fun s => s.underThree = true ∧ s.withoutParentalCare = true ∧ s.residentInCanton = true
    deontic := .duty fun s d => d.foster = true ∨ (reasonsForInstitution.Holds s ∧ d.institution = true) }

/-- SOC čl. 173 st. 1 (quoted above). Conditions: the canton's law applies, and the person owns property of the kind named. Neither placement is lawful. -/
def bar : Norm Child Decision :=
  { source := cantonal "čl. 173 st. 1"
    scope := fun s => s.residentInCanton = true ∧ s.ownsProperty = true ∧ barringProperty.Holds s
    deontic := .duty fun _ d => ¬ d.Placed }

/-- No decision of the centre honours both. -/
theorem clash (s : Child) (d : Decision) :
    ¬ (¬ d.Placed ∧ (d.foster = true ∨ (reasonsForInstitution.Holds s ∧ d.institution = true))) := by
  intro ⟨h1, h2⟩
  exact h1 (h2.elim Or.inl (fun h => Or.inr h.2))

/-- Witness: a child of two whose parents have died, with residence in the canton, who inherited a house; the guardian lets it and the rent pays the placement. -/
def witness : Child :=
  { underThree := true, withoutParentalCare := true, residentInCanton := true, ownsProperty := true, costsUnpaid := false }

/-- If the house is property of the kind čl. 173 st. 1 names (the hypothesis), the child has to be placed and may not be placed. -/
theorem conflict (h : Determined [barringProperty] witness) : GenuineConflict bar placement :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (by simp)⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun d => clash witness d⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A child without property is not barred. -/
theorem no_collision_without_property (s : Child) (h : s.ownsProperty = false) : ¬ Collide bar placement s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

/-- The bar with čl. 173 st. 3 as its exception. -/
def barExceptSt3 : Norm Child Decision :=
  { bar with exceptions := [ { source := cantonal "čl. 173 st. 3", holds := fun s => s.costsUnpaid = true } ] }

/-- On that reading the witness, whose costs are paid, is still barred. -/
theorem conflict_despite_st3 (h : Determined [barringProperty] witness) : GenuineConflict barExceptSt3 placement := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, h _ (by simp)⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, fun d => clash witness d⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [barExceptSt3, List.mem_singleton] at he
  subst he
  simp [witness]

/-- On that reading a child whose costs are not paid is not barred. -/
theorem no_collision_if_st3_exception (s : Child) (h : s.costsUnpaid = true) : ¬ Collide barExceptSt3 placement s :=
  not_collide_of_defeated_left ⟨_, by simp [barExceptSt3]; rfl, h⟩

/-- The bar as a limit on placement at the canton's expense. -/
def barOnSubsidy : Norm Child Decision :=
  { bar with deontic := .duty fun _ d => ¬ (d.Placed ∧ d.cantonPays = true) }

/-- On that reading a placement the child pays honours both. -/
theorem honoured_if_only_subsidy (s : Child) : ¬ Collide barOnSubsidy placement s :=
  fun hc => hc.2.2 ⟨true, false, false, true⟩ ⟨fun h => Bool.noConfusion h.2, Or.inl rfl⟩

/-- The bar as a limit on the right of the cantonal law only. -/
def barOnOwnRight : Norm Child Decision :=
  { bar with deontic := .duty fun _ d => ¬ (d.Placed ∧ d.asCantonalRight = true) }

/-- On that reading a placement under the federal law honours both. -/
theorem honoured_if_federal_right (s : Child) : ¬ Collide barOnOwnRight placement s :=
  fun hc => hc.2.2 ⟨true, false, true, false⟩ ⟨fun h => Bool.noConfusion h.2, Or.inl rfl⟩

end BihLaw.Findings.Bih4379
