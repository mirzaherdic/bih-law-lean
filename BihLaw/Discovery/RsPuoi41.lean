import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPuoi41

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-puoi-41.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS rulebook on the management of confiscated property čl. 41, 48, 55, 62, 63, 67, 68, 86 and 94: days to conclude the contract and to pay, by procedure and step.

* act: Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom, Službeni glasnik Republike Srpske 91/20; jurisdiction `rs`, rank `bylaw`;
  version: 91/20 as published; no amendment found.
* situation: A step after a sale or lease procedure of the Agency: who must conclude or pay, and the day the time runs from.
* measures: .
* feature `step` (`bidC` (завршетка јавног надметања), `offC` (пријема обавјештења Агенције о избору најбољег понуђача, приступи закључењу уговора о купопродаји), `dirC` (пријема обавјештења Агенције о избору најбољег предлагача), `pay` (од дана закључења уговора о купопродаји), `payDir` (Најбољи предлагач цијене у року од три дана од дана закључења уговора о купопродаји), `secC` (од дана достављања позива Агенције), `leaseC` (приступа закључењу уговора о закупу), `leasePay` (од дана закључења уговора о закупу), `leaseSec` (од дана достављања позива Агенције за закључење уговора о закупу)): the step and the day its time runs from (čl. 48 st. 1: "Са најбољим понуђачем Агенција најкасније у року од пет дана од дана завршетка јавног надметања закључује уговор о купопродаји").
* the search runs once per feature assignment (9, `assignments`), each a threshold grid.
* no gap search: the rulebook does not say that it sets a time for every step; for the sale entrusted to others (čl. 70, 71) it leaves it to the contract, so a gap search would report cases it leaves open on purpose.
* reading: The step is named by the procedure, by who is called and by the day the time runs from. 'Најбољи понуђач' is the winner of the bidding or of the collection of offers; 'најбољи предлагач цијене' is the winner of the direct sale, so čl. 48 st. 2 and čl. 63 st. 2 do not reach them.
* reading: The grounds for losing a deposit (čl. 41 st. 2, 55 st. 2, 86 st. 2) repeat the time whose passing they attach the loss to; they are read as rules on the same time.
* reading: Čl. 48 st. 1 gives the time to the Agency, čl. 41 st. 2 tač. 5 to the winner; both concern the one contract.
* not modelled (unsupported): čl. 55 st. 1, "у року од осам дана од дана окончања поступка јавног отварања понуда враћа се уплаћени депозит": compared with čl. 55 st. 2 tač. 3 the deadlines add up (a date plus several periods): a computed time; read by hand (MH-2953, leads file).
* not modelled (unsupported): čl. 40 st. 1, "износи 10% од почетне цијене продаје предмета": a fixed share of an amount with a ceiling: a computed value.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPuoi41

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom (Službeni glasnik Republike Srpske 91/20). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
    gazette := "Službeni glasnik Republike Srpske 91/20", article }

/-- the step and the day its time runs from (čl. 48 st. 1: "Са најбољим понуђачем Агенција најкасније у року од пет дана од дана завршетка јавног надметања закључује уговор о купопродаји"). -/
inductive StepKind where
  /-- завршетка јавног надметања (čl. 48 st. 1) -/
  | bidC
  /-- пријема обавјештења Агенције о избору најбољег понуђача, приступи закључењу уговора о купопродаји (čl. 62 st. 2) -/
  | offC
  /-- пријема обавјештења Агенције о избору најбољег предлагача (čl. 67 st. 4) -/
  | dirC
  /-- од дана закључења уговора о купопродаји (čl. 48 st. 2) -/
  | pay
  /-- Најбољи предлагач цијене у року од три дана од дана закључења уговора о купопродаји (čl. 68 st. 2) -/
  | payDir
  /-- од дана достављања позива Агенције (čl. 63 st. 5) -/
  | secC
  /-- приступа закључењу уговора о закупу (čl. 94 st. 1) -/
  | leaseC
  /-- од дана закључења уговора о закупу (čl. 94 st. 3) -/
  | leasePay
  /-- од дана достављања позива Агенције за закључење уговора о закупу (čl. 94 st. 7) -/
  | leaseSec
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the step and the day its time runs from (čl. 48 st. 1: "Са најбољим понуђачем Агенција најкасније у року од пет дана од дана завршетка јавног надметања закључује уговор о купопродаји") -/
  step : StepKind
  deriving DecidableEq, Repr

