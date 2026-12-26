import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2407: veterinary offence for which the lowest fine is enough: the inspector starts the proceedings with the competent court (state Zakon o veterinarstvu čl. 93 st. 4) vs a request to the court only where a misdemeanour order cannot be issued (state Zakon o prekršajima čl. 26 st. 2)

Formalized in MH-1812. The same shape as BIH-2395, here within one legal order.

**The veterinary law**: Zakon o veterinarstvu u Bosni i Hercegovini, Službeni glasnik BiH 34/02 (published 22. 11. 2002, in force on the eighth day, čl. 103).
* čl. 93 st. 4: 'Postupak za utvrđivanje prekršaja i izricanja novčanih kazni propisanih ovim zakonom pokreće nadležni veterinarski inspektor kod
  nadležnog suda prema teritorijalnoj pripadnosti.'
* čl. 94 st. 4: 'Mandatne kazne utvrđene ovim zakonom izriču i naplaćuju nadležni veterinarski inspektori …' (the fixed fines of čl. 94 and 96).

**The state law on misdemeanours** ("ZP"): Zakon o prekršajima, Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20.
* čl. 26 st. 2: 'Zahtjev za pokretanje prekršajnog postupka može se podnijeti samo u slučajevima kada ne postoje uvjeti za izdavanje prekršajnog naloga
  određeni u članu 27. ovog Zakona.'
* čl. 27 st. 1: 'Ovlašteni organ izdat će prekršajni nalog ukoliko ustanovi da je prekršaj iz njegove nadležnosti utvrđen na jedan od sljedećih načina: …
  c) prilikom inspekcijskog ili drugog nadzora pregledom dokumentacije, prostorija i robe …'. St. 2: only for a fixed or computed fine, 'ili kada
  ovlašteni organ odluči da izrekne minimalnu novčanu kaznu'. St. 5: never against a minor.

**Does čl. 93 st. 4 set a procedure, or only say who starts it and which court has jurisdiction? Read here: it sets one.** It has the proceedings, those
'za … izricanja novčanih kazni' too, started 'kod nadležnog suda', and the law divides the work: ranges of fines through the court (čl. 93 st. 4),
protective measures by the court (čl. 97 st. 3), only fixed fines by the inspector (čl. 94 st. 4, čl. 86 tač. 36). An order the inspector issues starts nothing at a
court. If st. 4 leaves the form to the misdemeanour law of the day, nothing collides (`no_collision_if_any_form`).

Modelling choices.
* Conduct: how the inspector starts the proceedings, if at all.
* The decision that the lowest fine is enough is a fact of the situation, as in BIH-2395: ZP čl. 27 st. 2 leaves it to the body, and čl. 93 does not
  speak of it. An inspector who wants more keeps both laws by going to the court (`no_collision_above_lowest`), so the finding is narrow.
* The offences for which čl. 97 makes a protective measure mandatory are not the witness's.

**Priority.** One legal order, one rank, no clause on either side. The veterinary law is narrower and earlier, the ZP general and later: *lex specialis*
and *lex posterior* point opposite ways.
-/

namespace BihLaw.Findings.Bih2407

open BihLaw

inductive Provision where
  /-- Zakon o veterinarstvu čl. 93 st. 1 (also čl. 95): ranges of fines. -/
  | veterinary93
  /-- Zakon o veterinarstvu čl. 94 st. 1 (also čl. 96): fixed fines on the spot. -/
  | veterinary94
  | other
  deriving Repr, DecidableEq

/-- A misdemeanour of a regulation of BiH within the competence of the authorised body that found it. -/
structure Offence where
  provision : Provision
  /-- found in one of the ways of ZP čl. 27 st. 1 -/
  establishedAsListed : Bool
  /-- the fine is fixed or computed, or the body decided that the lowest one is to be imposed (ZP čl. 27 st. 2) -/
  fineFitsOrder : Bool
  /-- ZP čl. 27 st. 5 -/
  minor : Bool
  deriving Repr

