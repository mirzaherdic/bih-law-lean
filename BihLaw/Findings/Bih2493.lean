import BihLaw.Defeasible

/-!
# BIH-2493: the ceiling on the yearly servicing of the debt of Srednjobosanski kanton

Formalized in MH-1864.

Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu (Službene novine SBK 1/26, 2/26, 9/26; "SBK") čl. 41 st. 1: the canton 'može
stvoriti obaveze na osnovu dugoročnog zaduživanja ako u vrijeme dugoročnog zaduženja iznos servisiranja duga za ukupni vanjski i unutrašnji dug i
garancije, koji dospijeva u svakoj sljedećoj godini, uključujući i servisiranje za predloženo novo zaduženje i sve zajmove za koje su izdate
garancije Kantona, ne prelazi 10 % prihoda ostvarenih u prethodnoj fiskalnoj godini i u okvirima ukupnih ograničenja u skladu sa procedurom
definisanom u članu 7. stavu (5) Zakona o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine.'

Zakon o dugu, zaduživanju i garancijama u FBiH (45/25; "D"):
* čl. 75 st. 1: the total debt of a canton with unpaid guaranteed debt is at most the average regular revenue of the last three fiscal years.
* čl. 75 st. 2: a canton may borrow 'u okvirima ukupnih ograničenja iz stava (1) ovog člana' if the servicing of debt and potential debt in every
  following year, the new loan included, is at most 15% of that average.
* čl. 75 st. 3: 'U okviru ograničenja iz stava (2) ovog člana iznos servisiranja duga koji je alociran ili se alocira na budžet kantona može
  iznositi najviše do 10% prosječnih redovnih prihoda kantona ostvarenih u posljednje tri fiskalne godine.'
* čl. 75 st. 4: debt that arose from paying a lawful guarantee is outside st. 3.
* čl. 77: 'Odredbe čl. 73. st. (1) i (3) i 76. st. (1) i (3) ne odnose se na zaduživanje alocirano na kanton, grad i općinu' for energy efficiency
  and for pre-financing EU projects. It does not cite čl. 75, though it names the canton; it is encoded as an exception of st. 3 all the same,
  so that the conflict does not rest on that slip.

**'Može … ako' is a permission**, unlike the duty of čl. 42 st. 1 of the same law (BIH-2492): it says when the canton may take the loan.

**'U okvirima ukupnih ograničenja'.** The article cited, čl. 7 st. 5, does not exist in 45/25 (čl. 7 has three paragraphs, on void debt); the debt law
in force before (86/07 with its amendments) is not in the corpus. In D the same words are used for the limit on the total debt (čl. 75 st. 2: 'ukupnih ograničenja iz stava (1)'), and
st. 2 sets the ceilings on servicing apart from them. So the condition is encoded as the limit of st. 1. If it brings in every limit of čl. 75, the
canton may borrow only within st. 3 too and nothing collides (`compatible_if_all_limits`).

**Priority.** Two legal orders. SBK čl. 57 (that law before other laws on the execution of the budget) works only within the canton's order.

Modelling choices. Situation: the canton's revenue and its debt before the loan. Conduct: the proposed long-term loan. The servicing is that of the
heaviest following year. Revenue in SBK is all revenue; in D regular revenue (čl. 2 tač. 29); they are separate fields. Three times the average is
the sum of the three years, so 'at most 10% of the average' is '30 times the servicing at most the sum'. Other conditions of borrowing (the
prior consent of čl. 15, the yearly limit of čl. 12) are taken as met; neither changes the ceilings.
-/

namespace BihLaw.Findings.Bih2493

open BihLaw

structure Finances where
  fiscalYear : Nat
  /-- all revenue of the previous fiscal year, KM -/
  lastRevenue : Nat
  /-- regular revenue of the last three fiscal years together, KM -/
  regularThreeYears : Nat
  /-- total debt with unpaid guaranteed debt before the loan, KM -/
  totalDebt : Nat
  /-- servicing of the debt on the canton's budget in the heaviest following year, without the loan, KM -/
  budgetService : Nat
  /-- servicing of the loans the canton guarantees, in the same year, KM -/
  guaranteedService : Nat
  /-- the loan is for energy efficiency or for pre-financing an EU project (D čl. 77) -/
  art77Purpose : Bool
  /-- the debt arises from paying a lawful guarantee (D čl. 75 st. 4) -/
  fromPaidGuarantee : Bool

/-- The long-term loan the canton takes. -/
structure Loan where
  principal : Nat
  /-- its servicing in the heaviest following year -/
  service : Nat

