import BihLaw.Findings.Bih4306

/-!
# BIH-4307: property and the maintenance help in Posavina Canton

The federal right (FZ čl. 22, 23), the applicant, the reading of FZ čl. 19 st. 2 and the reasons why the help is the federal allowance are in
`BihLaw/Findings/Bih4306.lean`. The cantonal rules (KZ):

* čl. 27: 'Samac ili obitelj koji su ostvarili sredstva prodajom imovine ili su darovali svoju imovinu nemaju pravo na pomoć za uzdržavanje za razdoblje za koje iznos
  pomoći odgovara visini osnovice za plaćanje poreza na promet nekretnina.'
* čl. 21: 'Pravo na pomoć za uzdržavanje nema samac niti član obitelji koji: … – ima u vlasništvu ili suvlasništvu stan, kuću ili drugi objekt koji ne služi njemu ili
  članu obitelji za podmirenje osnovnih stambenih potreba.' (added by 7/09)

**The gift is the main case**, as in BIH-2126 and BIH-4413: it brings no income, so FZ item 2 ('nemaju dovoljno prihoda') is met, and čl. 27 asks for no finding of a
body. For the owner one may say that a building which could be sold or let bears on item 2. Against it: KZ čl. 19 counts what is received from property, KZ čl. 22 has a rule of
its own for property that could bring income, and the item of čl. 21 bars the right also where the building can bring none. On the other reading nothing collides for the
owner (`no_collision_if_building_gives_means`); the gift is not touched by it.
-/

namespace BihLaw.Findings.Bih4307

open BihLaw
open BihLaw.Findings.Bih4306

/-- KZ čl. 27 (quoted above). Condition encoded: property given away or sold, while the period the article sets still runs. -/
def noDisposal : Norm Applicant Act := bar "čl. 27" fun s => s.disposalPeriodRuns = true

/-- KZ čl. 21, last item. -/
def notForHousing : OpenTerm Applicant :=
  { term := "ne služi njemu ili članu obitelji za podmirenje osnovnih stambenih potreba"
    source := cantonal "čl. 21"
    decidedBy := "the centre for social work deciding on the help, under appeal and court review"
    why := "the law does not say which housing needs are basic" }

/-- KZ čl. 21, last item (quoted above). Conditions encoded: ownership or co-ownership of another building, and that it does not serve basic housing needs (open term). -/
def noOtherBuilding : Norm Applicant Act := bar "čl. 21 alineja 6" fun s => s.ownsOtherBuilding = true ∧ notForHousing.Holds s

/-- Witness: the man of 70 of BIH-4306, without a car, who last year gave a plot with a tax value of 8,400 KM to a nephew. At 70 KM a month the bar lasts ten years. -/
def donor : Applicant := { witness with ownsRegisteredCar := false, disposalPeriodRuns := true }

theorem donor_federal (r : Item3) : (allowance r).applies donor :=
  allowance_applies rfl (.inr (.inl (by decide))) (by decide) rfl rfl rfl rfl

/-- The three federal conditions are met; the canton refuses the help because of the gift. No open term is needed. -/
theorem conflict (r : Item3) : GenuineConflict (allowance r) noDisposal :=
  genuine_of_applies (donor_federal r) (Norm.applies_of_no_exceptions rfl rfl)

/-- The same man, who gave nothing away and owns a sixth of an empty inherited house in another village. -/
def owner : Applicant := { witness with ownsRegisteredCar := false, ownsOtherBuilding := true }

/-- If the centre finds that the house does not serve basic housing needs, the canton refuses the right that the federal law gives. -/
theorem conflict_owner (r : Item3) (h : Determined [notForHousing] owner) : GenuineConflict (allowance r) noOtherBuilding :=
  genuine_of_applies (s := owner) (allowance_applies rfl (.inr (.inl (by decide))) (by decide) rfl rfl rfl rfl)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (.head _)⟩)

/-- Control: if a second building counted as enough income under FZ čl. 22 st. 1 item 2, the owner would have no federal right and nothing would collide. -/
theorem no_collision_if_building_gives_means (r : Item3) (s : Applicant) :
    ¬ Collide (allowanceWith r fun s => s.ownsOtherBuilding = false) noOtherBuilding s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.ownsOtherBuilding = false := ha.1.2
  have h2 : s.ownsOtherBuilding = true := hb.1.1
  exact Bool.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih4307
