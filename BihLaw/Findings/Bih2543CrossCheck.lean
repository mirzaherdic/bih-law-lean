import BihLaw.Defeasible

/-!
# BIH-2543, second formalization (MH-3979)

Written from the claim and the articles alone. If the budget is not adopted by 31 December, the Council of Ministers' decision on the pay base for
2026 has the new base applied "tek od narednog mjeseca od dana usvajanja budžeta" (čl. 4 st. 2). The state pay law, as written by 41/26 (in force
24 June 2026, applied from 1 January 2026), has the base applied from 1 January and the difference paid retroactively within 30 days of the
adoption (čl. 7 st. 5).

What the result rests on:

* **'Tek od narednog mjeseca' leaves the earlier months at the old base.** The law uses the same words in čl. 7 st. 6 for the officials it takes
  out of the retroactive payment, and the decision for 2027, made after 41/26, writes something else for the other employees ("od 1.1.2027.
  godine tek nakon usvajanja budžeta"). If the words only said from which payroll on the base is used, paying the difference later would keep both
  (`no_collision_if_only_payroll`). An inference.
* **The new text of the law does not end the decision.** The decision repeated the law as it stood in 2025; the consolidated law has no clause that ends it.
* **Čl. 7 st. 6 officials** are outside st. 5: an exception of the law's norm. Čl. 7c and 7b concern other posts and years.
* **Diplomatic missions** have a base of their own (čl. 7 st. 7), which this decision does not set.
* The budget for 2026 was late: its law was published on 28 July 2026 (53/26). Taken from the first module after the comparison; the blind version left
  it open, with the same month of adoption.
-/

namespace BihLaw.Findings.Bih2543CrossCheck

/-- The pay of one employee for one month. -/
structure Situation where
  /-- Employed in an institution financed from the budget of the institutions of BiH (law čl. 1, 2 tač. a, d). -/
  budgetInstitution : Bool
  /-- Judges, prosecutors and the staff of judicial institutions whose pay a special law regulates (law čl. 1). -/
  judicialSpecialLaw : Bool
  /-- Works in a diplomatic, consular or military-diplomatic mission (law čl. 7 st. 7). -/
  diplomaticMission : Bool
  /-- One of the posts listed in law čl. 7 st. 6 (also those of čl. 7c). -/
  listedOfficial : Bool
  year : Nat
  /-- The month worked, 1 to 12. -/
  month : Nat
  /-- The budget of `year` was adopted by 31 December of the year before. -/
  budgetInTime : Bool
  /-- The month of adoption, counted from January of `year`, where the budget is late. -/
  adoptionMonth : Nat
  deriving Repr, DecidableEq

/-- What is done for that month in the end. -/
structure Conduct where
  /-- The year whose base the month's pay finally rests on, a later payment of the difference included. -/
  baseOfYear : Nat
  /-- The year whose base the payroll of the month itself used. -/
  payrollBaseOfYear : Nat
  /-- Days from the adoption of the budget to the payment of the difference, where one is paid. -/
  differencePaidAfter : Option Nat
  deriving Repr, DecidableEq

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

def baseDecision (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o visini osnovice za obračun plaće zaposlenim u institucijama Bosne i Hercegovine za 2026. godinu"
    gazette := "Službeni glasnik BiH 48/25", article }

/-- Čl. 4 st. 2: "Izuzetno od odredbi stava (1) ovog člana, ukoliko budžet za narednu fiskalnu godinu ne bude usvojen do 31. decembra tekuće godine,
osnovica za obračun plaće utvrđena shodno odredbama člana 7. stav (1) Zakona … primjenjivat će se tek od narednog mjeseca od dana usvajanja
budžeta." Čl. 1, 2: the base of 690,86 KM for the employees of the institutions for 2026. So a month up to and with the month of adoption does not
get the base of 2026. Made on 24 July 2025. -/
def onlyAfterAdoption : Norm Situation Conduct :=
  { source := baseDecision "čl. 4 st. 2", enacted := 20250724
    scope := fun s =>
      s.budgetInstitution = true ∧ s.judicialSpecialLaw = false ∧ s.diplomaticMission = false ∧ s.year = 2026 ∧
      s.budgetInTime = false ∧ s.month ≤ s.adoptionMonth
    deontic := .duty fun s c => c.baseOfYear ≠ s.year }

/-- Čl. 7 st. 6: "Odredba stava (5) ovog člana ne primjenjuje se na osnovicu za obračun plaće za sljedeća radna mjesta: …". -/
def listedOfficials : Exception Situation :=
  { source := payLaw "čl. 7 st. 6", holds := fun s => s.listedOfficial = true }

/-- Čl. 7 st. 5: "Osnovica za obračun plaće primjenjuje se od 1. januara tekuće godine za tu godinu, te će nadležne institucije osigurati
retroaktivnu isplatu razlike u plaći, u roku koji ne može biti duži od 30 dana od dana usvajanja budžeta, ako budžet za narednu fiskalnu godinu ne
bude usvojen do 31. decembra tekuće godine." Written by 41/26, in force 24 June 2026, applied from 1 January 2026. -/
def fromJanuary : Norm Situation Conduct :=
  { source := payLaw "čl. 7 st. 5", enacted := 20260624
    scope := fun s =>
      s.budgetInstitution = true ∧ s.judicialSpecialLaw = false ∧ 2026 ≤ s.year
    exceptions := [listedOfficials]
    deontic := .duty fun s c =>
      c.baseOfYear = s.year ∧
      (s.budgetInTime = false → c.payrollBaseOfYear ≠ s.year → ∃ d, c.differencePaidAfter = some d ∧ d ≤ 30) }

theorem unsettled : ¬ Settled onlyAfterAdoption fromJanuary ∧ ¬ Settled fromJanuary onlyAfterAdoption :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem fromJanuary_applies {s : Situation} (h : fromJanuary.scope s) (hl : s.listedOfficial = false) : fromJanuary.applies s := by
  refine ⟨h, ?_⟩
  intro e hm hs
  simp only [fromJanuary, List.mem_cons, List.not_mem_nil, or_false] at hm
  subst hm
  simp [listedOfficials, hl] at hs

/-- A civil servant of a ministry, the pay for February 2026, where the budget for 2026 is adopted in July 2026. -/
def witness : Situation :=
  { budgetInstitution := true, judicialSpecialLaw := false, diplomaticMission := false, listedOfficial := false, year := 2026, month := 2
    budgetInTime := false, adoptionMonth := 7 }

/-- February lies before the month after the adoption, so the decision keeps it at the old base; the law has the base of 2026 for it, with the
difference paid within 30 days of the adoption. The civil servant is an employee under both acts and no official of čl. 7 st. 6. -/
theorem conflict : GenuineConflict onlyAfterAdoption fromJanuary := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, fromJanuary_applies ?_ rfl, ?_⟩, unsettled⟩
  · show true = true ∧ false = false ∧ false = false ∧ 2026 = 2026 ∧ false = false ∧ 2 ≤ 7
    decide
  · show true = true ∧ false = false ∧ 2026 ≤ 2026
    decide
  · rintro c ⟨hn, hy, _⟩
    exact hn hy

/-- For an official of čl. 7 st. 6 nothing collides: the law takes them out of st. 5. -/
theorem no_collision_for_listed (s : Situation) (h : s.listedOfficial = true) : ¬ Collide onlyAfterAdoption fromJanuary s :=
  not_collide_of_defeated_right ⟨listedOfficials, by simp [fromJanuary], h⟩

/-- Control: čl. 4 st. 2 read as speaking only of the payroll in which the new base is first used. -/
def payrollOnly : Norm Situation Conduct :=
  { onlyAfterAdoption with deontic := .duty fun s c => c.payrollBaseOfYear ≠ s.year }

/-- Control: then a payroll at the old base and the difference paid within 30 days keep both. -/
theorem no_collision_if_only_payroll (s : Situation) : ¬ Collide payrollOnly fromJanuary s := by
  rintro ⟨_, _, h⟩
  refine h ⟨s.year, s.year + 1, some 30⟩ ⟨?_, rfl, fun _ _ => ⟨30, rfl, Nat.le_refl _⟩⟩
  show s.year + 1 ≠ s.year
  omega

end BihLaw.Findings.Bih2543CrossCheck
