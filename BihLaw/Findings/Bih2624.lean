import BihLaw.Defeasible

/-!
# BIH-2624 (rejected): the base of the payments for foster care in Kanton Sarajevo

* FBiH Zakon o hraniteljstvu (19/17) čl. 32 st. 2: 'Osnovica za utvrđivanje iznosa hraniteljske naknade je prosječna neto-plaća isplaćena u Federaciji
  prema objavljenom podatku Federalnog zavoda za statistiku za prethodnu godinu.' Čl. 34 st. 2: the same base for the maintenance payment.
* Kanton Sarajevo Zakon o socijalnoj zaštiti … (38/14 to 13/25) čl. 13 st. 1: 'Osnov za utvrđivanje novčanih i drugih materijalnih davanja je prosječna
  neto plaća ostvarena u Kantonu u prethodnoj kalendarskoj godini pomnožena sa odgovarajućim koeficijentom.'
* Čl. 45: foster care is secured 'u skladu sa Zakonom o hraniteljstvu'. Čl. 48: 'Ministar će instrukcijom iz člana 13. stava 3. ovog zakona utvrditi
  iznose novčanih davanja i način isplata za hraniteljstvo.'

**Why nothing collides.** Čl. 48 takes from čl. 13 the form, the instruction of st. 3, and not the base of st. 1; čl. 45 ties foster care to the federal
law, whose own rules on these two payments include their base. So čl. 13 st. 1 does not reach them. This is an inference, no clause 'osim ako'. Čl. 13
keeps its field: every other payment of the law. The Minister reads it so: the instruction 20/26 (made under čl. 13 st. 3 and under čl. 32 and 34 of
the federal law) sets the cantonal base in čl. 1 st. 1 and, for the two payments, the federal one in st. 2 and in čl. 2 st. 5.
-/

namespace BihLaw.Findings.Bih2624

open BihLaw

inductive Payment where
  /-- 'hraniteljska naknada' -/
  | carerFee
  /-- 'naknada za izdržavanje hranjenika' -/
  | maintenance
  /-- Any other payment of the cantonal law (permanent allowance, care allowance, …). -/
  | other
  deriving DecidableEq, Repr

inductive Base where
  /-- Average net pay in the Federation in the previous year. -/
  | federation
  /-- Average net pay in the canton in the previous year times the coefficient. -/
  | cantonTimesCoefficient
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

def ForFosterCare (p : Payment) : Prop := p = .carerFee ∨ p = .maintenance

/-- Čl. 32 st. 2 and 34 st. 2 (quoted above). -/
def federalBase : Norm Payment Base :=
  { source := federal "čl. 32 st. 2, čl. 34 st. 2"
    scope := ForFosterCare
    deontic := .duty fun _ b => b = .federation }

/-- Čl. 13 st. 1 (quoted above), every payment under the law, without čl. 45 and 48. -/
def cantonalBaseAlone : Norm Payment Base :=
  { source := cantonal "čl. 13 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ b => b = .cantonTimesCoefficient }

/-- Čl. 13 st. 1 with čl. 45 and 48, which leave the two payments for foster care to the federal law. -/
def cantonalBase : Norm Payment Base :=
  { cantonalBaseAlone with exceptions := [ { source := cantonal "čl. 45, čl. 48", holds := ForFosterCare } ] }

/-- No payment falls under both rules. -/
theorem not_genuine : ¬ GenuineConflict cantonalBase federalBase := by
  rintro ⟨p, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- Čl. 13 st. 1 keeps a field of its own. -/
theorem cantonal_base_for_others : cantonalBase.applies .other := by
  refine ⟨trivial, ?_⟩
  intro e h
  simp only [cantonalBase, List.mem_singleton] at h
  subst h
  rintro (h | h) <;> cases h

/-- Control: if čl. 13 st. 1 reached the payments for foster care too, the two bases would collide. -/
theorem conflict_without_reference : GenuineConflict cantonalBaseAlone federalBase := by
  refine ⟨.carerFee, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  rintro b ⟨h, h'⟩
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih2624
