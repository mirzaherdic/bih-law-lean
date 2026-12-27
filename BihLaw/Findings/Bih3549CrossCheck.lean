import BihLaw.Defeasible

/-!
# BIH-3549, second formalization (MH-2528)

Written from the claim and the articles alone. When no session can be called, čl. 64 st. 2 of the Rules of the Constitutional
Court of BiH lets its president order an interim measure alone. The Constitution makes a majority of all members the quorum
(čl. VI st. 2 tač. a), and the Court has nine (st. 1).

The conflict rests on reading the quorum as a condition of whatever is decided as the Court's decision. The Constitution
writes no exception for urgency, and the Rules count a decision on an interim measure among the decisions of the Court
(čl. 57 st. 2 tač. e), binding until the final one (čl. 64 st. 4). `no_conflict_if_quorum_of_sessions_only` shows the other
reading.
-/

namespace BihLaw.Findings.Bih3549CrossCheck

/-- An interim measure is considered in a case before the Constitutional Court of BiH. -/
structure Situation where
  /-- 'na vlastitu inicijativu' (čl. 64 st. 1). -/
  ownInitiative : Bool
  /-- 'na zahtjev podnositelja zahtjeva ili apelanta' (st. 1), from a participant who first asked for a stay where the law
  gives that possibility (st. 5). -/
  properRequest : Bool
  /-- The one who decides considers that the measure should be adopted 'u interesu stranaka ili pravilnog vođenja postupka'
  (st. 1): his own view, a fact of the case. -/
  consideredNeeded : Bool
  /-- 'u nemogućnosti sazivanja sjednice' (st. 2): no session can be called. -/
  sessionImpossible : Bool
  deriving Repr, DecidableEq

/-- Who orders the measure. -/
structure Conduct where
  /-- Judges who take part in the decision. -/
  judges : Nat
  /-- The president is among them. -/
  president : Bool
  /-- It is taken in a session of the Court. -/
  inSession : Bool
  deriving Repr, DecidableEq

def rulesSource : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravila Ustavnog suda Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24"
    article := "čl. 64 st. 2" }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. VI st. 1; čl. VI st. 2 tač. a" }

/-- Čl. 64 st. 2: "Izuzetno, predsjednik Ustavnog suda može, u nemogućnosti sazivanja sjednice, odrediti privremenu mjeru iz
stava (1) ovog člana.", so with the conditions of st. 1: "na vlastitu inicijativu ili na zahtjev podnositelja zahtjeva ili
apelanta, … svaku privremenu mjeru za koju smatra da je treba donijeti u interesu stranaka ili pravilnog vođenja postupka",
and of st. 5 for a request. Čl. 1 of the Rules says that they regulate the procedure "u skladu sa Ustavom": that states
their duty to conform and names no norm that gives way, so `yields` stays empty. -/
def presidentOrders : Norm Situation Conduct :=
  { source := rulesSource
    scope := fun s => (s.ownInitiative = true ∨ s.properRequest = true) ∧ s.consideredNeeded = true ∧
      s.sessionImpossible = true
    deontic := .permission fun _ c => c.judges = 1 ∧ c.president = true ∧ c.inSession = false }

/-- Čl. VI st. 1: "Ustavni sud Bosne i Hercegovine sastoji se od devet članova." -/
def members : Nat := 9

/-- Čl. VI st. 2 tač. a: "Većina svih članova suda sačinjava kvorum." No kind of decision and no urgency is left out, so it
governs every case of the situation type. -/
def quorum : Norm Situation Conduct :=
  { source := constitutionSource
    enacted := 19951214
    scope := fun _ => True
    deontic := .duty fun _ c => members < 2 * c.judges }

/-- The other reading: a quorum is a condition for holding a session and says nothing of what is decided outside one. -/
def quorumOfSessions : Norm Situation Conduct :=
  { quorum with deontic := .duty fun _ c => c.inSession = true → members < 2 * c.judges }

/-- An appellant who was refused a stay by the courts asks for an interim measure; the president thinks it is needed and no
session can be called. -/
def witness : Situation :=
  { ownInitiative := false, properRequest := true, consideredNeeded := true, sessionImpossible := true }

/-- The president orders it alone. -/
def alone : Conduct := { judges := 1, president := true, inSession := false }

theorem president_applies : presidentOrders.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl⟩

theorem quorum_applies : quorum.applies witness := Norm.applies_of_no_exceptions rfl trivial

/-- **BIH-3549.** The Rules let the president alone order the measure; the Constitution asks for at least five judges. The
Rules rank below the Constitution, so their narrower case and later date do not settle it. -/
theorem conflict : GenuineConflict presidentOrders quorum :=
  ⟨witness, ⟨president_applies, quorum_applies, alone, ⟨rfl, rfl, rfl⟩, show ¬ (9 < 2 * 1) by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails quorum presidentOrders witness :=
  (superior_beats_posterior (a := quorum) (b := presidentOrders) rfl (by decide) (fun h => h) (fun h => h)
    quorum_applies president_applies).2

/-- Control: nothing collides if the quorum were a condition of sessions only. -/
theorem no_conflict_if_quorum_of_sessions_only : ¬ GenuineConflict presidentOrders quorumOfSessions := by
  intro ⟨_, hc, _⟩
  obtain ⟨c, hp, hn⟩ := hc.2.2
  apply hn
  intro h
  have h' : c.inSession = false := hp.2.2
  rw [h] at h'; cases h'

/-- Control: where a session can be called, the president has no such power. -/
theorem no_conflict_if_session_possible (s : Situation) (h : s.sessionImpossible = false) :
    ¬ GenuineConflictAt presidentOrders quorum s := by
  intro hg
  have h' : s.sessionImpossible = true := hg.1.1.1.2.2
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3549CrossCheck
