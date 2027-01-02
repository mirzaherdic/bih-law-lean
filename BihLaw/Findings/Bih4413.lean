import BihLaw.Findings.Bih4412

/-!
# BIH-4413: property and the maintenance aid in Kanton 10

The federal right (FZ čl. 22, 23) and the applicant are in `BihLaw/Findings/Bih4412.lean`, the reading of FZ čl. 19 st. 2 in `BihLaw/Findings/Bih2125.lean`. The
cantonal rules (KZ):

* čl. 32: 'Samac ili obitelj koji su ostvarili sredstva prodajom imovine ili su darovali svoju imovinu nemaju pravo na pomoć za uzdržavanje za razdoblje za koje
  iznos pomoći odgovara visini osnovice za plaćanje poreza na promet nekretninama.'
* čl. 25 first indent: no right for who 'može sam sebe uzdržavati'; čl. 26 st. 1: 'Smatra se da u smislu članka 25. ovoga Zakona osoba može sama sebe uzdržavati ako
  prihode može ostvariti prodajom imovine ili davanjem u zakup ili najam imovine koja ne služi njoj ni članovima njezine obitelji za podmirenje osnovnih životnih
  potreba.' St. 2: 'Iznimno … imovina djeteta može se izuzeti od opterećenja ili otuđenja, o čemu odlučuje nadežni centar za socijalnu skrb.'

**The gift is the main case**: it brings no income, so the second federal condition ('nemaju dovoljno prihoda') is met, and čl. 32 asks for no finding of a body.
For the owner of čl. 26 one may say that property which could be sold bears on that condition, and FZ čl. 27 st. 1 lets the canton say which 'prihodi' count. Against
it: KZ čl. 24 counts means 'koja samac ili obitelj ostvari', which are received, and čl. 26 bars the right whatever the amount. On the other reading nothing collides for
the owner (`no_collision_if_property_gives_means`); the gift is not touched by it.
-/

namespace BihLaw.Findings.Bih4413

open BihLaw
open BihLaw.Findings.Bih2125 (Act)
open BihLaw.Findings.Bih4411 (cantonal)
open BihLaw.Findings.Bih4412 (Applicant allowance allowanceWith allowance_applies PreventedFromWork)

/-- KZ čl. 32 (quoted above). Condition encoded: property given away or sold, while the period the article sets still runs. Compliant: the right is not exercised. -/
def noDisposal : Norm Applicant Act :=
  { source := cantonal "čl. 32"
    scope := fun s => s.disposalPeriodRuns = true
    deontic := .duty fun _ a => a ≠ .exercise }

/-- KZ čl. 26 st. 1, first part. -/
def couldBringIncome : OpenTerm Applicant :=
  { term := "prihode može ostvariti prodajom imovine ili davanjem u zakup ili najam imovine"
    source := cantonal "čl. 26 st. 1"
    decidedBy := "the centre for social care deciding on the aid, under appeal and court review"
    why := "it is a forecast of what the property would bring, for which the law gives no measure" }

/-- KZ čl. 26 st. 1, second part. -/
def notForBasicNeeds : OpenTerm Applicant :=
  { term := "imovine koja ne služi njoj ni članovima njezine obitelji za podmirenje osnovnih životnih potreba"
    source := cantonal "čl. 26 st. 1"
    decidedBy := "the centre for social care deciding on the aid, under appeal and court review"
    why := "the law does not say which property serves the basic needs of life" }

/-- KZ čl. 25 first indent with čl. 26 st. 1 (quoted above). Conditions encoded: property of the kind described (open terms). Exception: čl. 26 st. 2. -/
def noUsableProperty : Norm Applicant Act :=
  { source := cantonal "čl. 25, 26"
    scope := fun s => s.ownsProperty = true ∧ couldBringIncome.Holds s ∧ notForBasicNeeds.Holds s
    exceptions := [{ source := cantonal "čl. 26 st. 2", holds := fun s => s.exemptedChildProperty = true }]
    deontic := .duty fun _ a => a ≠ .exercise }

/-- Witness: a man of 70 living alone in Livno, without income and without relatives able to maintain him, gave his second flat to a nephew last year. The aid is
160 KM a month; added up it has not reached the tax value of the flat. -/
def donor : Applicant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, residentInCanton := true, age := 70, female := false,
    whollyUnfit := false, maternityTime := false, caresForInfant := false, regularSchooling := false, lastingImpairment := false, caresForIll := false,
    income := 0, enough := 16000, maintainedByFamily := false, registeredUnemployed := false, refusedJob := false, couldEarnCasually := false,
    ownsProperty := false, exemptedChildProperty := false, disposalPeriodRuns := true }

/-- The three federal conditions are met; the canton refuses the aid because of the gift. No open term is needed. -/
theorem conflict : GenuineConflict allowance noDisposal :=
  ⟨donor, ⟨allowance_applies rfl (by simp [PreventedFromWork, donor]) (by decide) rfl rfl rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      .exercise, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same man before the gift, as owner of a plot he neither uses nor lets. -/
def owner : Applicant := { donor with ownsProperty := true, disposalPeriodRuns := false }

/-- If the centre finds that the plot could be sold or let and does not serve his basic needs, the canton refuses the right that the federal law gives. -/
theorem conflict_owner (h : Determined [couldBringIncome, notForBasicNeeds] owner) : GenuineConflict allowance noUsableProperty := by
  refine ⟨owner, ⟨allowance_applies rfl (by simp [PreventedFromWork, owner, donor]) (by decide) rfl rfl rfl rfl,
      ⟨⟨rfl, h _ (.head _), h _ (.tail _ (.head _))⟩, ?_⟩, .exercise, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [noUsableProperty, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [owner, donor]

/-- Control: if FZ čl. 22 were only a minimum to which the canton's bar is added, nothing would collide. -/
theorem no_collision_if_minimum (s : Applicant) : ¬ Collide (allowanceWith fun s => ¬ noDisposal.applies s) noDisposal s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb

/-- Control: if property that could bring income counted as sufficient income under FZ čl. 22 st. 1 item 2, the owner would have no federal right and nothing
would collide. -/
theorem no_collision_if_property_gives_means (s : Applicant) :
    ¬ Collide (allowanceWith fun s => ¬ couldBringIncome.Holds s) noUsableProperty s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1.2.1

end BihLaw.Findings.Bih4413
