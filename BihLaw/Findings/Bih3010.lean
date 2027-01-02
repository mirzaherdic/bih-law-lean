import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3010: the fee of a member of the Commission for appeals of Srednjobosanski kanton: 100 KM a case (decision 7/26 čl. 8 st. 2) vs at most one and a half pay bases a month (pay law 12/25 čl. 38 st. 1)

Formalized in MH-2090.

Odluka o osnivanju Komisije za drugostepeno upravno rješavanje (7/26, in force 21. 5. 2026):
* čl. 8 st. 2: 'Predsjednik i članovi Komisije za rad u Komisiji imaju pravo na naknadu u neto iznosu od po 100 KM za svakog člana, po
  urađenom predmetu.' St. 4: it is paid 'iz sredstava kantonalnog organa državne službe iz kojeg je član Komisije'.
* čl. 1, 4: the Commission is an expert body of the Government; the Government appoints its members 'posebnim rješenjem'.

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (12/25, in force 4. 12. 2025), čl. 38:
* st. 1: 'Članovi komisija koje se osnivaju na osnovu rješenja Vlade Kantona, odnosno rukovodilaca organa uprave imaju pravo na mjesečnu
  naknadu za rad u komisijama maksimalno do iznosa jedne i po (1,5) osnovice iz člana 5. ovog Zakona.'
* st. 2: a regulation of the Government lays down how the fee is realised, 'a tačan iznos, odnosno visinu naknade za rad svojim aktom
  utvrđuje Vlada Kantona … za svaku pojedinačnu komisiju'.
* st. 3: 'Naknade za rad u komisijama iz stava (1) ovog člana, a koje se finansiraju od uplata fizičkih ili pravnih lica ne ulaze u
  ograničenje iz stava (1) ovog člana.' St. 4 takes two groups of payments back out of st. 3.
* čl. 5 st. 1: the base is set by the yearly law on the execution of the budget; for 2026 its čl. 21 st. 2: 500 KM from 1 July.

Is a fee per case a 'mjesečna naknada' of st. 1? Read here: yes, for what a member gets for one month. St. 3 calls the maximum a limit on
'naknade za rad u komisijama' and lets out only those paid by persons, so the other fees for work in commissions are inside it, however they
are worked out; čl. 47 tač. c fines the head who sets a fee contrary to čl. 25 to 38; and st. 1 would limit nothing if an act could pass it by
counting cases. This is an inference, no clause says it. The other
readings are controls: a fee per case is another thing (`no_collision_if_only_monthly_fees`); only commissions founded by an act called
'rješenje' are meant (`no_collision_if_only_founded_by_rjesenje`); the amount of st. 2 is free of the maximum
(`no_collision_if_amount_free`); the decision tacitly stops at the maximum (`no_collision_if_decision_stops`).

Modelling choices.
* Situation: one member and one calendar month. Conduct: the fee the member's body pays for the work of that month, net and gross, in fening.
* The decision's amount is net; the law does not say what its maximum is. The conflict is proved for both (`conflict_either`); `conflict`
  takes the net one, which leaves the law the most room.
* A right to a fixed amount is the payer's duty to pay that amount, as in BIH-1520.
* Priority: the law is higher in rank, which does not settle (`law_prevails`).
-/

namespace BihLaw.Findings.Bih3010

