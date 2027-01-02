import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2387, cross-check (MH-2194)

Second formalization, written without reading `BihLaw.Findings.Bih2387` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2194 and
`corpus/fbih/opsti-uslovi-za-isporuku-i-snabdijevanje-elektricnom-energijom/` (59/24 with 43/25 applied).

**The texts.**

* čl. 71 st. 1: the operator (ODS) may suspend delivery: a) unauthorised consumption, b) dangerous installations, c) hindering
  delivery to others, d) interference not removed, e) "ako korisnik sistema nema zaključen ugovor o korištenju distributivne
  mreže, odnosno ugovor o snabdijevanju električnom energijom", f) to k) further reasons (third party, unpaid bill, …).
* čl. 71 st. 2: "U slučajevima iz stava (1) tačke od a) do e) ovog člana, ODS može izvršiti obustavu isporuke električne energije
  bez prethodnog upozorenja." st. 3: for f) to k) a written warning with a time of at most eight days.
* čl. 72 st. 1: a customer that does not act on the warning of čl. 71 st. 3 is sent, at least eight days before, a notice
  ("obavještenje") with the day of the disconnection.
* čl. 74 st. 1: "Obustavljanje isporuke električne energije - isključenja zbog razloga propisanih u članu 71. stav (1) od tačke e)
  do tačke j) može se izvršiti samo između 8:00 i 15:00 sati na datum naveden u obavještenju."

43/25 čl. 5 put the missing contract in as e), moved the old e) to j) to f) to k) and adjusted st. 2 and 3, but not čl. 74.

**Reading.** As printed, reason e) is in both lists. Čl. 71 st. 2 lets the operator cut without announcing it; the notice of čl. 72
follows only a warning, so for e) none is foreseen. Čl. 74 allows a cut for reason e) only on the day a notice names and from 8:00 to
15:00. A cut for e) without any notice is allowed by the first and forbidden by the second.

**Priority.** One act. The lists cross: a) to d) are only in čl. 71 st. 2, f) to j) only in čl. 74. So neither is the narrower
rule (`unsettled_within_act_of_incomparable`), and no clause orders them.

**The readings not taken**, each a control:

* *Čl. 74 as a limit on how the power of čl. 71 is used.* Čl. 74 names the reasons of čl. 71 one by one, so it can be meant to bind
  a cut for e) too: no warning with a time to cure, but a notice of the day. Then the permission goes only as far as čl. 74 leaves it
  (`no_collision_if_limit`). Against it: no article has such a notice sent in case e), and čl. 71 st. 2 would give next to nothing there.
* *The list of čl. 74 as it was meant*, f) to k), the old e) to j) under their new letters (`no_collision_if_moved`).
* *Only case e) compared*: then the conditions are equal and the result is the same (`conflict_case_e_alone`).

A customer connected without any contract is also an unauthorised consumer (čl. 62 st. 2 tač. a), reason a), outside čl. 74. The
witness was connected lawfully and its supply contract has ended, so e) is the only reason.
-/

namespace BihLaw.Findings.Bih2387CrossCheck

open BihLaw

/-- The reasons of čl. 71 st. 1, by their letters since 43/25. -/
inductive Reason where
  | a | b | c | d | e | f | g | h | i | j | k
  deriving Repr, DecidableEq

/-- The operator cuts a final customer off for one reason of čl. 71 st. 1. -/
structure Situation where
  reason : Reason
  deriving Repr, DecidableEq

/-- How the cut is carried out. -/
structure Conduct where
  /-- a warning under čl. 71 st. 3 came before -/
  warned : Bool
  /-- a notice names this day for the cut -/
  onNoticedDay : Bool
  /-- minute of the day -/
  minute : Nat
  deriving Repr, DecidableEq

def ou (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Opšti uslovi za isporuku i snabdijevanje električnom energijom",
    gazette := "Službene novine Federacije BiH 59/24, 43/25", article }

/-- Points a) to e) (čl. 71 st. 2). -/
def aToE (r : Reason) : Prop := r = .a ∨ r = .b ∨ r = .c ∨ r = .d ∨ r = .e

