import BihLaw.Defeasible

/-!
# BIH-4386: who pays for a home when the resident owns property and the relatives earn little, Tuzlanski kanton (rejected)

Formalized in MH-3752. Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Tuzlanskog kantona 18/23, 7/24), čl. 31:
* st. 1: the resident pays; st. 2: what the resident's income does not cover is paid by relatives bound to maintain them 'ako prihodi po članu njihovog
  domaćinstva prelaze visinu od 30% prosječne plaće', or by whoever took the obligation over.
* st. 3: 'Ako smješteno lice nema obveznike izdržavanja iz stava 2. ovog člana ili njegovi obveznici izdržavanja nemaju dovoljno prihoda, a smješteno lice ima
  imovinu, učestvuje u troškovima smještaja … sa svojom imovinom'. St. 4: if the property is not enough, the Ministry pays 'do punog iznosa'.
* st. 5: 'Ako smješteno lice nema imovinu ili obveznike izdržavanja iz stava 2. ovog člana ili prihodi tih lica ne prelaze visinu od 30% prosječne plaće po članu
  njihovog domaćinstva, troškove smještaja u cijelosti snosi Ministarstvo.'
* čl. 16 st. 2: a relative is deemed unable to maintain 'ukoliko njegovi prihodi po članu njegovog domaćinstva mjesečno ne prelaze iznos 30% prosječne plaće'.

**The reading taken: st. 5 is the last step, for a resident without property whom no relative can maintain.** Its three cases cannot each be enough alone. If
'nema imovinu' were, the Ministry would pay everything for a resident without property whose relatives are rich, against st. 2
(`literal_empties_relatives_duty`); and a resident without relatives who owns property, the first case of st. 3, would never take part with it
(`literal_covers_owner_without_relatives`). St. 4 would have nothing left to add to there. The history points the same way: 11/15 wrote čl. 26 st. 3, on
boarding, where property does not count, with only 'nema obveznike … ili prihodi tih lica ne prelaze'; beside it, for foster families (taken over for homes by 4/18), it wrote st. 3 and 4 on
property and put 'nema imovinu' into st. 5. This is an inference from the article as a whole; the words say 'ili'.

**A second way to the same result.** With 'ili' taken literally, and 'nemaju dovoljno prihoda' in st. 3 taken as čl. 16 st. 2 defines it, every case of st. 3 is a case of st. 5,
which keeps others: st. 3 is the special rule of one act and prevails (`settled_if_literal`).

**The reading not taken** (`conflict_if_crossing`): st. 5 literal, and st. 3 also reaching relatives who earn more than 30 % and still cannot cover the cost. Then the conditions cross and
the two collide.
-/

namespace BihLaw.Findings.Bih4386

open BihLaw

/-- An adult resident of a home (for the children of st. 7 the Ministry always pays). -/
structure Resident where
  /-- the resident's income covers the whole cost (st. 1) -/
  incomeCovers : Bool
  /-- there is someone bound to maintain the resident (st. 2) -/
  hasPayers : Bool
  /-- their income per household member is above 30 % of the average pay -/
  payersAbove30 : Bool
  /-- what they have to pay covers the rest of the cost -/
  payersCover : Bool
  hasProperty : Bool
  deriving DecidableEq, Repr

/-- Who bears the cost the income leaves open. -/
structure Split where
  fromProperty : Bool
  fromPayers : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

/-- St. 3 (quoted above), for a meaning of 'nemaju dovoljno prihoda'. Conditions: the income does not cover the cost, no relative or relatives without
enough income, and property. Compliant: the resident takes part with the property. -/
def fromPropertyFor (notEnough : Resident → Prop) : Norm Resident Split :=
  { source := src "čl. 31 st. 3"
    scope := fun r => r.incomeCovers = false ∧ (r.hasPayers = false ∨ notEnough r) ∧ r.hasProperty = true
    deontic := .duty fun _ c => c.fromProperty = true }

/-- Not enough income in the sense of čl. 16 st. 2. -/
def belowLimit (r : Resident) : Prop := r.payersAbove30 = false