/-- D čl. 75 st. 1: the limit on the total debt, the loan included. -/
def TotalWithin (f : Finances) (l : Loan) : Prop := 3 * (f.totalDebt + l.principal) ≤ f.regularThreeYears

/-- D čl. 75 st. 2: 15% of the average, guarantees included. -/
def Within15 (f : Finances) (l : Loan) : Prop :=
  300 * (f.budgetService + f.guaranteedService + l.service) ≤ 15 * f.regularThreeYears

/-- D čl. 75 st. 3: 10% of the average, the debt on the budget. -/
def Within10 (f : Finances) (l : Loan) : Prop := 300 * (f.budgetService + l.service) ≤ 10 * f.regularThreeYears

/-- SBK čl. 41 st. 1: 10% of last year's revenue, guarantees included, and within the total limits. -/
def SbkLimit (f : Finances) (l : Loan) : Prop :=
  100 * (f.budgetService + f.guaranteedService + l.service) ≤ 10 * f.lastRevenue ∧ TotalWithin f l

/-- SBK čl. 41 st. 1 (quoted above). Condition: the fiscal year 2026 (čl. 58). Allows: a long-term loan within `SbkLimit`. -/
def sbk : Norm Finances Loan :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law,
                act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu",
                gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article := "čl. 41 st. 1" }
    enacted := 20260106
    scope := fun f => f.fiscalYear = 2026
    deontic := .permission SbkLimit }

def debtLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

/-- D čl. 75 st. 3 (quoted above): any loan on the canton's budget keeps the servicing within 10% of the average. Exceptions: st. 4 and čl. 77. -/
def fbih : Norm Finances Loan :=
  { source := debtLaw "čl. 75 st. 3"
    enacted := 20250626
    scope := fun _ => True
    exceptions := [⟨debtLaw "čl. 75 st. 4", fun f => f.fromPaidGuarantee = true⟩, ⟨debtLaw "čl. 77", fun f => f.art77Purpose = true⟩]
    deontic := .duty Within10 }

/-- Regular revenue of 200, 220 and 300 million KM (average 240 million), all revenue being regular; debt of 60 million, its servicing 20 million a
year; no guarantees. -/
def witness : Finances :=
  { fiscalYear := 2026, lastRevenue := 300000000, regularThreeYears := 720000000, totalDebt := 60000000, budgetService := 20000000,
    guaranteedService := 0, art77Purpose := false, fromPaidGuarantee := false }

/-- A loan of 40 million KM that adds 8 million a year. -/
def loan : Loan := { principal := 40000000, service := 8000000 }

/-- The other federal limits are kept: the total debt (st. 1) and 15% of the average (st. 2). -/
theorem other_limits_kept : TotalWithin witness loan ∧ Within15 witness loan := by
  constructor <;> simp [TotalWithin, Within15, witness, loan]

/-- With the loan the servicing is 28 million KM a year. SBK čl. 41 st. 1 allows it (10% of last year's 300 million is 30 million, and the total debt
is within its limit); D čl. 75 st. 3 stops at 24 million, 10% of the average. -/
theorem conflict : GenuineConflict sbk fbih :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨trivial, by simp [fbih, witness]⟩,
      ⟨loan, by simp [SbkLimit, TotalWithin, witness, loan], by simp [Within10, witness, loan]⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where last year's revenue is no higher than the regular average (three times it is at most the three-year sum), the cantonal ceiling is the stricter one. -/
theorem compatible_if_no_growth (f : Finances) (h : 3 * f.lastRevenue ≤ f.regularThreeYears) : ¬ Collide sbk fbih f := by
  intro ⟨_, _, l, ⟨h1, _⟩, hn⟩
  apply hn
  show 300 * (f.budgetService + l.service) ≤ 10 * f.regularThreeYears
  omega

/-- Control: if 'ukupna ograničenja' brings in every limit of D čl. 75, nothing collides. -/
theorem compatible_if_all_limits (f : Finances) :
    ¬ Collide { sbk with deontic := .permission fun f l => SbkLimit f l ∧ Within15 f l ∧ Within10 f l } fbih f :=
  fun ⟨_, _, _, h, hn⟩ => hn h.2.2

/-- Control: a loan for a purpose of čl. 77 is outside the federal ceiling as encoded. -/
theorem compatible_if_77 (f : Finances) (h : f.art77Purpose = true) : ¬ Collide sbk fbih f :=
  not_collide_of_defeated_right ⟨⟨debtLaw "čl. 77", fun f => f.art77Purpose = true⟩, by simp [fbih], h⟩

end BihLaw.Findings.Bih2493
