import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0820, cross-check (MH-1144)

Second formalization, written without reading `BihLaw.Findings.Bih0820` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1144 and the text in `corpus/`.

The framework law (OZ, 18/03) binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the
schools to "primjenjivati i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought
into line with it. The cantonal law (KS, 27/24) has no clause giving way to it, and the two are of different legal orders.

**The state's limit.** OZ čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila
navršava šest godina života". St. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s drugim stručnim i
nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka obaveznog obrazovanja, ukoliko je to u
najboljem interesu djeteta."
So at most one year earlier, with every condition met.

**The canton's permission.** KS čl. 63 st. 4: "Škola koja ima odgovarajuće prostorne i kadrovske uvjete može omogućiti upis u
školu djetetu koje je mlađe od utvrđene starosne dobi predviđene za početak obaveznog odgoja i obrazovanja, uz pismeni
zahtjev roditelja i ako škola, nakon što razmotri preporuke komisije …, da mišljenje da je to u najboljem interesu
djeteta." St. 5: "… samo ako dijete do kraja kalendarske godine puni šest godina života. Izuzetno, uz stručno mišljenje
komisije koju imenuje Ministarstvo može se izvršiti upis djeteta koje šest godina života puni poslije kraja kalendarske
godine." The exception sets no latest day for the sixth birthday. A child enrolled in year `c` who turns six after 1 April of `c + 1`
starts two years or more before the year of OZ čl. 16 st. 2.
-/

namespace BihLaw.Findings.Bih0820CrossCheck

open BihLaw

/-- A day as a number that keeps the order of dates; a year is 372, a month 31, so that "navršava šest godina" and "pet i
po godina" are exact sums (`years`, `months`). -/
def day (y m d : Nat) : Nat := y * 372 + (m - 1) * 31 + (d - 1)

/-- OZ čl. 16 st. 2: `y` is the calendar year "u kojoj dijete do 1. aprila navršava šest godina života": the first in which
the child is six by 1 April. -/
def StartYear (born y : Nat) : Prop :=
  born + 6 * 372 ≤ day y 4 1 ∧ day (y - 1) 4 1 < born + 6 * 372

/-- A child whose parents want school to begin early. -/
structure Situation where
  born : Nat
  inCanton : Bool
  /-- "uz pismeni zahtjev roditelja" (KS); the parents' initiative of OZ čl. 16 st. 4 -/
  parentsWrittenRequest : Bool
  /-- "odgovarajuće prostorne i kadrovske uvjete" -/
  spaceAndStaff : Bool
  /-- the school, having considered its commission's recommendations, gave the opinion that early enrolment is in the
  child's best interest -/
  schoolOpinion : Bool
  /-- "stručno mišljenje komisije koju imenuje Ministarstvo" in favour -/
  ministryCommissionOpinion : Bool
  /-- the competent education authority, after consultations, allowed another year (OZ čl. 16 st. 4) -/
  authorityAllowed : Bool

/-- The conduct: the calendar year in which the child is enrolled and begins school (KS čl. 63 st. 2: "počinje upisom u
prvi razred"). -/
abbrev Conduct := Nat

def framework (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article }

/-- OZ čl. 16 st. 2 and 4 (quoted above). Conditions: any child. Lawful: the year of st. 2, or one year before or after it
where st. 4's permission was given. St. 4's best-interest condition is left out: that only widens what this norm allows. -/
def stateNorm : Norm Situation Conduct :=
  { source := framework "čl. 16 st. 2, 4; čl. 1 st. 16"
    enacted := 20030701
    scope := fun _ => True
    deontic := .duty fun s c =>
      StartYear s.born c ∨
        (s.parentsWrittenRequest = true ∧ s.authorityAllowed = true ∧
          (StartYear s.born (c + 1) ∨ StartYear s.born (c - 1))) }

/-- KS čl. 63 st. 4 and 5 (quoted above). Conditions: a child in the canton, room and staff, the parents' written request,
the school's opinion. Allowed: enrolment in a year `c` (from 2025, čl. 141) in which the child is not yet five and a half by
1 March (younger than the age of st. 3), if the child turns six by 31 December of `c` or the Ministry's commission gave
its opinion. -/
def cantonNorm : Norm Situation Conduct :=
  { source := ks "čl. 63 st. 4, 5"
    enacted := 20240719
    scope := fun s => s.inCanton = true ∧ s.spaceAndStaff = true ∧ s.parentsWrittenRequest = true ∧
      s.schoolOpinion = true
    deontic := .permission fun s c =>
      2025 ≤ c ∧ day c 3 1 < s.born + 5 * 372 + 6 * 31 ∧
        (s.born + 6 * 372 ≤ day c 12 31 ∨ s.ministryCommissionOpinion = true) }

/-- Whatever the authority allows and the parents ask, a child who turns six after 1 April of the year after enrolment starts
too early for OZ čl. 16. -/
theorem too_early (s : Situation) (c : Nat) (h : day (c + 1) 4 1 < s.born + 6 * 372) :
    ¬ (StartYear s.born c ∨ (s.parentsWrittenRequest = true ∧ s.authorityAllowed = true ∧
      (StartYear s.born (c + 1) ∨ StartYear s.born (c - 1)))) := by
  unfold StartYear day at *
  omega

/-- A child born on 15 June 2020 whose parents ask for enrolment in 2025; every opinion and permission is in favour. -/
def witness : Situation :=
  { born := day 2020 6 15, inCanton := true, parentsWrittenRequest := true, spaceAndStaff := true, schoolOpinion := true
    ministryCommissionOpinion := true, authorityAllowed := true }

/-- The child turns six on 15 June 2026, after the end of 2025, so the school may enrol the child in 2025 on the
commission's opinion (KS). OZ čl. 16 st. 2 starts in 2027 and st. 4 allows 2026 at the earliest. Different legal orders,
and neither text gives way: genuine. -/
theorem conflict : GenuineConflict cantonNorm stateNorm := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl trivial, 2025, ⟨by decide, by decide, Or.inr rfl⟩,
    too_early witness 2025 (by decide)⟩, ?_⟩
  exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: a child who turns six from 1 January to 1 April after enrolment starts exactly one year early, which OZ
čl. 16 st. 4 can allow. The finding rests only on children who turn six after 1 April. -/
theorem one_year_early_can_be_allowed :
    StartYear (day 2020 2 10) (2025 + 1) ∧ day 2025 12 31 < day 2020 2 10 + 6 * 372 := by
  simp [StartYear, day]

end BihLaw.Findings.Bih0820CrossCheck
