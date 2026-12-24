import BihLaw.Defeasible

/-!
# BIH-1711: an appeal against a second-instance decision on the registration of residence, to the state Ministry of Civil Affairs

* State Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine (residence law; Službeni glasnik BiH 32/01, 56/08,
  58/15) čl. 5 st. 3: "Stranka nezadovoljna odlukom drugostepenog organa može uložiti žalbu Ministarstvu civilnih poslova
  BiH". St. 2: "Nadležni organ rješava kao drugostepeni organ u žalbenom postupku na odluke tog organa koji je rješavao u
  prvom stepenu za prijavljivanje i odjavljivanje prebivališta kao i adrese stanovanja."
* State Zakon o upravnom postupku (ZUP; Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16) čl. 15 st. 3:
  "Protiv rješenja donesenog u drugom stepenu, žalba nije dopuštena."

Formalized in MH-1263. The identity card law (čl. 7 st. 4, BIH-1695, MH-1249) has the same three steps in the same words,
and the same reading is taken here.

**Both govern.** ZUP čl. 1 st. 1 binds "organi uprave Bosne i Hercegovine kad u upravnim stvarima … rješavaju … u
upravnim stvarima koje su u nadležnosti institucija Bosne i Hercegovine". The appeal of čl. 5 st. 3 goes to a state
ministry, on a matter the state law puts in its hands, so the ministry decides whether it is admissible under the state
ZUP, whichever procedure law the first two instances applied. In Brčko the first two are themselves made by a body
"koji funkcionalno djeluje kao državna institucija" (residence law čl. 5 st. 1). The witness is such a case.

**Priority.** Two laws of one legal order and rank.

* *Specialis* points to the residence law: its paragraph covers second-instance decisions on residence only.
* *Posterior* points to the ZUP: 32/01 (published 28. 12. 2001, čl. 38: 30 days) is in force from 27. 1. 2002, 29/02
  (published 12. 10. 2002, čl. 295: the eighth day) from 20. 10. 2002. St. 3 is of the first text; 56/08 čl. 11 changed
  only the name of the ministry in it, 56/08 čl. 2 rewrote st. 1 and 2 beside it, and 58/15 does not touch čl. 5.
* ZUP čl. 3: "U upravnim oblastima za koje je zakonom propisan poseban postupak, postupa se po odredbama tog zakona"
  (`defers`): a clause that gives way to special procedures.
* ZUP čl. 2: "Pojedina pitanja postupka … mogu se samo izuzetno, posebnim zakonom, urediti drugačije … s tim da ne mogu
  biti protivna načelima ovog zakona." (`principles`). Čl. 15 stands in the chapter "I - OSNOVNA NAČELA". Whether one
  ordinary law can bind another so is open.

The rules point both ways, and `conflict` holds whichever effect čl. 2 and 3 have. It rests on st. 3 being a provision
of 2002; `conflict_if_reenacted` and `settled_if_reenacted_and_unprotected` show what follows if 56/08 enacted it anew.
-/

namespace BihLaw.Findings.Bih1711

open BihLaw

/-- The matter a decision is about. -/
inductive Matter where
  /-- registration or deregistration of residence and of the home address -/
  | residence
  /-- another administrative matter within the competence of the institutions of BiH -/
  | otherState
  /-- a matter outside that competence, where the state ZUP does not apply -/
  | notState
  deriving Repr, DecidableEq

/-- An administrative decision and its party. -/
structure Decision where
  matter : Matter
  /-- 1 for a first-instance decision, 2 for one on an appeal against it -/
  level : Nat
  partyDissatisfied : Bool
  deriving Repr

/-- What the party does against the decision. -/
inductive Step where
  | appeal
  | noAppeal
  deriving Repr, DecidableEq

