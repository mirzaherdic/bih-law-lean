import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0072: abnormally low price: the authority 'will' ask for a written explanation when it judges the price abnormally low (ZJN čl. 66 st. 1) vs 'may' ask, outside the thresholds of the Uputstvo (Uputstvo za pripremu modela tenderske dokumentacije i ponuda čl. 17 st. 8)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text; čl. 66 is unchanged since 39/14) and the Agency's Uputstvo za pripremu modela
tenderske dokumentacije i ponuda (Službeni glasnik BiH 90/14, 20/15; 20/15 changes only Annex I), adopted
under ZJN čl. 53 st. 3, 55, 57, 58, 66, 67 and 88. Formalized in MH-115.

The law: 'Ako ugovorni organ ocijeni da je ponuđena cijena neprirodno niska, pismeno će od ponuđača
zahtijevati da obrazloži ponuđenu cijenu' (čl. 66 st. 1), and it may reject the tender only if the
explanation is not well founded. The Uputstvo makes the request mandatory ('obavezno … traži') where the
price is more than 50 % below the average of the other acceptable tenders (at least three received) or
more than 20 % below the second-ranked one (čl. 17 st. 7), and otherwise says the authority 'može …
zatražiti objašnjenje cijene ponude, ako smatra da je ona neprirodno niska i iz drugih razloga navedenih u
članu 66. Zakona' (st. 8).

Witness: the lowest tender is 15 % below the second-ranked one and not 50 % below the average, so neither
threshold of st. 7 is met; the contracting authority, under review by the URŽ, judges the price abnormally
low (say, below the cost of the materials alone). The law requires a written request for an explanation;
read against st. 7's 'obavezno', the Uputstvo's 'može' leaves the request to the authority, so it allows
the authority to decide on the tender without asking.

Modelling choices.
* One open term for both texts: the law's 'ocijeni da je ponuđena cijena neprirodno niska' and the
  Uputstvo's 'smatra da je ona neprirodno niska' name the same judgement of the same body. The theorems
  take its determination in the witness as a hypothesis (`Determined`).
* St. 8 is read as the residual rule of st. 7 ('iz drugih razloga': the price judged abnormally low for
  reasons other than the thresholds), so its scope has the thresholds unmet. That only narrows the
  bylaw's scope; specialis does not reach across ranks anyway.
* The doubt the finding carries: 'može' may only restate that the authority has the power to ask (read
  so, it allows asking and collides with nothing: `no_collision_if_power`). The contrast with st. 7's
  'obavezno', in the same article and on the same subject, is what makes it a discretion here; the
  cross-check should test that reading.
-/

namespace BihLaw.Findings.Bih0072

/-- The evaluation of the lowest tender, by the thresholds of Uputstvo čl. 17 st. 7. -/
structure Evaluation where
  /-- St. 7 tač. a: more than 50 % below the average of the other acceptable tenders, at least three
  acceptable tenders received. -/
  belowAverage : Bool
  /-- St. 7 tač. b: more than 20 % below the second-ranked acceptable tender. -/
  belowSecond : Bool
  deriving Repr

/-- Conduct: the contracting authority asks the tenderer in writing to explain the price. -/
abbrev Asks := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def uputstvoSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Uputstvo za pripremu modela tenderske dokumentacije i ponuda",
    gazette := "Službeni glasnik BiH 90/14, 20/15", article }

/-- ZJN čl. 66 st. 1 'ocijeni da je ponuđena cijena neprirodno niska'; Uputstvo čl. 17 st. 8 'smatra
da je ona neprirodno niska'. -/
def abnormallyLow : OpenTerm Evaluation :=
  { term := "ocijeni da je ponuđena cijena neprirodno niska",
    source := lawSource "čl. 66 st. 1",
    decidedBy := "the contracting authority, reviewed by the URŽ on appeal",
    why := "the law gives no criteria; the Uputstvo's thresholds (čl. 17 st. 7) cover only two cases" }

/-- ZJN čl. 66 st. 1: "Ako ugovorni organ ocijeni da je ponuđena cijena neprirodno niska, pismeno će od
ponuđača zahtijevati da obrazloži ponuđenu cijenu. Ako ponuđač ugovornom organu ne ponudi osnovano
obrazloženje, …, ugovorni organ odbacit će ponudu."

Conditions encoded: the authority judges the price abnormally low (the open term). Compliant: a written
request for an explanation. -/
def mustAsk : Norm Evaluation Asks :=
  { source := lawSource "čl. 66 st. 1"
    scope := fun e => abnormallyLow.Holds e
    deontic := .duty fun _ asks => asks = true }

/-- Uputstvo čl. 17 st. 7: "Ugovorni organ obavezno od ponuđača traži objašnjenje cijene ponude koju
smatra neprirodno niskom ako su ispunjeni slijedeći uslovi: a) … za više od 50% niža od prosječne cijene
preostalih prihvatljivih ponuda, ukoliko su primljene najmanje tri prihvatljive ponude, ili b) … za više
od 20% niža od cijene drugorangirane prihvatljive ponude." St. 8: "Ugovorni organ može od ponuđača
zatražiti objašnjenje cijene ponude, ako smatra da je ona neprirodno niska i iz drugih razloga navedenih u
članu 66. Zakona."

Conditions encoded: the authority considers the price abnormally low (the open term); neither threshold
of st. 7 is met. Allowed: not asking ('može', against st. 7's 'obavezno'). -/
def mayAsk : Norm Evaluation Asks :=
  { source := uputstvoSource "čl. 17 st. 8"
    scope := fun e => abnormallyLow.Holds e ∧ e.belowAverage = false ∧ e.belowSecond = false
    deontic := .permission fun _ asks => asks = false }

/-- Witness: the lowest tender 15 % below the second-ranked one, not 50 % below the average. -/
def witness : Evaluation := { belowAverage := false, belowSecond := false }

theorem collide (h : Determined [abnormallyLow] witness) : Collide mayAsk mustAsk witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h abnormallyLow (List.Mem.head _), rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (h abnormallyLow (List.Mem.head _)),
    false, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: neither threshold of Uputstvo čl. 17 st. 7 is met, and the contracting
authority judges the lowest price abnormally low. ZJN čl. 66 st. 1 requires it to ask the tenderer in
writing to explain the price; Uputstvo čl. 17 st. 8 leaves the request to it, so allows deciding without
asking. The Uputstvo is a bylaw of the law, neither yields to the other, and specialis and posterior do not
reach across ranks: the collision is genuine, if the authority so judges. -/
theorem conflict (h : Determined [abnormallyLow] witness) : GenuineConflict mayAsk mustAsk :=
  ⟨witness, collide h, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other reading of st. 8: 'može' only states the power to ask (allowed: asking). -/
def mayAskAsPower : Norm Evaluation Asks :=
  { mayAsk with deontic := .permission fun _ asks => asks = true }

/-- On that reading the Uputstvo allows only what the law requires: no collision anywhere. -/
theorem no_collision_if_power (e : Evaluation) : ¬ Collide mayAskAsPower mustAsk e := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn hc

/-- *Lex superior* decides which to apply: the law over the Uputstvo, wherever both govern. -/
theorem law_prevails (e : Evaluation) (ha : mustAsk.applies e) (hb : mayAsk.applies e) :
    Prevails mustAsk mayAsk e :=
  (superior_beats_posterior (a := mustAsk) (b := mayAsk) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0072
