import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0148: e-auction held during an accepted extension of tender validity: new prices lowered (Pravilnik o e-aukciji čl. 3 tač. a, 4 st. 1) vs a tender that cannot be changed in the extension (ZJN čl. 60 st. 4)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text) and the Council of Ministers' Pravilnik o uslovima i načinu korištenja
e-aukcije (Službeni glasnik BiH 80/23, applied from 1 January 2024, čl. 14), adopted under ZJN čl. 123
st. 2. Formalized in MH-406.

ZJN čl. 60 (period of validity of the tender): the authority sets the period in the tender documents, at
least 30 days (st. 1); within it, it may ask the tenderers in writing to extend it to a given date (st. 2);
a tenderer that does not answer, refuses or does not extend its tender guarantee is taken to refuse and its
tender is not considered further (st. 3); a tenderer that agrees and notifies the authority in writing
extends the validity and must extend the guarantee, and 'U periodu produženja važenja ponude ponuda se ne
može mijenjati' (st. 4). The rulebook allows an e-auction in the open, restricted and negotiated procedure
with a notice, the competitive request and the qualification system (čl. 4 st. 1), where it is foreseen in
the notice and the tender documents (st. 4), more than one acceptable tender was received (st. 2) and the
subject is not unrankable intellectual work (st. 3); an e-auction is the submission of 'novih cijena,
izmijenjenih naniže' after the initial evaluation of the tenders (čl. 3 tač. a, čl. 5 st. 1), each lowering
of the tender's price ('snižavanje cijene ponude') between 0,1 % and 10 % of the price offered (čl. 10
st. 1), and the contract is offered on the lowered prices (čl. 10 st. 2).

Modelling choices.
* Situation: one acceptable tender in a procurement procedure, with the facts the rulebook's čl. 4 and čl. 5
  st. 1 make conditions, and the facts of ZJN čl. 60 st. 2–4 (an extension asked for in writing within the
  validity, agreed to in writing, the guarantee extended), with days counted from the deadline for tenders:
  the end of the original validity, the date it was extended to and the day of the conduct. Conduct: the
  lowering of the tender's price on that day, in tenths of a per cent of the price offered (0 = unchanged).
* 'U periodu produženja važenja ponude' is read as the added period: after the original validity ended and
  up to the date it was extended to. A wider reading (from the consent on) would only widen the law's scope;
  the witness lies in the added period on either reading.
* The law's sentence is read literally: any change of the tender in that period, whoever makes it and on
  whatever basis. The narrow reading (only changes made with or by reason of the extension) is the doubt the
  finding records for the cross-check; on it this module's law norm is too wide and the finding falls.
* The bylaw's permission has no date condition: neither the ZJN nor the rulebook ties the e-auction to the
  original validity (the decision on selection, which follows the e-auction, Pravilnik čl. 7 st. 5, may come
  in the extended period, ZJN čl. 70 st. 1).
* Čl. 123 st. 2 of the law delegates 'Elektronske nabavke, elektronska aukcija … način, rokovi i početak
  primjene' to a bylaw; it says nothing about setting aside čl. 60 st. 4, so no `yields` is encoded. The
  rulebook names no priority clause either.
* The rulebook's čl. 11 (authorities using the lowest price must foresee an e-auction in at least 60 % of
  the procedures of čl. 4 st. 1) is not needed: the permission alone collides.
-/

namespace BihLaw.Findings.Bih0148

/-- The kind of procedure (Pravilnik čl. 4 st. 1). -/
inductive Procedure where
  | open_
  | restricted
  | negotiatedWithNotice
  | competitiveRequest
  /-- The qualification system of ZJN čl. 85. -/
  | qualificationSystem
  /-- Any other (negotiated without notice, competitive dialogue, direct agreement, design contest). -/
  | other
  deriving Repr, DecidableEq

