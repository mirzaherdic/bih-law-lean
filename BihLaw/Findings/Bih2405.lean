import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2405: fine collected at once, on the spot and whole (state Zakon o veterinarstvu čl. 94, 96) vs eight days to pay half of it or to ask for a court decision (state Zakon o prekršajima čl. 30 st. 2, čl. 32 st. 2)

Formalized in MH-1812. This module also holds what BIH-2406 shares: the situation type, the two rules of the misdemeanour law and the general theorems.

**The state law on misdemeanours** ("ZP"): Zakon o prekršajima, Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20.
* čl. 1: 'Ovim Zakonom propisuje se postupanje ovlaštenih organa u Bosni i Hercegovini kada odlučuju o prekršajima propisanim zakonima i drugim
  propisima institucija Bosne i Hercegovine …'. An inspector is an 'ovlašteni organ' (čl. 3 st. 1 tač. a podtač. 2).
* čl. 26 st. 1: such a body starts proceedings 'a) izdavanjem prekršajnog naloga; ili b) podnošenjem zahtjeva za pokretanje prekršajnog postupka
  nadležnom sudu'. Čl. 27 st. 2: an order may be issued only for a fixed or computed fine, or where the body chooses the lowest one. So a fixed fine
  the inspector imposes is imposed by an order.
* čl. 30 st. 2 (81/15): 'Ako lice prihvati odgovornost za prekršaj i u roku od osam dana od dana prijema prekršajnog naloga plati polovinu od punog
  iznosa izrečene novčane kazne utvrđene prekršajnim nalogom, oslobađa se plaćanja druge polovine izrečene novčane kazne.'
* čl. 32 st. 2: 'Ako okrivljeni zahtijeva sudsko odlučivanje, sankcije određene u prekršajnom nalogu smatrat će se ništavnim.' (st. 1 and čl. 28 st. 1
  tač. l: within eight days of delivery; čl. 5 st. 1: everyone charged has the right to demand it.)
* Exceptions: čl. 27 st. 5 'Prekršajni nalog ne može biti izdat prema maloljetniku.'; čl. 33, a person without residence in BiH may be offered to pay
  at the nearest police station, and is otherwise deemed to have asked for the court.

**The veterinary law**: Zakon o veterinarstvu u Bosni i Hercegovini, Službeni glasnik BiH 34/02 (published 22. 11. 2002, in force on the eighth day, čl. 103).
* čl. 94 st. 1: 'Novčanom kaznom od 2.600 KM, koja se naplaćuje odmah na licu mjesta, za prekršaj će se kazniti pravno lice: …'; st. 2 (870 KM, the
  responsible person) and st. 3 (1.740 KM, a natural person in an independent business) use the same words.
* čl. 94 st. 4: 'Mandatne kazne utvrđene ovim zakonom izriču i naplaćuju nadležni veterinarski inspektori zavisno od vrste učinjenog prekršaja.'
* čl. 96: 'Novčanom kaznom od 260 KM, koja se naplaćuje odmah na licu mjesta, kaznit će se fizičko lice koje učini prekršaj iz člana 94. stav 1.'

**Does 'naplaćuje se odmah na licu mjesta' set a procedure, or only name a kind of fine? Read here: it sets one.** The words say when, where and (st. 4)
by whom the fine is collected, and the law keeps the on-the-spot fines apart from those for which the inspector goes to the court (čl. 93 st. 4). It does
not refer to a law on misdemeanours. If the words only name the kind of fine and leave collection to the misdemeanour law of the day, nothing
collides (`no_conflict_if_kind_only`).

Modelling choices.
* Conduct: what is paid on the spot, what is paid later within the eight days, and whether a court decision is asked for.
* The rules of the ZP are permissions of the person fined. One who pays the whole at once of their own will uses neither and breaks neither law; the
  conflict is about the person who keeps to what the ZP allows, and the inspector who has to collect at once.
* The situation is one misdemeanour of a regulation of BiH for which an inspector (or another authorised body) imposes a fine, found in one of the
  ways of ZP čl. 27 st. 1, as an offence dealt with on the spot is.

