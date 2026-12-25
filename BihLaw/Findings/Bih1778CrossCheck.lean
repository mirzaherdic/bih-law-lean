import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1778, cross-check (MH-1583)

Second formalization, written without reading `BihLaw.Findings.Bih1778` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

* Cantonal law, čl. 178: "Novčanom kaznom u iznosu od 10.000 do 15.000 KM kaznit će se za prekršaj svaki od sudionika: i
  investitor i izvođač ako se nastavi gradnja, odnosno izvođenje pojedinih radova nakon zatvaranja gradilišta, odnosno
  objekta od strane nadležne inspekcije, u skladu sa članom 156. stav (4) ovog Zakona." Čl. 94 st. 1: "Investitor je
  pravno ili fizičko lice u čije ime i za čiji račun se gradi građevina …"
* FBiH Zakon o prekršajima (ZoP), čl. 22 st. 5: "Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko
  lice do 10.000,00 KM, za odgovornu osobu u pravnom licu do 20.000,00 KM, a za pravno lice do 200.000,00 KM"; st. 6: up
  to 20.000 KM for a person who carries on a trade ('obrt').

**Readings.**

* Čl. 178 has one range for all participants, unlike čl. 176, 177, 181 and 182, which part natural from legal persons.
  With čl. 94 st. 1 it fines a natural person who is the investor.
* 'Do 10.000,00 KM' includes 10.000 KM. That one amount satisfies both provisions; the conflict is about the fines above
  it, which čl. 178 lets the court impose. The two are not contradictory as duties (`shared_amount`).
* A natural person who committed the misdemeanour in a trade falls under st. 6, whose ceiling is above 15.000 KM: outside.
* Čl. 164 st. 2 of the cantonal law also calls going on after the closure a punishable act under the Criminal Code. The
  FBiH Criminal Code in the corpus has no article on building after a closure as such; its čl. 366 punishes breaking an
  official seal or sign, or entering what it secures. Čl. 178 makes the same act a
  misdemeanour, and both norms here speak only of a fine for a misdemeanour.
* A minor (čl. 41 ZoP) is left out of both norms by the situation type: the offender is an adult.
* Concurrence (čl. 24) sums fines set for each misdemeanour; the fine here is the one set for čl. 178 alone.

**Priority.** Čl. 12 st. 2: "Organi ovlašteni za donošenje propisa o prekršajima mogu propisivati samo kazne i zaštitne
mjere predviđene ovim zakonom i u granicama koje određuje ovaj zakon"; st. 1 names the cantons' laws among those
provisions. Čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se
ovaj zakon." So the limits bind the body that sentences too, not only the assembly that prescribes. The clause names the
norm to apply across two legal orders, which makes the cantonal provision unlawful where it collides; it does not settle
the pair (`docs/method/conflicts.md`). The cantonal law has no clause giving way to it.
-/

namespace BihLaw.Findings.Bih1778CrossCheck

open BihLaw BihLaw.Patterns

def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26", article }

/-- In what capacity the offender built. -/
inductive Role where
  /-- 'investitor' (čl. 94 st. 1) -/
  | investor
  /-- 'izvođač' -/
  | contractor
  /-- anyone else -/
  | other
  deriving Repr, DecidableEq

/-- The classes of offenders of čl. 22 st. 4 to 6 ZoP. -/
inductive Person where
  /-- 'fizičko lice', not acting in a trade -/
  | natural
  /-- 'osoba koja obavlja samostalnu poslovnu djelatnost - obrt' -/
  | trader
  /-- 'pravno lice' -/
  | legal
  deriving Repr, DecidableEq

/-- An adult or a legal person fined for one misdemeanour prescribed by a law.

* `siteClosed`: the inspection had closed the site or the building under čl. 156.
* `wentOn`: building, or single works, went on after that.
* `decidedOn`: the day of the ruling, `YYYYMMDD`. -/
structure Case where
  role : Role
  person : Person
  siteClosed : Bool
  wentOn : Bool
  decidedOn : Nat
  deriving Repr, DecidableEq

/-- Čl. 178: a fine from 10.000 to 15.000 KM may be imposed on the investor and on the contractor,
whatever person each is. -/
def fineAfterClosure : Norm Case (Qty .fening) :=
  { source := cantonal "čl. 178; čl. 94 st. 1"
    enacted := 20100106
    scope := fun k => (k.role = .investor ∨ k.role = .contractor) ∧ k.siteClosed = true ∧ k.wentOn = true ∧
      20100106 ≤ k.decidedOn
    deontic := .permission fun _ c => km 10000 ≤ c ∧ c ≤ km 15000 }

/-- Čl. 22 st. 5 ZoP: at most 10.000 KM for a natural person, for a misdemeanour prescribed by a law, since the law entered
into force (čl. 114). Binding on what a canton prescribes (čl. 12 st. 2) and applied over it (čl. 113 st. 2). -/
def atMost10000 : Norm Case (Qty .fening) :=
  { source := zop "čl. 22 st. 5; čl. 12 st. 2; čl. 113 st. 2"
    enacted := 20140814
    scope := fun k => k.person = .natural ∧ 20140814 ≤ k.decidedOn
    deontic := atMost fun _ => km 10000 }

theorem unsettled : ¬ Settled fineAfterClosure atMost10000 ∧ ¬ Settled atMost10000 fineAfterClosure :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Every case both norms govern collides: čl. 178 allows 15.000 KM. -/
theorem collide_of_both {k : Case} (hc : fineAfterClosure.scope k) (hf : atMost10000.scope k) :
    Collide fineAfterClosure atMost10000 k :=
  ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hf, km 15000,
    ⟨by decide, by decide⟩, by show ¬ (km 15000).val ≤ (km 10000).val; decide⟩

/-- The one amount that honours both. -/
theorem shared_amount : (km 10000 ≤ km 10000 ∧ km 10000 ≤ km 15000) ∧
    ∀ c : Qty .fening, km 10000 ≤ c → c ≤ km 10000 → c = km 10000 :=
  ⟨⟨by decide, by decide⟩, fun _ h₁ h₂ => Qty.ext_iff'.2 (Nat.le_antisymm h₂ h₁)⟩

/-- A person building a house of their own, not in a trade, goes on after the inspector closed the site; the court
decides in 2026. -/
def witness : Case :=
  { role := .investor, person := .natural, siteClosed := true, wentOn := true, decidedOn := 20260901 }

/-- In the witness čl. 178 allows a fine of 15.000 KM: the investor went on building after the closure. The investor is a
natural person sentenced for a misdemeanour prescribed by a law, so čl. 22 st. 5 ZoP allows at most 10.000 KM. -/
theorem conflict : GenuineConflict fineAfterClosure atMost10000 :=
  ⟨witness, collide_of_both ⟨.inl rfl, rfl, rfl, by decide⟩ ⟨rfl, by decide⟩, unsettled⟩

end BihLaw.Findings.Bih1778CrossCheck