/-- step = bidC -/
def a0 : Features := ⟨.bidC⟩
/-- step = offC -/
def a1 : Features := ⟨.offC⟩
/-- step = dirC -/
def a2 : Features := ⟨.dirC⟩
/-- step = pay -/
def a3 : Features := ⟨.pay⟩
/-- step = payDir -/
def a4 : Features := ⟨.payDir⟩
/-- step = secC -/
def a5 : Features := ⟨.secC⟩
/-- step = leaseC -/
def a6 : Features := ⟨.leaseC⟩
/-- step = leasePay -/
def a7 : Features := ⟨.leasePay⟩
/-- step = leaseSec -/
def a8 : Features := ⟨.leaseSec⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- time for the step. -/
inductive Outcome where
  /-- у року од три дана -/
  | d3
  /-- у року од пет дана -/
  | d5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 48 st. 1, its own conditions: "Са најбољим понуђачем Агенција најкасније у року од пет дана од дана завршетка јавног надметања закључује уговор о купопродаји" -/
def c48_1 : FRule Features Outcome :=
  ⟨"čl. 48 st. 1", [⟨fun f => decide (f.step = .bidC), .always⟩], Outcome.d5⟩
def g48_1 : FRule Features Outcome := c48_1
/-- čl. 41 st. 2 tač. 5, its own conditions: "као проглашени најбољи понуђач не приступи закључењу купопродајног уговора у року од пет дана од дана завршетка јавног надметања" -/
def c41_2_5 : FRule Features Outcome :=
  ⟨"čl. 41 st. 2 tač. 5", [⟨fun f => decide (f.step = .bidC), .always⟩], Outcome.d5⟩
def g41_2_5 : FRule Features Outcome := c41_2_5
/-- čl. 62 st. 2, its own conditions: "Најбољи понуђач позива се да, у року од пет дана од дана пријема обавјештења Агенције о избору најбољег понуђача, приступи закључењу уговора о купопродаји" -/
def c62_2 : FRule Features Outcome :=
  ⟨"čl. 62 st. 2", [⟨fun f => decide (f.step = .offC), .always⟩], Outcome.d5⟩
def g62_2 : FRule Features Outcome := c62_2
/-- čl. 55 st. 2 tač. 1, its own conditions: "као проглашени најбољи понуђач не приступи закључењу купопродајног уговора у року од пет дана од дана пријема обавјештења Агенције о избору најбољег понуђача" -/
def c55_2_1 : FRule Features Outcome :=
  ⟨"čl. 55 st. 2 tač. 1", [⟨fun f => decide (f.step = .offC), .always⟩], Outcome.d5⟩
def g55_2_1 : FRule Features Outcome := c55_2_1
/-- čl. 67 st. 4, its own conditions: "Најбољи предлагач цијене позива се да, у року од три дана од дана пријема обавјештења Агенције о избору најбољег предлагача, приступи закључењу уговора о купопродаји" -/
def c67_4 : FRule Features Outcome :=
  ⟨"čl. 67 st. 4", [⟨fun f => decide (f.step = .dirC), .always⟩], Outcome.d3⟩
def g67_4 : FRule Features Outcome := c67_4
/-- čl. 48 st. 2, its own conditions: "Најбољи понуђач треба да, у року од пет дана од дана закључења уговора о купопродаји, уплати износ купопродајне цијене, умањен за износ уплаћеног депозита на рачун посебних намјена отворен у оквиру Трезорског система пословања" -/
def c48_2 : FRule Features Outcome :=
  ⟨"čl. 48 st. 2", [⟨fun f => decide (f.step = .pay), .always⟩], Outcome.d5⟩
