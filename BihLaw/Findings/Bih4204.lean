import BihLaw.Findings.Bih3756

/-!
# BIH-4204: a juvenile's telephone calls in the correctional home are listened to for security 'and other reasons' (RS house rules 31/12 čl. 48 st. 6) vs the secrecy of communication may be departed from only on a court decision (Ustav Republike Srpske čl. 22)

Formalized in MH-3677. The sources and the reading of čl. 5 below are also used by BIH-4206 to 4208, the sources also by BIH-4205.

**The house rules**, čl. 48 st. 6: 'Уколико се из безбједносних и других разлога телефонски разговор прислушкује, малољетник мора бити обавијештен о томе.'

**The Constitution**, čl. 22: st. 1 'Sloboda i tajnost dopisivanja i drugih oblika opštenja su nepovredivi.' St. 2 'Zakonom se može propisati da se samo na osnovu odluke suda može odstupiti od načela nepovredivosti slobode i tajnosti dopisivanja i
drugih oblika opštenja, ako je to neophodno radi provođenja krivičnog postupka ili radi bezbjednosti Republike.' It has no exception for juveniles in an institution.

**Readings of čl. 48 st. 6** (`Listening`):
* `.power`, the theorem's: the home may listen, for the reasons named, if it tells the juvenile. An inference, because the sentence has no 'može'. For it: the paragraph names the grounds; and it cannot be about listening a court orders in
  criminal proceedings, which would be pointless if the juvenile were told.
* `.onlyTell`: it only says what is owed where something else allows listening (`no_collision_if_only_tell`).

**Is there a law?** The juvenile law says nothing on listening. Its čl. 11 applies the law on the execution of sanctions where it does not provide otherwise, and čl. 96 st. 2 of that law lets a prison director order the control of calls for security
(BIH-3940). The witness supposes that a law provides for it, which favours the house rules: the missing court decision is enough.
-/

namespace BihLaw.Findings.Bih4204

open Bih3756 (ustavSource)

