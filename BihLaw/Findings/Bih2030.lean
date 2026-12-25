import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2030: cancelling a contract of the former municipal authorities: three fifths of all elected deputies (Brčko Statute čl. 77 st. 3 with čl. 33 st. 2) vs three quarters of them (čl. 33 st. 3)

Formalized in MH-1467.

Statut Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26):
* čl. 77 st. 3: contracts of the former municipal authorities had to be submitted to the mayor within 30 days, one not submitted 'smatra se
  otkazanim'; 'Po preporuci gradonačelnika ili na inicijativu pet (5) zastupnika, Skupština može, postupajući prema odluci donesenoj u skladu s
  članom 33(2) ovog statuta, otkazati bilo koje od ovih ugovora ili sporazuma.';
* čl. 33 st. 2: 'Skupština donosi odluke tropetinskom većinom glasova od ukupnog broja izabranih zastupnika u slučajevima kada se odluke tiču: …'
  (the list, a to d, does not name čl. 77);
* čl. 33 st. 3: 'Odluke vezane za usvajanje, te izmjene i dopune ovog statuta, kao i odluke donesene prema članu 77(3) ovog statuta zahtijevaju
  tročetvrtinsku većinu glasova od ukupnog broja izabranih zastupnika.'

**Which is special?** Neither. Čl. 33 st. 3 names two different matters, changes of the Statute 'kao i' decisions under čl. 77 st. 3; the matters are
compared one by one, and the second has exactly the conditions of čl. 77 st. 3. Compared whole, čl. 33 st. 3 would be the wider rule and
the three fifths would prevail (`settled_if_compared_whole`); but a provision that names čl. 77 st. 3 by number is not a general rule beside it.
Nor is čl. 33 st. 3 special over čl. 77 st. 3: it governs no narrower case.

**The harmless reading.** That čl. 33 st. 3 alone states the majority leaves the words 'u skladu s članom 33(2)' without effect: st. 2 says nothing
but a majority and its matters. That the matter is missing from the list of st. 2 does not help, because čl. 77 st. 3 itself applies st. 2. If čl. 77
st. 3 only set a further minimum, both could be met with 24 votes (`met_together_if_minimum`); but it says when the Assembly 'može' cancel.
-/

namespace BihLaw.Findings.Bih2030

/-- What the Assembly decides on. -/
inductive Matter where
  /-- Adopting or changing the Statute. -/
  | statute
  /-- Cancelling a contract or agreement of the municipal authorities of čl. 77 st. 2. -/
  | oldContract
  deriving Repr, DecidableEq

structure Proposal where
  matter : Matter
  /-- The contract was submitted to the mayor within the 30 days (otherwise it is already deemed cancelled). -/
  submitted : Bool
  /-- 'Po preporuci gradonačelnika ili na inicijativu pet (5) zastupnika'. -/
  proposedByMayor : Bool
  initiators : Nat
  /-- 'Ukupan broj izabranih zastupnika' (31, čl. 23 st. 1). -/
  elected : Nat
  deriving Repr

/-- The Assembly carries the proposal with this many votes for it. -/
abbrev Votes := Nat

def statut (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09, 40/26", article := article }

/-- A decision under čl. 77 st. 3: an old contract, submitted in time, on the mayor's recommendation or the initiative of five deputies. -/
def Under77 (p : Proposal) : Prop :=
  p.matter = .oldContract ∧ p.submitted = true ∧ (p.proposedByMayor = true ∨ 5 ≤ p.initiators)

/-- Čl. 77 st. 3 with čl. 33 st. 2. Allowed: cancelling with three fifths of all elected deputies. -/
def threeFifths : Norm Proposal Votes :=
  { source := statut "čl. 77 st. 3, čl. 33 st. 2"
    scope := Under77
    deontic := .permission fun p v => 3 * p.elected ≤ 5 * v ∧ v ≤ p.elected }

/-- Čl. 33 st. 3, 'odluke donesene prema članu 77(3) ovog statuta'. Compliant: three quarters of all elected deputies. -/
def threeQuarters : Norm Proposal Votes :=
  { source := statut "čl. 33 st. 3"
    scope := Under77
    deontic := .duty fun p v => 3 * p.elected ≤ 4 * v }

/-- A contract submitted in time, the mayor recommends cancelling it, 31 elected deputies. -/
def witness : Proposal :=
  { matter := .oldContract, submitted := true, proposedByMayor := true, initiators := 0, elected := 31 }

/-- 20 of 31 deputies vote for cancelling. Three fifths are 19 votes, so by čl. 77 st. 3 the Assembly may cancel; three quarters are 24, so by čl. 33
st. 3 the decision lacks its majority. One act, the same conditions, no clause on priority: genuine. -/
theorem conflict : GenuineConflict threeFifths threeQuarters :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    ⟨20, show 3 * 31 ≤ 5 * 20 ∧ 20 ≤ 31 by decide, show ¬ (3 * 31 ≤ 4 * 20) by decide⟩⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With 31 deputies the two provisions differ exactly for 19 to 23 votes. -/
theorem differ_iff (v : Nat) : (3 * 31 ≤ 5 * v ∧ ¬ 3 * 31 ≤ 4 * v) ↔ (19 ≤ v ∧ v ≤ 23) := by omega

/-- Control: čl. 33 st. 3 with both its matters taken as one condition. -/
def threeQuartersWhole : Norm Proposal Votes :=
  { threeQuarters with scope := fun p => p.matter = .statute ∨ Under77 p }

/-- Control: compared whole, čl. 77 st. 3 would be the narrower rule and the three fifths would prevail (not the reading taken, see above). -/
theorem settled_if_compared_whole : Settled threeFifths threeQuartersWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, { witness with matter := .statute }, Or.inl rfl, fun h => Matter.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: čl. 77 st. 3 read as a mere minimum. -/
def threeFifthsMinimum : Norm Proposal Votes :=
  { threeFifths with deontic := .duty fun p v => 3 * p.elected ≤ 5 * v }

/-- Control: two minimums are met together, by the votes of all elected deputies at the latest. -/
theorem met_together_if_minimum : ¬ GenuineConflict threeFifthsMinimum threeQuarters :=
  fun ⟨p, ⟨_, _, h⟩, _⟩ =>
    h p.elected ⟨show 3 * p.elected ≤ 5 * p.elected by omega, show 3 * p.elected ≤ 4 * p.elected by omega⟩

end BihLaw.Findings.Bih2030