/-- Not enough income also where the relatives pay their part and it does not cover the rest. -/
def belowLimitOrShort (r : Resident) : Prop := r.payersAbove30 = false ∨ r.payersCover = false

/-- St. 5 (quoted above), for a reading of its conditions. Compliant: the Ministry bears the whole, so neither the property nor the relatives do. -/
def ministryFor (cases : Resident → Prop) : Norm Resident Split :=
  { source := src "čl. 31 st. 5"
    scope := cases
    deontic := .duty fun _ c => c.fromProperty = false ∧ c.fromPayers = false }

/-- The reading taken: the income does not cover the cost, no property, and no relative or only relatives up to the limit. -/
def lastStep (r : Resident) : Prop :=
  r.incomeCovers = false ∧ r.hasProperty = false ∧ (r.hasPayers = false ∨ r.payersAbove30 = false)

/-- The three cases each enough alone. -/
def literal (r : Resident) : Prop :=
  r.hasProperty = false ∨ r.hasPayers = false ∨ r.payersAbove30 = false

/-- St. 3 is for owners and st. 5 for residents without property: nothing collides, whatever 'dovoljno' means. -/
theorem not_genuine (notEnough : Resident → Prop) : ¬ GenuineConflict (fromPropertyFor notEnough) (ministryFor lastStep) :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Bool.noConfusion (ha.1.2.2.symm.trans hb.1.2.1)

/-- With 'ili' literal and 'dovoljno' as in čl. 16 st. 2, st. 3 is the special rule and prevails. -/
theorem settled_if_literal : Settled (fromPropertyFor belowLimit) (ministryFor literal) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.1.elim (fun h => .inr (.inl h)) (fun h => .inr (.inr h)),
      ⟨⟨false, false, false, false, false⟩, .inl rfl, fun h => Bool.noConfusion h.2.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2: relatives above the limit pay what the income leaves open. -/
def relativesPay : Norm Resident Split :=
  { source := src "čl. 31 st. 2"
    scope := fun r => r.incomeCovers = false ∧ r.hasPayers = true ∧ r.payersAbove30 = true
    deontic := .duty fun _ c => c.fromPayers = true }

/-- Why 'ili' is not taken literally (1): for every resident without property whose relatives earn enough, st. 5 would contradict st. 2. -/
theorem literal_empties_relatives_duty (r : Resident) (h : relativesPay.scope r) (hp : r.hasProperty = false) :
    Collide relativesPay (ministryFor literal) r :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (.inl hp),
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2.2)⟩

/-- Why 'ili' is not taken literally (2): the first case of st. 3, an owner without relatives, would always fall under st. 5. -/
theorem literal_covers_owner_without_relatives (r : Resident) (h : r.hasPayers = false) : (ministryFor literal).applies r :=
  Norm.applies_of_no_exceptions rfl (.inr (.inl h))

/-- On the reading taken st. 5 never contradicts st. 2. -/
theorem last_step_keeps_relatives_duty (r : Resident) : ¬ Collide relativesPay (ministryFor lastStep) r := by
  intro ⟨ha, hb, _⟩
  rcases hb.1.2.2 with h | h
  · exact Bool.noConfusion (ha.1.2.1.symm.trans h)
  · exact Bool.noConfusion (ha.1.2.2.symm.trans h)

/-- The owner of a flat, without income, whose only child earns 20 % of the average pay per household member. -/
def witness : Resident := ⟨false, true, false, false, true⟩

/-- Control, the reading not taken: 'ili' literal, and st. 3 also for relatives who pay and do not cover the rest. The conditions cross and nothing
decides. -/
theorem conflict_if_crossing : GenuineConflict (fromPropertyFor belowLimitOrShort) (ministryFor literal) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inr (.inl rfl), rfl⟩, Norm.applies_of_no_exceptions rfl (.inr (.inr rfl)),
      fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2.1)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true, true, false, true⟩) ⟨rfl, .inr (.inr rfl), rfl⟩ (by simp [ministryFor, literal]))
      (not_moreSpecific_of (t := ⟨false, false, false, false, false⟩) (.inl rfl) (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih4386
