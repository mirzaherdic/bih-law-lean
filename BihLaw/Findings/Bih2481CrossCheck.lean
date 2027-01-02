import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2481, cross-check (MH-2293)

Second formalization, written and committed before `BihLaw.Findings.Bih2481` and the finding's explanation were opened
(docs/method/cross-check.md). Written from the claim in MH-2293 and the text in `corpus/fbih/`.

**The texts.**

* Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu (7/25, in force 1 February 2025), ZIB:
  * čl. 44 st. 7: "Kratkoročno zaduživanje izdavanjem trezorskih zapisa u iznosu od 120.000.000,00 KM može se realizirati
    s dospijećem u narednoj fiskalnoj godini."
  * čl. 46 st. 1: "Kratkoročni dug nastao zaduženjem radi privremenog finansiranja deficita nastalog iz gotovinskog toka
    otplaćuje se u periodu od jedne godine …". A longest term, which the witness keeps.
  * čl. 50: "U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Budžeta i pravima i obavezama
    korisnika budžetskih sredstava, koje su u suprotnosti s ovim Zakonom, primjenjuju se odredbe ovog Zakona."
* Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (45/25, published 18 June 2025, in force on the
  eighth day, 26 June 2025), ZD:
  * čl. 10 st. 1: "Kratkoročni dug nastao radi finansiranja budžetskog deficita proizašlog iz gotovinskog toka mora se
    otplatiti u fiskalnoj godini u kojoj je zaduženje i nastalo, te ni u kom vremenskom periodu tokom te fiskalne godine ne
    smije preći 15% redovnih prihoda budžeta ostvarenih u prethodnoj fiskalnoj godini."
  * čl. 2 tač. 24: short-term debt is repaid 'u roku kraćem od jedne godine od dana zaduženja'.
  * čl. 19 st. 1: "Odredbe propisa iz člana 12. st. (1), (2) i (4) Zakona su opća ovlaštenja za zaduživanje tokom fiskalne
    godine na osnovu unutrašnjeg duga do propisanog iznosa koje se provodi u skladu sa ovim Zakonom." Čl. 12 st. 1 names the
    law on the execution of the budget.

**Priority.** One legal order, one rank. The conditions cross: ZIB čl. 44 st. 7 covers treasury bills for every purpose,
ZD čl. 10 st. 1 every form of short-term debt for the cash-flow deficit, of cantons and municipalities too. ZD is later.
ZIB čl. 50 puts ZIB first against other laws on the execution of the budget. If it reaches the repayment of debt, the two
rules point opposite ways and the conflict is genuine (`conflict`).

**What that rests on.** No words decide either of these points, so each other reading is proved as a control:
1. čl. 50 speaks of 'način izvršavanja Budžeta' and the rights and duties of budget users. ZIB has borrowing in a chapter
   of its own (IV), apart from execution (III). If čl. 50 does not reach it, the later ZD prevails
   (`settled_if_clause_stops`).
2. ZD čl. 19 st. 1 has the borrowing that the execution law authorises carried out in accordance with ZD. If that subjects
   čl. 44 st. 7 to ZD čl. 10, the permission does not reach cash-flow debt (`not_genuine_if_art19_limits`).
3. čl. 44 st. 7 does not name the cash-flow deficit. Read as being about bills for other purposes, it never meets ZD čl. 10
   (`apart_if_other_purposes`); the 2026 law (6/26 čl. 47 st. 1) keeps 120.000.000 KM of refinancing apart from
   the cash-flow debt 'u skladu sa članom 10' of ZD.
-/

namespace BihLaw.Findings.Bih2481CrossCheck

open BihLaw

/-- Who borrows. -/
inductive Borrower where
  | federation | canton | cityOrMunicipality
  deriving DecidableEq

/-- A short-term debt when it is taken. -/
structure Debt where
  borrower : Borrower
  /-- "izdavanjem trezorskih zapisa" -/
  treasuryBills : Bool
  /-- "radi finansiranja budžetskog deficita proizašlog iz gotovinskog toka" -/
  cashFlowDeficit : Bool
  /-- "kratkoročni dug" (ZD čl. 2 tač. 24) -/
  shortTerm : Bool
  /-- the day the debt arises -/
  taken : Date
  /-- treasury bills due in the next fiscal year, this issue included, in KM -/
  billsDueNextYear : Nat

