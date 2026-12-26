import BihLaw.Defeasible

/-!
# BIH-2492 (rejected): repayment of the short-term cash-flow debt of Srednjobosanski kanton

Decided in MH-1864.

Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu (Službene novine SBK 1/26, 2/26, 9/26) čl. 42 st. 1: 'Kratkoročni dug nastao
zaduženjem radi privremenog finansiranja deficita nastalog iz gotovinskog toka otplaćuje se u periodu od jedne godine i ni u jednom periodu tokom
fiskalne godine ne može preći 5 % ostvarenih prihoda, bez primitaka, u prethodnoj fiskalnoj godini.'

Zakon o dugu, zaduživanju i garancijama u FBiH (45/25) čl. 10 st. 1: such debt 'mora se otplatiti u fiskalnoj godini u kojoj je zaduženje i
nastalo, te ni u kom vremenskom periodu tokom te fiskalne godine ne smije preći 15% redovnih prihoda budžeta ostvarenih u prethodnoj fiskalnoj
godini'. The budgets law (102/13 … 6/26) čl. 69 st. 2 with čl. 71 has the same words for the cantons.

**Both are duties of the borrower with a longest term and a highest amount.** 'Otplaćuje se' says what the canton must do; čl. 42 does not say that
it may wait ('može'), unlike čl. 41 st. 1 of the same law on long-term borrowing. Two longest terms never clash: repayment by 31 December of the
year of borrowing is always within one year of it. The same holds for the two highest amounts. So the canton meets all three articles by keeping
the federal term and the cantonal amount (`compatible`), and no situation makes them collide (`not_genuine`).

If čl. 42 st. 1 gave the canton a right to the whole year, the pair would collide for debt repaid after 31 December (`clash_if_permission`).

Modelling choices. Days are counted from 1 January 2026 (day 1; 31 December is day 365). The two bases of the amounts (revenue without receipts;
regular revenue) are separate fields. Conduct: the day of repayment and the highest amount of the debt during the year. Čl. 42 st. 2 (the
Assembly approves the amount in extraordinary circumstances) could only take the 5% away, so leaving it out makes the cantonal duty stricter.
-/

namespace BihLaw.Findings.Bih2492

open BihLaw

structure Borrowing where
  /-- the day of 2026 on which the canton borrows for a cash-flow deficit -/
  day : Nat
  /-- revenue of the previous fiscal year without receipts, KM -/
  revenue : Nat
  /-- regular revenue of the previous fiscal year, KM -/
  regularRevenue : Nat

structure Handling where
  repaidOn : Nat
  /-- the highest amount of this debt during the year, KM -/
  peak : Nat

/-- Short-term debt for a cash-flow deficit that arose in the fiscal year 2026. -/
def InYear (b : Borrowing) : Prop := 1 ≤ b.day ∧ b.day ≤ 365

/-- SBK čl. 42 st. 1: repaid within one year of borrowing, at most 5% of the revenue. -/
def sbk : Norm Borrowing Handling :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law,
                act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu",
                gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article := "čl. 42 st. 1" }
    enacted := 20260106
    scope := InYear
    deontic := .duty fun b h => h.repaidOn ≤ b.day + 365 ∧ 100 * h.peak ≤ 5 * b.revenue }

/-- Debt law čl. 10 st. 1 (and budgets law čl. 69 st. 2 with čl. 71): repaid in the fiscal year of borrowing, at most 15% of the regular
revenue. -/
def fbih : Norm Borrowing Handling :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 45/25", article := "čl. 10 st. 1" }
    enacted := 20250626
    scope := InYear
    deontic := .duty fun b h => h.repaidOn ≤ 365 ∧ 100 * h.peak ≤ 15 * b.regularRevenue }

/-- Repayment on 31 December is always within one year of borrowing: whoever keeps the federal term keeps the cantonal one. -/
theorem federal_term_suffices (b : Borrowing) (h : Handling) (hr : h.repaidOn ≤ 365) : h.repaidOn ≤ b.day + 365 := by omega

/-- In every case one conduct meets both: repayment by 31 December, and an amount within both limits (here the largest such amount). -/
theorem compatible (b : Borrowing) : ¬ Collide sbk fbih b := by
  intro ⟨_, _, h⟩
  refine h ⟨365, min (5 * b.revenue / 100) (15 * b.regularRevenue / 100)⟩ ⟨⟨?_, ?_⟩, ?_, ?_⟩ <;> dsimp only <;> omega

theorem not_genuine : ¬ GenuineConflict sbk fbih := fun ⟨b, h, _⟩ => compatible b h

/-- The reading not taken: čl. 42 st. 1 as a right to use the whole year. -/
def sbkAsPermission : Norm Borrowing Handling :=
  { sbk with deontic := .permission fun b h => h.repaidOn ≤ b.day + 365 ∧ 100 * h.peak ≤ 5 * b.revenue }

/-- Control: on that reading debt taken on 1 October 2026 (day 274) and repaid on 1 June 2027 (day 517) is allowed by one law and late under the
other. -/
theorem clash_if_permission : GenuineConflict sbkAsPermission fbih :=
  ⟨⟨274, 1000000, 1000000⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩,
      ⟨⟨517, 10000⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2492
