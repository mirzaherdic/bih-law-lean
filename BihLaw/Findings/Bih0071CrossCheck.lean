import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0071, cross-check (MH-312)

Second formalization, written without reading `BihLaw.Findings.Bih0071` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` and
`corpus/state/pravilnik-o-uslovima-i-nacinu-koristenja-e-aukcije/`.

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; amendments applied
by the corpus):

* čl. 87 st. 1, 2: the "konkurentski zahtjev za dostavu ponuda" is a procedure for contracts of low
  value (goods and services under 50 000 KM, works under 80 000 KM).
* čl. 89 st. 2: "Svaki ponuđač može ponuditi samo jednu cijenu, i to ukupnu cijenu, koju ne može
  mijenjati nakon isteka roka za dostavu ponuda. Ugovorni organ ne može pregovarati o ponudi, kao ni
  o cijeni."
* čl. 123 st. 2: "Elektronske nabavke, elektronska aukcija i dinamički sistem kupovine, način, rokovi
  i početak primjene bit će definirani podzakonskim aktom koji donosi Vijeće ministara BiH, …"

**The bylaw.** Pravilnik o uslovima i načinu korištenja e-aukcije (Službeni glasnik BiH 80/23),
adopted by the Council of Ministers under ZJN čl. 123 st. 2; applied from 1 January 2024:

* čl. 3 tač. a: "'E-Aukcija' je elektronski proces provođenja dijela postupka javne nabavke, koji
  uključuje podnošenje novih cijena, izmijenjenih naniže, i/ili novih vrijednosti određenih elemenata
  ponude, a odvija se nakon početne ocjene ponuda …"
* čl. 4 st. 1: "E-Aukciju je moguće koristiti u postupku dodjele ugovora/okvirnog sporazuma putem
  otvorenog i ograničenog postupka, pregovaračkog postupka sa objavom obavještenja o nabavci,
  konkurentskog zahtjeva za dostavu ponuda i u sistemu kvalifikacije …"
* čl. 4 st. 2: not with a single acceptable tender; st. 3: not for intellectual services or works
  that cannot be ranked automatically; st. 4: only "ako je predviđena u obavještenju o nabavci i
  tenderskoj dokumentaciji".
* čl. 10 st. 1: "Svako snižavanje cijene ponude je moguće u rasponu od 0,1% do 10% od ponuđene
  cijene."
* čl. 11: for procedures of čl. 4 st. 1 with the lowest price criterion the contracting authority
  "dužan je predvidjeti provođenje e-Aukcije za najmanje 60% postupaka javne nabavke".

**The collision.** A competitive request for goods, lowest price, e-auction announced in the notice
and the tender documents, two acceptable tenders. After the deadline for tenders and the initial
evaluation, a tenderer lowers its total price by 5 % in the e-auction. The Pravilnik allows it
(čl. 3 tač. a, čl. 4 st. 1, čl. 10 st. 1); ZJN čl. 89 st. 2 forbids changing the price after the
deadline. A bylaw against its law, neither yielding: genuine (`conflict`); the law prevails.

**Readings.**

* The norm of the law is the tenderer's duty in the first sentence of čl. 89 st. 2 (the price
  "ne može mijenjati nakon isteka roka"). The second sentence (no negotiation on the price) is not
  needed: an e-auction is not a negotiation with one tenderer, and the first sentence suffices.
* Čl. 123 st. 2 delegates "način, rokovi i početak primjene" of the e-auction to the Council of
  Ministers. It names no procedure and says nothing that lets a bylaw depart from čl. 89 st. 2, so it
  is not read as a `yields` clause of čl. 89; whether it implicitly authorizes e-auctions in every
  procedure is the question the finding raises, not a priority rule.
* The Pravilnik's conditions are encoded: the procedure (čl. 4 st. 1), at least two acceptable
  tenders (st. 2), not intellectual work (st. 3), e-auction foreseen in the notice and the tender
  documents (st. 4), the phase after the initial evaluation (čl. 3 tač. a; it follows the deadline
  for tenders), and the cut within 0,1 % to 10 % (čl. 10 st. 1, in tenths of a percent).
-/

namespace BihLaw.Findings.Bih0071CrossCheck

open BihLaw

/-- The procedures (ZJN čl. 2 st. 1, čl. 85, čl. 87). -/
inductive Procedure where
  | open
  | restricted
  | negotiatedWithNotice
  | negotiatedWithoutNotice
  | competitiveDialogue
  | competitiveRequest
  | directAgreement
  | qualificationSystem
  deriving Repr, DecidableEq

/-- The procedures in which Pravilnik čl. 4 st. 1 allows an e-auction. -/
def Procedure.eAuctionAllowed : Procedure → Bool
  | .open | .restricted | .negotiatedWithNotice | .competitiveRequest | .qualificationSystem => true
  | _ => false

/-- A tenderer whose acceptable tender is in a procedure, at a given phase. -/
structure Situation where
  procedure : Procedure
  /-- number of acceptable tenders received (Pravilnik čl. 4 st. 2) -/
  acceptableTenders : Nat
  /-- the subject is intellectual work that cannot be ranked automatically (čl. 4 st. 3) -/
  intellectualWork : Bool
  /-- the e-auction is foreseen in the notice and in the tender documents (čl. 4 st. 4) -/
  eAuctionAnnounced : Bool
  /-- the deadline for tenders has expired -/
  afterTenderDeadline : Bool
  /-- the initial evaluation of tenders is done (čl. 3 tač. a, čl. 5 st. 1) -/
  afterInitialEvaluation : Bool
  deriving Repr, DecidableEq

/-- What the tenderer does with its price: keeps it, or submits a new price lowered by
`cutPermille` thousandths. -/
structure Conduct where
  changesPrice : Bool
  cutPermille : Nat
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o uslovima i načinu korištenja e-aukcije",
    gazette := "Službeni glasnik BiH 80/23", article }

/-- ZJN čl. 89 st. 2. Conditions: a tenderer in the "konkurentski zahtjev za dostavu ponuda", after
the expiry of "roka za dostavu ponuda". Duty: the total price "ne može mijenjati". -/
def priceFixed : Norm Situation Conduct :=
  { source := lawSrc "čl. 89 st. 2",
    scope := fun s => s.procedure = .competitiveRequest ∧ s.afterTenderDeadline = true,
    deontic := .duty fun _ c => c.changesPrice = false }

/-- Pravilnik čl. 4 st. 1–4 with čl. 3 tač. a and čl. 10 st. 1. Conditions: a procedure of čl. 4
st. 1, more than one acceptable tender, not intellectual work, the e-auction foreseen in the notice
and the tender documents, after the initial evaluation. Permission: "podnošenje novih cijena,
izmijenjenih naniže", each cut "u rasponu od 0,1% do 10%". -/
def eAuctionCut : Norm Situation Conduct :=
  { source := pravSrc "čl. 4 st. 1",
    scope := fun s => s.procedure.eAuctionAllowed = true ∧ 2 ≤ s.acceptableTenders ∧
      s.intellectualWork = false ∧ s.eAuctionAnnounced = true ∧ s.afterInitialEvaluation = true,
    deontic := .permission fun _ c => c.changesPrice = true ∧ 1 ≤ c.cutPermille ∧ c.cutPermille ≤ 100 }

/-- The witness: a competitive request for goods with two acceptable tenders, the e-auction
announced, after the deadline and the initial evaluation. -/
def witness : Situation :=
  { procedure := .competitiveRequest, acceptableTenders := 2, intellectualWork := false,
    eAuctionAnnounced := true, afterTenderDeadline := true, afterInitialEvaluation := true }

/-- A 5 % cut in the e-auction. -/
def cut : Conduct := { changesPrice := true, cutPermille := 50 }

theorem collide : Collide eAuctionCut priceFixed witness := by
  refine ⟨⟨⟨rfl, by decide, rfl, rfl, rfl⟩, fun e he => by cases he⟩,
    ⟨⟨rfl, rfl⟩, fun e he => by cases he⟩, cut, ⟨rfl, by decide, by decide⟩, ?_⟩
  show ¬ (true = false)
  decide

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled eAuctionCut priceFixed ∧ ¬ Settled priceFixed eAuctionCut :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails priceFixed eAuctionCut witness :=
  (superior_beats_posterior (a := priceFixed) (b := eAuctionCut) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- A competitive request for goods with an announced e-auction and two acceptable tenders: after
the deadline and the initial evaluation the Pravilnik lets a tenderer lower its price by 5 %, which
ZJN čl. 89 st. 2 forbids. -/
theorem conflict : GenuineConflict eAuctionCut priceFixed :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0071CrossCheck
