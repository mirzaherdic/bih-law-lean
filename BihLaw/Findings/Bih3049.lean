import BihLaw.Defeasible

/-!
# BIH-3049: the leader of a group on a joint travel document leaving BiH without the group: not allowed (state Zakon o strancima čl. 17 st. 2) vs allowed in exceptional cases with the consent of the Service (rulebook čl. 7 st. 3)

Formalized in MH-2119.

**The law**, čl. 17 st. 2: 'Stranci koji imaju zajedničku putnu ispravu mogu ulaziti, kretati se i izlaziti iz BiH samo zajedno …. Izuzetno se članu grupe može dozvoliti pojedinačno napuštanje države, ako je to neophodno iz njegovih privatnih razloga ili ako tako odredi nadležni organ.
Vođa grupe mora imati ličnu putnu ispravu i ne može napustiti BiH bez grupe.'

**The rulebook**, čl. 7 st. 3: the same exception for 'članu grupe', then 'Vođa grupe ne može napustiti BiH bez grupe, osim u izuzetnim slučajevima i uz saglasnost Službe.'

**The doubt: is the leader a 'član grupe'?** If so, the law's own exception would reach the leader. Not taken: the law puts the ban on the leader after that exception, in a sentence of its own, with no exception, and next to a duty only the leader has (an own travel document); if the exception
covered the leader, the sentence would add nothing to the first one. The rulebook reads the law the same way: it repeats the exception for members and writes another one for the leader, with other conditions. An inference from the structure. `no_collision_if_leader_is_member` proves the other reading:
nothing collides where the law's own conditions are met. `conflict_even_if_member` proves that it does not remove the conflict where they are not (an exceptional case that is no private reason of the leader, such as the organiser sending the leader to another group, and no order of the competent body).

**The rulebook's words as a permission.** 'Ne može …, osim … uz saglasnost Službe' gives the Service a power to consent and the leader leave to go with it. Read as a narrower ban only, it would allow nothing and the law's ban would stand alone (`no_collision_if_only_a_ban`); then the consent would have no effect.

**Open term.** 'Izuzetni slučajevi' is not defined; the Service decides. The theorem takes it as a hypothesis.

**Priority.** A bylaw against its law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih3049

open BihLaw

/-- A foreigner who travels with a group on a joint travel document. -/
structure Traveller where
  /-- the group is in BiH on a joint travel document ('zajednička putna isprava') -/
  jointDocument : Bool
  /-- the foreigner is the leader of the group ('vođa grupe') -/
  leader : Bool
  /-- leaving alone is necessary for the foreigner's private reasons ('neophodno iz njegovih privatnih razloga') -/
  privateReasons : Bool
  /-- the competent body has ordered it ('ako tako odredi nadležni organ') -/
  bodyOrdered : Bool
  /-- the Service has consented (rulebook) -/
  serviceConsents : Bool
  deriving Repr

inductive Exit where
  | withGroup
  | alone
  deriving DecidableEq, Repr

def law : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 17 st. 2" }

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 7 st. 3" }

/-- 'u izuzetnim slučajevima' (rulebook čl. 7 st. 3). -/
def exceptional : OpenTerm Traveller :=
  { term := "u izuzetnim slučajevima"
    source := rulebook
    decidedBy := "the Service for Foreigners' Affairs, when it decides on the consent"
    why := "neither the rulebook nor the law says which cases are exceptional" }

/-- Law čl. 17 st. 2, third sentence (quoted above): the leader of the group does not leave BiH without it. -/
def leaderStays : Norm Traveller Exit :=
  { source := law
    scope := fun s => s.jointDocument = true ∧ s.leader = true
    deontic := .duty fun _ c => c ≠ .alone }

/-- Rulebook čl. 7 st. 3, second sentence (quoted above): in an exceptional case and with the Service's consent the leader may leave without the group. -/
def leaderMayLeave : Norm Traveller Exit :=
  { source := rulebook
    scope := fun s => s.jointDocument = true ∧ s.leader = true ∧ exceptional.Holds s ∧ s.serviceConsents = true
    deontic := .permission fun _ c => c = .alone }

/-- Witness: the leader of a group of twenty is to take over another group abroad at once. The Service finds the case exceptional and consents. It is no private reason of the leader, and no body has ordered the departure. -/
def witness : Traveller :=
  { jointDocument := true, leader := true, privateReasons := false, bodyOrdered := false, serviceConsents := true }

theorem collide (h : Determined [exceptional] witness) : Collide leaderStays leaderMayLeave witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.2 rfl), rfl⟩,
    .alone, rfl, fun hn => hn rfl⟩

/-- The leader of the witness falls under both sentences on the leader. If the Service finds the case exceptional, the rulebook lets the leader leave alone with its consent; the law does not. -/
theorem conflict (h : Determined [exceptional] witness) : GenuineConflict leaderStays leaderMayLeave :=
  ⟨witness, collide h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails (h : Determined [exceptional] witness) : Prevails leaderStays leaderMayLeave witness :=
  (superior_beats_posterior (a := leaderStays) (b := leaderMayLeave) rfl (by decide) (fun h => h) (fun h => h)
    (collide h).1 (collide h).2.1).2

/-- The reading not taken: the leader is a 'član grupe' too, and the law's second sentence is an exception of the ban on the leader. -/
def leaderStaysUnlessMember : Norm Traveller Exit :=
  { leaderStays with
    exceptions := [{ source := law, holds := fun s => s.privateReasons = true ∨ s.bodyOrdered = true }] }

/-- Control: on that reading nothing collides where the law's conditions for a member are met. -/
theorem no_collision_if_leader_is_member (s : Traveller) (h : s.privateReasons = true ∨ s.bodyOrdered = true) :
    ¬ Collide leaderStaysUnlessMember leaderMayLeave s :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) h

/-- Control: also on that reading the conflict remains where they are not met: the rulebook asks only for an exceptional case and the consent. -/
theorem conflict_even_if_member (h : Determined [exceptional] witness) :
    GenuineConflict leaderStaysUnlessMember leaderMayLeave := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, (collide h).2⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun hp => hp.elim Bool.noConfusion Bool.noConfusion

/-- The other reading not taken: the rulebook only bans, in fewer cases than the law. -/
def narrowerBan : Norm Traveller Exit :=
  { source := rulebook
    scope := fun s => s.jointDocument = true ∧ s.leader = true ∧ ¬ (exceptional.Holds s ∧ s.serviceConsents = true)
    deontic := .duty fun _ c => c ≠ .alone }

/-- Control: two bans never collide; leaving with the group keeps both. -/
theorem no_collision_if_only_a_ban (s : Traveller) : ¬ Collide leaderStays narrowerBan s :=
  fun hc => hc.2.2 .withGroup ⟨Exit.noConfusion, Exit.noConfusion⟩

end BihLaw.Findings.Bih3049
