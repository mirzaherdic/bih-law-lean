import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0970, cross-check (MH-1188)

Second formalization, written without reading `BihLaw.Findings.Bih0970` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1188 and the texts in
`corpus/canton-tuzlanski/zakon-o-zavodu-zdravstvenog-osiguranja-tuzlanskog-kantona/` and
`corpus/fbih/zakon-o-zdravstvenom-osiguranju/`.

**The texts.**

* Cantonal čl. 12 st. 2: "Višak rashoda nad prihodima Kantonalni zavod pokriva do visine sredstava sa kojima raspolaže."
* Cantonal čl. 12 st. 3 (as replaced by 14/16): "Ukoliko Vlada Kantona utvrdi da je višak rashoda nad prihodima nastao iz
  objektivnih razloga i da se nije mogao podmiriti iz redovnih prihoda i rezerve Kantonalnog zavoda, pokrit će se iz budžeta
  Kantona u skladu sa raspoloživim sredstvima u budžetu Kantona."
* Cantonal čl. 12 st. 4 (added by 14/16): "Pod objektivnim razlozima iz stava 3. ovog člana, podrazumijevaju se okolnosti na koje
  Kantonalni zavod nije mogao uticati, a nastale su usljed stanja prirodne nesreće i/ ili elementarne nepogode proglašenih od
  strane nadležnih organa u skladu sa zakonom."
* Federal čl. 108: "Ukoliko vlada kantona utvrdi da su gubici kantonalnog zavoda osiguranja nastali iz objektivnih okolnosti,
  gubici se pokrivaju iz budžeta kantona kao pomoć za likvidnost u iznosu koji nedostaje."
* Federal čl. 107: "Sredstva rezerve služe za osiguravanje tekuće likvidnosti, za pokriće gubitaka …"

**Reading.** Both provisions hang on the same act, the cantonal Government's finding on the cause of the loss, and address the same
budget. What the budget owes differs. Federal čl. 108 fixes the sum: the amount that is missing, that is the loss the institute
cannot meet from its own funds, the reserve included. Cantonal st. 3 bounds the sum by the funds available in the budget. When
these are less than what is missing, no payment is both. Where they suffice, the two agree (`agree_of_enough`).

**Available funds.** 'Raspoloživa sredstva' are read as budget funds not committed to other purposes when the loss is covered,
after any rearrangement the budget rules allow; they are a fact of the situation. Less than the whole budget may be available, so
the federal duty is not made impossible: the canton can pay the missing amount out of funds committed elsewhere, which st. 3 does
not have it do.

**Clauses that might reconcile the two, and do not.**

* Cantonal čl. 9 st. 1 has the institute's funds for founding and work secured "u skladu sa Zakonom o zdravstvenom osiguranju", and
  čl. 3 st. 1 names that law among the sources of its rights and duties. Neither says that čl. 12 st. 3 gives way where the federal
  law provides otherwise, so no `yields` is set.
* Cantonal čl. 11 st. 3 makes the Assembly subsidiarily liable for the institute's obligations. That is a liability to creditors, not
  the coverage of a loss.
* Federal čl. 89 leaves funds from the cantonal budget for higher costs to the approval of the cantonal legislature. Čl. 108 is a
  separate rule for losses, and asks for no approval beyond the Government's finding.

**The witness.** A flood, a natural disaster proclaimed by the competent bodies, leaves the institute with a loss of 10 million KM in
2020; its regular revenue and reserve meet 4 million. The Government finds so. The cantonal budget has 2 million available. The
federal law asks for 6 million, the cantonal law for 2.
-/

namespace BihLaw.Findings.Bih0970CrossCheck

open BihLaw

