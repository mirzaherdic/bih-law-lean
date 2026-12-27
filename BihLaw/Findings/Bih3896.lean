import BihLaw.Defeasible

/-!
# BIH-3896: profit used to increase the capital (FBiH Zakon o privrednim društvima čl. 152, 153) and the increase from own funds only from the reserve fund (čl. 154 st. 1, čl. 144 st. 1): settled

Formalized in MH-84. Službene novine Federacije BiH 81/15, 75/21.

* čl. 152, headed 'Povećanje iz vlastitih sredstava': 'Nakon usvajanja godišnjeg finansijskog izvještaja potvrđenim sa izvještajem revizije i izvršenog obaveznog izdvajanja u fond rezervi, skupština može donijeti odluku da dio dobiti koristi za povećanje osnovnog kapitala.'
* čl. 153: 'Odluka iz člana 152. ovog zakona obavezno sadrži iznos povećanja osnovnog kapitala i određenje da li se povećanje vrši povećanjem nominalne vrijednosti dionica ili emisijom novih dionica.'
* čl. 154 st. 1, headed 'Povećanje osnovnog kapitala iz vlastitih sredstava iz fonda rezervi': 'Povećanje osnovnog kapitala iz vlastitih sredstava može se vršiti samo iz fonda rezervi, za iznos iznad obavezne visine fonda rezervi utvrđene odredbama ovog zakona.'
* čl. 144 st. 1: 'Povećanje osnovnog kapitala povećanjem nominalne vrijednosti emitovanih dionica može se vršiti samo na teret fonda rezervi i to za iznos iznad obavezne visine fonda rezervi utvrđene odredbama ovog zakona.'

**Why settled.** By its heading čl. 152 is a rule on own funds, so every case of it is a case of čl. 154 st. 1. If čl. 154 prevailed, the meeting could never use what čl. 152 gives it. Čl. 154 keeps the reserve fund and every other own source. Čl. 152 is the narrower rule of
the same act and prevails (`settled`; `docs/method/conflicts.md`, "A ban and a permission for one of its cases"). The same holds for čl. 144 st. 1: čl. 153 names, for the decision on profit, the increase of the nominal value itself (`settled_nominal`). An inference from the act's structure, not a clause.

**Readings not taken** (controls): equal cases (`conflict_if_same_cases`); čl. 152 with both ways of čl. 153 compared whole with čl. 144 st. 1 (`conflict_if_ways_compared_whole`: then the conditions cross).
-/

namespace BihLaw.Findings.Bih3896

open BihLaw

/-- Where the money comes from. -/
inductive Funds where
  /-- 'dio dobiti' of the year -/
  | yearProfit
  /-- 'fond rezervi' -/
  | reserveFund
  /-- any other own source, for example profit left undivided from earlier years -/
  | other
  deriving DecidableEq, Repr

/-- The two ways of čl. 153. -/
inductive Way where
  | nominalValue
  | newShares
  deriving DecidableEq, Repr

/-- An increase of a joint-stock company's capital from its own funds, on which the general meeting is to decide. Amounts in KM. -/
structure Increase where
  funds : Funds
  way : Way
  amount : Nat
  /-- the year's profit left after the compulsory allocation -/
  profitLeft : Nat
  /-- what the reserve fund holds above its compulsory level (čl. 180 st. 3) -/
  reserveAbove : Nat
  /-- the annual accounts, confirmed by the audit report, were adopted -/
  accountsAdopted : Bool
  /-- the compulsory allocation to the reserve fund was made -/
  allocationMade : Bool
  deriving Repr

/-- The conduct: whether the meeting decides the increase. -/
abbrev Decided := Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article := article }

/-- The conditions of čl. 152: part of the year's profit, accounts adopted, allocation made. -/
def FromProfit (s : Increase) : Prop :=
  s.funds = .yearProfit ∧ s.accountsAdopted = true ∧ s.allocationMade = true ∧ s.amount ≤ s.profitLeft

