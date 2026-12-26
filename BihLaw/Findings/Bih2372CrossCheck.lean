import BihLaw.Defeasible

/-!
# BIH-2372, cross-check (MH-2183)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The state law lets every judge and prosecutor, those of Brčko District included (čl. 17 tač. 1 and 2), take part outside working
hours in teaching, scientific and other compatible activities, and be paid for it (čl. 83 st. 1 and 4, čl. 84). The Statute of
the District forbids its judges and prosecutors any other public function and any other work (čl. 73 st. 4).
-/

namespace BihLaw.Findings.Bih2372CrossCheck

structure Activity where
  /-- Judge or prosecutor of a court or the prosecutor's office of Brčko District. -/
  brckoJudgeOrProsecutor : Bool
  /-- 'van radnog vremena' -/
  outsideWorkingHours : Bool
  /-- A public function beside the office (barred by čl. 82 st. 5 too, judicial bodies aside). -/
  publicFunction : Bool
  /-- Another ban of čl. 82: party organs, a discriminating organisation, advocate, notary, member of a board. -/
  otherBanOfArticle82 : Bool
  /-- It is work ('posao'), as teaching under a contract for pay is, not a single unpaid talk. -/
  work : Bool
  /-- Pay for all additional activities in the year, in fening, and the yearly net salary (čl. 84 st. 1: at most 40%). -/
  yearlyPay : Nat
  yearlyNetSalary : Nat

/-- What the judge does about the activity. -/
inductive Conduct where
  | doesItForPay
  | leavesIt
  deriving DecidableEq

def vstvSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
    article := "čl. 83 st. 1 i 4" }

/-- Whether the activity is compatible with the office. The relative clause of čl. 83 st. 1 reaches the listed kinds too, so a
teaching post is not compatible by its name alone. -/
def compatible : OpenTerm Activity :=
  { term := "spojive sa sudijskom ili tužilačkom funkcijom"
    source := vstvSource
    decidedBy := "Visoko sudsko i tužilačko vijeće Bosne i Hercegovine (čl. 17 tač. 11, čl. 85)"
    why := "The law gives no test; the Council gives a binding opinion on the single activity (čl. 85 st. 1 and 4)." }

/-- Čl. 83 st. 1: "Sudija ili tužilac može, van radnog vremena, biti uključen u akademske, nastavne, naučne, stručne, kulturne i
druge aktivnosti koje su spojive sa sudijskom ili tužilačkom funkcijom i koje se ne mogu podvesti pod zabrane iz člana 82. ovog
zakona." St. 4: "Sudija ili tužilac može ostvariti prihod za vršenje dodatnih aktivnosti iz stava (1) ovog člana." Čl. 84 st. 1:
the pay may not pass 40% of the yearly net salary. -/
def additionalActivity : Norm Activity Conduct :=
  { source := vstvSource
    scope := fun s => s.outsideWorkingHours = true ∧ compatible.Holds s ∧ s.publicFunction = false ∧
      s.otherBanOfArticle82 = false ∧ 100 * s.yearlyPay ≤ 40 * s.yearlyNetSalary
    deontic := .permission fun _ c => c = .doesItForPay }

/-- Čl. 73 st. 4: "Sudije, tužioci, advokati Kancelarije za pravnu pomoć i pravobranioci ne mogu vršiti nikakvu drugu javnu
funkciju niti obavljati bilo koji drugi posao." No exception. The words 'osim ukoliko je drugačije predviđeno zakonima Distrikta'
stand in čl. 54 st. 1 (to which čl. 72 st. 3 sends judges as well), limit that article only, and speak of the District's laws. -/
def noOtherWork : Norm Activity Conduct :=
  { source :=
      { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine"
        gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)"
        article := "čl. 73 st. 4" }
    scope := fun s => s.brckoJudgeOrProsecutor = true
    deontic := .duty fun s c => c = .doesItForPay → s.publicFunction = false ∧ s.work = false }

/-- A judge of the Basic Court of Brčko District teaches at a law faculty in the evenings under a contract, for 6.000 KM a year
beside a net salary of 36.000 KM. -/
def witness : Activity where
  brckoJudgeOrProsecutor := true
  outsideWorkingHours := true
  publicFunction := false
  otherBanOfArticle82 := false
  work := true
  yearlyPay := 600000
  yearlyNetSalary := 3600000

/-- **The conflict**, if the Council finds the teaching compatible with the office. The state law allows it, for pay; the Statute
forbids any other work. Two legal orders, and neither text yields: nothing settles it. (Čl. 1 st. 4 of the Statute makes the
state's laws directly applicable in the District: that says which norm to apply, and does not cure the collision.) -/
theorem conflict (h : Determined [compatible] witness) : GenuineConflict additionalActivity noOtherWork :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h compatible (List.mem_singleton.2 rfl), rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl rfl,
      ⟨.doesItForPay, rfl, fun hn => Bool.noConfusion (hn rfl).2⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an activity that is no 'posao' collides with nothing. -/
theorem no_collision_if_not_work (s : Activity) (hw : s.work = false) :
    ¬ Collide additionalActivity noOtherWork s := by
  rintro ⟨⟨⟨_, _, hp, _⟩, _⟩, _, c, _, hn⟩
  exact hn fun _ => ⟨hp, hw⟩

end BihLaw.Findings.Bih2372CrossCheck
