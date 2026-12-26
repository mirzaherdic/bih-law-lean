import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2002: commission paid for a guarantee that is then not issued: non-refundable, and the Fund pays out only for activated guarantees and returned deposits (FBiH Zakon o dugu čl. 52 st. 3, čl. 50 st. 3) vs returned to the applicant (guarantee rulebook čl. 9 st. 7)

Formalized in MH-1776.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25):
* čl. 52 st. 3: 'Federalno ministarstvo finansija je ovlašteno naplatiti bespovratnu proviziju, kao preduslov za izdavanje garancije, na osnovu
  iznosa garancije koja se izdaje.' St. 7: the commission is paid 'u korist Garancijskog fonda'.
* čl. 50 st. 3: 'Sredstva iz Garancijskog fonda se isplaćuju isključivo novčanim odlivima po aktiviranim garancijama, povratom namjenskih novčanih
  depozita i ne mogu se koristiti u druge svrhe.'
* čl. 47 c, 48: the commission is paid before the contract on the issue is signed, and the guarantee is issued after its conditions are met. A
  commission paid without a guarantee following is thus a case the law's own order of steps allows.

Pravilnik o postupku izdavanja garancija (98/25) čl. 9 st. 7: 'U slučaju da se garancija ne izda, iznos uplaćene provizije se vraća tražiocu
garancije, umanjen za iznos administrativne takse iz člana 8. ovog pravilnika.' (The fee is 5.000 KM, čl. 8 st. 1.)

**The reading of 'bespovratna'** (`Reading`). `.always`: what was paid as a precondition stays paid, also when no guarantee follows. `.onceIssued`:
only the commission of an issued guarantee is non-refundable. For the first: the commission is non-refundable 'kao preduslov za izdavanje', so
the word speaks of the time before the issue; and st. 2 of the same article uses it for the fee, which stays paid whatever becomes of the
request. For the second: st. 1 has the commission charged 'za svaku izdatu garanciju', and st. 3 measures it by the guarantee 'koja se izdaje'.
`conflict` takes the first; on the second čl. 52 st. 3 does not reach the case (`no_conflict_onceIssued`).

**Čl. 50 st. 3 does not depend on that word** (`conflict_fund`): a return of the commission is none of the two payments the Fund may make. It
needs the return to be paid from the Fund, where the commission went. If it can come from other money of the budget, čl. 50 st. 3 is kept
(`no_conflict_other_money`).

**Priority**: a law against the rulebook issued under it. The law prevails, which does not settle the pair.
-/

namespace BihLaw.Findings.Bih2002

/-- A commission paid into the Guarantee Fund of the Federation. -/
structure Paid where
  /-- The commission, in KM. -/
  commission : Nat
  /-- The guarantee was issued. -/
  issued : Bool
  deriving Repr

/-- What the Ministry gives back. -/
structure Return where
  /-- In KM; 0 when nothing is returned. -/
  amount : Nat
  /-- Paid out of the Guarantee Fund. -/
  fromFund : Bool
  deriving Repr

inductive Reading where
  | always
  | onceIssued
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

def ruleSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := "čl. 9 st. 7" }

/-- Čl. 52 st. 3 (quoted above): the commission is 'bespovratna'. On `.onceIssued` only for an issued guarantee. Compliant: nothing is returned. -/
def nonRefundable (r : Reading) : Norm Paid Return :=
  { source := lawSrc "čl. 52 st. 3"
    enacted := 20250626
    scope := fun p => r = .onceIssued → p.issued = true
    deontic := .duty fun _ c => c.amount = 0 }

/-- Čl. 50 st. 3 (quoted above): the Fund makes no other payments. The commission is neither a payment on an activated guarantee nor a deposit. -/
def fundClosed : Norm Paid Return :=
  { source := lawSrc "čl. 50 st. 3"
    enacted := 20250626
    scope := fun _ => True
    deontic := .duty fun _ c => c.fromFund = true → c.amount = 0 }

/-- Čl. 9 st. 7 of the rulebook (quoted above). Condition encoded: the guarantee is not issued. Compliant: the commission less the fee of
5.000 KM is returned; with `viaFund` out of the Fund it was paid into. -/
def returned (viaFund : Bool) : Norm Paid Return :=
  { source := ruleSrc
    enacted := 20251225
    scope := fun p => p.issued = false
    deontic := .duty fun p c => c.amount = p.commission - 5000 ∧ (viaFund = true → c.fromFund = true) }

/-- A guarantee of 10.000.000 KM: the commission of 0,4 % (čl. 9 st. 2) is 40.000 KM. It is paid, the applicant does not deliver the agreed
security, and the guarantee is not issued. -/
def witness : Paid := { commission := 40000, issued := false }

/-- The rulebook has 35.000 KM returned; the law calls the commission non-refundable. Wherever the money comes from. -/
theorem conflict : GenuineConflict (nonRefundable .always) (returned false) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (fun h => Reading.noConfusion h), Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨(h1 : c.amount = 0), (h2 : c.amount = 40000 - 5000 ∧ _)⟩ => by omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same payment out of the Fund is one čl. 50 st. 3 does not allow, however 'bespovratna' is read. -/
theorem conflict_fund : GenuineConflict fundClosed (returned true) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨(h1 : c.fromFund = true → c.amount = 0), (h2 : c.amount = 40000 - 5000 ∧ (true = true → c.fromFund = true))⟩ => by
      have := h1 (h2.2 rfl)
      omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading čl. 52 st. 3 speaks only of issued guarantees, and the rulebook only of those not issued. -/
theorem no_conflict_onceIssued (v : Bool) : ¬ GenuineConflict (nonRefundable .onceIssued) (returned v) :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Bool.noConfusion ((ha.1 rfl).symm.trans hb.1)

/-- If the return need not come from the Fund, čl. 50 st. 3 is kept. -/
theorem no_conflict_other_money : ¬ GenuineConflict fundClosed (returned false) :=
  fun ⟨p, ⟨_, _, h⟩, _⟩ =>
    h { amount := p.commission - 5000, fromFund := false } ⟨fun e => Bool.noConfusion e, rfl, fun e => Bool.noConfusion e⟩

/-- Control: a commission of up to 5.000 KM is used up by the fee, and nothing collides. -/
theorem no_collision_small (p : Paid) (h : p.commission ≤ 5000) : ¬ Collide (nonRefundable .always) (returned false) p :=
  fun ⟨_, _, hc⟩ => hc { amount := 0, fromFund := false }
    ⟨rfl, show 0 = p.commission - 5000 by omega, fun e => Bool.noConfusion e⟩

end BihLaw.Findings.Bih2002