inductive Step where
  | misdemeanourOrder
  | requestToCourt
  | nothing
  deriving Repr, DecidableEq

/-- The conditions of ZP čl. 27 for a misdemeanour order. -/
def OrderPossible (s : Offence) : Prop := s.establishedAsListed = true ∧ s.fineFitsOrder = true ∧ s.minor = false

def veterinarySource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 34/02", article := article }

def zpSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 26 st. 2" }

/-- Čl. 94 st. 4: the inspector imposes the fixed fines. -/
def onSpotException : Exception Offence :=
  { source := veterinarySource "čl. 94 st. 4", holds := fun s => s.provision = .veterinary94 }

/-- Čl. 93 st. 4 (quoted above). Condition: a misdemeanour of this law. Exception: the fixed fines of čl. 94 and 96. Compliant: going to the court. -/
def veterinary : Norm Offence Step :=
  { source := veterinarySource "čl. 93 st. 4"
    enacted := 20021130
    scope := fun s => s.provision ≠ .other
    exceptions := [onSpotException]
    deontic := .duty fun _ c => c = .requestToCourt }

/-- ZP čl. 26 st. 2 with čl. 27 (quoted above). No condition besides the situation type. Compliant: a request to the court only where the conditions for an
order are not met. Dated by 41/07 (published 4. 6. 2007, in force on the eighth day). -/
def zp : Norm Offence Step :=
  { source := zpSource
    enacted := 20070612
    scope := fun _ => True
    deontic := .duty fun s c => c = .requestToCourt → ¬ OrderPossible s }

/-- A legal person does not keep the prescribed records (čl. 93 st. 1 tač. 2); the inspector sees it in the papers and finds 4.350 KM enough. -/
def witness : Offence := { provision := .veterinary93, establishedAsListed := true, fineFitsOrder := true, minor := false }

theorem collide : Collide veterinary zp witness :=
  ⟨⟨fun h => Provision.noConfusion h, by simp [veterinary, onSpotException, witness]⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => h.2 h.1 ⟨rfl, rfl, rfl⟩⟩

theorem narrower : MoreSpecific veterinary zp :=
  ⟨fun _ _ => trivial, { witness with provision := .other }, trivial, fun h => h rfl⟩

/-- The witness in words: during an inspection the papers show that a legal person does not keep the prescribed records, and the inspector decides that
the lowest fine, 4.350 KM, is enough. The veterinary law has the inspector start the proceedings at the court; the ZP lets a request go to the court
only where an order cannot be issued, and here it can. No step keeps both. -/
theorem conflict : GenuineConflict veterinary zp :=
  have h := unsettled_specialis_posterior (a := veterinary) (b := zp) ⟨rfl, rfl, narrower⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, collide, h.1, h.2⟩

/-- Control: where the inspector wants more than the lowest fine, the request keeps both laws. -/
theorem no_collision_above_lowest (s : Offence) (h : s.fineFitsOrder = false) : ¬ Collide veterinary zp s := by
  intro ⟨_, _, hc⟩
  refine hc .requestToCourt ⟨rfl, fun _ ho => ?_⟩
  have h' := ho.2.1
  rw [h] at h'
  exact Bool.noConfusion h'

/-- The reading not taken: čl. 93 st. 4 only orders that proceedings be started, in whichever form the ZP gives. -/
def veterinaryAnyForm : Norm Offence Step :=
  { veterinary with deontic := .duty fun _ c => c = .requestToCourt ∨ c = .misdemeanourOrder }

theorem no_collision_if_any_form (s : Offence) : ¬ Collide veterinaryAnyForm zp s := by
  intro ⟨_, _, hc⟩
  exact hc .misdemeanourOrder ⟨Or.inr rfl, fun h => Step.noConfusion h⟩

end BihLaw.Findings.Bih2407
