import BihLaw.Defeasible

/-!
# BIH-1733: an appeal against a second-instance decision on the unique personal number, to the state Ministry of Civil Affairs

* State Zakon o jedinstvenom matičnom broju (number law; Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15) čl. 3 st. 4: "Stranka
  nezadovoljna odlukom drugostepenog organa može uložiti žalbu Ministarstvu civilnih poslova BiH – MCP." St. 3: "Nadležni organ rješava kao
  drugostepeni organ u žalbenom postupku na odluke tog organa koji je rješavao u prvom stepenu za određivanje, poništavanje i zamjenu JMB."
* State Zakon o upravnom postupku (ZUP; Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16) čl. 15 st. 3:
  "Protiv rješenja donesenog u drugom stepenu, žalba nije dopuštena."

Formalized in MH-1270, in the shape of BIH-1695 (identity card law čl. 7 st. 4). A foreigner's number is assigned by the Ministry itself (čl. 31), so
the three steps concern the numbers the authority of čl. 3 st. 1 decides on.

**Both govern.** ZUP čl. 1 st. 1 binds "organi uprave Bosne i Hercegovine kad u upravnim stvarima … rješavaju … u upravnim stvarima koje su u
nadležnosti institucija Bosne i Hercegovine". The appeal of čl. 3 st. 4 goes to a state ministry, on a matter the state law puts in its hands, so the
ministry decides whether it is admissible under the state ZUP, whichever procedure law the first two instances applied. In Brčko the first two are
themselves made by a body "koji funkcionalno djeluje kao državna institucija" (number law čl. 3 st. 1). The witness is such a case. ZUP čl. 15 st. 3
does not ask who made the second-instance decision or on what matter.

**Priority.** Two laws of one legal order and rank.

* *Specialis* points to the number law: its paragraph covers second-instance decisions on personal numbers only.
* *Posterior* points to the ZUP: 32/01 (published 28. 12. 2001, čl. 57: 90 days) is in force from 28. 3. 2002, 29/02 (published 12. 10. 2002,
  čl. 295: the eighth day) from 20. 10. 2002. St. 4 is of the first text; 63/08 rewrote st. 1 and 3 beside it (čl. 2) and in it changed only the name
  of the ministry (čl. 14).
* ZUP čl. 3: "U upravnim oblastima za koje je zakonom propisan poseban postupak, postupa se po odredbama tog zakona" (`defers`): a clause that gives
  way to special procedures.
* ZUP čl. 2: "Pojedina pitanja postupka … mogu se samo izuzetno, posebnim zakonom, urediti drugačije … s tim da ne mogu biti protivna načelima ovog
  zakona." (`principles`). Čl. 15 stands in the chapter "I - OSNOVNA NAČELA", so for it čl. 3 gives way to nothing. Whether one ordinary law can bind
  another so is open.

The rules point both ways, and `conflict` holds whichever effect čl. 2 and 3 have. It rests on st. 4 being a provision of 2002. If 63/08 is taken to
have enacted it anew, the pair is still genuine when čl. 2 protects the principles (`conflict_if_reenacted`), and settled for the number law when it
does not (`settled_if_reenacted_and_unprotected`). A changed name of a ministry enacts no new rule on appeals, so the first reading is taken.
-/

namespace BihLaw.Findings.Bih1733

open BihLaw

/-- The matter a decision is about. -/
inductive Matter where
  /-- assignment, annulment or replacement of a citizen's unique personal number -/
  | personalNumber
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

/-- Number law čl. 3 st. 4 with st. 3 (quoted above), in force from `date`. Conditions encoded: a second-instance decision on a
personal number and a party dissatisfied with it. Allows: an appeal (to the Ministry of Civil Affairs). -/
def thirdAppeal (date : Nat) : Norm Decision Step :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o jedinstvenom matičnom broju",
        gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15",
        article := "čl. 3 st. 4" }
    enacted := date
    scope := fun d => d.matter = .personalNumber ∧ d.level = 2 ∧ d.partyDissatisfied = true
    deontic := .permission fun _ c => c = .appeal }

/-- The day 32/01 entered into force. -/
def firstText : Nat := 20020328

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

/-- The witness: the Brčko authority has refused to replace a number and, as the second instance, the appeal. -/
def refusedTwice : Decision := ⟨.personalNumber, 2, true⟩

theorem collide (date : Nat) (p f : Bool) : Collide (thirdAppeal date) (noSecondAppeal p f) refusedTwice :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
   .appeal, rfl, fun h => h rfl⟩

/-- *Lex specialis* points to the number law. -/
theorem numberLaw_special (date : Nat) (p f : Bool) :
    PrevailsBy .specialis (thirdAppeal date) (noSecondAppeal p f) := by
  refine ⟨rfl, rfl, ?_, ⟨⟨.otherState, 2, true⟩, ⟨rfl, by decide⟩, fun h => nomatch h.1⟩⟩
  intro t h
  refine ⟨h.2.1, ?_⟩
  intro hm
  have h1 : t.matter = .personalNumber := h.1
  rw [h1] at hm
  cases hm

/-- **BIH-1733.** A person is refused the replacement of a wrong number and loses the appeal before the second instance. The number law lets
them appeal once more, to the Ministry of Civil Affairs; the ZUP allows no appeal against a second-instance decision. The
earlier law is the special one and the later the general one, so nothing settles the pair, whatever ZUP čl. 2 and 3 add. -/
theorem conflict (principles defers : Bool) :
    GenuineConflict (thirdAppeal firstText) (noSecondAppeal principles defers) :=
  ⟨refusedTwice, collide _ _ _,
    unsettled_specialis_posterior (numberLaw_special _ _ _)
      ⟨rfl, rfl, by simp [thirdAppeal, noSecondAppeal], show 0 < 20020328 by decide,
        show 20020328 < 20021020 by decide⟩⟩

/-- Whatever the date of čl. 3 st. 4, the conflict is genuine when ZUP čl. 2 protects the principles against special
laws. -/
theorem conflict_if_reenacted (date : Nat) (defers : Bool) :
    GenuineConflict (thirdAppeal date) (noSecondAppeal true defers) :=
  ⟨refusedTwice, collide _ _ _,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis (numberLaw_special _ _ _)⟩

/-- What the finding depends on: were čl. 3 st. 4 later than the ZUP and čl. 2 without effect on other laws, the number law
would simply prevail. -/
theorem settled_if_reenacted_and_unprotected (date : Nat) (h : 20021020 < date) (defers : Bool) :
    Settled (thirdAppeal date) (noSecondAppeal false defers) := by
  refine ⟨⟨.specialis, rfl, numberLaw_special _ _ _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨ha, hb⟩ => hb ((numberLaw_special date false defers).2.2.1 t ha)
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

end BihLaw.Findings.Bih1733