**Priority.** One legal order, one rank, no clause on either side (the ZP has nothing like čl. 113 st. 2 of the FBiH misdemeanour law). The veterinary law is
narrower and earlier; the ZP is general and later. *Lex specialis* and *lex posterior* point opposite ways, so nothing settles the pair.
-/

namespace BihLaw.Findings.Bih2405

open BihLaw

inductive Offender where
  | natural
  /-- a natural person, in connection with an independent business -/
  | trader
  /-- the responsible person of a legal person -/
  | responsible
  | legal
  deriving Repr, DecidableEq

/-- The provision that lays the fine down. -/
inductive Provision where
  /-- Zakon o veterinarstvu u Bosni i Hercegovini čl. 94 st. 1 (the offences also of čl. 96). -/
  | veterinary94
  /-- Zakon o fitofarmaceutskim sredstvima Bosne i Hercegovine čl. 61 st. 1. -/
  | plantProtection61
  | other
  deriving Repr, DecidableEq

/-- How the fine imposed stands to ZP čl. 27 st. 2. -/
inductive FineKind where
  | fixed
  | computed
  /-- the lowest fine of a range, chosen by the body -/
  | lowest
  /-- above the lowest fine of a range: no order is possible -/
  | higher
  deriving Repr, DecidableEq

/-- A misdemeanour of a regulation of BiH for which an authorised body imposes a fine. -/
structure Case where
  offender : Offender
  provision : Provision
  kind : FineKind
  /-- the fine imposed, in KM -/
  fine : Nat
  /-- the offender is a minor (ZP čl. 27 st. 5) -/
  minor : Bool
  /-- residence (for a legal person, seat) in BiH (ZP čl. 33) -/
  resident : Bool
  deriving Repr

/-- What happens to the fine, amounts in KM. -/
structure Payment where
  onSpot : Nat
  /-- paid later, within eight days of delivery -/
  withinEight : Nat
  /-- a court decision is asked for within the eight days -/
  courtAsked : Bool
  deriving Repr

/-! ## The state law on misdemeanours -/

def zpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

def minorException : Exception Case :=
  { source := zpSource "čl. 27 st. 5", holds := fun s => s.minor = true }

def nonResidentException : Exception Case :=
  { source := zpSource "čl. 33", holds := fun s => s.resident = false }

/-- ZP čl. 30 st. 2 (quoted above). Condition: a fine for which an order is the form (čl. 27 st. 2). Exceptions: minors, persons without residence in BiH.
Allowed: accepting responsibility and paying, within the eight days, half of the fine and no more. Dated by 81/15 (published 19. 10. 2015). -/
def halfPrice : Norm Case Payment :=
  { source := zpSource "čl. 30 st. 2"
    enacted := 20151027
    scope := fun s => s.kind ≠ .higher
    exceptions := [minorException, nonResidentException]
    deontic := .permission fun s p => p.courtAsked = false ∧ 2 * (p.onSpot + p.withinEight) = s.fine }

/-- ZP čl. 32 st. 2 (quoted above), dated by 41/07 (published 4. 6. 2007, in force on the eighth day; a later date would not change the result). Same condition; exception: minors. Allowed: asking for a
court decision and paying nothing on the order. -/
def courtDecision : Norm Case Payment :=
  { source := zpSource "čl. 32 st. 2"
    enacted := 20070612
    scope := fun s => s.kind ≠ .higher
    exceptions := [minorException]
    deontic := .permission fun _ p => p.courtAsked = true ∧ p.onSpot = 0 ∧ p.withinEight = 0 }

/-! ## The shape of the on-the-spot fine -/

/-- 'Novčanom kaznom od … KM, koja se naplaćuje odmah na licu mjesta, kaznit će se …'. Conditions: an offence of `p`, an offender for whom `amount` gives a
fine, and that fixed fine. Compliant: the whole fine is collected on the spot. -/
def onSpotFine (src : Source) (inForce : Nat) (p : Provision) (amount : Offender → Option Nat) : Norm Case Payment :=
  { source := src
    enacted := inForce
    scope := fun s => s.provision = p ∧ s.kind = .fixed ∧ amount s.offender = some s.fine
    deontic := .duty fun s c => c.onSpot = s.fine }

