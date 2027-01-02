import BihLaw.Defeasible

/-!
# BIH-4382, second formalization (MH-3966)

Written from the claim and the articles alone. In Tuzlanski kanton the permanent allowance is 16 % of the average pay (čl. 14 st. 1), with
30 % of it for each incapable member or child at school (st. 2). The FBiH law fixes it as the difference between the household's income
and the lowest income held sufficient (čl. 25), a sum the canton sets (čl. 27 st. 1; cantonal law čl. 13).

The doubt: čl. 27 st. 1 has the canton set 'iznosi stalne novčane pomoći'. Read as the amount of the allowance itself, and not only the
figure čl. 25 needs, the federal law gives way to the canton's 16 % (`settled_if_canton_sets_amount`). Not taken: čl. 25 says what the canton's figure is for and would
else order nothing, and čl. 19 st. 2 leaves amounts to the canton only 'ukoliko to nije uređeno ovim zakonom'. An inference, no clause.
-/

namespace BihLaw.Findings.Bih4382CrossCheck

/-- A household that asks for the permanent allowance. Sums in fening a month. -/
structure Situation where
  /-- Average net pay in the canton in the previous year (cantonal law čl. 7). -/
  averagePay : Nat
  members : Nat
  /-- Members incapable of work, or children in regular schooling, beside the beneficiary (cantonal čl. 14 st. 2). -/
  dependants : Nat
  /-- A member is a person with a disability: the limit is 12 % and not 7 % (cantonal čl. 13 st. 2). -/
  disabledMember : Bool
  /-- All income of the members together. -/
  income : Nat
  /-- FBiH čl. 22 st. 1 tač. 1, čl. 23. -/
  incapableOfWork : Bool
  /-- No relative bound and able to support them (FBiH čl. 22 st. 1 tač. 3). -/
  noSupporter : Bool
  /-- A citizen of BiH, not convicted of the offences of FBiH čl. 7 st. 1, without the same right elsewhere (čl. 7 st. 1, 2, 4). -/
  notBarred : Bool
  /-- Residence, or stay for the last six months, in the municipality (FBiH čl. 22 st. 2; cantonal čl. 6 st. 2). -/
  resident : Bool
  /-- Placed in another family or an institution at the cost of the cantonal budget (cantonal čl. 12 st. 2). -/
  placedAtCantonsCost : Bool
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- 'Ukupna primanja po jednom članu domaćinstva mjesečno ne prelaze 7% prosječne plaće' (cantonal čl. 13 st. 1; 12 % in st. 2), for the
whole household: the lowest income held sufficient. -/
def sufficient (s : Situation) : Nat :=
  s.members * ((if s.disabledMember then 12 else 7) * s.averagePay / 100)

