import BihLaw.Findings.Bih3625

/-!
# BIH-3628: incest with one's own child: six months to five years (Brčko Krivični zakon čl. 218a) vs three to 12 (čl. 207d st. 2), one to ten (čl. 207e st. 1) or five to 15 years (čl. 200 st. 3)

Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2649; ranges, mitigation and concurrence as in
`BihLaw.Findings.Bih3625`.

The law: 'Ko učini spolni odnos ili s njim izjednačenu spolnu radnju s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom, kaznit će se kaznom zatvora od šest mjeseci
do pet godina.' (čl. 218a). 'Ako djelo iz stava 1 ovoga člana učini srodnik po krvi u pravoj liniji do bilo kojeg stepena, u pobočnoj liniji zaključno s četvrtim stepenom,
očuh, maćeha, usvojilac, staratelj, nastavnik … ili drugo lice kojem je dijete povjereno …, učinilac će se kazniti kaznom zatvora od tri do 12 godina.' (čl. 207d st. 2;
st. 1: 's djetetom mlađim od 15 godina'). The same persons with 'djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje …': 'od jedne do deset godina' (čl. 207e
st. 1). Without consent and 'prema članu porodice': 'od pet do 15 godina' (čl. 200 st. 3).

Modelling choices.
* **Specialty is the main doubt.** Unlike the FBiH law (čl. 222a st. 2), čl. 218a has no paragraph for a child. As written the conditions of čl. 218a and 207d st. 2 cross: the
  first reaches adult relatives, the second a cousin or a teacher. That takes the list of perpetrators in čl. 207d st. 2 as one class (relatives and persons of trust,
  closed by 'drugo lice kojem je dijete povjereno'). If its members are different facts, compared one by one (docs/method/conflicts--fines-and-penalties.md, MH-1247),
  only 'srodnik po krvi u pravoj liniji' meets the case; that alternative is strictly narrower than čl. 218a, by the child's age, and its three to 12 years prevail
  (`settled_if_direct_line_alone`). The same for čl. 207e st. 1 (`settled_if_direct_line_alone_207e`). The text does not decide between the two comparisons.
* The pair with čl. 200 st. 3 does not have that doubt: 'član porodice' is one defined class (čl. 2 st. 26), and the lack of consent stands beside it (`conflict_without_consent`).
  A brother or sister and any relative in the direct line belong to it. There the doubt is concurrence: the lack of consent is a harm čl. 218a does not name.
