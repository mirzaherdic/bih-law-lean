import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0148, cross-check (MH-410)

Second formalization, written without reading `BihLaw.Findings.Bih0148` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` and
`corpus/state/pravilnik-o-uslovima-i-nacinu-koristenja-e-aukcije/`.

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; amendments applied
by the corpus; čl. 60 and čl. 70 were not amended):

* čl. 60 st. 1: the contracting authority sets the period of validity in the tender documents, not
  shorter than 30 days.
* čl. 60 st. 2: "U periodu važenja ponude, ugovorni organ može zahtijevati od ponuđača, u pisanoj
  formi, da produži period važenja do određenog roka. Svaki ponuđač ima pravo odbiti takav zahtjev
  …"
* čl. 60 st. 3: a tenderer who does not answer, does not agree "ili ne osigura produženje garancije
  za ozbiljnost ponude" is deemed to have refused, "te se njegova ponuda ne razmatra u daljnjem toku
  postupka".
* čl. 60 st. 4: "Ponuđač koji pristane produžiti period važenja ponude, i o tome u pisanoj formi
  obavijesti ugovorni organ, produžava period važenja ponude i dužan je osigurati produženje
  garancije za ozbiljnost ponude. U periodu produženja važenja ponude ponuda se ne može mijenjati."
* čl. 70 st. 1: the selection or cancellation decision is taken within the validity period "odnosno
  u produženom periodu roka važenja ponuda, u skladu s članom 60. stav (2) ovog zakona": the law
  expects the procedure, evaluation included, to go on during an extension.
* čl. 123 st. 2: "Elektronske nabavke, elektronska aukcija i dinamički sistem kupovine, način, rokovi
  i početak primjene bit će definirani podzakonskim aktom koji donosi Vijeće ministara BiH, …"

**The bylaw.** Pravilnik o uslovima i načinu korištenja e-aukcije (Službeni glasnik BiH 80/23),
adopted by the Council of Ministers under ZJN čl. 123 st. 2; in force on the eighth day after
publication, applied from 1 January 2024 (čl. 14); ZJN čl. 60 st. 4 has applied unchanged since
39/14, so both govern any day from 1 January 2024:

* čl. 3 tač. a: "'E-Aukcija' je elektronski proces provođenja dijela postupka javne nabavke, koji
  uključuje podnošenje novih cijena, izmijenjenih naniže, i/ili novih vrijednosti određenih elemenata
  ponude, a odvija se nakon početne ocjene ponuda …"
* čl. 4 st. 1: "E-Aukciju je moguće koristiti u postupku dodjele ugovora/okvirnog sporazuma putem
  otvorenog i ograničenog postupka, pregovaračkog postupka sa objavom obavještenja o nabavci,
  konkurentskog zahtjeva za dostavu ponuda i u sistemu kvalifikacije …"; st. 2: not with one
  acceptable tender; st. 3: not for intellectual services or works that cannot be ranked
  automatically; st. 4: only "ako je predviđena u obavještenju o nabavci i tenderskoj dokumentaciji".
* čl. 5 st. 1 and čl. 6 st. 6: only the acceptable tenders are entered and their tenderers invited.
* čl. 7 st. 5: "Ugovorni organ po završetku e-Aukcije donosi odluku o izboru ili poništenju postupka
  javne nabavke." The e-auction precedes the decision of ZJN čl. 70 st. 1, which may fall in the
  extended period.
* čl. 10 st. 1: "Svako snižavanje cijene ponude je moguće u rasponu od 0,1% do 10% od ponuđene
  cijene."; st. 2: the positions of the tender are reduced by the same percentage and the contract
  is offered at the reduced prices.

Neither act says when, relative to the validity period, the e-auction is held; nothing in the
Pravilnik confines it to the original period.

**The collision.** An open procedure, an e-auction announced in the notice and the tender documents,
two acceptable tenders, no tender guarantee required. During the original validity period the
contracting authority asks in writing for an extension; the tenderer agrees in writing. In the
extended period, after the initial evaluation, the e-auction is held and the tenderer lowers its
price by 5 %. The Pravilnik allows it (čl. 3 tač. a, čl. 4 st. 1, čl. 10 st. 1); ZJN čl. 60 st. 4
forbids changing the tender in the extended period. A bylaw against its law, neither yielding:
genuine (`conflict`); the law prevails (`law_prevails`).

**Readings.**

* The tender's price is part of the tender (ZJN čl. 63 st. 4 tač. b "ukupna cijena navedena u
  ponudi"; Pravilnik čl. 3 tač. a calls them "nove cijene … elemenata ponude", čl. 10 st. 2 reduces
  the positions of the tender), so a new, lower price changes the tender.
* "U periodu produženja važenja ponude ponuda se ne može mijenjati" is read as written: a ban for
  the whole extended period, not only on changes made in the answer to the extension request. A
  purposive reading (the extension may not be used to renegotiate; a step announced in the tender
  documents is no change "of the tender") would remove the collision; the text does not say so.
* St. 3 is an `Exception` to both norms: a tender whose guarantee is required and not extended is
  deemed refused and "ne razmatra u daljnjem toku postupka", so it is neither bound by st. 4 nor in
  the e-auction. The witness requires no guarantee (čl. 61 st. 2: "može zahtijevati").
* Čl. 123 st. 2 delegates "način, rokovi i početak primjene" of the e-auction; it names no
  departure from čl. 60 st. 4 and is not read as a `yields` clause of it.
* The Pravilnik's conditions are encoded: the procedure (čl. 4 st. 1), at least two acceptable
  tenders and the tenderer's own among them (st. 2, čl. 5 st. 1), not intellectual work (st. 3),
  foreseen in the notice and the tender documents (st. 4), after the initial evaluation (čl. 3
  tač. a), and the cut within 0,1 % to 10 % (čl. 10 st. 1, in thousandths).
-/

namespace BihLaw.Findings.Bih0148CrossCheck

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

/-- One tenderer's tender in a procedure, at a given moment. -/
structure Situation where
  procedure : Procedure
  /-- number of acceptable tenders entered (Pravilnik čl. 4 st. 2, čl. 5 st. 1) -/
  acceptableTenders : Nat
  /-- this tenderer's tender is one of them (čl. 5 st. 1, čl. 6 st. 6) -/
  ownTenderAcceptable : Bool
  /-- the subject is intellectual work that cannot be ranked automatically (čl. 4 st. 3) -/
  intellectualWork : Bool
  /-- the e-auction is foreseen in the notice and in the tender documents (čl. 4 st. 4) -/
  eAuctionAnnounced : Bool
  /-- the initial evaluation of tenders is done (čl. 3 tač. a, čl. 5 st. 1) -/
  afterInitialEvaluation : Bool
  /-- in the validity period the authority asked in writing to extend it to a set date (ZJN čl. 60
  st. 2) -/
  extensionRequested : Bool
  /-- the tenderer agreed and informed the authority in writing (čl. 60 st. 4) -/
  agreedInWriting : Bool
  /-- a tender guarantee was required (čl. 61 st. 2) -/
  guaranteeRequired : Bool
  /-- the tenderer secured the extension of the guarantee (čl. 60 st. 3, 4) -/
  guaranteeExtended : Bool
  /-- the moment lies in the extended period of validity (after the original period ended) -/
  inExtendedPeriod : Bool
  deriving Repr, DecidableEq

/-- What the tenderer does with its tender: keeps it, or submits a new price lowered by
`cutPermille` thousandths. -/
structure Conduct where
  changesTender : Bool
  cutPermille : Nat
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o uslovima i načinu korištenja e-aukcije",
    gazette := "Službeni glasnik BiH 80/23", article }

/-- ZJN čl. 60 st. 3: where a guarantee was required and its extension not secured, the tenderer is
deemed to have refused and "njegova ponuda ne razmatra u daljnjem toku postupka". -/
def deemedRefused : Exception Situation :=
  { source := lawSrc "čl. 60 st. 3",
    holds := fun s => s.guaranteeRequired = true ∧ s.guaranteeExtended = false }

/-- ZJN čl. 60 st. 4 sentence 2, with st. 2. Conditions: the authority asked "u periodu važenja
ponude … u pisanoj formi" to extend it (st. 2); the tenderer "pristane produžiti period važenja
ponude, i o tome u pisanoj formi obavijesti ugovorni organ" (st. 4); "U periodu produženja važenja
ponude". Exception: st. 3. Duty: "ponuda se ne može mijenjati". -/
def noChangeInExtension : Norm Situation Conduct :=
  { source := lawSrc "čl. 60 st. 4",
    scope := fun s => s.extensionRequested = true ∧ s.agreedInWriting = true ∧
      s.inExtendedPeriod = true,
    exceptions := [deemedRefused],
    deontic := .duty fun _ c => c.changesTender = false }

/-- Pravilnik čl. 4 st. 1–4 with čl. 3 tač. a, čl. 5 st. 1 and čl. 10 st. 1. Conditions: a
procedure of čl. 4 st. 1, more than one acceptable tender and the tenderer's own among them, not
intellectual work, the e-auction foreseen in the notice and the tender documents, "nakon početne
ocjene ponuda". Exception: ZJN čl. 60 st. 3 (a tender deemed refused is not considered further).
Permission: "podnošenje novih cijena, izmijenjenih naniže", each cut "u rasponu od 0,1% do 10%". -/
def eAuctionCut : Norm Situation Conduct :=
  { source := pravSrc "čl. 4 st. 1",
    scope := fun s => s.procedure.eAuctionAllowed = true ∧ 2 ≤ s.acceptableTenders ∧
      s.ownTenderAcceptable = true ∧ s.intellectualWork = false ∧ s.eAuctionAnnounced = true ∧
      s.afterInitialEvaluation = true,
    exceptions := [deemedRefused],
    deontic := .permission fun _ c => c.changesTender = true ∧ 1 ≤ c.cutPermille ∧ c.cutPermille ≤ 100 }

/-- The witness: an open procedure with two acceptable tenders, the e-auction announced, no
guarantee required, the validity extended at the authority's written request with the tenderer's
written consent, after the initial evaluation, in the extended period. -/
def witness : Situation :=
  { procedure := .open, acceptableTenders := 2, ownTenderAcceptable := true,
    intellectualWork := false, eAuctionAnnounced := true, afterInitialEvaluation := true,
    extensionRequested := true, agreedInWriting := true, guaranteeRequired := false,
    guaranteeExtended := false, inExtendedPeriod := true }

/-- A 5 % cut in the e-auction. -/
def cut : Conduct := { changesTender := true, cutPermille := 50 }

theorem noExceptionAtWitness : ∀ e ∈ [deemedRefused], ¬ e.holds witness := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  intro h
  exact absurd h.1 (by decide)

theorem collide : Collide eAuctionCut noChangeInExtension witness := by
  refine ⟨⟨⟨rfl, by decide, rfl, rfl, rfl, rfl⟩, noExceptionAtWitness⟩,
    ⟨⟨rfl, rfl, rfl⟩, noExceptionAtWitness⟩, cut, ⟨rfl, by decide, by decide⟩, ?_⟩
  show ¬ (true = false)
  decide

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled eAuctionCut noChangeInExtension ∧
    ¬ Settled noChangeInExtension eAuctionCut :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails noChangeInExtension eAuctionCut witness :=
  (superior_beats_posterior (a := noChangeInExtension) (b := eAuctionCut) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- An open procedure with an announced e-auction, two acceptable tenders and no tender guarantee:
the authority asked in writing to extend the validity and the tenderer agreed in writing; in the
extended period, after the initial evaluation, the Pravilnik lets the tenderer lower its price by
5 % in the e-auction, which ZJN čl. 60 st. 4 forbids ("ponuda se ne može mijenjati"). -/
theorem conflict : GenuineConflict eAuctionCut noChangeInExtension :=
  ⟨witness, collide, unsettled⟩

/-- In the original validity period (no extension), čl. 60 st. 4 does not govern: the e-auction
collides with it only in an extended period. -/
theorem no_collision_without_extension (s : Situation) (h : s.inExtendedPeriod = false) :
    ¬ Collide eAuctionCut noChangeInExtension s := by
  intro hc
  have := hc.2.1.1.2.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih0148CrossCheck