/-- One acceptable tender in a procurement procedure, on one day. Days are counted from the deadline
for tenders. -/
structure Situation where
  procedure : Procedure
  /-- The e-auction is foreseen in the procurement notice and the tender documents (Pravilnik čl. 4
  st. 4). -/
  eAuctionForeseen : Bool
  /-- Number of acceptable tenders received (Pravilnik čl. 4 st. 2, čl. 5 st. 1; ZJN čl. 2 st. 1 tač. l
  al. 1). -/
  acceptableTenders : Nat
  /-- Services or works whose subject is intellectual work that cannot be ranked by automatic methods
  (Pravilnik čl. 4 st. 3). -/
  intellectualUnrankable : Bool
  /-- The authority has made the initial evaluation of the tenders and entered the acceptable ones in
  e-Nabavke (Pravilnik čl. 3 tač. a, čl. 5 st. 1). -/
  initialEvaluationDone : Bool
  /-- The authority asked, in writing and within the period of validity, for the validity to be extended
  to a given date (ZJN čl. 60 st. 2). -/
  extensionRequested : Bool
  /-- The tenderer agreed to extend and notified the authority in writing (ZJN čl. 60 st. 4). -/
  agreedInWriting : Bool
  /-- The tenderer extended its tender guarantee, or none was required (ZJN čl. 60 st. 3, 4; čl. 61
  st. 2). Read so after the cross-check (MH-410): st. 3 removes only a tender whose required guarantee
  was not extended. -/
  guaranteeExtended : Bool
  /-- The last day of the original period of validity (ZJN čl. 60 st. 1). -/
  validUntil : Nat
  /-- The day the validity was extended to (ZJN čl. 60 st. 2). -/
  extendedUntil : Nat
  /-- The day of the conduct. -/
  day : Nat
  deriving Repr

/-- The tender's price on the day: by how many tenths of a per cent of the price offered it is
lowered (0 = unchanged). -/
abbrev Lowering := Nat

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o uslovima i načinu korištenja e-aukcije",
    gazette := "Službeni glasnik BiH 80/23", article }

/-- ZJN čl. 60 st. 4: "Ponuđač koji pristane produžiti period važenja ponude, i o tome u pisanoj formi
obavijesti ugovorni organ, produžava period važenja ponude i dužan je osigurati produženje garancije za
ozbiljnost ponude. U periodu produženja važenja ponude ponuda se ne može mijenjati." St. 2: "U periodu
važenja ponude, ugovorni organ može zahtijevati od ponuđača, u pisanoj formi, da produži period važenja do
određenog roka." St. 3: "Ako ponuđač ne odgovori na pismeni zahtjev … ili ne pristane produžiti rok važenja
ponude ili ne osigura produženje garancije za ozbiljnost ponude, smatra se da je ponuđač odbio zahtjev …".

Conditions encoded: an extension asked for in writing within the validity (st. 2), agreed to in writing
(st. 4), the guarantee extended (st. 3, 4: otherwise the tenderer is taken to refuse), and the day in the
period of the extension (after the original validity, up to the date it was extended to). No condition on
the procedure (čl. 60 stands in Dio drugi, Poglavlje II 'Provođenje postupka javne nabavke', Odjeljak C
'Ponuda'; the witness is an open procedure). Compliant: the tender unchanged. The ZJN has no exception to it
(čl. 57 st. 2 allows changes only before the deadline for tenders). -/
def noChangeInExtension : Norm Situation Lowering :=
  { source := lawSource "čl. 60 st. 4"
    scope := fun s =>
      s.extensionRequested = true ∧ s.agreedInWriting = true ∧ s.guaranteeExtended = true ∧
        s.validUntil < s.day ∧ s.day ≤ s.extendedUntil
    deontic := .duty fun _ l => l = 0 }

/-- Pravilnik čl. 4 st. 1: "E-Aukciju je moguće koristiti u postupku dodjele ugovora/okvirnog sporazuma
putem otvorenog i ograničenog postupka, pregovaračkog postupka sa objavom obavještenja o nabavci,
konkurentskog zahtjeva za dostavu ponuda i u sistemu kvalifikacije iz člana 85. …". St. 2: "U slučaju
prijema jedne prihvatljive ponude e-Aukcija se ne zakazuje." St. 3: "Ugovori o javnoj nabavci usluga ili
radova koji za predmet imaju intelektualni rad, a koji se ne mogu rangirati pomoću automatskih metoda
ocjene, ne mogu biti predmet e-Aukcije." St. 4: "E-Aukcija je moguća ako je predviđena u obavještenju o
nabavci i tenderskoj dokumentaciji." Čl. 3 tač. a: "\"E-Aukcija\" je elektronski proces provođenja dijela
postupka javne nabavke, koji uključuje podnošenje novih cijena, izmijenjenih naniže, … a odvija se nakon
početne ocjene ponuda …". Čl. 5 st. 1: "Prije zakazivanja e-Aukcije ugovorni organ vrši početnu ocjenu
ponuda, … te u sistem e-Nabavke unosi sve prihvatljive ponude …". Čl. 10 st. 1: "Svako snižavanje cijene
ponude je moguće u rasponu od 0,1% do 10% od ponuđene cijene."