* **One offence or two.** Taken here: one. Čl. 207d st. 2, 207e st. 1 and 200 st. 3 each name the kinship, so čl. 218a takes in no fact they leave out
  (`incest_under_15_within_207d`). Against it: incest is an offence against marriage and family (chapter XX), also between consenting adults. `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3628

open Bih3625

/-- A completed intercourse with another person by a perpetrator who knew the victim's age, the kinship and, where it was missing, that there was no consent. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- The victim is a blood relative in the direct line (čl. 218a, 207d st. 2, 207e st. 1). -/
  directLine : Bool := false
  /-- The victim is a brother or sister (čl. 218a; a collateral relative of the second degree in čl. 207d st. 2, 207e st. 1). -/
  sibling : Bool := false
  /-- The perpetrator is another of the persons of čl. 207d st. 2 and 207e st. 1 (a cousin, a step-parent, a teacher, …). -/
  otherListed : Bool := false
  /-- The child is entrusted to the perpetrator (čl. 207e st. 1). -/
  entrusted : Bool := false
  /-- No consent (čl. 200 st. 1, 5), or force (st. 2). -/
  noConsent : Bool := false
  /-- Another circumstance of čl. 200 st. 3 than the victim's age and this kinship. -/
  otherCircumstance : Bool := false
  /-- A circumstance of čl. 207d st. 4: force, a threat, the child's helplessness, cruelty, several persons, grievous injury or impaired health, pregnancy. -/
  aggravated : Bool := false
  /-- The victim died of the act. -/
  death : Bool := false

/-- Čl. 218a (quoted above). Conditions: the kinship; no age. Range: six months to five years. -/
def incest : Penalty Case :=
  { article := "čl. 218a", scope := fun s => s.directLine ∨ s.sibling, min := 6, max := 60 }

/-- Čl. 207d st. 2 (quoted above). Conditions: a child under 15 and a listed perpetrator. Exceptions: the circumstances of st. 4, death (st. 5). Range: three to 12 years. -/
def under15 : Penalty Case :=
  { article := "čl. 207d st. 2"
    scope := fun s => s.age < 180 ∧ (s.directLine ∨ s.sibling ∨ s.otherListed)
    exceptions := [⟨kz "čl. 207d st. 4", fun s => s.aggravated⟩, ⟨kz "čl. 207d st. 5", fun s => s.death⟩]
    min := 36, max := 144 }

/-- Čl. 207e st. 1 (quoted above). Conditions: a child who has turned 15, entrusted to a listed perpetrator. Range: one to ten years. -/
def over15 : Penalty Case :=
  { article := "čl. 207e st. 1"
    scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ s.entrusted ∧ (s.directLine ∨ s.sibling ∨ s.otherListed)
    min := 12, max := 120 }

/-- Čl. 200 st. 3 (quoted above). Conditions: no consent and a family member, a child older than 15 or another circumstance of st. 3. Exception: death (st. 4). Range: five to
15 years. -/
def rape : Penalty Case :=
  { article := "čl. 200 st. 3"
    scope := fun s => s.noConsent ∧ (s.directLine ∨ s.sibling ∨ (180 < s.age ∧ s.age < 216) ∨ s.otherCircumstance)
    exceptions := [⟨kz "čl. 200 st. 4", fun s => s.death⟩]
    min := 60, max := 180 }

/-- A parent and their child of 12; no force. -/
def ownChild : Case := { age := 144, directLine := true }

/-- Two adult relatives in the direct line who agree: čl. 218a only. -/
def adults : Case := { age := 360, directLine := true }

/-- A teacher and a child of 12: čl. 207d st. 2 only. -/
def teacher : Case := { age := 144, otherListed := true, entrusted := true }

/-- A parent and their child of 16, in the parent's care, who agrees. -/
def olderChild : Case := { age := 198, directLine := true, entrusted := true }

/-- A teacher and a pupil of 16: čl. 207e st. 1 only. -/
def teacherOlder : Case := { age := 198, otherListed := true, entrusted := true }

/-- A parent and their child of 16 who refuses; no force. -/
def refusingChild : Case := { olderChild with noConsent := true }

/-- A stranger and a child of 16 who refuses: čl. 200 st. 3 only. -/
def stranger : Case := { age := 198, noConsent := true }

/-- A parent has intercourse with their child of 12. The child is under 15 and the perpetrator a blood relative in the direct line, so čl. 207d st. 2 allows ten years. The two are
blood relatives in the direct line, so čl. 218a forbids more than five. As written neither article is the special one: the first covers a teacher, the second adult relatives. -/
theorem conflict : GenuineConflict under15.allows incest.binds :=
  Penalty.genuine (s := ownChild) (t := teacher) (u := adults) 120
    (by simp [Norm.applies, Penalty.allows, under15, ownChild]) (by simp [Norm.applies, Penalty.binds, incest, ownChild])
    (by simp [Penalty.Within, under15]) (by simp [Penalty.Within, incest])
    (by simp [under15, incest, teacher]) (by simp [under15, incest, adults])

/-- The same case the other way round: čl. 218a allows two years, čl. 207d st. 2 no less than three (no ground for mitigation supposed). -/
theorem conflict_below_floor : GenuineConflict incest.allows under15.binds :=
  Penalty.genuine (s := ownChild) (t := adults) (u := teacher) 24
    (by simp [Norm.applies, Penalty.allows, incest, ownChild]) (by simp [Norm.applies, Penalty.binds, under15, ownChild])
    (by simp [Penalty.Within, incest]) (by simp [Penalty.Within, under15])
    (by simp [under15, incest, adults]) (by simp [under15, incest, teacher])

/-- A parent has intercourse with their child of 16, who is in their care and agrees. Čl. 207e st. 1 allows eight years, čl. 218a no more than five. -/
theorem conflict_over_15 : GenuineConflict over15.allows incest.binds :=
  Penalty.genuine (s := olderChild) (t := teacherOlder) (u := adults) 96
    (by simp [Norm.applies, Penalty.allows, over15, olderChild]) (by simp [Norm.applies, Penalty.binds, incest, olderChild])
    (by simp [Penalty.Within, over15]) (by simp [Penalty.Within, incest])
    (by simp [over15, incest, teacherOlder]) (by simp [over15, incest, adults])

/-- A parent has intercourse with their child of 16, who refuses. Čl. 200 st. 3 allows 12 years, čl. 218a no more than five. -/
theorem conflict_without_consent : GenuineConflict rape.allows incest.binds :=
  Penalty.genuine (s := refusingChild) (t := stranger) (u := adults) 144
    (by simp [Norm.applies, Penalty.allows, rape, refusingChild, olderChild])
    (by simp [Norm.applies, Penalty.binds, incest, refusingChild, olderChild])
    (by simp [Penalty.Within, rape]) (by simp [Penalty.Within, incest])
    (by simp [rape, incest, stranger]) (by simp [rape, incest, adults])

/-- Every incest with a child under 15 meets the description of čl. 207d st. 2 too: that paragraph names both the kinship and the child. -/
theorem incest_under_15_within_207d (s : Case) (h : incest.scope s) (hage : s.age < 180) : under15.scope s :=
  ⟨hage, h.elim Or.inl fun h => Or.inr (Or.inl h)⟩

/-! ## Controls: the other readings -/

/-- Čl. 207d st. 2, only its alternative 'srodnik po krvi u pravoj liniji'. -/
def under15DirectLine : Penalty Case := { under15 with scope := fun s => s.age < 180 ∧ s.directLine }

/-- If the listed perpetrators are compared one by one, čl. 207d st. 2 is the special rule for the parent and prevails. -/
theorem settled_if_direct_line_alone : Settled under15DirectLine.binds incest.allows :=
  Penalty.settled (t := adults) (fun _ h => Or.inl h.2) (by simp [under15DirectLine, incest, adults])

/-- Čl. 207e st. 1, only the same alternative. -/
def over15DirectLine : Penalty Case :=
  { over15 with scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ s.entrusted ∧ s.directLine }

/-- The same for čl. 207e st. 1. -/
theorem settled_if_direct_line_alone_207e : Settled over15DirectLine.binds incest.allows :=
  Penalty.settled (t := adults) (fun _ h => Or.inl h.2.2.2) (by simp [over15DirectLine, incest, adults])

/-- Two offences: each range bounds its own sentence. -/
theorem no_collision_if_two (s : Case) :
    ¬ Collide under15.allowsIfTwo incest.bindsIfTwo s ∧ ¬ Collide over15.allowsIfTwo incest.bindsIfTwo s ∧
      ¬ Collide rape.allowsIfTwo incest.bindsIfTwo s :=
  ⟨Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s, Penalty.not_collide_if_two (by decide) s⟩

end BihLaw.Findings.Bih3628
