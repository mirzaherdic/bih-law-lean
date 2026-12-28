import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2153, cross-check (MH-1927)

Second formalization, written without reading `BihLaw.Findings.Bih2153` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.**

* Zakon o krivičnom postupku Federacije Bosne i Hercegovine (35/03 … 74/20) čl. 78 st. 1: "Ovlaštena službena osoba može ući
  u stan i druge prostorije bez naredbe i bez svjedoka i, po potrebi, izvršiti pretresanje ako stanar tog stana to želi, ako
  neko zove u pomoć, ako je potrebno uhvatiti učinitelja krivičnog djela koji je zatečen na djelu ili radi sigurnosti
  ljudi i imovine, ako se u stanu ili drugoj prostoriji nalazi osoba koja se po naredbi suda ima pritvoriti ili prinudno
  dovesti ili koja se tu sklonila od gonjenja." Čl. 21 tač. g: an "ovlaštena službena osoba" is an officer of the police
  bodies, the judicial and financial police, customs, tax and military police bodies, and a prosecutor's investigator.
* Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09) čl. 23: "Objekti
  licenciranih visokoškolskih ustanova su nepovredivi. / Bez odobrenja rektora univerziteta, direktora visoke škole ili
  lica koje su oni ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu
  ili visokoj školi. / Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu se
  preduzeti neophodne mjere, s tim da se o preduzetim radnjama odmah obavijesti uprava …"

*Readings.*

* St. 3 of čl. 23 is an exception of st. 2 ("Izuzetno"): it covers an offence still to be prevented or stopped. An offence
  that is over is neither, so catching its offender is outside it. The witness is a person who hid from pursuit after the
  offence, with no new offence threatening. `conflict_caught_in_act` has an offender found in the act whose offence is
  complete by the time the police reach the building. While the offence lasts nothing collides
  (`no_collision_while_offence_lasts`).
* "Druge prostorije" are any other premises: čl. 65 st. 1 speaks of the "stan i ostale prostorije" of the suspect "i drugih
  osoba". `no_collision_if_only_dwellings` is the narrow reading that removes the conflict.
* `no_collision_if_exception_covers_capture`: the reading of st. 3 that would take in every capture. Its words do not carry
  it: they name preventing and stopping an offence, not catching the offender.
* St. 1 speaks of licensed institutions; the ban of st. 2 is read with that condition too.
* The framework law is of the state and governs the whole of BiH; the procedure law is of the Federation. Neither yields
  to the other by its words, so no rule settles the pair.
-/

namespace BihLaw.Findings.Bih2153CrossCheck

open BihLaw

/-- Who wants to enter ("ovlaštena službena osoba", čl. 21 tač. g). -/
inductive Officer where
  /-- an officer of a police body -/
  | police
  /-- a prosecutor's investigator: of a body for prosecution -/
  | prosecutorInvestigator
  /-- an officer of a customs or tax body -/
  | customsOrTax
  /-- anyone else -/
  | none
  deriving Repr, DecidableEq

/-- Where. -/
inductive Premises where
  | dwelling
  /-- a university or a college, licensed or not (čl. 10 of the framework law) -/
  | higherEducation (licensed : Bool)
  | other
  deriving Repr, DecidableEq

/-- Somebody wants to enter premises without a court order. -/
structure Situation where
  officer : Officer
  premises : Premises
  /-- the occupant of the dwelling wishes it -/
  occupantWishes : Bool
  /-- somebody calls for help -/
  callForHelp : Bool
  /-- an offender found in the act has to be caught -/
  offenderFoundInAct : Bool
  /-- entry is needed for the safety of people and property -/
  safety : Bool
  /-- a person to be detained or brought in by order of a court is there -/
  orderedPersonInside : Bool
  /-- a person who took shelter there from pursuit is there -/
  shelteringFromPursuit : Bool
  /-- the rector, the director or a person they authorised has approved the access -/
  approved : Bool
  /-- the entry serves to prevent an offence or to stop one being committed -/
  preventsOrStopsOffence : Bool
  deriving Repr, DecidableEq

/-- Whether the officer enters. -/
structure Conduct where
  enters : Bool
  deriving Repr, DecidableEq

/-- The grounds of čl. 78 st. 1. -/
def Ground (s : Situation) : Prop :=
  (s.premises = .dwelling ∧ s.occupantWishes = true) ∨ s.callForHelp = true ∨ s.offenderFoundInAct = true ∨
    s.safety = true ∨ s.orderedPersonInside = true ∨ s.shelteringFromPursuit = true

def zkp : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, \
      9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 78 st. 1" }

