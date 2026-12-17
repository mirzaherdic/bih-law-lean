import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0454: an appeal against an appealable conclusion (zaključak) of a federal inspector within eight days (Zakon o inspekcijama FBiH čl. 136 st. 1 and 3) vs within three days against the conclusion allowing execution for security (čl. 155 st. 4)

Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 73/14, with the
judgment U-1/15 of the Constitutional Court of FBiH, 19/17, applied). Rejected candidate, proved here
(MH-539).

čl. 136 st. 1 allows an appeal against a federal inspector's decision on administrative measures 'u roku
osam dana od dana prijema rješenja', and st. 3 extends st. 1 to 3 to 'zaključak inspektora protiv kojeg je
dopuštena žalba'. čl. 155 st. 4 allows a special appeal against the conclusion allowing execution for
security 'u roku tri dana od dana uručenja'. An appeal lodged on the fifth day after delivery of such a
conclusion is in time under čl. 136 and late under čl. 155 (`collide`).

Settled by *lex specialis*: one act, no clause on priority, and čl. 155 st. 4 governs one kind of
appealable conclusion while čl. 136 st. 3 governs them all (`settled`). (čl. 136 st. 3 also extends its
own st. 3 to conclusions, a harmless self-reference.)

Modelling choices. The situation type is an appealable conclusion of a federal inspector (čl. 155 also
covers cantonal inspectors applying the act; čl. 136 st. 1 only federal ones, so the type is restricted to
federal inspectors for both norms alike). Conduct: the day after delivery on which the appeal is lodged.
Delivery ('uručenje') and receipt ('prijem') are the same event here.
-/

namespace BihLaw.Findings.Bih0454

/-- An appealable conclusion of a federal inspector. -/
structure Conclusion where
  /-- It allows execution of a decision for security before it becomes executable (čl. 155 st. 1–2);
  čl. 155 st. 4 makes it appealable. -/
  securityExecution : Bool
  /-- It is another conclusion against which the act allows an appeal. -/
  otherAppealable : Bool
  deriving Repr

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- čl. 136 st. 1 and 3: "Na rješenje federalnog inspektora o naloženim upravnim mjerama može se izjaviti
žalba u roku osam dana od dana prijema rješenja. … Odredbe st. 1), 2) i 3) ovog člana odnose se i na
zaključak inspektora protiv kojeg je dopuštena žalba."

Conditions encoded: a conclusion against which an appeal is allowed. Allowed: an appeal lodged within
eight days of receipt. -/
def eightDays : Norm Conclusion Nat :=
  { source := ziSource "čl. 136 st. 1, 3"
    enacted := 20140911
    scope := fun s => s.securityExecution = true ∨ s.otherAppealable = true
    deontic := .permission fun _ d => d ≤ 8 }

/-- čl. 155 st. 4: "Protiv zaključka o izvršenju upravne mjere radi osiguranja može se izjaviti posebna
žalba u roku tri dana od dana uručenja, a izjavljena žalba ne odgađa izvršenje rješenja."

Conditions encoded: a conclusion on execution for security. Compliant: the appeal is lodged within three
days of delivery (a later one is out of time). -/
def threeDays : Norm Conclusion Nat :=
  { source := ziSource "čl. 155 st. 4"
    enacted := 20140911
    scope := fun s => s.securityExecution = true
    deontic := .duty fun _ d => d ≤ 3 }

def witness : Conclusion := { securityExecution := true, otherAppealable := false }

def other : Conclusion := { securityExecution := false, otherAppealable := true }

/-- An appeal on day 5: in time under čl. 136, late under čl. 155. -/
theorem collide : Collide eightDays threeDays witness :=
  ⟨Norm.applies_of_no_exceptions rfl (.inl rfl), Norm.applies_of_no_exceptions rfl rfl,
    5, by decide, by decide⟩

theorem more_specific : MoreSpecific threeDays eightDays :=
  ⟨fun _ h => .inl h, ⟨other, .inr rfl, fun h => Bool.noConfusion h⟩⟩

/-- The rejection of BIH-0454, proved: čl. 155 st. 4 prevails by *lex specialis*. -/
theorem settled : Settled threeDays eightDays :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt eightDays threeDays s :=
  fun _ => not_genuine_of_settled (.inr settled)

end BihLaw.Findings.Bih0454
