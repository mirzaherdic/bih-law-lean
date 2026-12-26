import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2481: treasury bills of the Federation issued in 2025 for the cash-flow deficit and due in 2026

Formalized in MH-1860.

"E": Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu (Službene novine Federacije BiH 7/25), in force 1. 2. 2025:
* čl. 44 st. 7: 'Kratkoročno zaduživanje izdavanjem trezorskih zapisa u iznosu od 120.000.000,00 KM može se realizirati s dospijećem u narednoj
  fiskalnoj godini.'
* čl. 46 st. 1: 'Kratkoročni dug nastao zaduženjem radi privremenog finansiranja deficita nastalog iz gotovinskog toka otplaćuje se u periodu od
  jedne godine …'
* čl. 50: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Budžeta i pravima i obavezama korisnika budžetskih sredstava,
  koje su u suprotnosti s ovim Zakonom, primjenjuju se odredbe ovog Zakona.'
* čl. 51: applied 'za fiskalnu 2025. godinu'.

"D": Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (45/25), in force 26. 6. 2025 (čl. 94: 'osmog dana od dana
objavljivanja'; published 18. 6. 2025):
* čl. 10 st. 1: 'Kratkoročni dug nastao radi finansiranja budžetskog deficita proizašlog iz gotovinskog toka mora se otplatiti u fiskalnoj godini u
  kojoj je zaduženje i nastalo …'
* čl. 2 tač. 24: 'Kratkoročni dug je dug koji se otplaćuje u roku kraćem od jedne godine od dana zaduženja.' Tač. 47: borrowing includes issuing
  securities. Čl. 1 st. 1: the law binds the Federation, cantons, cities, municipalities and others.
* čl. 90 st. 3: borrowing begun and not finished before D goes on under D. No article spares debt of the fiscal year 2025.

**The purpose.** Čl. 44 st. 7 of E names none, so it covers bills for the cash-flow deficit, and čl. 46 st. 1 confirms that such debt may run past the end of
the year. If čl. 44 st. 7 spoke only of bills that refinance older debt, D čl. 10 st. 1 would not reach them (`apart_if_refinancing_only`).
Čl. 46 st. 1 is not the colliding norm: it is a ceiling of its own, and debt repaid by 31 December meets both.

**Priority.** E alone has a clause on contrary laws; D is the later law and has none (čl. 14 st. 3 concerns health laws; čl. 91 st. 1, the order to align
other rules within 180 days, is no such clause). They point opposite ways, as in BIH-1600 (`docs/method/conflicts.md`, "Two laws that each claim
priority": where only the earlier law has a clause, a later law without one stays a finding). If the clause does not reach a later law, the answer
turns on the scope of čl. 44 st. 7: read with čl. 46 st. 1, as the rule for cash-flow bills, it is the narrower rule and the pair stays open
(`conflict_without_clause`); read for bills of any purpose, it is not, and D prevails (`settled_if_no_clause_and_any_purpose`).

Situation: one short-term borrowing. Conduct: the day on which it falls due and is repaid. Buying the bills back early is not modelled: E allows
them to stay out until the due day, and D does not.
-/

namespace BihLaw.Findings.Bih2481

open BihLaw

inductive Borrower where
  | federation
  | canton
  | cityOrMunicipality
  deriving DecidableEq, Repr

inductive Purpose where
  /-- 'Deficit proizašao iz gotovinskog toka' (D čl. 2 tač. 3) -/
  | cashFlowDeficit
  | refinancing
  | other
  deriving DecidableEq, Repr

/-- A short-term borrowing. -/
structure Borrowing where
  borrower : Borrower
  treasuryBills : Bool
  purpose : Purpose
  /-- the day on which the debt arose -/
  day : Date
  /-- all such bills of the fiscal year with this issue, KM -/
  total : Nat

def eAct : String := "Zakon o izvršavanju Budžeta Federacije Bosne i Hercegovine za 2025. godinu"
def dAct : String := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"

/-- Repaid in less than one year from the day of borrowing (D čl. 2 tač. 24). -/
def ShortTerm (b : Borrowing) (due : Date) : Prop := due.Valid ∧ b.day ≤ due ∧ due.key < b.day.key + 10000

/-- E čl. 44 st. 7 with čl. 50 and 51 (quoted above).

Conditions: the Federation borrows by treasury bills, in the fiscal year 2025 with E in force, up to 120.000.000 KM; for any purpose. Allows: a due
day in the next fiscal year, less than a year away. -/
def nextYear : Norm Borrowing Date :=
  { source := { jurisdiction := .fbih, rank := .law, act := eAct, gazette := "Službene novine Federacije BiH 7/25", article := "čl. 44 st. 7" }
    enacted := 20250201
    scope := fun b => b.borrower = .federation ∧ b.treasuryBills = true ∧ (⟨2025, 2, 1⟩ : Date) ≤ b.day ∧ b.day ≤ (⟨2025, 12, 31⟩ : Date) ∧
      b.total ≤ 120000000
    overrides := fun src => src.act ≠ eAct
    deontic := .permission fun b due => ShortTerm b due ∧ due.year = b.day.year + 1 }

/-- D čl. 10 st. 1 (quoted above).

Conditions: short-term debt (the situation type) for the cash-flow deficit, of any borrower with a budget, arisen since D is in force. Compliant:
repaid in the fiscal year in which it arose. The ceiling of 15% in the same sentence is another duty. -/
def sameYear : Norm Borrowing Date :=
  { source := { jurisdiction := .fbih, rank := .law, act := dAct, gazette := "Službene novine Federacije BiH 45/25", article := "čl. 10 st. 1" }
    enacted := 20250626
    scope := fun b => b.purpose = .cashFlowDeficit ∧ (⟨2025, 6, 26⟩ : Date) ≤ b.day
    deontic := .duty fun b due => due.year = b.day.year }

/-- 100.000.000 KM of treasury bills issued on 15 September 2025 for the cash-flow deficit. -/
def witness : Borrowing :=
  { borrower := .federation, treasuryBills := true, purpose := .cashFlowDeficit, day := ⟨2025, 9, 15⟩, total := 100000000 }

/-- Due on 16 March 2026: allowed by E, too late under D. -/
theorem collision : Collide nextYear sameYear witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    ⟨⟨2026, 3, 16⟩, ⟨⟨by decide, by decide, by decide⟩, rfl⟩, show ¬ (2026 = 2025) by decide⟩⟩

theorem acts_ne : dAct ≠ eAct := by decide

theorem later_law : PrevailsBy .posterior sameYear nextYear := ⟨rfl, rfl, acts_ne, by decide, by decide⟩

theorem clause : PrevailsBy .express nextYear sameYear := Or.inr ⟨acts_ne, rfl, rfl⟩

/-- In September 2025 the Federation issues treasury bills of 100.000.000 KM for its cash-flow deficit, due in March 2026. The budget execution law
for 2025 allows that due day for bills up to 120.000.000 KM; under the debt law, in force since 26 June 2025, the debt must be repaid by 31
December 2025. The debt law is the later one, the clause on contrary laws stands in the other. -/
theorem conflict : GenuineConflict nextYear sameYear :=
  ⟨witness, collision, fun h => h.2 .posterior later_law, fun h => h.2 .express clause⟩

/-- E čl. 44 st. 7 read with čl. 46 st. 1 as the rule for cash-flow bills arisen while both laws were in force, without the clause of čl. 50. -/
def cashFlowBills : Norm Borrowing Date :=
  { nextYear with
    scope := fun b => nextYear.scope b ∧ b.purpose = .cashFlowDeficit ∧ (⟨2025, 6, 26⟩ : Date) ≤ b.day
    overrides := fun _ => False }

/-- A canton's debt for its cash-flow deficit: only D governs. -/
def cantonal : Borrowing := { witness with borrower := .canton }

/-- Control: without the clause, the earlier special rule still stands against the later general one. -/
theorem conflict_without_clause : GenuineConflict cashFlowBills sameYear :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨collision.1.1, collision.2.1.1⟩, collision.2.1, collision.2.2⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, cantonal, ⟨rfl, by decide⟩, fun h => Borrower.noConfusion h.1.1⟩
      ⟨rfl, rfl, acts_ne, by decide, by decide⟩⟩

/-- Bills that refinance older debt: only E governs. -/
def refinancing : Borrowing := { witness with purpose := .refinancing }

/-- The reading on which there is no defect: the clause does not reach a later law, and čl. 44 st. 7 is a rule for bills of any purpose. -/
theorem settled_if_no_clause_and_any_purpose : Settled sameYear { nextYear with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_ne, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact Purpose.noConfusion (hp.2.2.1 refinancing ⟨rfl, rfl, by decide, by decide, by decide⟩).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- Control: bills for another purpose than the cash-flow deficit do not fall under D čl. 10 st. 1. -/
theorem apart_if_refinancing_only (b : Borrowing) (h : b.purpose ≠ .cashFlowDeficit) : ¬ Collide nextYear sameYear b :=
  fun hc => h hc.2.1.1.1

end BihLaw.Findings.Bih2481