/-- Čl. 78 st. 1: an authorised officer may enter a dwelling and other premises without an order, on one of the grounds. -/
def mayEnter : Norm Situation Conduct :=
  { source := zkp
    enacted := 20030801
    scope := fun s => s.officer ≠ .none ∧ Ground s
    deontic := .permission fun _ c => c.enters = true }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- Čl. 23 st. 2: the police and other bodies for prosecuting and preventing offences have no access to a university or
college without approval; st. 3 is its exception. In force 15 August 2007. -/
def noAccess : Norm Situation Conduct :=
  { source := okvirni "čl. 23 st. 2"
    enacted := 20070815
    scope := fun s => (s.officer = .police ∨ s.officer = .prosecutorInvestigator) ∧
      s.premises = .higherEducation true ∧ s.approved = false
    exceptions := [{ source := okvirni "čl. 23 st. 3", holds := fun s => s.preventsOrStopsOffence = true }]
    deontic := .duty fun _ c => c.enters = false }

/-- After an offence, its offender runs from the police into a licensed university and hides there; nothing more is
threatening, and the rector has not approved the entry. -/
def witness : Situation :=
  { officer := .police, premises := .higherEducation true, occupantWishes := false, callForHelp := false,
    offenderFoundInAct := false, safety := false, orderedPersonInside := false, shelteringFromPursuit := true,
    approved := false, preventsOrStopsOffence := false }

/-- The same with an offender found in the act, whose offence is over when he or she enters the building. -/
def caughtInAct : Situation :=
  { witness with offenderFoundInAct := true, shelteringFromPursuit := false }

theorem unsettled : ¬ Settled mayEnter noAccess ∧ ¬ Settled noAccess mayEnter :=
  unsettled_of_order_ne (by simp [mayEnter, noAccess, zkp, okvirni]) (fun h => h) (fun h => h)

theorem noAccess_applies {s : Situation} (h : noAccess.scope s) (hp : s.preventsOrStopsOffence = false) :
    noAccess.applies s := by
  refine ⟨h, ?_⟩
  intro e he hs
  cases List.mem_singleton.mp he
  exact absurd hs (by simp [hp])

/-- **The conflict.** An offender hides from pursuit in a university. The Federation's law lets the police enter without
an order; the state law gives them no access without the rector's approval, and its exception is for offences to be
prevented or stopped, not for one that is over. -/
theorem conflict : GenuineConflict mayEnter noAccess :=
  ⟨witness, ⟨⟨⟨by decide, by simp [Ground, witness]⟩, by intro e he; cases he⟩,
    noAccess_applies ⟨Or.inl rfl, rfl, rfl⟩ rfl, ⟨true⟩, rfl, by simp [noAccess]⟩, unsettled⟩

/-- The other ground of the claim: an offender found in the act, the offence being over. -/
theorem conflict_caught_in_act : GenuineConflictAt mayEnter noAccess caughtInAct :=
  ⟨⟨⟨⟨by decide, by simp [Ground, caughtInAct, witness]⟩, by intro e he; cases he⟩,
    noAccess_applies ⟨Or.inl rfl, rfl, rfl⟩ rfl, ⟨true⟩, rfl, by simp [noAccess]⟩, unsettled⟩

/-- Control: while an offence is to be prevented or stopped, st. 3 lifts the ban. -/
theorem no_collision_while_offence_lasts (s : Situation) (h : s.preventsOrStopsOffence = true) :
    ¬ Collide mayEnter noAccess s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- Čl. 78 st. 1 read for dwellings and the premises that belong to them only. -/
def mayEnterDwelling : Norm Situation Conduct :=
  { mayEnter with scope := fun s => mayEnter.scope s ∧ s.premises = .dwelling }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_only_dwellings (s : Situation) : ¬ Collide mayEnterDwelling noAccess s := by
  intro hc
  have h1 := hc.1.1.2
  have h2 := hc.2.1.1.2.1
  rw [h1] at h2
  cases h2

/-- St. 3 read so widely that it also covers catching an offender. -/
def noAccessWide : Norm Situation Conduct :=
  { noAccess with
    exceptions := [{ source := okvirni "čl. 23 st. 3",
                     holds := fun s => s.preventsOrStopsOffence = true ∨ s.offenderFoundInAct = true ∨
                       s.shelteringFromPursuit = true }] }

/-- Control: on that reading neither ground of the claim collides. -/
theorem no_collision_if_exception_covers_capture (s : Situation)
    (h : s.offenderFoundInAct = true ∨ s.shelteringFromPursuit = true) : ¬ Collide mayEnter noAccessWide s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, Or.inr h⟩

end BihLaw.Findings.Bih2153CrossCheck