/-- The RS house rules of the correctional home, as in `corpus/` (from the prison's page, not the gazette page; paragraphs by position). -/
def houseRules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом",
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The RS law on children and juveniles in criminal proceedings, as consolidated in `corpus/`. -/
def juvenileLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- House rules čl. 5: 'Према малољетницима … могу се примјењивати само она ограничења која су нужна за остварење сврхе извршења васпитне мјере, у складу са Законом.' ('Закон' is the juvenile law, čl. 2.)
* `.general`, the theorems': it repeats that restrictions must keep to the law (Ustav RS čl. 108 st. 2) and takes no case out of the rules that follow.
  The rules of BIH-4204, 4206, 4207 and 4208 each name their limit themselves; no words decide between the two readings (as for BIH-4210 to 4212, MH-3678).
* `.limitsEachRule`: no rule of the act restricts a juvenile beyond the law. -/
inductive Clause5 where
  | general
  | limitsEachRule
  deriving Repr, DecidableEq

/-- Čl. 5 as an exception of a rule of the house rules, in the cases `beyond` in which the rule restricts more than the law. -/
def clause5 {S : Type} (r : Clause5) (beyond : S → Prop) : Exception S :=
  { source := houseRules "čl. 5", holds := fun s => r = .limitsEachRule ∧ beyond s }

/-- On the general reading čl. 5 takes nothing out. -/
theorem applies_general {S C : Type} {n : Norm S C} {s : S} {beyond : S → Prop}
    (he : n.exceptions = [clause5 .general beyond]) (h : n.scope s) : n.applies s := by
  refine ⟨h, ?_⟩
  rw [he]
  intro e hm hh
  cases List.mem_singleton.mp hm
  exact Clause5.noConfusion hh.1

/-- On the other reading the rule does not govern the cases beyond the law. -/
theorem defeated_by_clause5 {S C : Type} {n : Norm S C} {s : S} {beyond : S → Prop}
    (he : n.exceptions = [clause5 .limitsEachRule beyond]) (h : beyond s) : n.Defeated s :=
  ⟨clause5 .limitsEachRule beyond, by rw [he]; exact List.mem_singleton.mpr rfl, rfl, h⟩

/-- A telephone call of a juvenile in the correctional home. -/
structure Call where
  /-- a law provides for departing from the secrecy of such calls (Constitution čl. 22 st. 2) -/
  lawProvides : Bool
  /-- a court has decided that the secrecy of this juvenile's communication may be departed from -/
  courtDecided : Bool
  /-- the departure is necessary for criminal proceedings or the security of the Republic (čl. 22 st. 2) -/
  necessary : Bool
  /-- the measure of committal to the home was imposed by a court -/
  measureByCourt : Bool
  deriving Repr

inductive Conduct where
  | leave
  | listenAndTell
  | listenSecretly
  deriving Repr, DecidableEq

/-- What the Constitution's 'na osnovu odluke suda' asks for. -/
inductive Reading where
  /-- a decision on departing from the secrecy (the theorem's) -/
  | ownDecision
  /-- the decision that imposed the measure is enough -/
  | measure
  deriving Repr, DecidableEq

def Reading.basis : Reading → Call → Prop
  | .ownDecision, s => s.courtDecided = true
  | .measure, s => s.courtDecided = true ∨ s.measureByCourt = true

/-- 'из безбједносних и других разлога' (čl. 48 st. 6). -/
def reasons : OpenTerm Call :=
  { term := "из безбједносних и других разлога"
    source := houseRules "čl. 48 st. 6"
    decidedBy := "the correctional home"
    why := "the house rules do not say what reasons of security are or what the other reasons are" }

/-- Čl. 48 st. 6 as a power (quoted above). Condition: reasons of security or others. Allowed: listening, the juvenile being told. -/
def homeMay (r : Clause5) : Norm Call Conduct :=
  { source := houseRules "čl. 48 st. 6"
    scope := fun s => reasons.Holds s
    exceptions := [clause5 r fun _ => True]
    deontic := .permission fun _ c => c = .leave ∨ c = .listenAndTell }

/-- Čl. 48 st. 6 as a duty only: whoever listens tells the juvenile. -/
def onlyTell : Norm Call Conduct :=
  { source := houseRules "čl. 48 st. 6"
    scope := fun s => reasons.Holds s
    deontic := .duty fun _ c => c ≠ .listenSecretly }

/-- Constitution čl. 22 (quoted above), for all communication. Complying: nobody listens, or a law provides for it, it is necessary and it has the court decision the reading asks for. -/
def secrecy (r : Reading) : Norm Call Conduct :=
  { source := ustavSource "čl. 22"
    scope := fun _ => True
    deontic := .duty fun s c => c ≠ .leave → s.lawProvides = true ∧ s.necessary = true ∧ r.basis s }

/-- A law is supposed to provide for it and it is supposed necessary, which favours the home; no court has decided on the calls. -/
def witness : Call := { lawProvides := true, courtDecided := false, necessary := true, measureByCourt := true }

/-- Every call listened to for such reasons without a court decision is a collision. -/
theorem collides_without_court_decision (s : Call) (h : reasons.Holds s) (hc : s.courtDecided = false) :
    Collide (homeMay .general) (secrecy .ownDecision) s :=
  ⟨applies_general rfl h, Norm.applies_of_no_exceptions rfl trivial, .listenAndTell, .inr rfl,
    fun hs => Bool.noConfusion (hc.symm.trans (hs (by decide)).2.2)⟩

/-- The home listens to a juvenile's call to a friend for reasons of security or others and tells the juvenile; no court has decided on the juvenile's calls. The house rules allow that; the Constitution lets the secrecy of communication be departed from
only on the basis of a court decision. The hypothesis is the home's finding that there are such reasons. The ranks differ, so no reconciling rule decides. -/
theorem conflict (h : reasons.Holds witness) : GenuineConflict (homeMay .general) (secrecy .ownDecision) :=
  ⟨witness, collides_without_court_decision witness h rfl, unsettled_of_rank_ne (by decide) id id⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : PrevailsBy .superior (secrecy .ownDecision) (homeMay .general) := ⟨.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- If čl. 48 st. 6 only says that the juvenile is told, not listening honours both. -/
theorem no_collision_if_only_tell (r : Reading) (s : Call) : ¬ Collide onlyTell (secrecy r) s :=
  fun hc => hc.2.2 .leave ⟨fun h => Conduct.noConfusion h, fun h => absurd rfl h⟩

/-- If the decision that imposed the measure is enough, a necessary listening a law provides for collides with nothing. -/
theorem no_collision_if_measure_is_enough (r : Clause5) (s : Call) (hl : s.lawProvides = true) (hn : s.necessary = true)
    (hm : s.measureByCourt = true) : ¬ Collide (homeMay r) (secrecy .measure) s := by
  rintro ⟨_, _, _, _, h⟩
  exact h fun _ => ⟨hl, hn, .inr hm⟩

/-- If čl. 5 takes out every restriction the juvenile law does not provide, the home has no such power. -/
theorem no_collision_if_clause5_limits (r : Reading) (s : Call) : ¬ Collide (homeMay .limitsEachRule) (secrecy r) s :=
  not_collide_of_defeated_left (defeated_by_clause5 rfl trivial)

end BihLaw.Findings.Bih4204
