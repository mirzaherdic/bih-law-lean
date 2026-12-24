import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1357: appeal of an unsuccessful candidate for a post of an employee (namještenik) in Zapadnohercegovački kanton: 15 days (ŽZH čl. 26 st. 4) vs eight (FBiH Zakon o namještenicima čl. 26 st. 1)

Formalized in MH-1016. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH
Zakon o namještenicima u organima državne službe.

ŽZH:
* čl. 26 st. 4: 'Protiv rješenja iz stavaka (1) ovog članka kandidat koji nije primljen u radni odnos može u roku od 15 dana od dana
  prijema rješenja, izjaviti priziv Odboru za prizive, a izjavljeni priziv zadržava izvršenje rješenja o prijemu u radni odnos.' St. 1:
  the decision is served on all candidates of the public competition; čl. 21 st. 5 extends čl. 23 to 26 to the internal one.

ZN:
* čl. 26 st. 1: 'Kandidat koji nije primljen u radni odnos ima pravo da po prijemu obavještenja o izboru primljenih kandidata, na
  obavještenje, odnosno rješenje o prijemu u radni odnos izjavi žalbu Odboru za žalbe u roku od osam dana od dana prijema rješenja,
  odnosno obavještenja.' St. 2: the appeal holds back the admission; čl. 22 st. 4 extends čl. 26 to the internal advertisement.

FBiH Zakon o upravnom postupku: the first-instance body examines whether an appeal is in time and rejects one that is not (čl. 231 st. 1,
2). ŽZH čl. 15 st. 3 and ZN čl. 15 st. 3 apply the law on administrative procedure to making and serving the decisions on staff, and
neither act has other rules on receiving an appeal. So the head who gave the decision is the first to apply either period.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional. Its reasoning (the employment of
officials is social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court
applied it to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause
by which ZN gives way.

Modelling choices.
* The situation is one appeal by an unsuccessful candidate, with the day it is filed; the conduct is whether it is taken as filed in
  time. A late appeal is rejected and the chosen candidate starts work; one in time holds the admission back.
* The two laws send the appeal to different boards (BIH-1364). The head who first examines whether it is in time is one and the same,
  so the pair does not rest on that other clash.
* Both periods run from the receipt of the decision; the day counts calendar days from it.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1357

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An appeal against the decision on admission to the post of an employee. -/
structure Appeal where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- The post is one of a 'namještenik', filled by a public or an internal advertisement. -/
  employeePostAdvertised : Bool
  /-- The appellant is a 'kandidat koji nije primljen u radni odnos'. -/
  unsuccessfulCandidate : Bool
  /-- Days from the receipt of the decision to the appeal. -/
  day : Nat
  deriving DecidableEq, Repr

/-- Whether the appeal is taken as filed in time or rejected as late. -/
structure Handling where
  inTime : Bool
  deriving DecidableEq, Repr

/-- ŽZH čl. 26 st. 4 (quoted above).

Conditions encoded: a body in the canton; an advertised employee post; an unsuccessful candidate. Compliant: the appeal is in time exactly
when filed within 15 days of receipt. -/
def cantonal : Norm Appeal Handling :=
  { source := zzhSource "čl. 26 st. 4"
    enacted := 20081118
    scope := fun a => a.inCanton = true ∧ a.employeePostAdvertised = true ∧ a.unsuccessfulCandidate = true
    deontic := .duty fun a h => h.inTime = true ↔ a.day ≤ 15 }

/-- ZN čl. 26 st. 1 with čl. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an advertised employee post; an unsuccessful candidate. Compliant: the appeal is in
time exactly when filed within eight days of receipt. -/
def federal : Norm Appeal Handling :=
  { source := znSource "čl. 26 st. 1"
    enacted := 20050816
    scope := fun a => a.inCanton = true ∧ a.employeePostAdvertised = true ∧ a.unsuccessfulCandidate = true
    deontic := .duty fun a h => h.inTime = true ↔ a.day ≤ 8 }

/-- Every such appeal from day 9 to day 15 collides. -/
theorem collide (a : Appeal) (hs : cantonal.scope a) (hlo : 8 < a.day) (hhi : a.day ≤ 15) : Collide cantonal federal a :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs,
    fun _ ⟨hc, hf⟩ => absurd (hf.1 (hc.2 hhi)) (Nat.not_le_of_lt hlo)⟩

/-- Witness: the decision on a post in a cantonal ministry is served on day 0; a candidate not admitted appeals on day 11. -/
def witness : Appeal := { inCanton := true, employeePostAdvertised := true, unsuccessfulCandidate := true, day := 11 }

/-- In the witness the appeal is in time under the cantonal law and late under ZN; it cannot be both heard and rejected. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl⟩ (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an appeal within eight days is in time under both. -/
theorem no_collision_within_eight (a : Appeal) (h : a.day ≤ 8) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨true⟩ ⟨⟨fun _ => Nat.le_trans h (by decide), fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩

/-- Control: an appeal after day 15 is late under both. -/
theorem no_collision_after_fifteen (a : Appeal) (h : 15 < a.day) : ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc ⟨false⟩
    ⟨⟨fun hf => Bool.noConfusion hf, fun hd => absurd hd (Nat.not_le_of_lt h)⟩,
      ⟨fun hf => Bool.noConfusion hf, fun hd => absurd (Nat.le_trans hd (by decide)) (Nat.not_le_of_lt h)⟩⟩

end BihLaw.Findings.Bih1357
