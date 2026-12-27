import BihLaw.Defeasible

/-!
# BIH-3728: RS strike: going to conciliation is left to the employer and the strike committee (Zakon o štrajku čl. 7 st. 1) vs a fine for not going (čl. 23 st. 1 tač. a, čl. 24 st. 1 tač. b)

Formalized in MH-2471. Zakon o štrajku, Službeni glasnik Republike Srpske 111/08, 23/20 (no official consolidation).

* Čl. 7 st. 1: 'Štrajkački odbor i poslodavac, odnosno pregovaračko tijelo koje odredi poslodavac dužni su da od dana dostavljanja pisane odluke o stupanju u štrajk, kao i za
  vrijeme trajanja štrajka pokušaju da sporazumno riješe nastali spor ili mogu iznijeti spor pred posebno tijelo za mirenje, koje strane u sporu sporazumno osnivaju.'
* Čl. 23 st. 1 (employer, 1.000 to 5.000 KM) tač. a, and čl. 24 st. 1 (union that organises the strike, 500 to 3.000 KM) tač. b: 'ne pristupi postupku mirenja u roku utvrđenim
  ovim zakonom, odnosno postupku posredovanja (član 7. stav 1.)'.

**History.** In 111/08 the two items cited 'član 7. stav 1. i član 14. st. 1. i 2.'. Čl. 14 had a duty to conciliate within five days in activities of general interest. 23/20 deleted
čl. 14 and its citation and left the items with čl. 7 st. 1 alone.

Readings.
* **Literal (formalized).** The item states the offence itself: not going to conciliation. It cites only čl. 7 st. 1, which leaves that step to the parties. 'U roku utvrđenim ovim
  zakonom' means the period čl. 7 st. 1 names, from the delivery of the decision to the end of the strike. A fine for an omission is read as a duty to do the thing omitted, as in BIH-0060.
* **Only the cited duty.** The item punishes what čl. 7 st. 1 orders: not trying to settle at all. Then nothing collides (`no_collision_if_only_cited_duty`). Against it: the
  item does not mention trying, and nobody can be fined for an act not laid down as a misdemeanour (Zakon o prekršajima Republike Srpske čl. 3).
* **No time limit, no offence.** The words meant čl. 14; without it the item has no case (`no_collision_if_no_time_limit`). It would then be a dead item.

Modelling choices. The situation is one party (employer or union) after the decision to strike was delivered. Going to conciliation needs the other party's agreement on the body; that makes
the fine harsher and is not modelled. Priority: one act, the same conditions, no clause.
-/

namespace BihLaw.Findings.Bih3728

/-- The party of the dispute whose conduct is judged. -/
inductive Party where
  | employer
  | strikingUnion
  deriving Repr, DecidableEq

/-- A labour dispute over which a strike is announced or under way. -/
structure Strike where
  party : Party
  /-- The written decision to strike was delivered and the strike has not ended. -/
  open_ : Bool
  deriving Repr, DecidableEq

/-- What the party did until the end of the strike. -/
structure Conduct where
  /-- It tried to settle the dispute by agreement. -/
  negotiated : Bool
  /-- It went to a conciliation body. -/
  conciliation : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o štrajku",
    gazette := "Službeni glasnik Republike Srpske 111/08, 23/20", article }

/-- Čl. 7 st. 1 (quoted above). Condition: from the delivery of the decision, during the strike. Allowed: to try to settle by agreement, or to go to a conciliation body. -/
def choice : Norm Strike Conduct :=
  { source := src "čl. 7 st. 1"
    scope := fun s => s.open_ = true
    deontic := .permission fun _ c => c.negotiated = true ∨ c.conciliation = true }

/-- Čl. 23 st. 1 tač. a and čl. 24 st. 1 tač. b (quoted above; the same words for the two parties). Condition: the period of čl. 7 st. 1. Compliant: the party goes to conciliation. -/
def fined : Norm Strike Conduct :=
  { source := src "čl. 23 st. 1 tač. a, čl. 24 st. 1 tač. b"
    scope := fun s => s.open_ = true
    deontic := .duty fun _ c => c.conciliation = true }

/-- An employer whose workers have announced and begun a strike. -/
def witness : Strike := { party := .employer, open_ := true }

theorem collide : Collide choice fined witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
   { negotiated := true, conciliation := false }, .inl rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: after the decision to strike is delivered the employer negotiates in good faith to the end and does not go to a conciliation body. Čl. 7 st. 1 lets
it do so; čl. 23 st. 1 tač. a fines it for not going, and cites čl. 7 st. 1. One act, the same conditions, no clause: the conflict is genuine. -/
theorem conflict : GenuineConflict choice fined :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for the union (čl. 24). -/
theorem conflict_union : GenuineConflictAt choice fined { witness with party := .strikingUnion } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    { negotiated := true, conciliation := false }, .inl rfl, fun h => Bool.noConfusion h⟩, conflict.elim fun _ h => h.2⟩

/-- The reading not taken: the items punish only the breach of the duty in čl. 7 st. 1. -/
def finedOnlyCitedDuty : Norm Strike Conduct :=
  { fined with deontic := .duty fun _ c => c.negotiated = true ∨ c.conciliation = true }

theorem no_collision_if_only_cited_duty (s : Strike) : ¬ Collide choice finedOnlyCitedDuty s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

/-- The other reading not taken: without čl. 14 no time limit is set, so the items have no case. -/
def finedNoTimeLimit : Norm Strike Conduct := { fined with scope := fun _ => False }

theorem no_collision_if_no_time_limit (s : Strike) : ¬ Collide choice finedNoTimeLimit s :=
  fun h => h.2.1.1

end BihLaw.Findings.Bih3728
