import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3548: an interim measure of the Constitutional Court of BiH decided by three judges (Pravila čl. 12 st. 1, 2, čl. 11 vs Ustav BiH čl. VI st. 2 tač. a)

Formalized in MH-2437.

* Pravila čl. 12 st. 1: 'Malo vijeće sastoji se od predsjednika Ustavnog suda i dva potpredsjednika …'; st. 2: 'Malo vijeće jednoglasno odlučuje o
  zahtjevima za donošenje privremenih mjera i o administrativnim pitanjima o kojima se ne odlučuje u sjednicama Ustavnog suda.' Čl. 11: 'Kvorum Malog
  vijeća čine svi njegovi članovi.'
* Ustav BiH čl. VI st. 1: 'Ustavni sud Bosne i Hercegovine sastoji se od devet članova.' St. 2 tač. a: 'Većina svih članova suda sačinjava kvorum.'

Text: the Rules from the consolidated text 94/14 with 47/23 and 41/24 applied by the project; the Constitution from the Constitutional Court's Bosnian
text, a translation (the English original is not in the corpus).

**Whom the quorum binds** (`Reading`). The Constitution knows one Court and one quorum and names no chambers.
* `everyDecision`, taken: whatever is decided as a decision of the Court needs the quorum. A quorum is the number of members without whom a body cannot
  decide; it would mean nothing if fewer could decide under the Court's name. And the measure is such a decision by the Rules' own words: čl. 57 st. 2 tač. e
  lists the interim measure among the 'Odluke Ustavnog suda', čl. 8 has the Court decide in sessions and counts that of the Small Chamber among them, and
  čl. 64 st. 4 makes the measure binding. For the Plenary Session and the Grand Chamber the Rules keep to five judges (čl. 10 st. 3, čl. 11).
* `fullCourt`: the quorum is that of the full Court, and čl. VI st. 2 tač. b (the Court adopts its rules) leaves it free to form smaller chambers.
  Nothing then collides (`no_collision_if_full_court`).
The choice is an inference; no text says it.
-/

namespace BihLaw.Findings.Bih3548

/-- A provision of the Rules. Čl. VI st. 2 tač. b of the Constitution is their authority. -/
def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravila Ustavnog suda Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24",
    article }

/-- A provision of the Constitution of BiH. -/
def constitution (article : String) : Source :=
  { jurisdiction := .state, rank := .constitution,
    act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
    article }

/-- A request put to the Court. 'O kojima se ne odlučuje u sjednicama Ustavnog suda' is read with the administrative questions it follows; were it to
limit the requests for interim measures too, the witness meets it, as `takenByLargerSession` is false there. -/
structure Matter where
  interimRequest : Bool
  /-- The Plenary Session or the Grand Chamber itself decides on it (čl. 64 st. 1 leaves that open). -/
  takenByLargerSession : Bool
  deriving Repr, DecidableEq

/-- How the decision is made. -/
structure Decision where
  judges : Nat
  unanimous : Bool
  /-- By the full Court, not by a chamber. -/
  fullCourt : Bool
  deriving Repr, DecidableEq

/-- Pravila čl. 12 st. 1, 2 with čl. 11 (quoted above). Conditions encoded: a request for an interim measure that no larger session has taken. Allowed: the
three members of the Small Chamber decide, all of them, with one voice. -/
def smallChamber : Norm Matter Decision :=
  { source := rules "čl. 12 st. 1, 2, čl. 11"
    scope := fun m => m.interimRequest = true ∧ m.takenByLargerSession = false
    deontic := .permission fun _ d => d.judges = 3 ∧ d.unanimous = true ∧ d.fullCourt = false }

inductive Reading where
  | everyDecision
  | fullCourt
  deriving Repr, DecidableEq

/-- A majority of the nine members (čl. VI st. 1). -/
def quorate (judges : Nat) : Prop := 9 < 2 * judges

/-- Ustav BiH čl. VI st. 2 tač. a (quoted above). No conditions. Compliant: a majority of all nine takes part. -/
def quorum (r : Reading) : Norm Matter Decision :=
  { source := constitution "čl. VI st. 2 tač. a"
    scope := fun _ => True
    deontic := .duty fun _ d => match r with
      | .everyDecision => quorate d.judges
      | .fullCourt => d.fullCourt = true → quorate d.judges }

/-- The majority of nine is five, the number the Rules name themselves (čl. 10 st. 3, čl. 11: 'najmanje pet sudija'). -/
theorem quorate_iff (n : Nat) : quorate n ↔ 5 ≤ n := by unfold quorate; omega

/-- An appellant asks that the enforcement of a judgment be put off; the Small Chamber takes the request. -/
def request : Matter := { interimRequest := true, takenByLargerSession := false }

/-- The three judges grant it with one voice: allowed by čl. 12, below the quorum of the Constitution. -/
theorem conflict : GenuineConflict smallChamber (quorum .everyDecision) :=
  ⟨request, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    { judges := 3, unanimous := true, fullCourt := false }, ⟨rfl, rfl, rfl⟩, fun h => absurd ((quorate_iff 3).1 h) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

theorem constitution_superior (r : Reading) : PrevailsBy .superior (quorum r) smallChamber :=
  ⟨.inl ⟨rfl, by cases r <;> decide⟩, fun h => h⟩

/-- Control: were the quorum only that of the full Court, a chamber of three would not meet it. -/
theorem no_collision_if_full_court (m : Matter) : ¬ Collide smallChamber (quorum .fullCourt) m := by
  rintro ⟨_, _, d, ⟨_, _, hd⟩, hn⟩
  exact hn fun h => absurd (hd.symm.trans h) (by decide)

end BihLaw.Findings.Bih3548
