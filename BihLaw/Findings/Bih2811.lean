import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2811: fine for a repeated breach by a legal person up to 300.000 KM (state Zakon o komunikacijama čl. 46 st. 3 tač. d) vs at most 200.000 KM (state Zakon o prekršajima čl. 19 st. 3): no genuine conflict

Formalized in MH-2681. **Rejected.** This module also holds what BIH-2812 and BIH-2813 share: the situation type and the special regime.

**The communications law** ("ZKom"): Zakon o komunikacijama, Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12 (31/03 published 21. 10. 2003, in force eight days
later, čl. 50; čl. 46 and 47 never amended).
* čl. 46 st. 3: 'Agencija je ovlaštena da primjenjuje izvršne mjere srazmjerno prekršajima kako slijedi: … d) iznos određene novčane kazne ne smije biti veći od
  150.000 KM u slučaju namjerne povrede ili povrede iz nehata pojedinih odredbi zakona ili uslova koji se navode u izdatoj dozvoli ili kodeksima rada i pravilima
  Agencije. … U slučaju da se povrede ponove, izrečena novčana kazna ne smije biti veća od 300.000 KM.'
* čl. 47 st. 1: the Council decides on appeals 'prema Zakonu o upravnom postupku'; st. 3: its decisions 'konačne su i obavezujuće u upravnom postupku', with review by
  the Court of BiH.

**The state law on misdemeanours** ("ZP"): Zakon o prekršajima, Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20.
* čl. 19 st. 3: 'Zakonom se može propisati fizičkom licu novčana kazna u najvećem iznosu od 10.000,00 KM, odgovornom licu u pravnom licu novčana kazna u najvećem
  iznosu od 20.000,00 KM, a pravnom licu novčana kazna u najvećem iznosu od 200.000,00 KM.' As in 41/07 (published 4. 6. 2007, in force on the eighth day).

**Do the limits and forms of the ZP reach the fines of čl. 46? Read here: no.** ZKom gives these fines a regime of its own: 'izvršne mjere' of a regulator, its own
ceilings, an administrative procedure and review in an administrative dispute. The Constitutional Court of BiH decided so in AP 4275/11 (26 February 2015, VIKOM RTV,
read at ustavnisud.ba). A broadcaster, fined 20.000 KM by the Agency on 14 October 2008, when the ZP was in force, argued that the matter was one of misdemeanours, that
only a misdemeanour court could fine, and that the much lower fines of the ZP applied (§§ 17, 20, 38). The Court: the application of the ZKom 'kao lex specialis u
konkretnom slučaju, za Ustavni sud nije upitna' (§ 39); the fine was 'zakonito i u zakonom propisanoj proceduri' (§ 53).

The regime is written as an exception of the norms of the ZP. It is no clause of either law, but a reading that rests on that decision. Its limits: that fine was below
200.000 KM, the Court looked for arbitrariness, and it did not say that such a breach is no 'prekršaj'. The other reading leaves a genuine conflict
(`conflict_if_misdemeanour_law_applies`).

Modelling choices.
* Conduct: the amount of the fine.
* Čl. 46 also asks that the fine be proportionate to the gravity of the breach. Left out: that only makes the power wider, so `not_genuine` holds with it too; the
  control needs a breach grave enough for its amount.
* The tax and customs measure of čl. 19 st. 6 is an exception of st. 3, as in BIH-2396.
-/

namespace BihLaw.Findings.Bih2811

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

inductive Offender where
  /-- 'fizičko lice', outside an independent business -/
  | natural
  /-- 'pojedinac obavljajući samostalnu poslovnu djelatnost' -/
  | trader
  /-- 'odgovorno lice u pravnom licu' -/
  | responsible
  /-- 'pravno lice' -/
  | legal
  deriving Repr, DecidableEq

/-- Where the breach and its fine are laid down. -/
inductive Breach where
  /-- ZKom čl. 46 st. 3 tač. d: an intentional or negligent breach of the law, a licence, or the codes and rules of the Agency -/
  | communications
  | otherLaw
  /-- a decision of the Council of Ministers ('drugi propis', ZP čl. 4) -/
  | otherRegulation
  deriving Repr, DecidableEq

structure Case where
  offender : Offender
  breach : Breach
  /-- 'u slučaju da se povrede ponove' -/
  repeated : Bool
  /-- 'iz oblasti poreza i carina' (ZP čl. 19 st. 6) -/
  taxOrCustoms : Bool
  deriving Repr

def zkomSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o komunikacijama",
    gazette := "Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12", article := article }

def zpSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := article }

/-- The greatest fine of čl. 46 st. 3 tač. d, in KM. -/
def zkomCap (c : Case) : Nat := if c.repeated then 300000 else 150000

/-- ZKom čl. 46 st. 3 tač. d (quoted above). Condition: a breach it names, by anyone. Allowed: any amount up to the ceiling. -/
def cl46 : Norm Case Fine :=
  { source := zkomSource "čl. 46 st. 3 tač. d"
    enacted := 20031029
    scope := fun c => c.breach = .communications
    deontic := .permission fun c f => f ≤ km (zkomCap c) }

/-- The regime of ZKom čl. 46 and 47 for the Agency's fines, *lex specialis* to the ZP (Constitutional Court of BiH, AP 4275/11, §§ 38, 39, 53). -/
def agencyRegime : Exception Case :=
  { source := zkomSource "čl. 46 st. 3, čl. 47", holds := fun c => c.breach = .communications }

def traderException : Exception Case :=
  { source := zpSource "čl. 19 st. 5", holds := fun c => c.offender = .trader }

def taxException : Exception Case :=
  { source := zpSource "čl. 19 st. 6", holds := fun c => c.taxOrCustoms = true }

/-- The greatest fine of ZP čl. 19 st. 3, in KM (`traderException` takes the trader out). -/
def greatest : Offender → Nat
  | .natural => 10000
  | .trader => 10000
  | .responsible => 20000
  | .legal => 200000

/-- ZP čl. 19 st. 3 read alone, without the regime of the ZKom. Condition: the fine is laid down by a law. -/
def ceilingAlone : Norm Case Fine :=
  { source := zpSource "čl. 19 st. 3"
    enacted := 20070612
    scope := fun c => c.breach ≠ .otherRegulation
    exceptions := [traderException, taxException]
    deontic := .duty fun c f => f ≤ km (greatest c.offender) }

/-- ZP čl. 19 st. 3 as read here. -/
def ceiling : Norm Case Fine :=
  { ceilingAlone with exceptions := [agencyRegime, traderException, taxException] }

/-- No fine of čl. 46 meets a norm that leaves the Agency's regime out. -/
theorem not_genuine_of_regime {C : Type} {a b : Norm Case C} (ha : ∀ c, a.scope c → c.breach = .communications)
    (hb : agencyRegime ∈ b.exceptions) : ¬ GenuineConflict a b :=
  fun ⟨s, hg⟩ => not_genuine_of_defeated (Or.inr ⟨agencyRegime, hb, ha s hg.1.1.1⟩) hg

/-- **Rejection.** -/
theorem not_genuine : ¬ GenuineConflict cl46 ceiling :=
  not_genuine_of_regime (fun _ h => h) (by simp [ceiling])

/-! ## The reading not taken: the ZP reaches these fines -/

/-- An earlier special law and a later general one of the same order and rank that collide. -/
theorem genuine_of_earlier_special {S C : Type} {a b : Norm S C} {c : S} (hc : Collide a b c)
    (hord : SameOrder a b) (hrank : SameRank a b) (hact : a.source.act ≠ b.source.act)
    (hpos : 0 < a.enacted) (hlt : a.enacted < b.enacted) (hspec : MoreSpecific a b) : GenuineConflict a b :=
  have h := unsettled_specialis_posterior (a := a) (b := b) ⟨hord, hrank, hspec⟩
    ⟨hord.symm, hrank.symm, hact.symm, hpos, hlt⟩
  ⟨c, hc, h.1, h.2⟩

/-- A telecommunications company that breaches its licence again. -/
def witness : Case := { offender := .legal, breach := .communications, repeated := true, taxOrCustoms := false }

theorem narrower : MoreSpecific cl46 ceilingAlone :=
  ⟨fun _ h he => Breach.noConfusion (h.symm.trans he),
    { witness with breach := .otherLaw }, fun h => Breach.noConfusion h, fun h => Breach.noConfusion h⟩

/-- Control: were these fines under ZP čl. 19 st. 3, the pair would be genuine. The company is fined 250.000 KM: within 300.000 KM, above 200.000 KM. -/
theorem conflict_if_misdemeanour_law_applies : GenuineConflict cl46 ceilingAlone :=
  genuine_of_earlier_special (c := witness)
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      ⟨fun h => Breach.noConfusion h, by simp [ceilingAlone, traderException, taxException, witness]⟩,
      km 250000, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide) narrower

end BihLaw.Findings.Bih2811