/-- Points e) to j) (čl. 74 st. 1, as printed). -/
def eToJ (r : Reason) : Prop := r = .e ∨ r = .f ∨ r = .g ∨ r = .h ∨ r = .i ∨ r = .j

/-- Points f) to k), the same reasons as e) to j) before 43/25. -/
def fToK (r : Reason) : Prop := r = .f ∨ r = .g ∨ r = .h ∨ r = .i ∨ r = .j ∨ r = .k

/-- What čl. 74 st. 1 asks: the day named in the notice, between 8:00 and 15:00. -/
def inWindow (c : Conduct) : Prop := c.onNoticedDay = true ∧ 480 ≤ c.minute ∧ c.minute ≤ 900

/-- Čl. 71 st. 2 with st. 1: for a) to e) the operator may cut "bez prethodnog upozorenja"; no day or hour is named. -/
def withoutWarning : Norm Situation Conduct :=
  { source := ou "čl. 71 st. 2", enacted := 20250619, scope := fun s => aToE s.reason
    deontic := .permission fun _ _ => True }

/-- Čl. 74 st. 1: for e) to j) the cut "može se izvršiti samo između 8:00 i 15:00 sati na datum naveden u obavještenju". -/
def window : Norm Situation Conduct :=
  { source := ou "čl. 74 st. 1", enacted := 20240808, scope := fun s => eToJ s.reason
    deontic := .duty fun _ c => inWindow c }

/-- A customer whose supply contract has ended and who has concluded no new one. -/
def witness : Situation := { reason := .e }

/-- A cut at once, at 17:00, with no warning and no notice. -/
def atOnce : Conduct := { warned := false, onNoticedDay := false, minute := 1020 }

theorem not_inWindow : ¬ inWindow atOnce := fun h => absurd h.1 (by decide)

theorem collide : Collide withoutWarning window witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr (Or.inr (Or.inr rfl)))),
    Norm.applies_of_no_exceptions rfl (Or.inl rfl), atOnce, trivial, not_inWindow⟩

/-- The customer of the witness has no supply contract: reason e). Čl. 71 st. 2 lets the operator cut at once and unannounced;
čl. 74 st. 1 only on the day a notice names and between 8:00 and 15:00. The lists of reasons cross, so nothing orders the two. -/
theorem conflict : GenuineConflict withoutWarning window := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro ⟨h, _⟩
    have := h { reason := .a } (Or.inl rfl)
    simp [window, eToJ] at this
  · intro ⟨h, _⟩
    have := h { reason := .f } (Or.inr (Or.inl rfl))
    simp [withoutWarning, aToE] at this

/-! ## Controls -/

/-- Both provisions taken for case e) alone: equal conditions, the same conflict. -/
theorem conflict_case_e_alone :
    GenuineConflict { withoutWarning with scope := fun s => s.reason = .e }
      { window with scope := fun s => s.reason = .e } :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, atOnce, trivial, not_inWindow⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 71 st. 2 with čl. 74 st. 1 as its limit: no warning is needed, but the day and hours of čl. 74 are kept. -/
def limited : Norm Situation Conduct :=
  { withoutWarning with deontic := .permission fun s c => eToJ s.reason → inWindow c }

theorem no_collision_if_limit (s : Situation) : ¬ Collide limited window s := by
  intro ⟨_, hb, _, hc, hn⟩
  exact hn (hc hb.1)

/-- Čl. 74 st. 1 with its list moved by one letter, as 43/25 moved those of čl. 71. -/
def windowMoved : Norm Situation Conduct := { window with scope := fun s => fToK s.reason }

theorem no_collision_if_moved (s : Situation) : ¬ Collide withoutWarning windowMoved s := by
  intro ⟨ha, hb, _⟩
  have h1 : aToE s.reason := ha.1
  have h2 : fToK s.reason := hb.1
  cases hr : s.reason <;> simp [aToE, fToK, hr] at h1 h2

end BihLaw.Findings.Bih2387CrossCheck