/-- A member of a commission and one calendar month. -/
structure Month where
  /-- President or member (not the secretary) of the Komisija za drugostepeno upravno rješavanje. -/
  memberOfAppealsCommission : Bool
  /-- Member of a commission set up by the Government or the head of a body, its members named by a 'rješenje' (čl. 38 st. 1). -/
  memberOfOfficialCommission : Bool
  /-- The founding act itself is called 'rješenje'. -/
  foundedByRjesenje : Bool
  /-- A civil servant or employee of a cantonal body (čl. 38 stands in the law's part three, on them). -/
  staff : Bool
  /-- The fee is worked out per case, not per month. -/
  feePerCase : Bool
  /-- The fee is financed by payments of natural or legal persons (čl. 38 st. 3). -/
  paidByPersons : Bool
  /-- One of the two groups of payments of čl. 38 st. 4. -/
  groupOfSt4 : Bool
  /-- The cases completed in the month in which the member took part. -/
  cases : Nat
  /-- The pay base of čl. 5 valid for the month, in fening. -/
  base : Nat
  deriving Repr

/-- The fee paid for the month, in fening. -/
structure Payment where
  net : Nat
  gross : Nat
  net_le_gross : net ≤ gross

/-- What the maximum of čl. 38 st. 1 is compared with. -/
inductive Measure where
  | net
  | gross

def Measure.of : Measure → Payment → Nat
  | .net, p => p.net
  | .gross, p => p.gross

def decisionSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Odluka o osnivanju Komisije za drugostepeno upravno rješavanje",
    gazette := "Službene novine Srednjobosanskog kantona 7/26", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 12/25", article }

/-- Decision čl. 8 st. 2 (quoted above).

Conditions encoded: president or member of the Commission. Compliant: 100 KM net for each completed case. -/
def decision : Norm Month Payment :=
  { source := decisionSource "čl. 8 st. 2"
    enacted := 20260521
    scope := fun m => m.memberOfAppealsCommission = true
    deontic := .duty fun m p => p.net = 10000 * m.cases }

/-- Pay law čl. 38 st. 1 with čl. 5 st. 1 (quoted above).

Conditions encoded: member of a commission set up by the Government or a head; one of the staff of the law's part three. Exception: fees
financed by payments of persons (st. 3), save the groups of st. 4. Compliant: at most one and a half bases for the month. -/
def law (q : Measure) : Norm Month Payment :=
  { source := lawSource "čl. 38 st. 1"
    enacted := 20251204
    scope := fun m => m.memberOfOfficialCommission = true ∧ m.staff = true
    exceptions := [{ source := lawSource "čl. 38 st. 3, 4", holds := fun m => m.paidByPersons = true ∧ m.groupOfSt4 = false }]
    deontic := .duty fun m p => 2 * q.of p ≤ 3 * m.base }

/-- Wherever both govern and the cases at 100 KM pass one and a half bases, they collide, net or gross. -/
theorem collide_of_cases (q : Measure) (m : Month) (ha : decision.applies m) (hb : (law q).applies m)
    (h : 3 * m.base < 20000 * m.cases) : Collide decision (law q) m := by
  refine ⟨ha, hb, fun p ⟨h₁, h₂⟩ => ?_⟩
  have h₁ : p.net = 10000 * m.cases := h₁
  have h₂ : 2 * q.of p ≤ 3 * m.base := h₂
  have h₃ := p.net_le_gross
  cases q with
  | net => have h₂ : 2 * p.net ≤ 3 * m.base := h₂; omega
  | gross => have h₂ : 2 * p.gross ≤ 3 * m.base := h₂; omega

/-- At a base of 500 KM the eighth case of the month passes the maximum; seven cases do not. -/
theorem eighth_case (n : Nat) : 3 * 50000 < 20000 * n ↔ 8 ≤ n := by omega

/-- Witness: October 2026. A civil servant of a cantonal ministry, member of the Commission, took part in eight cases completed that month.
The fee is paid from the funds of the ministry. Base 500 KM. -/
def witness : Month :=
  { memberOfAppealsCommission := true, memberOfOfficialCommission := true, foundedByRjesenje := false, staff := true, feePerCase := true,
    paidByPersons := false, groupOfSt4 := false, cases := 8, base := 50000 }

theorem decision_governs : decision.applies witness := Norm.applies_of_no_exceptions rfl rfl

theorem law_governs (q : Measure) : (law q).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [law, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.1

/-- In the witness the body owes 800 KM net by the decision and may pay no more than 750 KM by the law, net or gross. -/
theorem conflict_either (q : Measure) : GenuineConflict decision (law q) :=
  ⟨witness, collide_of_cases q witness decision_governs (law_governs q) (by decide),
    unsettled_of_rank_ne (by cases q <;> decide) (fun h => h) (fun h => h)⟩

/-- The conflict with the maximum read as net, which leaves the law the most room. -/
theorem conflict : GenuineConflict decision (law .net) := conflict_either _

/-- The law is the norm to apply where they collide: the decision is unlawful there. -/
theorem law_prevails (q : Measure) : Prevails (law q) decision witness :=
  (superior_beats_posterior (a := law q) (b := decision) rfl (by cases q <;> decide) (fun h => h) (fun h => h) (law_governs q) decision_governs).2

/-! ## Controls: the readings not taken -/

/-- Control: čl. 38 st. 1 limits only a fee worked out per month. -/
def lawMonthlyOnly (q : Measure) : Norm Month Payment :=
  { law q with scope := fun m => (law q).scope m ∧ m.feePerCase = false }

theorem no_collision_if_only_monthly_fees (q : Measure) (m : Month) (h : m.feePerCase = true) :
    ¬ Collide decision (lawMonthlyOnly q) m := by
  intro hc
  have h' : m.feePerCase = false := hc.2.1.1.2
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: čl. 38 st. 1 means only commissions whose founding act is called 'rješenje'; this one was founded by an 'odluka'. -/
def lawRjesenjeOnly (q : Measure) : Norm Month Payment :=
  { law q with scope := fun m => (law q).scope m ∧ m.foundedByRjesenje = true }

theorem no_collision_if_only_founded_by_rjesenje (q : Measure) (m : Month) (h : m.foundedByRjesenje = false) :
    ¬ Collide decision (lawRjesenjeOnly q) m := by
  intro hc
  have h' : m.foundedByRjesenje = true := hc.2.1.1.2
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: the amount the Government sets for one commission (čl. 38 st. 2) is free of the maximum: an exception wherever the decision
governs. -/
def lawAmountFree (q : Measure) : Norm Month Payment :=
  { law q with
    exceptions := { source := lawSource "čl. 38 st. 2", holds := fun m => m.memberOfAppealsCommission = true } :: (law q).exceptions }

theorem no_collision_if_amount_free (q : Measure) (m : Month) : ¬ Collide decision (lawAmountFree q) m := fun hc =>
  hc.2.1.2 _ (List.mem_cons_self ..) hc.1.1

/-- Control: the decision tacitly stops at the law's maximum (read as net): 100 KM a case, but no more than one and a half bases. -/
def decisionWithin : Norm Month Payment :=
  { decision with deontic := .duty fun m p => p.net = min (10000 * m.cases) (3 * m.base / 2) }

theorem no_collision_if_decision_stops (m : Month) : ¬ Collide decisionWithin (law .net) m := by
  intro hc
  refine hc.2.2 ⟨min (10000 * m.cases) (3 * m.base / 2), _, Nat.le_refl _⟩ ⟨rfl, ?_⟩
  show 2 * min (10000 * m.cases) (3 * m.base / 2) ≤ 3 * m.base
  omega

end BihLaw.Findings.Bih3010
