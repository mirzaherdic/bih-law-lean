import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0623 (rejected): the charge for excluding forest from a management area, "u namjenski fond kantona" (čl. 19 st. 8) and revenue of the budgets (čl. 60 st. 1 tač. c)

Zakon o šumama, Službene novine Federacije BiH 20/02, with 29/03 and 37/04 applied in `corpus/fbih/zakon-o-sumama/`
(no official consolidated text; the edits of 29/03 are in `scripts/corpus/amendments/fbih-zakon-o-sumama.json` and
the act's `meta.json` notes):

* čl. 19 st. 8 (not changed by 29/03): "Radi smanjenja šumskog fonda i ograničenja korištenja zbog izdvajanja šuma iz
  područja podnosilac zahtjeva za izdvajanje dijela šuma iz područja uplatit će naknadu u namjenski fond kantona,
  osim ako je izvršena uplata naknade iz člana 4. stav 9. ovog zakona."
* čl. 19 st. 9: "Visina naknade iz stava 8. ovog člana utvrđuje se sporazumno ili po Zakonu o eksproprijaciji i
  sredstva se mogu koristiti samo za kupovinu i podizanje novih šuma u granicama istog šumskogospodarskog područja."
* čl. 60 st. 1 (as 29/03 čl. 1 amended it): "Prihodi budžeta Federacije i budžeta kantona su: … c) naknade iz člana
  4. stav 9., člana 19. stav 8., člana. 26. st. 3. i 4. i člana 45. stav 3.;" and st. 5: "Uplate će se vršiti u
  skladu sa posebnim propisom Federalnog ministarstva finansija."

**The candidate** read "namjenski fond kantona" in čl. 19 st. 8 as a fund apart from the cantonal budget, and čl. 60
st. 1 tač. c as fixing the account the charge is paid into: then one payment cannot go both into the fund and into a
budget (`candidate_reading_collides`).

**Why it is rejected (MH-712).** Read in the act as 29/03 left it, the cantonal earmarked fund is the earmarked
revenue of the cantonal budget, and one payment into the cantonal budget, kept for the purpose of čl. 19 st. 9,
honours both provisions (`no_collision`, `not_genuine`):

1. The act no longer sets up any fund apart from the budgets. The funds were named once, in čl. 4 st. 9 ("prihod
   namjenskog fonda za unapređenje šumarstva Federacije (u daljem tekstu: namjenski fond Federacije)" and the cantonal
   counterpart); 29/03 čl. 1 replaced those words by "budžeta Federacije" and "budžeta kantona", so čl. 4 st. 9 now
   reads "Naplaćena sredstva su prihod budžeta Federacije, u iznosu od 40% odnosno budžeta kantona, u iznosu od 60% i
   ista se mogu koristiti samo u svrhu kupovine šuma …". The words "namjenski fond kantona" that survive (čl. 17 st. 3,
   19 st. 8, 59 st. 1 tač. l, 61 st. 1-4) have no referent in the act other than earmarked budget revenue.
2. The act as amended writes an earmarked revenue as revenue of a budget whose use is limited, on a special account of
   the budget: čl. 4 st. 9 (above), čl. 26 st. 4 ("uplatiti iznos od 15% na poseban račun budžeta kantona"), čl. 45
   st. 3 ("prihod su budžeta Federacije 40% i budžeta kantona 60% i mogu se koristiti samo za kupovinu šuma …"),
   čl. 60 st. 4 ("na poseban račun budžeta kantona"). Čl. 19 st. 9 limits the use of this charge in the same way.
3. Čl. 60 st. 1 says whose revenue the listed charges are, and names this charge among them; it sets no other account
   for it (the payments are left to the Ministry of Finance's regulation, st. 5), and its "budžeta Federacije i budžeta
   kantona" is shared out by the articles it lists (čl. 4 st. 9 40/60, čl. 45 st. 3 40/60, čl. 26 st. 4 and čl. 19
   st. 8 the canton). Read together, the charge of čl. 19 st. 8 is revenue of the cantonal budget, earmarked by st. 9.

The candidate's reading needs a cantonal fund apart from the budget, which the amended act no longer creates or
feeds; on it čl. 19 st. 8 would ask for a payment into an account the act does not have, rather than collide with
čl. 60. That reading is encoded as the control. The same leftover words in čl. 17 st. 3, 59 st. 1 tač. l, 61 and 71
st. 1 tač. 25 spend or punish and set no second account for this charge; they are not part of this finding.

Time: both provisions govern from 29/03 until the law's end (six months after judgment U-26/08, 36/09); the
rejection holds on every day of that window, so the norms are not dated.