/-- An earlier special law that collides with a later general one of the same order and rank is in genuine conflict with it. -/
theorem genuine_of_earlier_special {S C : Type} {a b : Norm S C} {s : S} (hc : Collide a b s)
    (hord : SameOrder a b) (hrank : SameRank a b) (hact : a.source.act ≠ b.source.act)
    (hpos : 0 < a.enacted) (hlt : a.enacted < b.enacted) (hspec : MoreSpecific a b) : GenuineConflict a b :=
  have h := unsettled_specialis_posterior (a := a) (b := b) ⟨hord, hrank, hspec⟩
    ⟨hord.symm, hrank.symm, hact.symm, hpos, hlt⟩
  ⟨s, hc, h.1, h.2⟩

/-- The on-the-spot fines of one provision are fewer than the fines for which an order is the form. -/
theorem narrower (src : Source) (d : Nat) (p : Provision) (hp : p ≠ .other) (amount : Offender → Option Nat) (b : Norm Case Payment)
    (hb : ∀ s, b.scope s ↔ s.kind ≠ .higher) : MoreSpecific (onSpotFine src d p amount) b :=
  ⟨fun s h => (hb s).2 fun he => FineKind.noConfusion (h.2.1.symm.trans he),
    { offender := .natural, provision := .other, kind := .fixed, fine := 100, minor := false, resident := true },
    (hb _).2 (fun h => FineKind.noConfusion h), fun h => hp h.1.symm⟩

/-- The reading not taken: the words name a kind of fine and ask nothing about its collection. -/
def kindOnly (n : Norm Case Payment) : Norm Case Payment :=
  { n with deontic := .duty fun _ _ => True }

theorem no_conflict_if_kind_only (n : Norm Case Payment) :
    ¬ GenuineConflict (kindOnly n) halfPrice ∧ ¬ GenuineConflict (kindOnly n) courtDecision :=
  ⟨fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial, fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial⟩

/-! ## The veterinary law -/

def veterinarySource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 34/02", article := "čl. 94 st. 1–4, čl. 96" }

/-- Čl. 94 st. 1, 2, 3 and čl. 96, in KM. -/
def veterinaryFine : Offender → Option Nat
  | .legal => some 2600
  | .responsible => some 870
  | .trader => some 1740
  | .natural => some 260

/-- Čl. 94 st. 1 to 4 and čl. 96 (quoted above). Conditions: an offence of čl. 94 st. 1, with the fixed fine of the offender's class. -/
def veterinary : Norm Case Payment :=
  onSpotFine veterinarySource 20021130 .veterinary94 veterinaryFine

/-- The owner of an animal without the prescribed marking (čl. 94 st. 1 tač. d), a natural person: 260 KM (čl. 96). -/
def witness : Case :=
  { offender := .natural, provision := .veterinary94, kind := .fixed, fine := 260, minor := false, resident := true }

theorem veterinary_applies : veterinary.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- The witness in words: an inspector finds that an owner living in BiH has not had an animal marked as prescribed. The fine is fixed, 260 KM. The veterinary
law has the inspector collect the 260 KM at once. The ZP lets the person pay 130 KM within eight days and be free of the rest. -/
theorem conflict : GenuineConflict veterinary halfPrice :=
  genuine_of_earlier_special (s := witness)
    ⟨veterinary_applies, ⟨fun h => FineKind.noConfusion h, by simp [halfPrice, minorException, nonResidentException, witness]⟩,
      ⟨0, 130, false⟩, ⟨rfl, rfl⟩, by decide⟩
    rfl rfl (by decide) (by decide) (by decide) (narrower _ _ .veterinary94 (by decide) _ _ fun _ => Iff.rfl)

/-- The same person may instead ask for a court decision, which voids the fine: nothing is due on the spot. This does not rest on 81/15. -/
theorem conflict_court : GenuineConflict veterinary courtDecision :=
  genuine_of_earlier_special (s := witness)
    ⟨veterinary_applies, ⟨fun h => FineKind.noConfusion h, by simp [courtDecision, minorException, witness]⟩,
      ⟨0, 0, true⟩, ⟨rfl, rfl, rfl⟩, by decide⟩
    rfl rfl (by decide) (by decide) (by decide) (narrower _ _ .veterinary94 (by decide) _ _ fun _ => Iff.rfl)

end BihLaw.Findings.Bih2405