/-- What čl. 154 st. 1 and čl. 144 st. 1 both ask of an increase that is decided. -/
def OnlyReserve (s : Increase) (decided : Decided) : Prop :=
  decided = true → s.funds = .reserveFund ∧ s.amount ≤ s.reserveAbove

/-- Čl. 152 (quoted above). -/
def profit : Norm Increase Decided :=
  { source := src "čl. 152", enacted := 20151022, scope := FromProfit, deontic := .permission fun _ decided => decided = true }

/-- Čl. 152 with the first way of čl. 153: profit used by raising the nominal value. -/
def profitNominal : Norm Increase Decided :=
  { source := src "čl. 152, čl. 153", enacted := 20151022, scope := fun s => FromProfit s ∧ s.way = .nominalValue, deontic := .permission fun _ decided => decided = true }

/-- Čl. 154 st. 1 (quoted above): every increase from own funds. -/
def reserveOnly : Norm Increase Decided :=
  { source := src "čl. 154 st. 1", enacted := 20151022, scope := fun _ => True, deontic := .duty OnlyReserve }

/-- Čl. 144 st. 1 (quoted above): every increase by a higher nominal value. -/
def nominalReserveOnly : Norm Increase Decided :=
  { source := src "čl. 144 st. 1", enacted := 20151022, scope := fun s => s.way = .nominalValue, deontic := .duty OnlyReserve }

/-- Profit left undivided from earlier years: outside čl. 152, inside čl. 154 st. 1 and čl. 144 st. 1. -/
def earlierProfit : Increase :=
  { funds := .other, way := .nominalValue, amount := 200000, profitLeft := 0, reserveAbove := 0, accountsAdopted := true, allocationMade := true }

theorem earlierProfit_outside : ¬ FromProfit earlierProfit := fun h => Funds.noConfusion h.1

/-- Čl. 152 is strictly narrower than čl. 154 st. 1 and prevails. -/
theorem settled : Settled profit reserveOnly :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, earlierProfit, trivial, earlierProfit_outside⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The case čl. 153 names, profit used by raising the nominal value, is strictly narrower than čl. 144 st. 1 and prevails. -/
theorem settled_nominal : Settled profitNominal nominalReserveOnly :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, earlierProfit, rfl, fun h => earlierProfit_outside h.1⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- 200.000 KM of a profit of 500.000 KM used to raise the nominal value; the reserve fund stands exactly at its compulsory level. -/
def witness : Increase :=
  { funds := .yearProfit, way := .nominalValue, amount := 200000, profitLeft := 500000, reserveAbove := 0, accountsAdopted := true, allocationMade := true }

theorem witness_fromProfit : FromProfit witness := ⟨rfl, rfl, rfl, by decide⟩

theorem witness_forbidden : ¬ OnlyReserve witness true := fun h => Funds.noConfusion (h rfl).1

/-- The words do collide; the priority rule decides. -/
theorem literal_collision : Collide profit reserveOnly witness :=
  ⟨Norm.applies_of_no_exceptions rfl witness_fromProfit, Norm.applies_of_no_exceptions rfl trivial, true, rfl, witness_forbidden⟩

/-- The reading not taken: čl. 154 st. 1 speaks of exactly the cases of čl. 152. -/
def reserveOnlySameCases : Norm Increase Decided := { reserveOnly with scope := FromProfit }

theorem conflict_if_same_cases : GenuineConflict profit reserveOnlySameCases :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_fromProfit, Norm.applies_of_no_exceptions rfl witness_fromProfit, true, rfl, witness_forbidden⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: čl. 152 with both ways of čl. 153 is compared whole with čl. 144 st. 1. Then an increase from profit by new shares is outside čl. 144, and the conditions cross. -/
theorem conflict_if_ways_compared_whole : GenuineConflict profit nominalReserveOnly :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_fromProfit, Norm.applies_of_no_exceptions rfl rfl, true, rfl, witness_forbidden⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with way := .newShares }) witness_fromProfit (fun h => Way.noConfusion h))
      (not_moreSpecific_of (t := earlierProfit) rfl earlierProfit_outside)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3896
