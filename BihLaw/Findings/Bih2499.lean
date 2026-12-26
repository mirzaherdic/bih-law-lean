import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2499: carrying an unused 2026 appropriation of the Bosansko-podrinjski kanton into 2027 for a multi-year capital project below 500.000 KM

Formalized in MH-1866.

"E": Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu (13/25, 1/26):
* čl. 24 st. 1: 'Одобрене апропријације за фискалну годину се могу користити до 31. јануара наредне фискалне године.' St. 2: carry-over for
  capital projects from special funds.
* čl. 24 st. 3: 'Апропријације у сврху финансирања вишегодишњих капиталних пројеката преносе се у наредну фискалну годину према износима и
  временском распореду утврђеном у ДОБ-у.'
* čl. 81: the federal budgets law applies to questions 'која нису регулисана овим Законом'; the carry-over is regulated. Čl. 82: E applies
  where other laws are contrary to it.

"B": Zakon o budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26):
* čl. 58 st. 1: 'Odobrene aproprijacije za fiskalnu godinu mogu se koristiti do 31. januara naredne godine.'
* čl. 58 st. 2: carry-over 'za finansiranje kapitalnih projekata iz posebnih fondova'.
* čl. 58 st. 3, 4: carry-over 'za finansiranje višegodišnjih kapitalnih ulaganja iz usvojenih programa javnih investicija, a koji su iskazani u
  tabeli pregleda višegodišnjih kapitalnih ulaganja', if the investment goes on, at the user's request, by decision of the Government.
* čl. 2 tač. 56: such an investment has at least '500.000 KM na nivou kantona' and lasts 'najmanje tri godine'; for the cantons since the
  budget cycle for 2023 (čl. 106b st. 1).
* čl. 48: unused purpose revenue and receipts go over into the next year's budget.
* čl. 66: 'Odredbe čl. od 46. do 65. ovog zakona shodno se primjenjuju kod izvršavanja budžeta kantona, gradova i općina …'

**The limit is a limit.** Čl. 58 st. 1 has no 'samo', but st. 2 and 3 would have no function if an appropriation could be used later without them.

**Priority.** The federal twin BIH-2478 was settled for the Federation's own yearly law, whose clause is later than B čl. 105. That reasoning does
not carry over: E is a law of another legal order, and its čl. 82 cannot set a federal law aside, nor do *lex specialis* and *lex posterior*
reach across orders. So the pair stays open, as in BIH-1582 (`conflict_fbih`).

**What the finding rests on.** 'Вишегодишњи капитални пројекти' are not only the investments B defines 'u smislu ovog zakona'. E speaks of
projects of more than one year in the DOB and sets neither value nor duration. If the words mean B's investments, and the Government has decided on the
carry-over, nothing collides (`apart_if_federal_investment`).

Situation: one approved, unused appropriation of the canton. Conduct: the day on which it is used.
-/

namespace BihLaw.Findings.Bih2499

open BihLaw

/-- An approved appropriation of the cantonal budget, not used by the end of its fiscal year. -/
structure Appropriation where
  /-- the fiscal year for which it was approved -/
  year : Nat
  capitalProject : Bool
  /-- the project runs over more than one year -/
  multiYearProject : Bool
  /-- the last year in which the framework budget document (DOB) sets an amount for the project -/
  plannedUntil : Nat
  /-- the project is financed from a special fund -/
  specialFund : Bool
  /-- purpose revenue or receipts (B čl. 47, 48) -/
  purposeRevenue : Bool
  /-- value of the investment, KM -/
  value : Nat
  /-- its duration, years -/
  duration : Nat
  /-- in an adopted programme of public investments and in the table of multi-year capital investments -/
  inProgrammeAndTable : Bool
  /-- the investment goes on (B čl. 58 st. 3) -/
  continues : Bool
  /-- the user asked for the carry-over and the Government decided on it (B čl. 58 st. 3, 4) -/
  approvedCarryOver : Bool

def bSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
    article }

/-- E čl. 24 st. 3 with čl. 4 st. 2 and 82 (quoted above).

Conditions: an appropriation of the fiscal year 2026; for a multi-year capital project; an amount for the next year in the DOB. Allows: use on
any day of the next fiscal year. -/
def carryOver : Norm Appropriation Date :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26", article := "čl. 24 st. 3" }
    enacted := 20251229
    scope := fun a => a.year = 2026 ∧ a.capitalProject = true ∧ a.multiYearProject = true ∧ a.year + 1 ≤ a.plannedUntil
    overrides := fun src => src.act ≠ "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu"
    deontic := .permission fun a day => day.Valid ∧ day.year = a.year + 1 }

/-- An investment B lets go over (čl. 58 st. 3, 4, čl. 2 tač. 56, in a canton). -/
def FederalInvestment (a : Appropriation) : Prop :=
  500000 ≤ a.value ∧ 3 ≤ a.duration ∧ a.inProgrammeAndTable = true ∧ a.continues = true ∧ a.approvedCarryOver = true

/-- B čl. 58 st. 1 with its exceptions, applied to the cantons by čl. 66 (quoted above), and čl. 105, its priority clause.

Conditions: an approved appropriation of a cantonal budget (the situation type). Compliant: used by 31 January of the next year. -/
def limit : Norm Appropriation Date :=
  { source := bSource "čl. 58 st. 1, čl. 66"
    enacted := 20140102
    scope := fun _ => True
    exceptions :=
      [ { source := bSource "čl. 58 st. 2", holds := fun a => a.capitalProject = true ∧ a.specialFund = true },
        { source := bSource "čl. 58 st. 3, 4, čl. 2 tač. 56", holds := FederalInvestment },
        { source := bSource "čl. 48", holds := fun a => a.purposeRevenue = true } ]
    overrides := fun src => src.act ≠ "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    deontic := .duty fun a day => day ≤ (⟨a.year + 1, 1, 31⟩ : Date) }

/-- Part of a 2026 appropriation for a two-year project of 300.000 KM, planned in the DOB for 2027 too, paid from general revenue. -/
def witness : Appropriation :=
  { year := 2026, capitalProject := true, multiYearProject := true, plannedUntil := 2027, specialFund := false, purposeRevenue := false,
    value := 300000, duration := 2, inProgrammeAndTable := false, continues := true, approvedCarryOver := false }

theorem witness_limited : limit.applies witness := by
  refine ⟨trivial, ?_⟩
  intro x hx h
  simp only [limit, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl
  · exact Bool.noConfusion h.2
  · exact absurd h.1 (by decide)
  · exact Bool.noConfusion h

/-- A cantonal user has part of a 2026 appropriation left for a project of 300.000 KM over two years, planned in the DOB. The canton's law carries it
over, so it may be used on 1 June 2027. Under the federal budgets law, which binds cantonal budgets, it could be used until 31 January 2027: no
special fund, no purpose revenue, and less than 500.000 KM and three years. The two laws belong to different legal orders. -/
theorem conflict : GenuineConflict carryOver limit :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, witness_limited,
      ⟨⟨2027, 6, 1⟩, ⟨by decide, rfl⟩, show ¬ ((⟨2027, 6, 1⟩ : Date) ≤ ⟨2027, 1, 31⟩) by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an investment B carries over too, with the Government's decision, meets no limit. -/
theorem apart_if_federal_investment (a : Appropriation) (h : FederalInvestment a) : ¬ Collide carryOver limit a :=
  not_collide_of_defeated_right ⟨_, List.Mem.tail _ (List.Mem.head _), h⟩

end BihLaw.Findings.Bih2499