Modelled: whether the person applies for excluding part of a forest from a forest management area and whether the
charge of čl. 4 st. 9 was paid; for conduct, the account the charge is paid into and whether the money is kept for
the purpose of čl. 19 st. 9.
-/

namespace BihLaw.Findings.Bih0623

open BihLaw

/-- A person and the exclusion of forest they apply for. -/
structure Situation where
  /-- "podnosilac zahtjeva za izdvajanje dijela šuma iz područja" (čl. 19 st. 7-8) -/
  applicant : Bool
  /-- "izvršena uplata naknade iz člana 4. stav 9." -/
  paidClearingCharge : Bool
  deriving Repr

/-- Where a payment can go. -/
inductive Account where
  | cantonBudget
  | federationBudget
  /-- a cantonal fund apart from the cantonal budget (the candidate's reading of "namjenski fond kantona") -/
  | separateCantonFund
  deriving DecidableEq, Repr

/-- The applicant's payment of the charge. -/
structure Payment where
  account : Account
  /-- the money is kept for "kupovinu i podizanje novih šuma u granicama istog šumskogospodarskog područja"
  (čl. 19 st. 9) -/
  earmarked : Bool
  deriving Repr

/-- How "namjenski fond kantona" in čl. 19 st. 8 is read after 29/03. -/
inductive Reading where
  /-- the earmarked revenue of the cantonal budget (the act's reading, taken) -/
  | earmarkedBudget
  /-- a fund apart from the cantonal budget (the candidate's) -/
  | separateFund
  deriving DecidableEq, Repr

/-- A payment "u namjenski fond kantona", on reading `r`. -/
def IntoCantonFund : Reading → Payment → Prop
  | .earmarkedBudget, p => p.account = .cantonBudget ∧ p.earmarked = true
  | .separateFund, p => p.account = .separateCantonFund

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o šumama",
    gazette := "Službene novine Federacije BiH 20/02, 29/03, 37/04", article }

/-- čl. 19 st. 8 (quoted above), on reading `r`: the applicant for exclusion pays the charge into the cantonal
earmarked fund, unless the charge of čl. 4 st. 9 was paid (an exception, sourced to the same paragraph). -/
def fundDuty (r : Reading) : Norm Situation Payment :=
  { source := src "čl. 19 st. 8",
    enacted := 20020530,
    scope := fun s => s.applicant = true,
    exceptions := [{ source := src "čl. 19 st. 8", holds := fun s => s.paidClearingCharge = true }],
    deontic := .duty fun _ p => IntoCantonFund r p }

/-- čl. 60 st. 1 tač. c (as amended by 29/03, quoted above), read as generously to the candidate as it goes: as a
duty to pay the charge of čl. 19 st. 8 as revenue of the Federation budget or a cantonal budget. -/
def budgetRevenue : Norm Situation Payment :=
  { source := src "čl. 60 st. 1 tač. c",
    enacted := 20020530,
    scope := fun s => s.applicant = true,
    deontic := .duty fun _ p => p.account = .cantonBudget ∨ p.account = .federationBudget }

/-- The conduct that honours both: pay into the cantonal budget and keep the money for the purpose of čl. 19 st. 9. -/
def intoCantonBudget : Payment := { account := .cantonBudget, earmarked := true }

/-- The rejection: on the act's reading, in no situation do the two norms collide; the payment into the cantonal
budget, earmarked, meets both. -/
theorem no_collision (s : Situation) : ¬ Collide (fundDuty .earmarkedBudget) budgetRevenue s :=
  fun ⟨_, _, h⟩ => h intoCantonBudget ⟨⟨rfl, rfl⟩, Or.inl rfl⟩

/-- Hence no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict (fundDuty .earmarkedBudget) budgetRevenue :=
  fun ⟨s, h, _⟩ => no_collision s h

/-- An applicant who has not paid the charge of čl. 4 st. 9. -/
def applicant : Situation := { applicant := true, paidClearingCharge := false }

/-- Control: on the candidate's reading the applicant is a collision. That reading needs a cantonal fund apart from the
budget, which the act as 29/03 amended it no longer sets up, which is why it is not taken. -/
theorem candidate_reading_collides : Collide (fundDuty .separateFund) budgetRevenue applicant := by
  refine ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  · intro e he
    simp only [fundDuty, List.mem_singleton] at he
    subst he
    simp [applicant]
  · intro p ⟨hf, hb⟩
    simp only [IntoCantonFund] at hf
    rcases hb with hb | hb <;> rw [hf] at hb <;> exact Account.noConfusion hb

end BihLaw.Findings.Bih0623
