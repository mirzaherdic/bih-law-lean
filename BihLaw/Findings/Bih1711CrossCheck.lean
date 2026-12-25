import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1711, cross-check (MH-1523)

Second formalization, written without reading `BihLaw.Findings.Bih1711` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1523 and the texts in `corpus/state/`.

**The texts.**

* Zakon o prebivalištu i boravištu državljana BiH (Službeni glasnik BiH 32/01, 56/08, 58/15), čl. 5:
  st. 2 "Nadležni organ rješava kao drugostepeni organ u žalbenom postupku na odluke tog organa koji je rješavao u
  prvom stepenu za prijavljivanje i odjavljivanje prebivališta kao i adrese stanovanja."
  st. 3 "Stranka nezadovoljna odlukom drugostepenog organa može uložiti žalbu Ministarstvu civilnih poslova BiH".
* Zakon o upravnom postupku (Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16), čl. 15 st. 3:
  "Protiv rješenja donesenog u drugom stepenu, žalba nije dopuštena." It stands in chapter I, "Osnovna načela".
* The same law, čl. 1 st. 1: the rules by which "postupaju organi uprave Bosne i Hercegovine kad u upravnim stvarima …
  rješavaju o pravima, obavezama ili pravnim interesima … stranaka u upravnim stvarima koje su u nadležnosti
  institucija Bosne i Hercegovine".
* čl. 2: a special law may "samo izuzetno" regulate "pojedina pitanja postupka" differently, "ako je to nužno za
  drugačije postupanje u tim pitanjima, s tim da ne mogu biti protivna načelima ovog zakona".
* čl. 3: where a law lays down a special procedure "postupa se po odredbama tog zakona".
* Zakon o ministarstvima i drugim organima uprave BiH, čl. 15: the Ministry of Civil Affairs "nadležno je za …
  prijavljivanje prebivališta i boravišta".

**Does the state law on procedure govern?** The first two instances are cantonal or entity ministries or the Brčko body
(čl. 5 st. 1 and 2), which are not state bodies. But the matter is one of the Ministry's competence, regulated by a
state law, and the body the further appeal is lodged with is the Ministry, an "organ uprave Bosne i Hercegovine" that
would have to decide it by this law. So čl. 1 st. 1 covers the appeal. This is a reading: were the state law on
procedure held not to reach decisions of the entity bodies even before the Ministry, there would be no conflict.

**Priority.** čl. 5 st. 3 is the special and earlier rule (32/01, in force 27 January 2002; 56/08 changed only the
ministry's name in st. 3), čl. 15 st. 3 the general and later one (20 October 2002). čl. 3 alone would let the special
procedure prevail, but čl. 2 stops it at the principles of the law, and čl. 15 is one of them by its place. It is
therefore given as `overrides`, not `yields`. The rules point opposite ways and neither norm is settled
(`unsettled_any_clause`: whatever clause one reads into čl. 2 and 3; `conflict_any_date`: also if st. 3 is dated by 56/08).
-/

namespace BihLaw.Findings.Bih1711CrossCheck

open BihLaw

/-- The administrative matter decided. -/
inductive Matter where
  /-- registration or deregistration of residence ("prijavljivanje i odjavljivanje prebivališta") -/
  | residence
  /-- registration of the home address ("adrese stanovanja") -/
  | homeAddress
  /-- any other administrative matter, in the competence of the institutions of BiH or not -/
  | other (inBihCompetence : Bool)

/-- čl. 5 st. 1 and 2 speak of residence and the home address only, not of temporary residence (boravište). -/
def Matter.OfArticle5 : Matter → Prop
  | .residence | .homeAddress => True
  | .other _ => False

/-- "u upravnim stvarima koje su u nadležnosti institucija Bosne i Hercegovine" (čl. 1 st. 1 of the law on
procedure). Registration of residence is one: čl. 15 of the law on ministries and čl. 5 st. 3 itself. -/
def Matter.InBihCompetence : Matter → Prop
  | .residence | .homeAddress => True
  | .other b => b = true

/-- A decision in an administrative matter and the person who considers contesting it. -/
structure Situation where
  matter : Matter
  /-- the instance that made the decision (1 or 2) -/
  instance_ : Nat
  /-- "stranka": the person is a party to the procedure -/
  party : Bool
  /-- "nezadovoljna odlukom" -/
  dissatisfied : Bool

/-- What is done about the decision. -/
inductive Conduct where
  | nothing
  | appealToMinistry
  | appealToOtherBody
  /-- an action before the court, which is not an appeal ("žalba") -/
  | administrativeDispute
  deriving DecidableEq

def residenceSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15"
    article := "čl. 5 st. 3" }

def procedureSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16"
    article := "čl. 15 st. 3" }

