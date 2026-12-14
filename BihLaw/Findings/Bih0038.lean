import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0038: territorial competence in 'other matters': the party's residence (čl. 20 st. 1 tač. 6) vs the place where the cause arose whenever tač. 1–5 do not apply (tač. 7, still citing 'tač. 1. do 5.' after 50/10)

Zakon o opštem upravnom postupku (Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10,
66/18), read in the corpus's hand consolidation (no official consolidated text exists; `meta.json`
note (1) on čl. 20 st. 1). Rejected candidate, proved here (MH-276).

50/10 čl. 2 inserted a new tač. 4 in čl. 20 st. 1 and renumbered the old tač. 4–6 to 5–7, but the
residual rule (now tač. 7) still applies where competence 'se ne može odrediti po odredbama tač. 1.
do 5.', so it now also reaches the matters of tač. 6 ('u ostalim upravnim stvarima', the party's
residence). In a matter outside tač. 1–5 where the party lives in one area and the cause arose in
another, tač. 6 points to the first body and tač. 7 to the second (`both_competent`).

How čl. 21 st. 1 enters. "Ako su prema odredbama čl. 19. i 20. ovog zakona istovremeno mesno
nadležna dva ili više organa, nadležan će biti organ koji je prvi pokrenuo postupak. Mesno nadležni
organi mogu se sporazumeti koji će od njih voditi postupak." The act itself counts on čl. 20 making
two or more bodies territorially competent at once, and tač. 4 does so in its own words ('pored
organa opšte nadležnosti, nadležan je i organ na čijem području se nalazi ova poslovna jedinica').
So the points of čl. 20 st. 1 confer competence; they do not each forbid every other body to act.
Two readings, both proved:

* **Competence conferred** (the reading the act's own text supports): tač. 6 and tač. 7 are
  permissions, each making a body competent. Two permissions never clash, so the points never
  conflict (`not_genuine`, the theorem the finding names). Which competent body conducts the
  procedure is then čl. 21 st. 1's question, not a collision.
* **Exclusive designations** (the reading that made BIH-0038 a candidate): each point is a duty that
  only its body conducts the procedure. Then they collide (`collide_exclusive`), and čl. 21 st. 1 is
  the later article carving the concurrent case out of each ('istovremeno mesno nadležna dva ili više
  organa': the first to start, or the one agreed on, conducts instead), written as the `Exception` of
  both. Defeated wherever they would collide, they never conflict (`not_genuine_exclusive`), and
  čl. 21 st. 1 itself governs every such case (`governed_by_cl21`), so the case is not left without
  a rule.

Modelling choices. Bodies are numbered by the area they serve (`Nat`); the conduct is the body that
conducts the first-instance procedure. Matters under čl. 20 st. 2 (ships and aircraft, or a cause
that arose on one) are left out of the situation type: st. 2 takes them from both points alike. The
sub-rules of tač. 6 (several parties: the one the request is directed at; no residence in RS: the
boravište, then the last residence or boravište in RS) only pick the place; they are folded into
`partyPlaceInRS` and `partyBody`. čl. 21 st. 1 also covers concurrent competence under tač. 4 and
the other points; the exception is written only for the concurrence of tač. 6 and tač. 7 that the
type models, which makes it narrower, never broader, than the article. čl. 21 st. 1 names čl. 19
too (taking over and transferring matters, a separate slip noted in the finding); it plays no part
here.
-/

namespace BihLaw.Findings.Bih0038

/-- A first-instance administrative matter outside čl. 20 st. 2, as čl. 20 st. 1 sorts it for
territorial competence. Bodies are numbered by the area they serve. -/
structure Matter where
  /-- The matter is one of those tač. 1–5 list (immovable property; matters of a republic
  administration body; activity of a company or other legal person, also through a branch unit;
  activity of an entrepreneur or other natural person who carries on an activity
  professionally). tač. 6 covers 'ostalim upravnim stvarima', the others. -/
  listed1to5 : Bool
  /-- Territorial competence can be determined under tač. 1–5 ('može odrediti po odredbama tač. 1.
  do 5. ovog člana', tač. 7). -/
  determinable1to5 : Bool
  /-- tač. 6 finds a place in Republika Srpska: the party (with several parties, the one the request
  is directed at) has a residence there, or failing that a boravište, or failing that a last
  residence or boravište there. -/
  partyPlaceInRS : Bool
  /-- The body of the area of that place. -/
  partyBody : Nat
  /-- The body of the area where the cause for conducting the procedure arose ('mesto gde je nastao
  povod za vođenje postupka'). -/
  causeBody : Nat
  /-- čl. 21 st. 1: the competent body that first started the procedure. -/
  firstStarter : Nat
  /-- čl. 21 st. 1, sentence 2: the body the competent bodies agreed would conduct it, if they
  agreed. -/
  agreedBody : Option Nat
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-! ## The points' conditions -/

/-- čl. 20 st. 1 tač. 6: "u ostalim upravnim stvarima-prema prebivalištu stranke. Kad ima više
stranaka, nadležnost se određuje prema stranci prema kojoj je zahtev upravljen. Ako stranka nema
prebivalište u Republici Srpskoj, nadležnost se određuje prema njenom boravištu, a ako nema ni
boravišta-prema njenom poslednjem prebivalištu, odnosno boravištu u Republici Srpskoj;"

Conditions: a matter not listed in tač. 1–5 ('ostalim'), and a place in RS by the party's
residence, boravište, or last residence or boravište. -/
def scope6 (s : Matter) : Prop := s.listed1to5 = false ∧ s.partyPlaceInRS = true

/-- čl. 20 st. 1 tač. 7: "ako se mesna nadležnost ne može odrediti po odredbama tač. 1. do 5. ovog
člana, određuje se prema mestu gde je nastao povod za vođenje postupka."

Condition: competence cannot be determined under tač. 1–5, as printed after 50/10. -/
def scope7 (s : Matter) : Prop := s.determinable1to5 = false

/-- čl. 21 st. 1: "Ako su prema odredbama čl. 19. i 20. ovog zakona istovremeno mesno nadležna dva
ili više organa, …": in the modelled matters, tač. 6 and tač. 7 both apply and point to different
bodies. -/
def Concurrent (s : Matter) : Prop := scope6 s ∧ scope7 s ∧ s.partyBody ≠ s.causeBody

/-! ## Reading 1: the points confer competence -/

/-- čl. 20 st. 1 tač. 6, conferring competence: in a matter of `scope6`, the body of the party's
place is territorially competent (may conduct the procedure). -/
def tac6 : Norm Matter Nat :=
  { source := source "čl. 20 st. 1 tač. 6"
    scope := scope6
    deontic := .permission fun s b => b = s.partyBody }

/-- čl. 20 st. 1 tač. 7, conferring competence: in a matter of `scope7`, the body of the place where
the cause arose is territorially competent. -/
def tac7 : Norm Matter Nat :=
  { source := source "čl. 20 st. 1 tač. 7"
    scope := scope7
    deontic := .permission fun s b => b = s.causeBody }

/-- Witness: a matter none of tač. 1–5 lists (so none of them determines competence), the party
living in area 1, the cause arising in area 2. Both points apply and make different bodies
competent: the overlap the stale 'tač. 1. do 5.' creates is real. -/
theorem both_competent : ∃ s, tac6.applies s ∧ tac7.applies s ∧ s.partyBody ≠ s.causeBody :=
  ⟨⟨false, false, true, 1, 2, 1, none⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, by decide⟩

/-- Read as conferring competence, tač. 6 and tač. 7 never conflict: they are two permissions, and
no conduct one allows is made unlawful by the other. The rejection of BIH-0038, proved. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt tac6 tac7 s :=
  fun _ h => h.1.2.2

/-! ## Reading 2: the points as exclusive designations, čl. 21 st. 1 their exception -/

/-- čl. 21 st. 1 as an exception to an exclusive point: where two bodies are at once territorially
competent, the point's designation gives way to the first starter or the agreed body. -/
def concurrentException : Exception Matter :=
  { source := source "čl. 21 st. 1", holds := Concurrent }

/-- čl. 20 st. 1 tač. 6 read as a duty that only the body of the party's place conducts the
procedure, without čl. 21 st. 1. -/
def tac6Exclusive : Norm Matter Nat :=
  { source := source "čl. 20 st. 1 tač. 6"
    scope := scope6
    deontic := .duty fun s b => b = s.partyBody }

/-- čl. 20 st. 1 tač. 7 read as a duty that only the body of the place where the cause arose
conducts the procedure, without čl. 21 st. 1. -/
def tac7Exclusive : Norm Matter Nat :=
  { source := source "čl. 20 st. 1 tač. 7"
    scope := scope7
    deontic := .duty fun s b => b = s.causeBody }

/-- tač. 6 read exclusively, with čl. 21 st. 1 as its exception. -/
def tac6WithCl21 : Norm Matter Nat := { tac6Exclusive with exceptions := [concurrentException] }

/-- tač. 7 read exclusively, with čl. 21 st. 1 as its exception. -/
def tac7WithCl21 : Norm Matter Nat := { tac7Exclusive with exceptions := [concurrentException] }

/-- čl. 21 st. 1 itself: "nadležan će biti organ koji je prvi pokrenuo postupak. Mesno nadležni
organi mogu se sporazumeti koji će od njih voditi postupak."

Condition: two bodies at once territorially competent (`Concurrent`). Compliant: the body they
agreed on, if they agreed, else the one that first started the procedure. -/
def cl21 : Norm Matter Nat :=
  { source := source "čl. 21 st. 1"
    scope := Concurrent
    deontic := .duty fun s b => b = s.agreedBody.getD s.firstStarter }

/-- Read as exclusive designations without čl. 21 st. 1, the points collide in the witness of
`both_competent`: no body is both the party's body and the cause's body. -/
theorem collide_exclusive : Collide tac6Exclusive tac7Exclusive ⟨false, false, true, 1, 2, 1, none⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun b h => by
      have h₁ : b = 1 := h.1
      have h₂ : b = 2 := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- Wherever the exclusive designations would collide, the bodies differ, so čl. 21 st. 1 holds
and defeats both: the points, each carrying čl. 21 st. 1 as its exception, never conflict. -/
theorem not_genuine_exclusive : ∀ s, ¬ GenuineConflictAt tac6WithCl21 tac7WithCl21 s := by
  intro s hg
  have hc : Concurrent s := by
    refine ⟨hg.1.1.1, hg.1.2.1.1, ?_⟩
    intro heq
    exact hg.1.2.2 s.partyBody ⟨rfl, heq⟩
  exact not_genuine_of_defeated (.inl ⟨concurrentException, List.Mem.head _, hc⟩) hg

/-- The case is not left without a rule: wherever the exception removes the points, čl. 21 st. 1
governs it (and names one body: the agreed one, else the first to start). -/
theorem governed_by_cl21 : ∀ s, concurrentException.holds s → cl21.applies s :=
  fun _ h => Norm.applies_of_no_exceptions rfl h

end BihLaw.Findings.Bih0038
