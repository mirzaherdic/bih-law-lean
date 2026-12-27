import BihLaw.Defeasible

/-!
# BIH-3692, blind cross-check (MH-2554)

Independent second formalization, from the claim and the corpus text only (Brčko, Zakon o stečaju). The court stops pre-bankruptcy
because its reason is gone (čl. 42 st. 1 tač. a). Čl. 42 st. 3 and čl. 103 st. 4 then have it open bankruptcy by the same act; čl. 6 st. 1
and čl. 102 st. 6 let bankruptcy be opened only where a reason for bankruptcy exists, and a recovered debtor has none.
-/

namespace BihLaw.Findings.Bih3692CrossCheck

def zs (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o stečaju"
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)"
    article }

/-- Why the court stops pre-bankruptcy (čl. 42 st. 1). -/
inductive StopGround where
  /-- tač. a: 'ako utvrdi da više ne postoji razlog za otvaranje predstečajnog postupka' -/
  | reasonGone
  /-- tač. f: 'ako dužnik ispuni sve obaveze prema povjeriocima do ročišta za glasanje' -/
  | allPaid
  /-- the other items (claims too high or disputed, breach of čl. 52, wages late, time run out, other cases of the law) -/
  | other
  deriving DecidableEq

/-- A court deciding on a debtor over whom these proceedings may be conducted (čl. 4), no consent of a government being needed. -/
structure Situation where
  /-- pre-bankruptcy was opened and is now being stopped, on this ground; `none`: no such proceedings, a petition for bankruptcy only -/
  stops : Option StopGround
  /-- 'nije u stanju da izvršava svoje dospjele i potraživane obaveze plaćanja' (čl. 6 st. 3) -/
  cannotPayDue : Bool
  /-- days without a break in which due money debts are not paid (čl. 6 st. 5 tač. a; also the delay of čl. 5 st. 2) -/
  daysInArrears : Nat
  /-- days without a break for which the account is blocked (čl. 6 st. 5 tač. b) -/
  daysBlocked : Nat
  /-- by the plan of due dates the debtor will be unable to pay in the next 12 months (čl. 5 st. 2, čl. 6 st. 6) -/
  unableWithinYear : Bool
  /-- čl. 6 st. 2 tač. c, st. 9 -/
  planNotFollowed : Bool
  /-- čl. 6 st. 2 tač. d -/
  planByFraud : Bool

/-- The reason for pre-bankruptcy (čl. 5 st. 2): 'neće biti u stanju da izmiri … u narednih 12 mjeseci i ako dužnik kasni … do 60 dana'. -/
def PreReason (s : Situation) : Prop :=
  s.unableWithinYear = true ∧ 0 < s.daysInArrears ∧ s.daysInArrears ≤ 60

/-- 'Platežna nesposobnost' (čl. 6 st. 3 and 5). -/
def Insolvent (s : Situation) : Prop :=
  s.cannotPayDue = true ∨ 60 ≤ s.daysInArrears ∨ 60 ≤ s.daysBlocked

/-- 'Stečajni razlog': the four of čl. 6 st. 2, with st. 6 and 8. -/
def BankruptcyReason (s : Situation) : Prop :=
  Insolvent s ∨ s.unableWithinYear = true ∨ s.planNotFollowed = true ∨ s.planByFraud = true

/-- What the court does about bankruptcy in this decision. -/
inductive Decision where
  | opens
  | doesNotOpen
  deriving DecidableEq

/-- Čl. 103 st. 4, last words: 'osim ako se predstečajni postupak obustavlja zato što je dužnik ispunio sve obaveze prema povjeriocima'. -/
def allPaidException : Exception Situation where
  source := zs "čl. 103 st. 4"
  holds s := s.stops = some .allPaid

/-- Čl. 42 st. 3: 'U slučajevima iz stava 1 ovog člana, sud će po službenoj dužnosti postupiti u skladu s članom 103 stavom 4 ovog
zakona'; čl. 103 st. 4: 'Ako je otvoren predstečajni postupak koji je završen bez uspjeha, rješenje o otvaranju stečajnog postupka bez
provođenja prethodnog postupka sud donosi istovremeno s rješenjem o obustavi predstečajnog postupka'. 'Bez uspjeha' is read with
čl. 42 st. 3, which sends every case of st. 1 here, tač. a among them: a stop is an end without success unless the exception applies. -/
def openWithStop : Norm Situation Decision where
  source := zs "čl. 42 st. 1 tač. a, st. 3; čl. 103 st. 4"
  scope s := s.stops.isSome = true ∧ (s.stops = some .reasonGone → ¬ PreReason s)
  exceptions := [allPaidException]
  deontic := .duty (fun _ d => d = .opens)

