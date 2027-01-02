import BihLaw.Defeasible

/-!
# BIH-4494: refund of sick pay to an employer with unpaid health contributions, Kanton Sarajevo: none (Pravilnik 42/24 čl. 8, 25/20 čl. 6 st. 3) vs within 45 days (FBiH Zakon o zdravstvenom osiguranju čl. 56 st. 4)

Formalized in MH-3808.

* Pravilnik 42/24 čl. 8 st. 1: 'Pravno odnosno fizičko lice stiče pravo na refundaciju naknade plaće na teret sredstava Zavoda …, pod uslovom da nema dospjelih a
  neuplaćenih doprinosa za obavezno zdravstveno osiguranje za period za koji podnosi zahtjev.' St. 2: except where it concludes an agreement with the tax administration on
  paying by instalments or later.
* Pravilnik 25/20 čl. 6 st. 3 (illnesses begun before 1. 11. 2024: 42/24 čl. 13): 'Povrat isplaćene naknade plaće vrši se, pod uslovom da poslodavac … nema dospjelih, a
  neuplaćenih doprinosa …'; čl. 14: the institute's money for refunds may be used only under the conditions of the law and the rulebook. No exception for an agreement.
* Law čl. 56 st. 3: the employer works out and pays the compensation also after 42 (or seven) days, on the institute's account. St. 4: 'Kantonalni zavod osiguranja
  obavezan je vratiti isplaćenu naknadu plaće iz stava 3. ovog člana u roku do 45 dana od dana prijema zahtjeva za povrat.' Čl. 45, 61: no compensation is due on certain grounds.

Modelling choices.
* Conduct: the day after receipt on which the institute refunds, or no refund. The rulebooks allow none while the debt stands; the witness's debt stands past day 45.
* The request is complete and the compensation rightly paid; both are conditions of both norms.
* Priority: a federal law and a cantonal bylaw; neither gives way to the other.

Controls.
* `conflict_if_power`: if the rulebook only lets the institute refuse, it still allows what the law forbids.
* `no_collision_if_suspension`: law čl. 87 st. 2 suspends 'dalje korišćenje zdravstvene zaštite' for a payer who owes contributions. If that reached the refund, nothing
  would collide. Its words speak against it: čl. 31 lists 'zdravstvena zaštita' and 'naknada plaća' as two rights.
* `no_collision_if_paid_in_time`: a debt paid within the 45 days leaves room for both.
-/

namespace BihLaw.Findings.Bih4494

/-- An employer's request for the refund of sick pay. -/
structure Request where
  /-- the employer paid the worker compensation due under the law for days after the 42nd (or seventh) (law čl. 56 st. 3) -/
  paidAfterPeriod : Bool
  /-- a complete request was received -/
  received : Bool
  /-- one of the grounds of law čl. 45 on which no compensation is due -/
  rightLost : Bool
  /-- contributions for the period of the request are due and unpaid when it is received -/
  owes : Bool
  /-- the day after receipt on which that debt is paid (not read where nothing is owed) -/
  debtPaidOn : Nat
  /-- an agreement with the tax administration on instalments or deferred payment -/
  agreement : Bool

/-- The day after receipt on which the institute refunds the sum; `none`: it does not. -/
abbrev Act := Option Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 42/24, 45/24", article := article }

def oldRulebook (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Kantona Sarajevo (25/20)"
    gazette := "Službene novine Kantona Sarajevo 25/20", article := article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := article }

/-- No refund on a day before the debt is paid. -/
def NotWhileOwed (r : Request) (a : Act) : Prop := ∀ d, a = some d → r.debtPaidOn ≤ d

/-- Refunded within 45 days of receipt. -/
def InTime (a : Act) : Prop := ∃ d, a = some d ∧ d ≤ 45

/-- Rulebook 42/24 čl. 8 st. 1 (quoted above). Conditions: a request for the refund, contributions of its period due and unpaid. Exception: the agreement of st. 2. -/
def noRefund : Norm Request Act :=
  { source := rulebook "čl. 8 st. 1"
    enacted := 20241101
    scope := fun r => r.paidAfterPeriod = true ∧ r.received = true ∧ r.owes = true
    exceptions := [{ source := rulebook "čl. 8 st. 2", holds := fun r => r.agreement = true }]
    deontic := .duty NotWhileOwed }

/-- Rulebook 25/20 čl. 6 st. 3 (quoted above): the same condition, without the exception. -/
def noRefundOld : Norm Request Act :=
  { source := oldRulebook "čl. 6 st. 3"
    scope := fun r => r.paidAfterPeriod = true ∧ r.received = true ∧ r.owes = true
    deontic := .duty NotWhileOwed }

/-- Law čl. 56 st. 4 with st. 3 (quoted above). Conditions: compensation paid on the institute's account, a request received. Exception: the grounds of čl. 45. -/
def refund : Norm Request Act :=
  { source := law "čl. 56 st. 4"
    enacted := 19980102
    scope := fun r => r.paidAfterPeriod = true ∧ r.received = true
    exceptions := [{ source := law "čl. 45", holds := fun r => r.rightLost = true }]
    deontic := .duty fun _ a => InTime a }

theorem clash {r : Request} (h : 45 < r.debtPaidOn) (a : Act) : ¬ (NotWhileOwed r a ∧ InTime a) := by
  intro ⟨h1, d, hd, h45⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h (Nat.le_trans (h1 d hd) h45))

/-- Witness: an employer paid a worker sick pay from the 43rd day and files a complete request; it owes one month's health contribution of that period, without an
agreement, and pays it only on the 90th day. -/
def witness : Request := ⟨true, true, false, true, 90, false⟩

theorem noRefund_governs : noRefund.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, fun e he => ?_⟩
  simp only [noRefund, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

theorem refund_governs : refund.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  simp only [refund, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

/-- In the witness the law orders the refund by the 45th day; the rulebook gives no right to it before the 90th. -/
theorem conflict : GenuineConflict noRefund refund :=
  ⟨witness, ⟨noRefund_governs, refund_governs, clash (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for an illness begun before 1 November 2024, under 25/20. -/
theorem conflict_old : GenuineConflict noRefundOld refund :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, refund_governs, clash (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rulebook read as a power to refuse. -/
def mayRefuse : Norm Request Act :=
  { noRefund with deontic := .permission fun _ a => a = none }

/-- Control: the power collides too. -/
theorem conflict_if_power : GenuineConflict mayRefuse refund :=
  ⟨witness, ⟨noRefund_governs, refund_governs, none, rfl, fun ⟨_, h, _⟩ => Option.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law's duty with čl. 87 st. 2 read as an exception for every payer who owes contributions. -/
def refundUnlessOwing : Norm Request Act :=
  { refund with exceptions := { source := law "čl. 87 st. 2", holds := fun r => r.owes = true } :: refund.exceptions }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_suspension (r : Request) : ¬ Collide noRefund refundUnlessOwing r :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_cons_self ..) ha.1.2.2

/-- Control: a debt paid by the 45th day leaves room for both. -/
theorem no_collision_if_paid_in_time (r : Request) (h : r.debtPaidOn ≤ 45) : ¬ Collide noRefund refund r :=
  fun ⟨_, _, hc⟩ => hc (some 45) ⟨fun _ hd => Option.some.inj hd ▸ h, 45, rfl, Nat.le_refl _⟩

end BihLaw.Findings.Bih4494
