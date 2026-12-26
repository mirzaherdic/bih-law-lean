import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3142: child of a parent who acquires citizenship under the treaty with SR Yugoslavia (Serbia): certificate of a registered stay in the Federation (FBiH citizenship rulebook 85/16 čl. 31 st. 4 tač. a) vs may also stay abroad (treaty čl. 4)

Formalized in MH-2162. Rulebook: 85/16, 38/22, 26/25. Treaty: Službeni glasnik BiH – Međunarodni ugovori 4/03.

* Treaty Čl. 4: 'Dijete mlađe od 18 godina života može steći državljanstvo druge države ugovornice na zahtjev roditelja koji stiče dvojno državljanstvo po ovom
  ugovoru, ako s tim roditeljem boravi na teritoriji države ugovornice čije državljanstvo stiče ili u inostranstvu. Ako je dijete starije od 14 godina,
  potrebna je i njegova saglasnost.'
* Rulebook čl. 31 st. 4: 'Za prijem djece u državljanstvo Federacije prema članu 4. Ugovora, stranka je dužna uz zahtjev za dijete priložiti i
  sljedeću dokumentaciju: a) potvrdu o prijavi boravka za dijete na teritoriji Federacije; …'

**What follows without the certificate.** By čl. 59 st. 1 the Federal Ministry decides on the conditions of the law and on 'dokazi utvrđeni u čl. 24. do 32.', by st. 4
once 'kompletna dokumentacija' of those articles is there. So citizenship cannot be granted without the certificate, and a child whose stay in the
Federation is not registered has none. That is an inference from čl. 59 with 'dužna'.

**The treaty speaks to the persons.** It says what a child may acquire and on whose request, not only what the states are to enact
(docs/method/conflicts.md, "A treaty that binds only the state"). The FBiH law čl. 15 lets a foreigner acquire citizenship by such a treaty, and rulebook
čl. 30 asks for the documents 'utvrđena u međunarodnim ugovorima' and says that this treaty is now applied to Serbia.

**'Može steći'** gives no right to a favourable decision. The permission is only that citizenship may be granted; the rulebook closes that.

**The certificate only for those who stay in the Federation?** So read nothing collides (`no_collision_if_only_residents`). Tač. a has no such words, while
tač. d and f of the same paragraph and čl. 31 st. 3 tač. e and h name the case they are for ('ukoliko dijete pohađa', 'ukoliko je dijete starije', 'ako … nikad
nije imao boravak'). St. 3 itself is for a parent who stays abroad (treaty čl. 1 st. 3).

**Procedure left to national law.** Treaty čl. 1 st. 4 leaves it the procedure for čl. 1 st. 2 and 3. Where the child stays is a condition of čl. 4.

**Priority.** FBiH Constitution čl. VII.3: treaties in force are part of the Federation's legislation and 'u slučaju nesaglasnosti međunarodnog ugovora … i
zakonodavstva, preovladava međunarodni ugovor'. That names the norm to apply (`treaty_prevails`, `outranks`) and does not settle a clash of a bylaw with
a higher norm of another order.

Modelling choices.
* A situation is a request to grant a child the citizenship of the Federation under čl. 4. Conduct: whether it is granted.
-/

namespace BihLaw.Findings.Bih3142

open BihLaw

/-- Where the child stays. -/
inductive Place where
  | federation
  /-- Republika Srpska or the Brčko Distrikt -/
  | restOfBiH
  /-- the state of the first citizenship -/
  | serbia
  /-- a third state -/
  | thirdState
  deriving DecidableEq, Repr

structure Request where
  /-- the child's age in years -/
  age : Nat
  /-- a parent acquires dual citizenship under the treaty and asks for the child's -/
  parentAsks : Bool
  /-- the child stays with that parent -/
  withParent : Bool
  place : Place
  /-- the child's stay in the Federation is registered, so a certificate of it can be had -/
  registered : Bool
  /-- the child agrees (asked for above 14) -/
  childAgrees : Bool
  deriving Repr

/-- Treaty čl. 4 (quoted above). Conditions encoded: under 18; the parent acquiring under the treaty asks; the child stays with that parent in BiH or
abroad (a third state; a stay in Serbia itself is left out, as 'inostranstvo' may not mean it); above 14 the child agrees. Allowed: a grant. -/
def treaty : Norm Request Bool :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Ugovor o dvojnom državljanstvu između Bosne i Hercegovine i Savezne Republike Jugoslavije",
        gazette := "Službeni glasnik BiH – Međunarodni ugovori 4/03", article := "čl. 4" }
    scope := fun r => r.age < 18 ∧ r.parentAsks = true ∧ r.withParent = true ∧ r.place ≠ .serbia ∧ (14 < r.age → r.childAgrees = true)
    outranks := fun src => src.jurisdiction = .fbih ∧ src.rank ≠ .constitution
    deontic := .permission fun _ granted => granted = true }

/-- Rulebook čl. 31 st. 4 tač. a (quoted above) for the requests in `asked`. Condition encoded: a request for a child under čl. 4 of the treaty. Compliant: no
grant without the certificate, so none where the stay is not registered. -/
def certificateFrom (asked : Request → Prop) : Norm Request Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 31 st. 4 tač. a" }
    scope := fun r => r.parentAsks = true ∧ asked r
    deontic := .duty fun r granted => granted = true → r.registered = true }

def certificate : Norm Request Bool := certificateFrom fun _ => True

/-- A ten-year-old who stays with the mother in Vienna. She is married to a citizen of the Federation and acquires citizenship under čl. 1 st. 3. -/
def vienna : Request := ⟨10, true, true, .thirdState, false, false⟩

theorem collide : Collide treaty certificate vienna :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩,
    true, rfl, fun h => Bool.noConfusion (h rfl)⟩

/-- Witness: `vienna`. The treaty lets the child acquire the citizenship; the rulebook bars it for want of a registered stay in the Federation. -/
theorem conflict : GenuineConflict treaty certificate :=
  ⟨vienna, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The treaty is the norm to apply (FBiH Constitution čl. VII.3). -/
theorem treaty_prevails : Prevails treaty certificate vienna := by
  refine ⟨collide.1, collide.2.1, ⟨.superior, Or.inr (Or.inr ⟨rfl, by decide⟩), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: with the stay registered nothing collides. -/
theorem no_collision_if_registered (r : Request) (h : r.registered = true) : ¬ Collide treaty certificate r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: nor if the certificate is asked only of children who stay in the Federation and are registered there. -/
theorem no_collision_if_only_residents (r : Request) (hr : r.place = .federation → r.registered = true) :
    ¬ Collide treaty (certificateFrom fun r => r.place = .federation) r :=
  fun ⟨_, hb, _, _, hn⟩ => hn fun _ => hr hb.1.2

end BihLaw.Findings.Bih3142
