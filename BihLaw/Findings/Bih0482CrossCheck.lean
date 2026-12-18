import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0482, cross-check (MH-576)

Second formalization, written without reading `BihLaw.Findings.Bih0482` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-576 and the texts in
`corpus/fbih/zakon-o-porezu-na-dohodak/` (10/08, 9/10, 44/11, 7/13, 65/13) and
`corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dohodak/` (48/21 to 62/26).

**The texts.**

* Zakon o porezu na dohodak čl. 24 st. 1: "Prema članu 4. ovog Zakona, rezidentnim poreznim obveznicima iz člana 2.
  st. (3) i (4) ovog Zakona, ukupan iznos ostvarenog dohotka umanjuje se za osnovni lični odbitak u visini od
  3.600,00 KM za porezni period za koji postoji obaveza plaćanja poreza." St. 2: the same taxpayers "mogu odbiti i
  lični odbitak" for dependants and disability. Neither names a tax card. čl. 4: income from "3) imovine i
  imovinskih prava" is taxed. čl. 2 st. 3 tač. 1: a person domiciled in the Federation is a resident.
* čl. 28 st. 1 conditions on the tax card only the monthly advance on employment income: "Pravo na umanjenje osnovice
  za obračun mjesečne akontacije poreza na dohodak, u skladu sa članom 24. st. od (1) do (6) ovog Zakona, zaposlenik
  stiče na osnovu svoje porezne kartice …".
* čl. 32 st. 1: the advance on income from rent ("naplatom najamnine i zakupnine") is paid monthly, "Kod utvrđivanja
  akontacije poreza ne uzima se u obzir lični odbitak"; st. 2 (rooms let to tourists) is a final tax "bez prava na
  lični odbitak" and leaves the annual return, so it is excluded.
* Pravilnik o primjeni Zakona o porezu na dohodak čl. 65 st. 1: "Na osnovu člana 24. Zakona, obveznici poreza na
  dohodak – rezidenti Federacije, imaju pravo na osnovni lični odbitak i lične odbitke po osnovu izdržavanja članova
  uže porodice i invalidnosti …, ukoliko su od Porezne uprave pribavili svoju Poreznu karticu (Obrazac PK–1002)."
  čl. 67 st. 4, for a taxpayer who earned income only from letting property and paid advances under čl. 32 st. 1:
  "Po isteku godine za taj porezni period obveznik može, ukoliko je od Porezne uprave pribavio svoju Poreznu
  karticu (Obrazac PK– 1002), utvrditi lični odbitak i za isti umanjiti poreznu osnovicu …".

**Reading.** The law's st. 1 and 2 are read as a permission to the resident: in the annual computation it may
reduce its total income by the personal deductions (st. 1 "umanjuje se" for the basic deduction is at least that).
The Pravilnik's "ukoliko su … pribavili", read *a contrario*, denies the deductions to a resident without a tax card:
the duty not to claim them. The witness earns no employment income, so čl. 28 st. 1, the law's only card
condition, does not reach it.

**The witness.** A person domiciled in Sarajevo whose only income in a year is the rent of a flat let for the whole
year to a long-term tenant (not to tourists), who paid the monthly advances and never obtained a Porezna kartica, and
files the annual return. The law reduces the income by 3.600 KM; the Pravilnik gives no deduction.
-/

namespace BihLaw.Findings.Bih0482CrossCheck

open BihLaw

/-- A natural person's income for one tax period. -/
structure Situation where
  /-- a resident taxpayer of čl. 2 st. 3 or 4 -/
  resident : Bool
  /-- the person has taxable income of čl. 4 assessed in the annual computation (here rent under čl. 32 st. 1) -/
  annuallyAssessedIncome : Bool
  /-- the income includes employment income (the monthly advance of čl. 28 st. 1) -/
  employmentIncome : Bool
  /-- the person obtained a Porezna kartica (Obrazac PK–1002) from the Tax Administration -/
  hasTaxCard : Bool

/-- What the taxpayer claims in the annual computation. -/
structure Conduct where
  /-- reduces its total income by the basic personal deduction -/
  claimsDeduction : Bool

def zpdoh (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Zakon o porezu na dohodak čl. 24 st. 1: for residents of čl. 2 st. 3 and 4 "ukupan iznos ostvarenog dohotka
umanjuje se za osnovni lični odbitak u visini od 3.600,00 KM". Conditions: a resident; income of čl. 4 in the
annual computation. No tax card is named. -/
def lawDeduction : Permission Situation Conduct :=
  { source := zpdoh "čl. 24 st. 1"
    applies := fun s => s.resident = true ∧ s.annuallyAssessedIncome = true
    allows := fun _ c => c.claimsDeduction = true }

/-- Pravilnik čl. 65 st. 1 (and čl. 67 st. 4), read *a contrario*: residents have the deductions "ukoliko su od
Porezne uprave pribavili svoju Poreznu karticu (Obrazac PK–1002)". Conditions: a resident; income in the annual
computation; no tax card. -/
def bylawNoCardNoDeduction : Duty Situation Conduct :=
  { source := pravilnik "čl. 65 st. 1"
    applies := fun s => s.resident = true ∧ s.annuallyAssessedIncome = true ∧ s.hasTaxCard = false
    compliant := fun _ c => c.claimsDeduction = false }

def a : Norm Situation Conduct := lawDeduction.toNorm
def b : Norm Situation Conduct := bylawNoCardNoDeduction.toNorm

/-- A Sarajevo resident living only on the rent of a flat let long-term, without a tax card. -/
def witness : Situation :=
  { resident := true, annuallyAssessedIncome := true, employmentIncome := false, hasTaxCard := false }

theorem collision : PermissionConflict lawDeduction bylawNoCardNoDeduction :=
  ⟨witness, ⟨true⟩, ⟨rfl, rfl⟩, ⟨rfl, rfl, rfl⟩, rfl, fun h => Bool.noConfusion h⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the law reduces the rent income by the basic personal deduction and the Pravilnik denies it
for want of a tax card; a bylaw against its law, neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- With a tax card the two agree. -/
theorem agree_with_card (s : Situation) (h : s.hasTaxCard = true) : ¬ Collide a b s := by
  intro ⟨_, ⟨⟨_, _, hb⟩, _⟩, _⟩
  rw [h] at hb
  exact Bool.noConfusion hb

end BihLaw.Findings.Bih0482CrossCheck