/-- The day the debt falls due and is repaid. -/
structure Repayment where
  day : Date

def zibSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu"
    gazette := "Službene novine Federacije BiH 7/25", article := "čl. 44 st. 7" }

def zdSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/25", article := "čl. 10 st. 1" }

/-- ZIB čl. 51: the day after 31 January 2025. -/
def zibInForce : Date := ⟨2025, 2, 1⟩

/-- ZD čl. 94: the eighth day after 18 June 2025. -/
def zdInForce : Date := (⟨2025, 6, 18⟩ : Date).addDays 8

theorem zdInForce_eq : zdInForce = ⟨2025, 6, 26⟩ := by decide

/-- ZIB čl. 50, read as reaching the repayment of debt: other laws of the Federation contrary to ZIB. -/
def OtherLaw (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ zibSource.act

/-- ZIB čl. 44 st. 7. Conditions: the Federation borrows short-term, by treasury bills, in the fiscal year 2025 under this
law, within 120.000.000 KM. Allowed: bills due in the next fiscal year, within a year of the issue (ZIB čl. 46 st. 1, ZD
čl. 2 tač. 24). -/
def mayFallDueNextYear : Norm Debt Repayment :=
  { source := zibSource
    enacted := 20250201
    scope := fun s => s.borrower = .federation ∧ s.treasuryBills = true ∧ s.shortTerm = true ∧
      zibInForce ≤ s.taken ∧ s.taken.year = 2025 ∧ s.billsDueNextYear ≤ 120000000
    overrides := OtherLaw
    deontic := .permission fun s c =>
      c.day.year = s.taken.year + 1 ∧ c.day.key < s.taken.key + 10000 }

/-- ZD čl. 10 st. 1. Conditions: a short-term debt for the cash-flow deficit, of the Federation, a canton, a city or a
municipality (čl. 9 st. 1), taken since ZD is in force. Complying: repaid in the fiscal year in which it arose. The ceiling
of 15% is a separate limit and plays no part. -/
def repaySameYear : Norm Debt Repayment :=
  { source := zdSource
    enacted := 20250626
    scope := fun s => s.shortTerm = true ∧ s.cashFlowDeficit = true ∧ zdInForce ≤ s.taken
    deontic := .duty fun s c => c.day.year = s.taken.year }

theorem later : PrevailsBy .posterior repaySameYear mayFallDueNextYear := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [repaySameYear, mayFallDueNextYear, zibSource, zdSource]

theorem clause : PrevailsBy .express mayFallDueNextYear repaySameYear :=
  Or.inr ⟨by simp [mayFallDueNextYear, repaySameYear, OtherLaw, zibSource, zdSource], rfl, rfl⟩

/-- The later law and the clause of čl. 50 point opposite ways. -/
theorem unsettled :
    ¬ Settled mayFallDueNextYear repaySameYear ∧ ¬ Settled repaySameYear mayFallDueNextYear :=
  ⟨fun h => h.2 .posterior later, fun h => h.2 .express clause⟩

/-- On 1 October 2025 the Federation issues treasury bills of 50.000.000 KM for a cash-flow deficit. -/
def witness : Debt :=
  { borrower := .federation, treasuryBills := true, cashFlowDeficit := true, shortTerm := true
    taken := ⟨2025, 10, 1⟩, billsDueNextYear := 50000000 }

theorem witness_bills : mayFallDueNextYear.scope witness :=
  ⟨rfl, rfl, rfl, by decide, rfl, by decide⟩

theorem witness_debt : repaySameYear.scope witness := ⟨rfl, rfl, by decide⟩

/-- The bills fall due on 1 April 2026: ZIB allows it, ZD asks for repayment by 31 December 2025. -/
theorem collide : Collide mayFallDueNextYear repaySameYear witness :=
  ⟨Norm.applies_of_no_exceptions rfl witness_bills, Norm.applies_of_no_exceptions rfl witness_debt,
    ⟨⟨2026, 4, 1⟩⟩, ⟨rfl, by decide⟩, by decide⟩

/-- Witness: on 1 October 2025 the Federation issues treasury bills of 50.000.000 KM, due on 1 April 2026, for a deficit from
the cash flow. They are short-term bills of the Federation within the amount of ZIB čl. 44 st. 7, and short-term debt for
the cash-flow deficit taken after ZD entered into force. Rests on čl. 50 reaching the repayment of debt and on čl. 19 st. 1
of ZD not limiting čl. 44 st. 7. -/
theorem conflict : GenuineConflict mayFallDueNextYear repaySameYear :=
  ⟨witness, collide, unsettled⟩

/-! ## The other readings -/

/-- ZIB čl. 44 st. 7 is not narrower: it also covers bills issued for another purpose. -/
theorem bills_not_special : ¬ MoreSpecific mayFallDueNextYear repaySameYear :=
  not_moreSpecific_of (t := { witness with cashFlowDeficit := false })
    ⟨rfl, rfl, rfl, by decide, rfl, by decide⟩ (by simp [repaySameYear])

/-- ZD čl. 10 st. 1 is not narrower: it also covers loans. -/
theorem debt_not_special : ¬ MoreSpecific repaySameYear mayFallDueNextYear :=
  not_moreSpecific_of (t := { witness with treasuryBills := false })
    ⟨rfl, rfl, by decide⟩ (by simp [mayFallDueNextYear])

/-- Reading 1: čl. 50 does not reach the repayment of debt. -/
def withoutClause : Norm Debt Repayment :=
  { mayFallDueNextYear with overrides := fun _ => False }

/-- Control: then the later debt law prevails and nothing is left open. -/
theorem settled_if_clause_stops : Settled repaySameYear withoutClause := by
  refine ⟨⟨.posterior, rfl, later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact bills_not_special hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by simp [repaySameYear, withoutClause, mayFallDueNextYear])
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [repaySameYear, withoutClause, mayFallDueNextYear, zibSource, zdSource, Rank.Above])
    · exact absurd h (by simp [withoutClause, mayFallDueNextYear, zibSource])
    · exact h

