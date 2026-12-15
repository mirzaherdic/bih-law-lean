import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0071: e-auction in the competitive request: price lowered after the deadline (Pravilnik o e-aukciji čl. 3 tač. a, 4 st. 1, 10 st. 1) vs one price that cannot be changed after the deadline (ZJN čl. 89 st. 2)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text) and the Council of Ministers' Pravilnik o uslovima i načinu korištenja
e-aukcije (Službeni glasnik BiH 80/23, applied from 1 January 2024), adopted under ZJN čl. 123 st. 2.
Formalized in MH-115.

In the competitive request for tenders (konkurentski zahtjev, ZJN čl. 87 st. 1 tač. a, st. 2, čl. 88),
'Svaki ponuđač može ponuditi samo jednu cijenu, i to ukupnu cijenu, koju ne može mijenjati nakon isteka
roka za dostavu ponuda' (čl. 89 st. 2). The rulebook allows an e-auction in that procedure (čl. 4 st. 1:
'konkurentskog zahtjeva za dostavu ponuda'); an e-auction is the submission of 'novih cijena, izmijenjenih
naniže' after the initial evaluation of the tenders (čl. 3 tač. a, čl. 5 st. 1), each lowering between
0,1 % and 10 % of the price offered (čl. 10 st. 1).

Witness: a competitive request for goods, lowest price, three acceptable tenders, the e-auction announced
in the notice and the tender documents. In the e-auction a tenderer lowers its price by 5 %. The rulebook
allows it; the law forbids any change of the price after the deadline for tenders, which the e-auction
necessarily follows (the initial evaluation is of the tenders received by the deadline).

Modelling choices.
* Situation: a procurement procedure with the facts the rulebook's čl. 4 makes conditions (kind of
  procedure, e-auction foreseen in the notice and the tender documents, number of acceptable tenders,
  intellectual services or works that cannot be ranked automatically). Conduct: the lowering of a
  tenderer's price after the deadline, in tenths of a per cent of the price offered (0 = unchanged).
* The rulebook's čl. 11 (authorities using the lowest price must foresee an e-auction in at least 60 % of
  the procedures of čl. 4 st. 1) is not needed: the permission alone collides.
* Čl. 123 st. 2 of the law delegates 'Elektronske nabavke, elektronska aukcija … način, rokovi i početak
  primjene' to a bylaw; it says nothing about setting aside čl. 89 st. 2, so no `yields` is encoded. The
  law names the e-auction nowhere else.
-/

namespace BihLaw.Findings.Bih0071

/-- The kind of procedure. -/
inductive Procedure where
  | open_
  | restricted
  | negotiatedWithNotice
  | competitiveRequest
  /-- The qualification system of ZJN čl. 85. -/
  | qualificationSystem
  /-- Any other (negotiated without notice, competitive dialogue, direct agreement, …). -/
  | other
  deriving Repr, DecidableEq

structure Procurement where
  procedure : Procedure
  /-- The e-auction is foreseen in the procurement notice and the tender documents (čl. 4 st. 4). -/
  eAuctionForeseen : Bool
  /-- Number of acceptable tenders (čl. 4 st. 2). -/
  acceptableTenders : Nat
  /-- Services or works whose subject is intellectual work that cannot be ranked automatically
  (čl. 4 st. 3). -/
  intellectual : Bool
  deriving Repr

/-- A tenderer's price after the deadline for tenders: by how many tenths of a per cent of the price
offered it is lowered (0 = unchanged). -/
abbrev Lowering := Nat

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o uslovima i načinu korištenja e-aukcije",
    gazette := "Službeni glasnik BiH 80/23", article }

/-- ZJN čl. 89 st. 2: "Svaki ponuđač može ponuditi samo jednu cijenu, i to ukupnu cijenu, koju ne može
mijenjati nakon isteka roka za dostavu ponuda. Ugovorni organ ne može pregovarati o ponudi, kao ni o
cijeni."