/-- A loss of the health insurance institute of Tuzlanski kanton. Amounts in thousands of KM. -/
structure Situation where
  /-- the day the Government of the canton makes its finding -/
  day : Date
  /-- 'višak rashoda nad prihodima', 'gubici' -/
  loss : Nat
  /-- what the institute can meet from regular revenue and the reserve (cantonal čl. 12 st. 2, 3, čl. 13 st. 2; federal čl. 107) -/
  ownFunds : Nat
  /-- 'raspoloživa sredstva u budžetu Kantona' -/
  available : Nat
  /-- the Government found that the loss arose for objective reasons ('iz objektivnih razloga', 'iz objektivnih okolnosti') -/
  foundObjective : Bool
  /-- the Government found that it could not be met from regular revenue and the reserve -/
  foundNotCoverable : Bool
  /-- 'okolnosti na koje Kantonalni zavod nije mogao uticati' -/
  beyondInfluence : Bool
  /-- they arose from a natural disaster ('prirodne nesreće i/ ili elementarne nepogode') proclaimed by the competent bodies -/
  proclaimedDisaster : Bool

/-- 'iznos koji nedostaje' -/
def Situation.missing (s : Situation) : Nat := s.loss - s.ownFunds

/-- What the canton pays from its budget to cover the loss. -/
structure Conduct where
  paid : Nat

/-- The eighth day after publication in 30/97 of 25 December 1997 (federal čl. 129). -/
def federalInForce : Date := ⟨1998, 1, 2⟩

/-- 14/16 čl. 2: in force on the day of publication, 27 December 2016 (`meta.json`). -/
def cantonalInForce : Date := ⟨2016, 12, 27⟩

theorem federalInForce_eq : federalInForce = (⟨1997, 12, 25⟩ : Date).addDays 8 := by decide

/-- Cantonal čl. 12 st. 3 with the definition of st. 4: a loss not met from the institute's own funds, both findings of the
Government, and circumstances beyond the institute's influence that arose from a proclaimed natural disaster. The loss is covered as
far as the available funds go. -/
def cantonalCover : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona"
      gazette := "Službene novine Tuzlanskog kantona 14/99, 15/13, 7/15, 14/16", article := "čl. 12 st. 3, 4" }
  enacted := 20161227
  scope s := cantonalInForce ≤ s.day ∧ s.ownFunds < s.loss ∧ s.foundObjective = true ∧ s.foundNotCoverable = true ∧
    s.beyondInfluence = true ∧ s.proclaimedDisaster = true
  deontic := .duty fun s c => c.paid = min s.missing s.available

/-- Federal čl. 108: a loss with an amount missing, found by the cantonal Government to come from objective circumstances. The budget
covers the missing amount. -/
def federalCover : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
      gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 108" }
  enacted := 19980102
  scope s := federalInForce ≤ s.day ∧ s.ownFunds < s.loss ∧ s.foundObjective = true
  deontic := .duty fun s c => c.paid = s.missing

/-- Every loss under both provisions is a case when the available funds are less than what is missing. -/
theorem collide_of_short {s : Situation} (hc : cantonalCover.scope s) (hf : federalCover.scope s)
    (hs : s.available < s.missing) : Collide cantonalCover federalCover s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, ?_⟩
  intro c h
  have h1 : c.paid = min s.missing s.available := h.1
  have h2 : c.paid = s.missing := h.2
  omega

/-- Control: with enough available funds, paying the missing amount meets both. -/
theorem agree_of_enough {s : Situation} (h : s.missing ≤ s.available) : ¬ Collide cantonalCover federalCover s := by
  intro hc
  exact hc.2.2 ⟨s.missing⟩ ⟨(Nat.min_eq_left h).symm, rfl⟩

def flood : Situation :=
  { day := ⟨2020, 7, 1⟩, loss := 10000, ownFunds := 4000, available := 2000, foundObjective := true, foundNotCoverable := true
    beyondInfluence := true, proclaimedDisaster := true }

/-- The loss after the flood: 6 million KM are missing and 2 million available. Čl. 108 has the budget pay 6 million, čl. 12 st. 3 no
more than 2. Two legal orders, and neither law yields. -/
theorem conflict : GenuineConflict cantonalCover federalCover :=
  ⟨flood, collide_of_short ⟨by decide, by decide, rfl, rfl, rfl, rfl⟩ ⟨by decide, by decide, rfl⟩ (by decide),
    unsettled_of_order_ne (by simp [cantonalCover, federalCover]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0970CrossCheck