/-- Residence law čl. 5 st. 3 (quoted above), in force from `date`. Conditions encoded: a second-instance decision (st. 2:
on the registration or deregistration of residence or of the home address) and a party dissatisfied with it. Allows: an
appeal (to the Ministry of Civil Affairs). -/
def thirdAppeal (date : Nat) : Norm Decision Step :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o prebivalištu i boravištu državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 56/08, 58/15",
        article := "čl. 5 st. 3" }
    enacted := date
    scope := fun d => d.matter = .residence ∧ d.level = 2 ∧ d.partyDissatisfied = true
    deontic := .permission fun _ c => c = .appeal }

/-- The day 32/01 entered into force. -/
def firstText : Nat := 20020127

/-- ZUP čl. 15 st. 3 with čl. 1 st. 1 (quoted above). Conditions encoded: a second-instance decision, in a matter within
the competence of the institutions of BiH. Compliant: no appeal. `principles`: čl. 2 puts the principles above a special
law; `defers`: čl. 3 gives way to special procedures. -/
def noSecondAppeal (principles defers : Bool) : Norm Decision Step :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16",
        article := "čl. 15 st. 3" }
    enacted := 20021020
    scope := fun d => d.level = 2 ∧ d.matter ≠ .notState
    overrides := fun _ => principles = true
    yields := fun _ => defers = true
    deontic := .duty fun _ c => c ≠ .appeal }

/-- The witness: the Brčko authority has refused to register a residence and, as the second instance, the appeal. -/
def refusedTwice : Decision := ⟨.residence, 2, true⟩

theorem collide (date : Nat) (p f : Bool) : Collide (thirdAppeal date) (noSecondAppeal p f) refusedTwice :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
   .appeal, rfl, fun h => h rfl⟩

/-- *Lex specialis* points to the residence law. -/
theorem residenceLaw_special (date : Nat) (p f : Bool) :
    PrevailsBy .specialis (thirdAppeal date) (noSecondAppeal p f) := by
  refine ⟨rfl, rfl, ?_, ⟨⟨.otherState, 2, true⟩, ⟨rfl, by decide⟩, fun h => nomatch h.1⟩⟩
  intro t h
  refine ⟨h.2.1, ?_⟩
  intro hm
  have h1 : t.matter = .residence := h.1
  rw [h1] at hm
  cases hm

/-- **BIH-1711.** A person is refused the registration of a residence and loses the appeal before the second instance. The
residence law lets them appeal once more, to the Ministry of Civil Affairs; the ZUP allows no appeal against a
second-instance decision. The earlier law is the special one and the later the general one, so nothing settles the pair,
whatever ZUP čl. 2 and 3 add. -/
theorem conflict (principles defers : Bool) :
    GenuineConflict (thirdAppeal firstText) (noSecondAppeal principles defers) :=
  ⟨refusedTwice, collide _ _ _,
    unsettled_specialis_posterior (residenceLaw_special _ _ _)
      ⟨rfl, rfl, by simp [thirdAppeal, noSecondAppeal], show 0 < 20020127 by decide,
        show 20020127 < 20021020 by decide⟩⟩

/-- Whatever the date of čl. 5 st. 3, the conflict is genuine when ZUP čl. 2 protects the principles against special
laws. -/
theorem conflict_if_reenacted (date : Nat) (defers : Bool) :
    GenuineConflict (thirdAppeal date) (noSecondAppeal true defers) :=
  ⟨refusedTwice, collide _ _ _,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis (residenceLaw_special _ _ _)⟩

/-- What the finding depends on: were čl. 5 st. 3 later than the ZUP and čl. 2 without effect on other laws, the
residence law would simply prevail. -/
theorem settled_if_reenacted_and_unprotected (date : Nat) (h : 20021020 < date) (defers : Bool) :
    Settled (thirdAppeal date) (noSecondAppeal false defers) := by
  refine ⟨⟨.specialis, rfl, residenceLaw_special _ _ _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨ha, hb⟩ => hb ((residenceLaw_special date false defers).2.2.1 t ha)
  | posterior =>
    have h' : date < 20021020 := hp.2.2.2.2
    omega
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, thirdAppeal, noSecondAppeal])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact nomatch h.1

end BihLaw.Findings.Bih1711