/-- Čl. 6 st. 1: 'Stečajni postupak može se otvoriti ako sud utvrdi postojanje stečajnog razloga'; čl. 102 st. 6: 'otvara stečajni postupak
… ako postoji stečajni razlog'. Without a reason the court may not open bankruptcy, on whatever way it comes to decide. -/
def noReasonNoBankruptcy : Norm Situation Decision where
  source := zs "čl. 6 st. 1; čl. 102 st. 6"
  scope s := ¬ BankruptcyReason s
  deontic := .duty (fun _ d => d = .doesNotOpen)

/-- A company entered pre-bankruptcy because it would not be able to pay within the year. A new contract and a loan have changed that: it
pays every debt as it falls due and will go on doing so. Its long-term debts are not paid off, so the exception is not met. -/
def witness : Situation :=
  { stops := some .reasonGone, cannotPayDue := false, daysInArrears := 0, daysBlocked := 0, unableWithinYear := false
    planNotFollowed := false, planByFraud := false }

/-- The reason for pre-bankruptcy is gone because things got worse: ninety days in arrears. Čl. 103 st. 4 alone. -/
def worse : Situation := { witness with cannotPayDue := true, daysInArrears := 90, unableWithinYear := true }

/-- A creditor's petition against a solvent debtor, no pre-bankruptcy. Čl. 6 alone. -/
def petition : Situation := { witness with stops := none }

theorem open_witness : openWithStop.applies witness := by
  constructor <;> simp [openWithStop, allPaidException, witness, PreReason]

theorem noReason_witness : noReasonNoBankruptcy.applies witness := by
  constructor <;> simp [noReasonNoBankruptcy, BankruptcyReason, Insolvent, witness]

theorem open_worse : openWithStop.scope worse := by simp [openWithStop, worse, witness, PreReason]

theorem reason_worse : ¬ noReasonNoBankruptcy.scope worse := by
  simp [noReasonNoBankruptcy, BankruptcyReason, Insolvent, worse, witness]

theorem noReason_petition : noReasonNoBankruptcy.scope petition := by
  simp [noReasonNoBankruptcy, BankruptcyReason, Insolvent, petition, witness]

/-- The recovered debtor: čl. 42 st. 3 with čl. 103 st. 4 has the court open bankruptcy together with the stop, čl. 6 st. 1 forbids it.
The conditions cross: a stop can meet an insolvent debtor (`worse`), and čl. 6 governs petitions without any pre-bankruptcy. -/
theorem conflict : GenuineConflict openWithStop noReasonNoBankruptcy := by
  refine ⟨witness, ⟨open_witness, noReason_witness, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of open_worse reason_worse)
    (not_moreSpecific_of noReason_petition (by simp [openWithStop, petition]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro d ⟨h1, h2⟩
  exact absurd (h1.symm.trans h2) (by decide)

/-! ## Controls: the readings not taken -/

/-- Čl. 103 st. 4 for ends 'bez uspjeha' in the narrow sense, where a debtor's recovery would be a success. -/
def openOnlyWithoutRecovery : Norm Situation Decision :=
  { openWithStop with
    exceptions := [allPaidException, { source := zs "čl. 103 st. 4 ('bez uspjeha')", holds := fun s => s.stops = some .reasonGone ∧ ¬ BankruptcyReason s }] }

/-- Control: on that reading nothing collides where the stop rests on tač. a. It is not taken: čl. 42 st. 3 names all cases of st. 1, and
payment of all debts, the clearest success, needed an exception of its own. -/
theorem no_collision_if_recovery_is_success (s : Situation) (h : s.stops = some .reasonGone) :
    ¬ Collide openOnlyWithoutRecovery noReasonNoBankruptcy s := by
  intro hc
  refine Norm.not_applies_of_defeated (n := openOnlyWithoutRecovery) ?_ hc.1
  exact ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h, hc.2.1.1⟩

/-- Čl. 6 st. 1 as one rule for every decision on bankruptcy, the missing reason moved from its conditions into what it orders. -/
def generalLimit : Norm Situation Decision :=
  { noReasonNoBankruptcy with
    scope := fun _ => True
    deontic := .duty (fun s d => d = .opens → BankruptcyReason s) }

/-- Control: written so, čl. 103 st. 4 is strictly narrower and would prevail. Not taken: the reason is a fact the court finds in the case
('ako sud utvrdi postojanje'), so a condition; čl. 103 st. 4 drops only the 'prethodni postupak', while st. 1 of the same article,
where the reasons need not be examined, says so ('bez istraživanja razloga'). -/
theorem settled_if_general_limit : Settled openWithStop generalLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, petition, trivial, by simp [openWithStop, petition]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: where a reason for bankruptcy exists, nothing collides. -/
theorem no_collision_with_reason (s : Situation) (h : BankruptcyReason s) : ¬ Collide openWithStop noReasonNoBankruptcy s :=
  fun hc => hc.2.1.1 h

end BihLaw.Findings.Bih3692CrossCheck