Conditions encoded: one of the procedures of čl. 4 st. 1; the e-auction foreseen (st. 4); at least two
acceptable tenders (st. 2); not unrankable intellectual work (st. 3); after the initial evaluation (čl. 3
tač. a, čl. 5 st. 1). No condition on the day. Allowed: a lowering of 0,1 % to 10 %. -/
def eAuction : Norm Situation Lowering :=
  { source := rulebookSource "čl. 3 tač. a, čl. 4 st. 1–4, čl. 5 st. 1, čl. 10 st. 1"
    scope := fun s =>
      (s.procedure = .open_ ∨ s.procedure = .restricted ∨ s.procedure = .negotiatedWithNotice ∨
        s.procedure = .competitiveRequest ∨ s.procedure = .qualificationSystem) ∧
      s.eAuctionForeseen = true ∧ 2 ≤ s.acceptableTenders ∧ s.intellectualUnrankable = false ∧
      s.initialEvaluationDone = true
    deontic := .permission fun _ l => 1 ≤ l ∧ l ≤ 100 }

/-- Witness: an open procedure for goods, lowest price, three acceptable tenders, the e-auction foreseen.
The tenders are valid for 30 days from the deadline; an appeal suspends the procedure (ZJN čl. 110); on
day 25 the authority asks in writing for an extension to day 90, the tenderer agrees in writing and extends
its guarantee. After the appeal is decided the authority completes the initial evaluation and holds the
e-auction on day 60. -/
def witness : Situation :=
  { procedure := .open_, eAuctionForeseen := true, acceptableTenders := 3,
    intellectualUnrankable := false, initialEvaluationDone := true, extensionRequested := true,
    agreedInWriting := true, guaranteeExtended := true, validUntil := 30, extendedUntil := 90, day := 60 }

theorem collide : Collide eAuction noChangeInExtension witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, by decide, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, by decide⟩,
    (50 : Nat), ⟨by decide, by decide⟩, by decide⟩

/-- The witness in words: in an open procedure with three acceptable tenders and the e-auction foreseen,
the tenderer agreed in writing to extend the validity of its tender from day 30 to day 90 and extended its
guarantee; in the e-auction on day 60, after the initial evaluation, it lowers its price by 5 %. The
rulebook allows that lowering (čl. 3 tač. a, čl. 4 st. 1–4, čl. 5 st. 1, čl. 10 st. 1); ZJN čl. 60 st. 4
forbids any change of the tender in the period of the extension. The rulebook is a bylaw of the law,
neither text yields to the other, and specialis and posterior do not reach across ranks: the collision is
genuine. -/
theorem conflict : GenuineConflict eAuction noChangeInExtension :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Within the original validity the law's sentence does not reach: an e-auction held then collides with
nothing here. -/
theorem no_collision_before_extension (s : Situation) (h : s.day ≤ s.validUntil) :
    ¬ Collide eAuction noChangeInExtension s := by
  intro ⟨_, ⟨⟨_, _, _, hlt, _⟩, _⟩, _⟩
  omega

/-- Nor where the tenderer did not agree to extend (its tender is then not considered further, ZJN
čl. 60 st. 3). -/
theorem no_collision_without_consent (s : Situation) (h : s.agreedInWriting = false) :
    ¬ Collide eAuction noChangeInExtension s := by
  intro ⟨_, ⟨⟨_, ha, _⟩, _⟩, _⟩
  rw [h] at ha
  cases ha

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Situation) (ha : noChangeInExtension.applies s) (hb : eAuction.applies s) :
    Prevails noChangeInExtension eAuction s :=
  (superior_beats_posterior (a := noChangeInExtension) (b := eAuction) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0148
