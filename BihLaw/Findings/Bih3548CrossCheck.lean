import BihLaw.Defeasible

/-!
# BIH-3548, second formalization (MH-2528)

Written from the claim and the articles alone. The Rules of the Constitutional Court of BiH let the Small Chamber, three
judges, decide requests for interim measures (čl. 12 st. 1 and 2) and make its three members its quorum (čl. 11). The
Constitution makes a majority of all members of the Court the quorum (čl. VI st. 2 tač. a), and the Court has nine (st. 1).

The conflict rests on reading the quorum as a condition of whatever the Court decides. The Constitution knows no chambers and
writes no exception, and the Rules count a decision on an interim measure among the decisions of the Constitutional Court
(čl. 57 st. 2 tač. e). `no_conflict_if_quorum_of_full_court_only` shows the other reading.
-/

namespace BihLaw.Findings.Bih3548CrossCheck

inductive Matter where
  /-- 'zahtjevi za donošenje privremenih mjera' -/
  | interimMeasureRequest
  /-- 'administrativna pitanja o kojima se ne odlučuje u sjednicama Ustavnog suda' -/
  | administrativeOutsideSessions
  /-- Everything else the Court decides. -/
  | other
  deriving Repr, DecidableEq

/-- A matter the Constitutional Court of BiH is to decide. -/
structure Situation where
  matter : Matter
  deriving Repr, DecidableEq

/-- How the decision is taken. -/
structure Conduct where
  /-- Judges who sit and decide. -/
  judges : Nat
  /-- They sit as the Small Chamber (or as the full Court or the Grand Chamber). -/
  smallChamber : Bool
  unanimous : Bool
  deriving Repr, DecidableEq

def rulesSource : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravila Ustavnog suda Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24"
    article := "čl. 12 st. 1, 2; čl. 11" }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. VI st. 1; čl. VI st. 2 tač. a" }

/-- Čl. 12 st. 1: "Malo vijeće sastoji se od predsjednika Ustavnog suda i dva potpredsjednika …"; st. 2: "Malo vijeće
jednoglasno odlučuje o zahtjevima za donošenje privremenih mjera i o administrativnim pitanjima o kojima se ne odlučuje u
sjednicama Ustavnog suda."; čl. 11: "Kvorum Malog vijeća čine svi njegovi članovi." A prevented member is replaced (st. 3), so
they are always three. Čl. 1 of the Rules says that they regulate the procedure "u skladu sa Ustavom": that states
their duty to conform and names no norm that gives way, so `yields` stays empty. -/
def smallChamberDecides : Norm Situation Conduct :=
  { source := rulesSource
    scope := fun s => s.matter = .interimMeasureRequest ∨ s.matter = .administrativeOutsideSessions
    deontic := .permission fun _ c => c.smallChamber = true ∧ c.judges = 3 ∧ c.unanimous = true }

/-- Čl. VI st. 1: "Ustavni sud Bosne i Hercegovine sastoji se od devet članova." -/
def members : Nat := 9

/-- Čl. VI st. 2 tač. a: "Većina svih članova suda sačinjava kvorum." No kind of decision is left out, so it governs every
matter of the situation type. Rules čl. 11 counts the same majority as "najmanje pet sudija". -/
def quorum : Norm Situation Conduct :=
  { source := constitutionSource
    enacted := 19951214
    scope := fun _ => True
    deontic := .duty fun _ c => members < 2 * c.judges }

/-- The other reading: the quorum is that of the full Court (and its Grand Chamber) and leaves the Court free to set up a
smaller chamber in its Rules (čl. VI st. 2 tač. b). -/
def quorumOfFullCourt : Norm Situation Conduct :=
  { quorum with deontic := .duty fun _ c => c.smallChamber = false → members < 2 * c.judges }

/-- An appellant asks for an interim measure while the appeal is pending. -/
def witness : Situation := { matter := .interimMeasureRequest }

/-- The three members of the Small Chamber decide it unanimously. -/
def threeJudges : Conduct := { judges := 3, smallChamber := true, unanimous := true }

theorem smallChamber_applies : smallChamberDecides.applies witness :=
  Norm.applies_of_no_exceptions rfl (Or.inl rfl)

theorem quorum_applies : quorum.applies witness := Norm.applies_of_no_exceptions rfl trivial

/-- **BIH-3548.** The Rules let three judges decide the request; the Constitution asks for at least five. The Rules rank
below the Constitution, so their narrower case and later date do not settle it. All nine seats may be filled in the
witness, so it does not matter whether 'svih članova' counts seats or judges in office. -/
theorem conflict : GenuineConflict smallChamberDecides quorum :=
  ⟨witness, ⟨smallChamber_applies, quorum_applies, threeJudges, ⟨rfl, rfl, rfl⟩, show ¬ (9 < 2 * 3) by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails quorum smallChamberDecides witness :=
  (superior_beats_posterior (a := quorum) (b := smallChamberDecides) rfl (by decide) (fun h => h) (fun h => h)
    quorum_applies smallChamber_applies).2

/-- The constitutional quorum is five judges. -/
theorem quorum_is_five (n : Nat) : members < 2 * n ↔ 5 ≤ n := by
  unfold members; omega

/-- Control: nothing collides if the quorum did not reach a chamber. -/
theorem no_conflict_if_quorum_of_full_court_only : ¬ GenuineConflict smallChamberDecides quorumOfFullCourt := by
  intro ⟨_, hc, _⟩
  obtain ⟨c, hp, hn⟩ := hc.2.2
  apply hn
  intro h
  have h' : c.smallChamber = true := hp.1
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3548CrossCheck
