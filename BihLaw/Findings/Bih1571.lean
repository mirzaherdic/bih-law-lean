import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1571 (rejected): appointments of three to six months in Zapadnohercegovački kanton: outside the canton's appointments law (ŽZH čl. 4) and within the open procedure of the federal one (FBiH čl. 4, 3 st. 1, 6 st. 1)

Examined in MH-1085. "ZIM" is the canton's appointments law, "ZMVI" the federal one.

* ZIM čl. 4 (17/20): 'Ovaj zakon se ne primjenjuje na imenovanja kraća od šest mjeseci, kao i na imenovanja obuhvaćena zakonom kojim
  se regulira status državnih službenika …'
* ZIM čl. 6 st. 1: no final appointment to a regulated body 'ukoliko nisu primijenjene odredbe ovog Zakona'.
* ZMVI čl. 6 st. 1: 'da se nijedno konačno imenovanje u regulirane organe ne izvrši ukoliko nisu primijenjene odredbe ovog zakona';
  čl. 3 st. 2 excepts what čl. 4 names; čl. 4: 'nominacije ili imenovanja na najviše tri mjeseca koja se ne mogu ponoviti.'

**Why rejected.** The candidate reads ZIM čl. 4 as a permission to appoint for up to six months without an open procedure. It says only
that '*ovaj* zakon' does not apply: it removes the canton's own duty and says nothing on what another law asks (as BIH-0123, where an
article released from 'obaveze iz stava (2)'). An official who fills a five-month post by the open procedure honours both laws in every
situation (`no_collision`), and in the cases of čl. 4 the canton's norm does not even apply (`cantonal_silent`). What tells the official
not to use the federal procedure is ZIM čl. 18, a different norm: that conflict is BIH-1570, proved separately. BIH-1400 is different
too: there the law said 'може без конкурса'.

`conflict_if_permission` records the candidate's reading: if čl. 4 did permit such appointments without the procedure, the pair would be
a genuine conflict, and the finding should be reopened.

Modelling choices. Situation: a post in a body regulated by both laws, to be filled for a number of months, once or again. Conduct:
whether it is filled by the open procedure. The steps of the two procedures differ in detail (the gazette of the advertisement), but the
steps of both can be taken; the procedure is one `Bool` here.
-/

namespace BihLaw.Findings.Bih1571

open BihLaw

def zimSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 21/12, 17/20", article }

def zmviSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article }

/-- An appointment to a body regulated by both laws. -/
structure Post where
  months : Nat
  /-- The same short appointment is made again. -/
  repeated : Bool
  deriving DecidableEq, Repr

/-- Whether the post is filled by the open procedure (with the steps of both laws). -/
abbrev OpenProcedure := Bool

/-- ZIM čl. 6 st. 1 (quoted above): the open procedure. Exception: čl. 4, appointments shorter than six months. -/
def cantonal : Norm Post OpenProcedure :=
  { source := zimSource "čl. 6 st. 1"
    enacted := 20130108
    scope := fun _ => True
    exceptions := [{ source := zimSource "čl. 4", holds := fun p => p.months < 6 }]
    deontic := .duty fun _ o => o = true }

/-- ZMVI čl. 6 st. 1 with čl. 3 st. 1 (quoted above): the open procedure. Exception: čl. 4 with čl. 3 st. 2, at most three months and not
repeated. -/
def federal : Norm Post OpenProcedure :=
  { source := zmviSource "čl. 6 st. 1"
    enacted := 20030226
    scope := fun _ => True
    exceptions := [{ source := zmviSource "čl. 4", holds := fun p => p.months ≤ 3 ∧ p.repeated = false }]
    deontic := .duty fun _ o => o = true }

/-- The open procedure honours both laws, whatever the length. -/
theorem no_collision (p : Post) : ¬ Collide cantonal federal p :=
  fun ⟨_, _, h⟩ => h true ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨p, h⟩ => no_collision p h.1

/-- Under six months the canton's norm is defeated by čl. 4: it asks nothing. -/
theorem cantonal_silent (p : Post) (h : p.months < 6) : ¬ cantonal.applies p :=
  Norm.not_applies_of_defeated ⟨_, List.Mem.head _, h⟩

/-- The federal norm does govern a five-month appointment (the theorems above are not vacuous). -/
theorem federal_governs : federal.applies ⟨5, false⟩ := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp

/-- The reading not taken: čl. 4 as a permission to appoint for less than six months without the open procedure. -/
def asPermission : Norm Post OpenProcedure :=
  { source := zimSource "čl. 4"
    enacted := 20200708
    scope := fun p => p.months < 6
    deontic := .permission fun _ _ => True }

/-- On that reading a five-month appointment without the procedure is allowed by one law and barred by the other. -/
theorem conflict_if_permission : GenuineConflict asPermission federal :=
  ⟨⟨5, false⟩, ⟨Norm.applies_of_no_exceptions rfl (show 5 < 6 by decide), federal_governs, false, trivial, Bool.noConfusion⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1571