Conditions encoded: the competitive request for tenders (čl. 89 governs 'Dodjela ugovora u postupku
konkurentskog zahtjeva'). Compliant: the price not changed after the deadline. -/
def onePrice : Norm Procurement Lowering :=
  { source := lawSource "čl. 89 st. 2"
    scope := fun p => p.procedure = .competitiveRequest
    deontic := .duty fun _ l => l = 0 }

/-- Pravilnik čl. 4 st. 1: "E-Aukciju je moguće koristiti u postupku dodjele ugovora/okvirnog sporazuma
putem otvorenog i ograničenog postupka, pregovaračkog postupka sa objavom obavještenja o nabavci,
konkurentskog zahtjeva za dostavu ponuda i u sistemu kvalifikacije iz člana 85. …". St. 2: "U slučaju
prijema jedne prihvatljive ponude e-Aukcija se ne zakazuje." St. 3: "Ugovori o javnoj nabavci usluga ili
radova koji za predmet imaju intelektualni rad, a koji se ne mogu rangirati pomoću automatskih metoda
ocjene, ne mogu biti predmet e-Aukcije." St. 4: "E-Aukcija je moguća ako je predviđena u obavještenju o
nabavci i tenderskoj dokumentaciji." Čl. 3 tač. a: "\"E-Aukcija\" je elektronski proces provođenja dijela
postupka javne nabavke, koji uključuje podnošenje novih cijena, izmijenjenih naniže, … a odvija se nakon
početne ocjene ponuda …". Čl. 10 st. 1: "Svako snižavanje cijene ponude je moguće u rasponu od 0,1% do
10% od ponuđene cijene."

Conditions encoded: one of the procedures of čl. 4 st. 1; the e-auction foreseen; at least two acceptable
tenders; not intellectual work. Allowed: a lowering of 0,1 % to 10 %. -/
def eAuction : Norm Procurement Lowering :=
  { source := rulebookSource "čl. 3 tač. a, čl. 4 st. 1–4, čl. 10 st. 1"
    scope := fun p =>
      (p.procedure = .open_ ∨ p.procedure = .restricted ∨ p.procedure = .negotiatedWithNotice ∨
        p.procedure = .competitiveRequest ∨ p.procedure = .qualificationSystem) ∧
      p.eAuctionForeseen = true ∧ 2 ≤ p.acceptableTenders ∧ p.intellectual = false
    deontic := .permission fun _ l => 1 ≤ l ∧ l ≤ 100 }

/-- Witness: a competitive request for goods with three acceptable tenders and the e-auction announced. -/
def witness : Procurement :=
  { procedure := .competitiveRequest, eAuctionForeseen := true, acceptableTenders := 3,
    intellectual := false }

theorem collide : Collide eAuction onePrice witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr (Or.inr (Or.inl rfl))), rfl, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl,
    (50 : Nat), ⟨by decide, by decide⟩, by decide⟩

/-- The witness in words: in a competitive request with three acceptable tenders and the e-auction
announced, a tenderer lowers its price by 5 % in the e-auction, after the initial evaluation. The
rulebook allows it (čl. 4 st. 1–4, čl. 10 st. 1); ZJN čl. 89 st. 2 forbids changing the one total price
after the deadline for tenders. The rulebook is a bylaw of the law, neither text yields to the other, and
specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict eAuction onePrice :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Outside the competitive request the law has no such rule: in an open procedure the e-auction
collides with nothing here. -/
theorem no_collision_open (p : Procurement) (h : p.procedure = .open_) : ¬ Collide eAuction onePrice p := by
  intro ⟨_, ⟨hs, _⟩, _⟩
  simp [onePrice, h] at hs

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (p : Procurement) (ha : onePrice.applies p) (hb : eAuction.applies p) :
    Prevails onePrice eAuction p :=
  (superior_beats_posterior (a := onePrice) (b := eAuction) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0071
