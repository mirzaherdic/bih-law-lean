import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0072, cross-check (MH-312)

Second formalization, written without reading `BihLaw.Findings.Bih0072` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` and
`corpus/state/uputstvo-za-pripremu-modela-tenderske-dokumentacije-i-ponuda/`.

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; čl. 66 unchanged
since 39/14):

* čl. 66 st. 1: "Ako ugovorni organ ocijeni da je ponuđena cijena neprirodno niska, pismeno će od
  ponuđača zahtijevati da obrazloži ponuđenu cijenu. Ako ponuđač ugovornom organu ne ponudi osnovano
  obrazloženje, …, ugovorni organ odbacit će ponudu."

**The bylaw.** Uputstvo za pripremu modela tenderske dokumentacije i ponuda (Službeni glasnik BiH
90/14, 20/15; 20/15 changes only Annex I), adopted by the director of the Agency under ZJN čl. 53
st. 3, 55, 57, 58, 66, 67 and 88 (39/14):

* čl. 17 st. 7: "Ugovorni organ obavezno od ponuđača traži objašnjenje cijene ponude koju smatra
  neprirodno niskom ako su ispunjeni slijedeći uslovi: a) cijena ponude je za više od 50% niža od
  prosječne cijene preostalih prihvatljivih ponuda, ukoliko su primljene najmanje tri prihvatljive
  ponude, ili b) cijena ponude je za više od 20% niža od cijene drugorangirane prihvatljive ponude."
* čl. 17 st. 8: "Ugovorni organ može od ponuđača zatražiti objašnjenje cijene ponude, ako smatra da
  je ona neprirodno niska i iz drugih razloga navedenih u članu 66. Zakona."

**The collision.** Two acceptable tenders: 85 000 KM and 100 000 KM. The lower is 15 % below the
second-ranked (not more than 20 %) and there are fewer than three tenders, so neither threshold of
st. 7 is met. The contracting authority considers the lower price abnormally low (say, below the
market prices it knows). The law: it "will" ask the tenderer in writing to explain the price. The
Uputstvo, st. 8: it "may" ask; so it may also not ask. Not asking is allowed by the bylaw and
unlawful under the law. A bylaw against its law, neither yielding: genuine (`conflict`).

**Readings.**

* "može" in st. 8 is read as a discretion (ask or not), set against "obavezno" in st. 7. Read only as
  an empowerment to ask (with no leave not to ask), st. 8 would not collide with the law; the
  contrast with st. 7 in the same article is the reason for the first reading.
* St. 8 "i iz drugih razloga" is read as covering the cases outside the thresholds of st. 7 (in which
  st. 7 makes the request compulsory); its scope encodes that neither threshold is met.
* "neprirodno niska" in both texts is the authority's own assessment ("ocijeni", "smatra"); it is an
  `OpenTerm` decided by the contracting authority, so the conflict holds where the authority has
  determined the price abnormally low, which is the condition of both norms.
* Thresholds in whole KM: "više od 50% niža od prosječne" is `2 · price < average`; "više od 20%
  niža" is `5 · price < 4 · second`.
-/

namespace BihLaw.Findings.Bih0072CrossCheck

open BihLaw

/-- The tender under evaluation and the others received. -/
structure Situation where
  /-- the tender's price (KM) -/
  price : Nat
  /-- the number of acceptable tenders received -/
  acceptableTenders : Nat
  /-- the average price of the other acceptable tenders (KM) -/
  averageOfOthers : Nat
  /-- the price of the second-ranked acceptable tender (KM) -/
  secondRanked : Nat
  deriving Repr, DecidableEq

/-- What the contracting authority does: ask the tenderer in writing to explain the price, or not. -/
inductive Act where
  | askInWriting
  | refrain
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def uputstvoSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Uputstvo za pripremu modela tenderske dokumentacije i ponuda",
    gazette := "Službeni glasnik BiH 90/14, 20/15", article }

/-- ZJN čl. 66 st. 1 "ocijeni da je ponuđena cijena neprirodno niska" (Uputstvo čl. 17 st. 8:
"smatra da je ona neprirodno niska"). -/
def abnormallyLow : OpenTerm Situation :=
  { term := "ocijeni da je ponuđena cijena neprirodno niska",
    source := lawSrc "čl. 66 st. 1",
    decidedBy := "the contracting authority evaluating the tenders, under review by the URŽ and the Court of BiH",
    why := "the law gives no criterion for an abnormally low price; the authority's own assessment is the condition" }

/-- Uputstvo čl. 17 st. 7: one of its two thresholds is met. -/
def Situation.thresholdMet (s : Situation) : Prop :=
  (3 ≤ s.acceptableTenders ∧ 2 * s.price < s.averageOfOthers) ∨ 5 * s.price < 4 * s.secondRanked

/-- ZJN čl. 66 st. 1. Condition: the authority "ocijeni da je ponuđena cijena neprirodno niska".
Duty: it "pismeno će od ponuđača zahtijevati da obrazloži ponuđenu cijenu". -/
def mustAsk : Norm Situation Act :=
  { source := lawSrc "čl. 66 st. 1",
    scope := fun s => abnormallyLow.Holds s,
    deontic := .duty fun _ a => a = .askInWriting }

/-- Uputstvo čl. 17 st. 8 (with st. 7). Conditions: the authority "smatra da je ona neprirodno
niska", for reasons other than the thresholds of st. 7. Permission: it "može … zatražiti
objašnjenje": asking or not. -/
def mayAsk : Norm Situation Act :=
  { source := uputstvoSrc "čl. 17 st. 8",
    scope := fun s => abnormallyLow.Holds s ∧ ¬ s.thresholdMet,
    deontic := .permission fun _ a => a = .askInWriting ∨ a = .refrain }

/-- The witness: two acceptable tenders, 85 000 and 100 000 KM. -/
def witness : Situation :=
  { price := 85000, acceptableTenders := 2, averageOfOthers := 100000, secondRanked := 100000 }

theorem no_threshold : ¬ witness.thresholdMet := by
  simp [Situation.thresholdMet, witness]

theorem collide (h : Determined [abnormallyLow] witness) : Collide mayAsk mustAsk witness := by
  have hl : abnormallyLow.Holds witness := h abnormallyLow (List.Mem.head _)
  refine ⟨⟨⟨hl, no_threshold⟩, fun e he => by cases he⟩, ⟨hl, fun e he => by cases he⟩,
    .refrain, Or.inr rfl, ?_⟩
  show ¬ (Act.refrain = Act.askInWriting)
  decide

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled mayAsk mustAsk ∧ ¬ Settled mustAsk mayAsk :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Two acceptable tenders of 85 000 and 100 000 KM, the lower of which the contracting authority
determines abnormally low (no threshold of Uputstvo čl. 17 st. 7 met): the law obliges it to ask the
tenderer in writing for an explanation, the Uputstvo lets it refrain. -/
theorem conflict (h : Determined [abnormallyLow] witness) : GenuineConflict mayAsk mustAsk :=
  ⟨witness, collide h, unsettled⟩

end BihLaw.Findings.Bih0072CrossCheck