def g48_2 : FRule Features Outcome := c48_2
/-- čl. 41 st. 2 tač. 6, its own conditions: "као проглашени најбољи понуђач не уплати купопродајну цијену умањену за износ уплаћеног депозита у року од пет дана од дана закључења уговора о купопродаји" -/
def c41_2_6 : FRule Features Outcome :=
  ⟨"čl. 41 st. 2 tač. 6", [⟨fun f => decide (f.step = .pay), .always⟩], Outcome.d5⟩
def g41_2_6 : FRule Features Outcome := c41_2_6
/-- čl. 63 st. 2, its own conditions: "Најбољи понуђач треба да у року од пет дана од дана закључења уговора о купопродаји уплати износ купопродајне цијене, умањен за износ уплаћеног депозита на рачун посебних намјена отворен у оквиру Трезорског система пословања" -/
def c63_2 : FRule Features Outcome :=
  ⟨"čl. 63 st. 2", [⟨fun f => decide (f.step = .pay), .always⟩], Outcome.d5⟩
def g63_2 : FRule Features Outcome := c63_2
/-- čl. 55 st. 2 tač. 2, its own conditions: "као проглашени најбољи понуђач не уплати купопродајну цијену умањену за износ уплаћеног депозита у року од пет дана од дана закључења уговора о купопродаји" -/
def c55_2_2 : FRule Features Outcome :=
  ⟨"čl. 55 st. 2 tač. 2", [⟨fun f => decide (f.step = .pay), .always⟩], Outcome.d5⟩
def g55_2_2 : FRule Features Outcome := c55_2_2
/-- čl. 68 st. 2, its own conditions: "Најбољи предлагач цијене у року од три дана од дана закључења уговора о купопродаји уплаћује износ прихваћене купопродајне цијене на рачун посебних намјена отворен у оквиру Трезорског система пословања" -/
def c68_2 : FRule Features Outcome :=
  ⟨"čl. 68 st. 2", [⟨fun f => decide (f.step = .payDir), .always⟩], Outcome.d3⟩
def g68_2 : FRule Features Outcome := c68_2
/-- čl. 63 st. 5, its own conditions: "Уколико другопласирани понуђач не приступи закључењу уговора о купопродаји у року од пет дана од дана достављања позива Агенције, сматра се да је одустао од закључења уговора и не враћа му се уплаћени депозит" -/
def c63_5 : FRule Features Outcome :=
  ⟨"čl. 63 st. 5", [⟨fun f => decide (f.step = .secC), .always⟩], Outcome.d5⟩
def g63_5 : FRule Features Outcome := c63_5
/-- čl. 55 st. 2 tač. 3, its own conditions: "као други најбољи понуђач након одустајања најбољег понуђача не приступи закључењу купопродајног уговора у року од пет дана од дана достављања позива Агенције за закључење уговора о купопродаји" -/
def c55_2_3 : FRule Features Outcome :=
  ⟨"čl. 55 st. 2 tač. 3", [⟨fun f => decide (f.step = .secC), .always⟩], Outcome.d5⟩
def g55_2_3 : FRule Features Outcome := c55_2_3
/-- čl. 94 st. 1, its own conditions: "Најбољи понуђач у року од пет дана од дана пријема обавјештења Агенције о избору најбољег понуђача приступа закључењу уговора о закупу" -/
def c94_1 : FRule Features Outcome :=
  ⟨"čl. 94 st. 1", [⟨fun f => decide (f.step = .leaseC), .always⟩], Outcome.d5⟩
def g94_1 : FRule Features Outcome := c94_1
/-- čl. 94 st. 2, its own conditions: "Ако најбољи понуђач не приступи закључењу уговора о закупу у року од пет дана од дана пријема обавјештења Агенције о избору најбољег понуђача, сматра се да је одустао од закључења уговора о закупу и не враћа му се уплаћени депозит" -/
def c94_2 : FRule Features Outcome :=
  ⟨"čl. 94 st. 2", [⟨fun f => decide (f.step = .leaseC), .always⟩], Outcome.d5⟩
