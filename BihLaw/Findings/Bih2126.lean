import BihLaw.Findings.Bih2125

/-!
# BIH-2126: real property and the permanent allowance in Kanton Sarajevo

The federal norm (FZ čl. 22), the applicant and the reading of FZ čl. 19 st. 2 are in `BihLaw/Findings/Bih2125.lean`. The cantonal rule (KZ):

* čl. 21 st. 1: 'Za ostvarivanje prava na stalnu novčanu pomoć, osim uvjeta propisanih Federalnim zakonom i ovim zakonom, korisnik ne smije biti
  vlasnik nekretnina (kuće, stana i druge nekretnine) koje svojom veličinom prelaze potrebe domaćinstva, odnosno čijom bi se prodajom ili davanjem u
  zakup mogla ostvariti sredstva potrebna za izdržavanje ili bi se po osnovu te imovine izdržavanje moglo obezbijediti ugovorom o doživotnom
  izdržavanju, što u svakom konkretnom slučaju procjenjuje stručni tim Službe.'
* čl. 21 st. 2: 'Korisnik ili domaćinstvo koji su ostvarili sredstva prodajom imovine ili su darovali svoju imovinu nemaju pravo na stalnu novčanu pomoć
  za razdoblje za koje iznos pomoći odgovara visini osnovice za plaćanje poreza na promet nekretnina.'

**Property is not income.** The second federal condition asks for 'dovoljno prihoda'. KZ čl. 9 item 7 and čl. 11 count property as income only when it was
sold or let, and čl. 21 bars the right beside that and in its own words as a condition other than the federal ones ('osim uvjeta propisanih Federalnim
zakonom'). So a house that brings nothing leaves the federal condition met. If FZ čl. 27 st. 1 ('prihodi koji se uzimaju u obzir') let the canton count what
property could bring, it would have to be counted there, as an amount; čl. 21 does not do that.
-/

namespace BihLaw.Findings.Bih2126

open BihLaw
open BihLaw.Findings.Bih2125 (Applicant Act allowance allowanceWith allowance_applies cantonal)

/-- KZ čl. 21 st. 1, first case. -/
def exceedsNeeds : OpenTerm Applicant :=
  { term := "nekretnina … koje svojom veličinom prelaze potrebe domaćinstva"
    source := cantonal "čl. 21 st. 1"
    decidedBy := "the expert team of the social protection service ('stručni tim Službe'), in each case, under appeal and court review"
    why := "the law sets no size for a number of members and leaves the estimate to the team" }

/-- KZ čl. 21 st. 1, second case. -/
def couldGiveMeans : OpenTerm Applicant :=
  { term := "čijom bi se prodajom ili davanjem u zakup mogla ostvariti sredstva potrebna za izdržavanje ili bi se po osnovu te imovine izdržavanje moglo obezbijediti ugovorom o doživotnom izdržavanju"
    source := cantonal "čl. 21 st. 1"
    decidedBy := "the expert team of the social protection service ('stručni tim Službe'), in each case, under appeal and court review"
    why := "it is a forecast of what the property would bring, for which the law gives no measure" }

/-- How 'odnosno' joins the two cases of KZ čl. 21 st. 1: either is enough, or the second explains the first and both are needed. -/
inductive Joined where
  | either
  | both
  deriving DecidableEq

def Barring : Joined → Applicant → Prop
  | .either, s => exceedsNeeds.Holds s ∨ couldGiveMeans.Holds s
  | .both, s => exceedsNeeds.Holds s ∧ couldGiveMeans.Holds s

/-- KZ čl. 21 st. 1 (quoted above). Conditions encoded: the person owns real property of the kind described (open terms). Compliant: the right is not
exercised. -/
def noLargeProperty (j : Joined) : Norm Applicant Act :=
  { source := cantonal "čl. 21 st. 1"
    scope := fun s => s.ownsRealProperty = true ∧ Barring j s
    deontic := .duty fun _ a => a ≠ .exercise }

/-- KZ čl. 21 st. 2 (quoted above). Condition encoded: property sold or given away, while the period the paragraph sets still runs. -/
def noDisposal : Norm Applicant Act :=
  { source := cantonal "čl. 21 st. 2"
    scope := fun s => s.disposalPeriodRuns = true
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness: a citizen of 70 living alone in a family house of 250 m2 in Hadžići, resident there for thirty years, with an income of 100 KM a month where
300 KM are regarded as enough, and without relatives able to maintain them. The house is not let. -/
def witness : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, residentInCanton := true, monthsResident := 360,
    returneeOf1992 := false, displaced := false, unfitForWork := true, income := 10000, enough := 30000, maintainedByFamily := false,
    ownsRealProperty := true, disposalPeriodRuns := false, ownsCompany := false, companyInBankruptcyOrLiquidation := false,
    registeredCraft := false }

/-- If the expert team finds that the house exceeds the household's needs and could give the means of maintenance, the canton bars the right that the
federal law gives, on either way of joining the two cases. -/
theorem conflict (j : Joined) (h : Determined [exceedsNeeds, couldGiveMeans] witness) :
    GenuineConflict allowance (noLargeProperty j) := by
  have h1 := h _ (List.Mem.head _)
  have h2 := h _ (List.Mem.tail _ (List.Mem.head _))
  have hb : Barring j witness := by
    cases j with
    | either => exact .inl h1
    | both => exact ⟨h1, h2⟩
  exact ⟨witness, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, hb⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If 'odnosno' joins alternatives, the size of the house is enough for the bar, also where nobody would buy or rent it (MH-3084). Then no reading of
FZ čl. 15 ('ne može osigurati sredstva za život po nekom drugom osnovu') takes the federal right away. -/
theorem conflict_size (h : exceedsNeeds.Holds witness) : GenuineConflict allowance (noLargeProperty .either) :=
  ⟨witness, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, .inl h⟩,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same person after giving the house to a neighbour, during the period of KZ čl. 21 st. 2. -/
def donor : Applicant := { witness with ownsRealProperty := false, disposalPeriodRuns := true }

/-- St. 2 collides without any open term: a gift brings no income, so the federal conditions are met. The finding's main theorem since the cross-check
(MH-3084). -/
theorem conflict_disposal : GenuineConflict allowance noDisposal :=
  ⟨donor, ⟨allowance_applies rfl rfl (by decide) rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if FZ čl. 22 were only a minimum to which the canton's condition is added, nothing would collide. -/
theorem no_collision_if_minimum (j : Joined) (s : Applicant) :
    ¬ Collide (allowanceWith fun s => ¬ (s.ownsRealProperty = true ∧ Barring j s)) (noLargeProperty j) s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1

end BihLaw.Findings.Bih2126