/-- Reading 2: ZD čl. 19 st. 1, since ZD is in force, has the borrowing authorised by the execution law carried out under ZD,
so cash-flow debt keeps the term of its čl. 10. -/
def limitedByArt19 : Norm Debt Repayment :=
  { mayFallDueNextYear with
    exceptions := [{ source := { zdSource with article := "čl. 19 st. 1" }
                     holds := fun s => s.cashFlowDeficit = true ∧ zdInForce ≤ s.taken }] }

/-- Control: then nothing collides. -/
theorem not_genuine_if_art19_limits : ¬ GenuineConflict limitedByArt19 repaySameYear := by
  intro ⟨s, h⟩
  have hd : limitedByArt19.Defeated s :=
    ⟨_, List.mem_singleton.2 rfl, ⟨h.1.2.1.1.2.1, h.1.2.1.1.2.2⟩⟩
  exact not_genuine_of_defeated (Or.inl hd) h

/-- On reading 2 the permission still has cases of its own: bills for another purpose. -/
theorem art19_leaves_cases : limitedByArt19.applies { witness with cashFlowDeficit := false } := by
  refine ⟨⟨rfl, rfl, rfl, by decide, rfl, by decide⟩, ?_⟩
  intro e he h
  rw [List.mem_singleton.1 he] at h
  exact absurd h.1 (by decide)

/-- Reading 3: čl. 44 st. 7 is about bills for other purposes than the cash-flow deficit. -/
def otherPurposes : Norm Debt Repayment :=
  { mayFallDueNextYear with
    scope := fun s => mayFallDueNextYear.scope s ∧ s.cashFlowDeficit = false }

/-- Control: then no debt falls under both. -/
theorem apart_if_other_purposes : ¬ GenuineConflict otherPurposes repaySameYear := by
  intro ⟨s, h⟩
  have h1 := h.1.1.1.2
  have h2 := h.1.2.1.1.2.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih2481CrossCheck