/-- čl. 5 st. 3, with the date it is given. Conditions: a party ("stranka"), dissatisfied ("nezadovoljna"), a decision of
the second-instance body ("odlukom drugostepenog organa"), in a matter of st. 2 (residence or home address). It
allows an appeal to the Ministry of Civil Affairs. -/
def appealAllowedFrom (date : Nat) : Norm Situation Conduct :=
  { source := residenceSource
    enacted := date
    scope := fun s => s.matter.OfArticle5 ∧ s.instance_ = 2 ∧ s.party = true ∧ s.dissatisfied = true
    deontic := .permission fun _ c => c = .appealToMinistry }

/-- čl. 5 st. 3, in force since 27 January 2002 (32/01 of 28 December 2001, čl. 38: 30 days after publication). -/
def appealAllowed : Norm Situation Conduct := appealAllowedFrom 20020127

/-- čl. 15 st. 3, with the clauses on priority left open. Conditions: a decision made in the second instance ("rješenja
donesenog u drugom stepenu"), in an administrative matter in the competence of the institutions of BiH (čl. 1
st. 1), and a party, who alone has a right of appeal (st. 1). No appeal of any kind is allowed. -/
def noAppealWith (yields overrides : Source → Prop) : Norm Situation Conduct :=
  { source := procedureSource
    enacted := 20021020
    scope := fun s => s.matter.InBihCompetence ∧ s.instance_ = 2 ∧ s.party = true
    yields := yields
    overrides := overrides
    deontic := .duty fun _ c => c ≠ .appealToMinistry ∧ c ≠ .appealToOtherBody }

/-- čl. 15 st. 3 with čl. 2: the special law's rules "ne mogu biti protivna načelima ovog zakona". -/
def noAppeal : Norm Situation Conduct :=
  noAppealWith (fun _ => False) (fun src => src.act = residenceSource.act)

/-- A party dissatisfied with the second-instance decision refusing to register their residence. -/
def witness : Situation :=
  { matter := .residence, instance_ := 2, party := true, dissatisfied := true }

theorem collide (d : Nat) (y o : Source → Prop) :
    Collide (appealAllowedFrom d) (noAppealWith y o) witness :=
  ⟨⟨⟨trivial, rfl, rfl, rfl⟩, fun _ h => by cases h⟩, ⟨⟨trivial, rfl, rfl⟩, fun _ h => by cases h⟩,
    .appealToMinistry, rfl, fun h => h.1 rfl⟩

/-- čl. 5 st. 3 is the special rule: its cases are some of those of čl. 15 st. 3. -/
theorem specialis (d : Nat) (y o : Source → Prop) :
    PrevailsBy .specialis (appealAllowedFrom d) (noAppealWith y o) := by
  refine ⟨rfl, rfl, ?_, { witness with matter := .other true }, ⟨rfl, rfl, rfl⟩, fun h => h.1⟩
  intro ⟨m, i, p, q⟩ ⟨hm, hi, hp, _⟩
  refine ⟨?_, hi, hp⟩
  cases m with
  | residence => trivial
  | homeAddress => trivial
  | other b => exact False.elim hm

/-- čl. 15 st. 3 is the later rule. -/
theorem posterior (y o : Source → Prop) : PrevailsBy .posterior (noAppealWith y o) appealAllowed :=
  ⟨rfl, rfl, (show procedureSource.act ≠ residenceSource.act by decide), (show 0 < 20020127 by decide),
    (show 20020127 < 20021020 by decide)⟩

/-- Neither norm is settled over the other, whatever clause on priority čl. 2 and 3 are read to hold. -/
theorem unsettled_any_clause (y o : Source → Prop) :
    ¬ Settled appealAllowed (noAppealWith y o) ∧ ¬ Settled (noAppealWith y o) appealAllowed :=
  unsettled_specialis_posterior (specialis _ y o) (posterior y o)

/-- Witness: a party dissatisfied with a second-instance decision on the registration of residence. čl. 5 st. 3
governs it (second instance, residence, dissatisfied party) and allows an appeal to the Ministry; čl. 15 st. 3
governs it too (second instance, a matter of the Ministry's competence) and allows none. -/
theorem conflict : GenuineConflict appealAllowed noAppeal :=
  ⟨witness, collide _ _ _, unsettled_any_clause _ _⟩

/-- The same whatever date čl. 5 st. 3 is given, also that of 56/08, which would make it both special and
later: čl. 2 still forbids the special law to depart from a principle, so the rules point opposite ways. -/
theorem conflict_any_date (d : Nat) : GenuineConflict (appealAllowedFrom d) noAppeal :=
  ⟨witness, collide _ _ _, fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis (specialis _ _ _)⟩

end BihLaw.Findings.Bih1711CrossCheck
