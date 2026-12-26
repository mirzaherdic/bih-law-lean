import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2408: the Concessions Commission fines a concessionaire's responsible persons 1.000 to 10.000 KM itself (state Zakon o koncesijama čl. 33 st. 1) vs an authorised body may impose only a fixed, computed or lowest fine (state Zakon o prekršajima čl. 27 st. 2)

Formalized in MH-1812.

**The concessions law**: Zakon o koncesijama Bosne i Hercegovine, Službeni glasnik BiH 32/02, 56/04 (32/02 published 7. 11. 2002, in force on the eighth day,
čl. 36; 56/04 changed only čl. 31).
* čl. 33 st. 1: 'Komisija će kazniti novčanom kaznom u iznosu od 1.000 KM do 10.000 KM odgovorna lica i službenike koncesionara koji daju lažne izjave radi
  obezbjeđenja transfera udjela, dionica ili uvjerenja o dionicama ili na osnovu kojih Komisija izda odobrenje za transfer (član 30. stav 1.).'
* čl. 16: 'U isključivoj nadležnosti Komisije je: … e) vođenje postupka u slučaju prekršaja iz člana 33.'

**The state law on misdemeanours** ("ZP"): Zakon o prekršajima, Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20.
* čl. 26 st. 1: an authorised body starts proceedings 'a) izdavanjem prekršajnog naloga; ili b) podnošenjem zahtjeva za pokretanje prekršajnog postupka
  nadležnom sudu'.
* čl. 27 st. 2: 'Prekršajni nalog se može izdati samo u slučajevima kada odgovarajući zakon ili drugi propis određuje fiksnu novčanu kaznu, kada
  novčana kazna može biti izračunata korištenjem matematičke formule, ili kada ovlašteni organ odluči da izrekne minimalnu novčanu kaznu …'
* čl. 9: 'Za postupanje po prekršajima propisanim zakonima i drugim propisima Bosne i Hercegovine stvarno su nadležni sudovi …'

**Does 'Komisija će kazniti' set a procedure, or only name the body that acts? Read here: it sets one.** Čl. 16 tač. e gives the Commission the *conduct* of
the proceedings ('vođenje postupka'), not only their start, and exclusively. Čl. 33 st. 6 ('Pravo na pokretanje postupka u slučaju prekršaja …') limits that
right in time and names no court. That these are misdemeanours the law says itself (čl. 16 tač. e, 33 st. 6, 34). If čl. 33 st. 1 only names the body that acts,
in the forms of the misdemeanour law of the day, nothing collides (`no_collision_if_names_body`).

Modelling choices.
* Conduct: who fixes the fine, the body itself or a court, and the amount.
* The Commission is an 'ovlašteni organ' (ZP čl. 3 st. 1 tač. a podtač. 3: a body with public powers that carries out a law laying down misdemeanours). The
  concessions law calls it a 'nezavisno regulatorno tijelo' (čl. 5) and does not say whether it is a legal person. If it were no authorised body, the ZP would
  leave it no fine at all, only the courts (čl. 9), and it would collide more widely (`conflict_if_not_authorised`).
* The situation is one misdemeanour of an adult, found in one of the ways of ZP čl. 27 st. 1. Where it was not so found, no order is possible at all.
* The power to fix any amount in the range is a permission. At 1.000 KM both laws are kept (`lowest_fine_honours_both`).

**Priority.** One legal order, one rank, no clause on either side. The concessions law is narrower and earlier, the ZP general and later: *lex specialis* and
*lex posterior* point opposite ways.
-/

namespace BihLaw.Findings.Bih2408

open BihLaw

/-- The fine a provision lays down, in KM. -/
inductive FineRule where
  | fixed (amount : Nat)
  /-- the amount the formula gives in the case -/
  | computed (amount : Nat)
  | range (lowest highest : Nat)
  deriving Repr, DecidableEq

inductive Provision where
  /-- Zakon o koncesijama Bosne i Hercegovine čl. 33 st. 1. -/
  | concessions33_1
  | other
  deriving Repr, DecidableEq

/-- A misdemeanour of a regulation of BiH within the competence of a body. -/
structure Case where
  provision : Provision
  rule : FineRule
  deriving Repr

structure Decision where
  /-- a court fixes the fine, at the body's request; otherwise the body itself -/
  byCourt : Bool
  /-- in KM -/
  amount : Nat
  deriving Repr