def g94_2 : FRule Features Outcome := c94_2
/-- čl. 86 st. 2 tač. 1, its own conditions: "као проглашени најбољи понуђач не приступи закључењу уговора о закупу у року од пет дана од дана пријема обавјештења Агенције о избору најбољег понуђача" -/
def c86_2_1 : FRule Features Outcome :=
  ⟨"čl. 86 st. 2 tač. 1", [⟨fun f => decide (f.step = .leaseC), .always⟩], Outcome.d5⟩
def g86_2_1 : FRule Features Outcome := c86_2_1
/-- čl. 94 st. 3, its own conditions: "Најбољи понуђач у року од пет дана од дана закључења уговора о закупу уплаћује износ понуђене мјесечне закупнине умањен за износ уплаћеног депозита" -/
def c94_3 : FRule Features Outcome :=
  ⟨"čl. 94 st. 3", [⟨fun f => decide (f.step = .leasePay), .always⟩], Outcome.d5⟩
def g94_3 : FRule Features Outcome := c94_3
/-- čl. 86 st. 2 tač. 2, its own conditions: "као проглашени најбољи понуђач не уплати износ понуђене мјесечне закупнине умањен за износ уплаћеног депозита и износ средстава у висини једне понуђене мјесечне закупнине на име обезбјеђења плаћања потраживања закуподавца према закупцу у року од пет дана од дана закључења уговора о закупу" -/
def c86_2_2 : FRule Features Outcome :=
  ⟨"čl. 86 st. 2 tač. 2", [⟨fun f => decide (f.step = .leasePay), .always⟩], Outcome.d5⟩
def g86_2_2 : FRule Features Outcome := c86_2_2
/-- čl. 94 st. 7, its own conditions: "Уколико другопласирани понуђач не приступи закључењу уговора о закупу у року од пет дана од дана достављања позива Агенције за закључење уговора о закупу, сматра се да је одустао од закључења уговора и не враћа му се уплаћени депозит" -/
def c94_7 : FRule Features Outcome :=
  ⟨"čl. 94 st. 7", [⟨fun f => decide (f.step = .leaseSec), .always⟩], Outcome.d5⟩
def g94_7 : FRule Features Outcome := c94_7
/-- čl. 86 st. 2 tač. 3, its own conditions: "као други најбољи понуђач након одустајања најбољег понуђача не приступи закључењу уговора о закупу у року од пет дана од дана достављања позива Агенције за закључење уговора о закупу" -/
def c86_2_3 : FRule Features Outcome :=
  ⟨"čl. 86 st. 2 tač. 3", [⟨fun f => decide (f.step = .leaseSec), .always⟩], Outcome.d5⟩
def g86_2_3 : FRule Features Outcome := c86_2_3

def rules : List (FRule Features Outcome) :=
  [g48_1, g41_2_5, g62_2, g55_2_1, g67_4, g48_2, g41_2_6, g63_2, g55_2_2, g68_2, g63_5, g55_2_3, g94_1, g94_2, g86_2_1, g94_3, g86_2_2, g94_7, g86_2_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c48_1 : Text.g48_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_2_5 : Text.g41_2_5.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_2_5.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c62_2 : Text.g62_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g62_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c55_2_1 : Text.g55_2_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g55_2_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c67_4 : Text.g67_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g67_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_2 : Text.g48_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_2_6 : Text.g41_2_6.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_2_6.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c63_2 : Text.g63_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g63_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c55_2_2 : Text.g55_2_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g55_2_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c68_2 : Text.g68_2.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g68_2.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c63_5 : Text.g63_5.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g63_5.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c55_2_3 : Text.g55_2_3.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g55_2_3.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_1 : Text.g94_1.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_1.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_2 : Text.g94_2.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_2.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c86_2_1 : Text.g86_2_1.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g86_2_1.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_3 : Text.g94_3.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_3.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c86_2_2 : Text.g86_2_2.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g86_2_2.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_7 : Text.g94_7.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_7.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c86_2_3 : Text.g86_2_3.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g86_2_3.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsPuoi41
