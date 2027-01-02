import BihLaw.Findings.Bih4335

/-!
# BIH-4338 (rejected): a municipal social care institution that starts work on the mayor's decision (Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti čl. 69 st. 1) vs a fine for starting before the Ministry finds that the conditions are met (čl. 138 st. 1 tač. d)

Decided in MH-3748. Two articles of one act (4/25, official consolidated text).

* čl. 68 st. 1: 'Kantonalne, odnosno općinske/gradske Ustanove … osniva Kanton, odnosno općina/grad, kao javnu Ustanovu.'
* čl. 69 st. 1: 'Ministar, odnosno općinski načelnik/gradonačelnik … donosi rješenje o ispunjavanju uvjeta za početak obavljanja djelatnosti Ustanove.' Read with čl. 68 st. 1, whose 'odnosno' pairs each founder with its institutions: the mayor decides for
  the municipal ones.
* čl. 138 st. 1 d): a fine for an institution that 'otpočne sa radom i obavljanjem djelatnosti prije nego što Ministarstvo utvrdi da su ispunjeni uslovi za početak rada i obavljanje djelatnosti'.

**Why it is settled.** The fine rests on a ban for every institution: no start before the Ministry's finding. The mayor's decision lets one kind of them start. Every start on that decision is a case of the ban, so the mayor's power would never have an effect unless it is
the exception; the ban keeps the cantonal institutions and those that start without any decision. It is the shape of `docs/method/conflicts.md`, "A ban and a permission for one of its cases", here in two articles of one act. An inference, no clause says so. The
Zakon o prekršajima (FBiH) points the same way: a misdemeanour needs a 'protivpravna' act (čl. 2 st. 2, 3).

**The other ways end alike.** If 'Ministarstvo' is a loose word for the body of čl. 69, nothing collides (`no_collision_if_body_of_69`). Only the words of čl. 138 taken literally and for cases that cross with čl. 69 would leave a conflict
(`conflict_if_side_by_side`).

The federal decree on institutions (čl. 9) has the start wait for 'nadležni organ uprave koji vrši nadzor nad zakonitosti rada'; rules on institutions apply only where this law has no other (čl. 3 st. 3), and čl. 69 names the body.
-/

namespace BihLaw.Findings.Bih4338

open BihLaw

inductive Founder where
  | canton
  | municipality
  | otherPerson
  deriving Repr, DecidableEq

/-- An institution about to start work. -/
structure Institution where
  founder : Founder
  /-- a decision of the mayor under čl. 69 st. 1 that the conditions are met -/
  mayorDecided : Bool
  /-- the Ministry (the Minister) has found that they are met -/
  ministryFound : Bool
  deriving Repr

/-- Čl. 69 st. 1 for the municipal institutions. Conduct: whether the institution starts. Allowed: starting on the mayor's decision. -/
def onMayorsDecision : Norm Institution Bool :=
  { source := Bih4335.cantonalSource "čl. 69 st. 1"
    scope := fun s => s.founder = .municipality ∧ s.mayorDecided = true
    deontic := .permission fun _ starts => starts = true }

/-- The ban behind čl. 138 st. 1 d). Condition: an institution. Compliant: it does not start unless the Ministry has found that the conditions are met. -/
def waitForMinistry : Norm Institution Bool :=
  { source := Bih4335.cantonalSource "čl. 138 st. 1 tač. d"
    scope := fun _ => True
    deontic := .duty fun s starts => starts = true → s.ministryFound = true }

/-- A municipal home for old persons, with the mayor's decision and without a finding of the Ministry. -/
def home : Institution := ⟨.municipality, true, false⟩

/-- A cantonal institution without any decision: a case the ban keeps. -/
def cantonal : Institution := ⟨.canton, false, false⟩

/-- On the letter the two collide for the home. -/
theorem letter_collides : Collide onMayorsDecision waitForMinistry home :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl, fun h => Bool.noConfusion (h rfl)⟩

/-- The permission is the narrower rule of the same act and prevails. -/
theorem settled : Settled onMayorsDecision waitForMinistry :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, cantonal, trivial, fun h => Founder.noConfusion h.1⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

theorem not_genuine : ¬ GenuineConflict onMayorsDecision waitForMinistry :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls: readings not taken -/

/-- 'Ministarstvo' as a loose word for the body that decides under čl. 69 st. 1. -/
def waitForCompetentBody : Norm Institution Bool :=
  { waitForMinistry with
    deontic := .duty fun s starts => starts = true → s.ministryFound = true ∨ (s.founder = .municipality ∧ s.mayorDecided = true) }

theorem no_collision_if_body_of_69 (s : Institution) : ¬ Collide onMayorsDecision waitForCompetentBody s :=
  fun ⟨hp, _, _, _, hn⟩ => hn fun _ => Or.inr hp.1

/-- The missing finding as a condition of the ban, and not as what it asks for. -/
def banWithoutFinding : Norm Institution Bool :=
  { waitForMinistry with
    scope := fun s => s.ministryFound = false
    deontic := .duty fun _ starts => starts = false }

/-- So written, and if the Ministry could make a finding for a municipal institution too, the conditions cross and the conflict is genuine. -/
theorem conflict_if_side_by_side : GenuineConflict onMayorsDecision banWithoutFinding :=
  ⟨home, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.municipality, true, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := cantonal) rfl (fun h => Founder.noConfusion h.1))
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

end BihLaw.Findings.Bih4338