/-- The only fine an order may impose (ZP čl. 27 st. 2). -/
def orderAmount : FineRule → Nat
  | .fixed n => n
  | .computed n => n
  | .range lo _ => lo

def concessionsSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o koncesijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/02, 56/04", article := "čl. 33 st. 1" }

def zpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- Čl. 33 st. 1 with čl. 16 tač. e (quoted above). Conditions: a false statement of that paragraph by a responsible person or officer of the concessionaire, with
its range. Allowed: the Commission itself fixes any amount of the range. -/
def concessions : Norm Case Decision :=
  { source := concessionsSource
    enacted := 20021115
    scope := fun s => s.provision = .concessions33_1 ∧ s.rule = .range 1000 10000
    deontic := .permission fun _ d => d.byCourt = false ∧ 1000 ≤ d.amount ∧ d.amount ≤ 10000 }

/-- ZP čl. 27 st. 2 with čl. 26 st. 1 (quoted above). No condition besides the situation type. Compliant: a fine the body itself imposes is the fixed, the computed
or the lowest one. Dated by 41/07 (published 4. 6. 2007, in force on the eighth day; a later date would not change
the result). -/
def zp : Norm Case Decision :=
  { source := zpSource "čl. 27 st. 2"
    enacted := 20070612
    scope := fun _ => True
    deontic := .duty fun s d => d.byCourt = false → d.amount = orderAmount s.rule }

/-- An officer of a concessionaire gives a false statement to obtain approval of a transfer of shares. -/
def witness : Case := { provision := .concessions33_1, rule := .range 1000 10000 }

theorem narrower : MoreSpecific concessions zp :=
  ⟨fun _ _ => trivial, { witness with provision := .other }, trivial, fun h => Provision.noConfusion h.1⟩

theorem unsettled_against (b : Norm Case Decision) (hs : b.source.jurisdiction = .state) (hr : b.source.rank = .law)
    (ha : b.source.act = "Zakon o prekršajima") (he : b.enacted = 20070612) (hn : MoreSpecific concessions b) :
    ¬ Settled concessions b ∧ ¬ Settled b concessions :=
  unsettled_specialis_posterior ⟨hs.symm, hr.symm, hn⟩
    ⟨hs, hr, by rw [ha]; decide, by decide, by rw [he]; decide⟩

/-- The witness in words: an officer of a concessionaire gives a false statement to obtain approval of a transfer of shares, and the Commission fines the officer
5.000 KM. The concessions law allows it any amount from 1.000 to 10.000 KM. Under the ZP a body that fines by itself may impose, where a range is laid down, only
the lowest amount, 1.000 KM; for more it has to go to the court. -/
theorem conflict : GenuineConflict concessions zp :=
  have h := unsettled_against zp rfl rfl rfl rfl narrower
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨false, 5000⟩, ⟨rfl, by decide, by decide⟩, fun hd => absurd (hd rfl) (by decide)⟩, h.1, h.2⟩

/-- Were the Commission no 'ovlašteni organ', only the courts could fine (ZP čl. 9). -/
def zpCourtsOnly : Norm Case Decision :=
  { zp with source := zpSource "čl. 9", deontic := .duty fun _ d => d.byCourt = true }

theorem conflict_if_not_authorised : GenuineConflict concessions zpCourtsOnly :=
  have h := unsettled_against zpCourtsOnly rfl rfl rfl rfl narrower
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨false, 5000⟩, ⟨rfl, by decide, by decide⟩, fun hd => Bool.noConfusion hd⟩, h.1, h.2⟩

/-- Control: a fine of 1.000 KM is allowed by the one and keeps the other. -/
theorem lowest_fine_honours_both : (1000 ≤ 1000 ∧ 1000 ≤ 10000) ∧ (1000 : Nat) = orderAmount witness.rule := by decide

/-- The reading not taken: čl. 33 st. 1 names the body that acts, by an order for the lowest fine or by a request to the court for any in the range. -/
def concessionsNamesBody : Norm Case Decision :=
  { concessions with
    deontic := .permission fun s d => (d.byCourt = true ∧ 1000 ≤ d.amount ∧ d.amount ≤ 10000) ∨ (d.byCourt = false ∧ d.amount = orderAmount s.rule) }

theorem no_collision_if_names_body (s : Case) : ¬ Collide concessionsNamesBody zp s := by
  intro ⟨_, _, d, hp, hn⟩
  exact hn fun hb => hp.elim (fun h => Bool.noConfusion (hb.symm.trans h.1)) (fun h => h.2)

end BihLaw.Findings.Bih2408
