import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1958, cross-check (MH-1751)

Second formalization, written without reading `BihLaw.Findings.Bih1958` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1751 and the texts in `corpus/`.

**The texts**

* ŽZH čl. 27 st. 2: 'Arbitražu će u roku od mjesec dana obavljati tijelo koje će formirati Ministarstvo financija Županije, čiji
  je nalaz obvezujući.'
* FBiH čl. 19 st. 2: 'Arbitražu će u roku od mjesec dana vršiti tijelo koje će formirati Federalno ministarstvo finansija, čiji je
  nalaz obavezujući.'
* St. 1 is the same in both articles: 'Ukoliko načelnik/ca, vijeće ili jedna trećina vijećnika smatraju da usvojeni budžet u
  određenoj poziciji može ugroziti funkcioniranje jedinice lokalne samouprave, mogu u roku od sedam dana tražiti arbitražu.'
  Neither says from when the seven days run; the adoption is taken, in both alike.

**Readings**

* Both provisions speak of one body, whose finding binds. Its former is therefore one ministry; two bodies with two binding
  findings on one budget would satisfy neither article.
* The federal law on the principles binds the cantons: its čl. 58 st. 2 orders them to bring their laws into line with it, and its st. 4
  ended contrary provisions of the cantonal laws in force on 7. 9. 2006. The cantonal law is later, so st. 4 did not end it. The
  two laws are of different legal orders; neither has a clause giving way to the other.

-/

namespace BihLaw.Findings.Bih1958CrossCheck

open BihLaw

/-- Who asks for the arbitration. -/
inductive Trazilac where
  | nacelnik
  | vijece
  /-- a group of councillors -/
  | vijecnici (broj : Nat)
  /-- anybody else -/
  | drugi
  deriving Repr, DecidableEq

/-- A request for arbitration over the budget of a unit of local self-government of the canton. -/
structure Situation where
  /-- the budget has been adopted ('usvojeni budžet') -/
  budzetUsvojen : Bool
  trazilac : Trazilac
  /-- number of councillors in the council -/
  ukupnoVijecnika : Nat
  /-- the asker considers that the budget 'u određenoj poziciji može ugroziti funkcioniranje jedinice lokalne samouprave' -/
  smatraDaUgrozava : Bool
  /-- days from the adoption to the request -/
  danaDoZahtjeva : Nat
  deriving Repr, DecidableEq

/-- 'načelnik/ca, vijeće ili jedna trećina vijećnika'. -/
def ovlasten (s : Situation) : Prop :=
  match s.trazilac with
  | .nacelnik => True
  | .vijece => True
  | .vijecnici n => s.ukupnoVijecnika ≤ 3 * n
  | .drugi => False

/-- St. 1 of both articles, in the same words: the arbitration that st. 2 and 3 regulate. -/
def arbitraza (s : Situation) : Prop :=
  s.budzetUsvojen = true ∧ ovlasten s ∧ s.smatraDaUgrozava = true ∧ s.danaDoZahtjeva ≤ 7

/-- Which ministry forms the body that arbitrates. -/
inductive Osnivac where
  | federalnoMinistarstvoFinansija
  | ministarstvoFinancijaZupanije
  | drugi
  deriving Repr, DecidableEq

/-- The federal act. -/
def izvorFBiH (clanak : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article := clanak }

/-- The cantonal act. -/
def izvorZZH (clanak : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article := clanak }

/-- ŽZH čl. 27 st. 2, for the arbitration of st. 1: 'tijelo koje će formirati Ministarstvo financija Županije'. -/
def zupanijski : Norm Situation Osnivac :=
  { (fixes (izvorZZH "čl. 27 st. 2") arbitraza Osnivac.ministarstvoFinancijaZupanije).toNorm with enacted := 20090311 }

/-- FBiH čl. 19 st. 2, for the arbitration of st. 1: 'tijelo koje će formirati Federalno ministarstvo finansija'. -/
def federalni : Norm Situation Osnivac :=
  { (fixes (izvorFBiH "čl. 19 st. 2") arbitraza Osnivac.federalnoMinistarstvoFinansija).toNorm with enacted := 20060907 }

/-- The mayor asks for arbitration five days after the council adopted the budget. -/
def zahtjevNacelnika : Situation :=
  { budzetUsvojen := true, trazilac := .nacelnik, ukupnoVijecnika := 25, smatraDaUgrozava := true
    danaDoZahtjeva := 5 }

theorem zahtjev_arbitraza : arbitraza zahtjevNacelnika := by
  simp [arbitraza, ovlasten, zahtjevNacelnika]

/-- **Every** arbitration over a municipal budget in the canton falls under both, and one body cannot be formed by both. -/
theorem sukob (s : Situation) (h : arbitraza s) : GenuineConflictAt zupanijski federalni s := by
  refine ⟨⟨⟨h, ?_⟩, ⟨h, ?_⟩, ?_⟩, unsettled_of_order_ne ?_ id id⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c hc
    exact Osnivac.noConfusion (hc.1.symm.trans hc.2)
  · exact fun e => Jurisdiction.noConfusion e

/-- Witness: the mayor of a municipality in Zapadnohercegovački kanton asks for arbitration five days after the budget was
adopted. The cantonal law has the canton's ministry form the body, the federal law the federal ministry. -/
theorem conflict : GenuineConflict zupanijski federalni :=
  ⟨zahtjevNacelnika, sukob _ zahtjev_arbitraza⟩

end BihLaw.Findings.Bih1958CrossCheck