/-- The conditions of FBiH čl. 22 and 7, which cantonal čl. 6 st. 1 and 11 take over ('pod uslovima utvrđenim Federalnim zakonom i ovim
zakonom'). -/
def Entitled (s : Situation) : Prop :=
  s.incapableOfWork = true ∧ s.income ≤ sufficient s ∧ s.noSupporter = true ∧ s.notBarred = true ∧ s.resident = true

/-- Čl. 14 st. 1: "Stalna novčana pomoć utvrđuje se u mjesečnom iznosu u visini od 16% od prosječne plaće." St. 2: a supplement of 30 % of it
for each incapable member or child at school. -/
def cantonalAmount (s : Situation) : Nat :=
  16 * s.averagePay / 100 + s.dependants * (30 * (16 * s.averagePay / 100) / 100)

def cantonal : Norm Situation Nat :=
  { source := cantonSource "čl. 14 st. 1"
    scope := Entitled
    exceptions := [{ source := cantonSource "čl. 12 st. 2", holds := fun s => s.placedAtCantonsCost = true }]
    deontic := .duty fun s c => c = cantonalAmount s }

/-- Čl. 25: "Stalna novčana pomoć utvrđuje se u mjesečnom iznosu u visini razlike svih prihoda članova domaćinstva i iznosa najnižeg primanja
domaćinstva koji se smatra dovoljnim za izdržavanje, u smislu člana 27. ovog zakona." Exception: čl. 27 st. 2 has the canton set more favourable
amounts for persons with disabilities (added after the comparison with the first module). -/
def federal : Norm Situation Nat :=
  { source := federalSource "čl. 25"
    scope := Entitled
    exceptions := [{ source := federalSource "čl. 27 st. 2", holds := fun s => s.disabledMember = true }]
    deontic := .duty fun s c => c = sufficient s - s.income }

/-- Six persons without income, five of them children at school or incapable of work; average pay 1.500 KM. The canton's limit for them is
630 KM, so čl. 25 gives 630 KM; čl. 14 gives 240 KM and five supplements of 72 KM, 600 KM in all. The supplement is counted, so that the
canton's lower sum does not come from leaving it out. -/
def witness : Situation :=
  { averagePay := 150000, members := 6, dependants := 5, disabledMember := false, income := 0, incapableOfWork := true
    noSupporter := true, notBarred := true, resident := true, placedAtCantonsCost := false }

theorem entitled_witness : Entitled witness := by
  refine ⟨rfl, ?_, rfl, rfl, rfl⟩
  decide

theorem cantonal_applies : cantonal.applies witness := by
  refine ⟨entitled_witness, ?_⟩
  intro e he
  simp only [cantonal, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => nomatch h

theorem federal_applies : federal.applies witness := by
  refine ⟨entitled_witness, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => nomatch h

theorem amounts : cantonalAmount witness = 60000 ∧ sufficient witness - witness.income = 63000 := by decide

theorem collide : Collide cantonal federal witness := by
  refine ⟨cantonal_applies, federal_applies, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c = cantonalAmount witness := h1
  have h2' : c = sufficient witness - witness.income := h2
  rw [amounts.1] at h1'
  rw [amounts.2] at h2'
  omega

/-- **BIH-4382.** The same household is owed 600 KM under the cantonal law and 630 KM under the federal one. Two legal orders; neither
article gives way in its own words. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The first module's witness, added after the comparison: a person alone, average pay 1.300 KM, income 65 KM. -/
def alone : Situation := { witness with averagePay := 130000, members := 1, dependants := 0, income := 6500 }

/-- It is a case here too: 208 KM under the cantonal law, 26 KM under the federal one. -/
theorem alone_is_a_case : Entitled alone ∧ cantonalAmount alone = 20800 ∧ sufficient alone - alone.income = 2600 := by
  refine ⟨⟨rfl, ?_, rfl, rfl, rfl⟩, ?_, ?_⟩ <;> decide

/-- Control: čl. 25 as a minimum the canton may raise. The pair still collides: in the witness the canton gives less. -/
def federalMinimum : Norm Situation Nat :=
  { federal with deontic := .duty fun s c => sufficient s - s.income ≤ c }

theorem conflict_if_minimum : GenuineConflict cantonal federalMinimum := by
  refine ⟨witness, ⟨cantonal_applies, federal_applies, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1' : c = cantonalAmount witness := h1
  have h2' : sufficient witness - witness.income ≤ c := h2
  rw [amounts.1] at h1'
  rw [amounts.2] at h2'
  omega

/-- The other reading: čl. 27 st. 1, "Propisom kantona utvrđuju se iznosi stalne novčane pomoći …", leaves the amount itself to the canton, so
that čl. 25 gives way to a cantonal rule on it. -/
def federalYielding : Norm Situation Nat :=
  { federal with yields := fun src => src.jurisdiction = .canton "Tuzlanski" }

/-- On that reading the 16 % prevails by the federal law's own words, and there is no conflict. -/
theorem settled_if_canton_sets_amount : Settled cantonal federalYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by decide : ¬ (Jurisdiction.fbih = .canton "Tuzlanski"))
  | posterior => exact absurd hp.1 (by decide : ¬ (Jurisdiction.fbih = .canton "Tuzlanski"))
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (by decide : ¬ (Jurisdiction.fbih = .canton "Tuzlanski"))
    · exact absurd h.1 (by decide : ¬ (Jurisdiction.fbih = .state))
    · exact h

theorem no_conflict_if_canton_sets_amount : ¬ GenuineConflict cantonal federalYielding :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_canton_sets_amount) h

end BihLaw.Findings.Bih4382CrossCheck
