import BihLaw.Defeasible

/-!
# BIH-3060: absences of a foreigner especially useful to BiH who was present under 90 days in one of the residences: not counted (state Zakon o strancima čl. 79 st. 3 tač. b) vs counted (rulebook on foreigners čl. 73 st. 5, 7, 9)

Formalized in MH-2120.

**The law.** Čl. 79 st. 2: residence is continuous also with absences, in five years, of up to ten months in all or six months at once. St. 3: 'U period izbivanja iz stava (2) ovog člana ne uračunava se vrijeme koje stranac u periodu odobrenog privremenog boravka u BiH izbiva iz BiH zbog privremenih posebnih ili iznimnih
razloga, i to ako je riječ o: a) strancu koji boravi u BiH po osnovu spajanja porodice s državljaninom BiH koji ima prebivalište u BiH pod uslovom da stranac tokom svakog odobrenog privremenog boravka boravi najmanje 90 dana na teritoriji BiH ili b) strancu koji u posljednjih pet godina boravi u BiH po osnovu privremenog
boravka koji se uračunava u stalni boravak i smatra se naročito korisnim za BiH, što dokazuje preporukom institucije BiH, vlade entiteta ili Brčko Distrikta BiH.'

**The rulebook.** Čl. 73 st. 5 has the same ten and six months, and st. 7 repeats them as the limit. St. 9: 'U period izbivanja iz stava (5) ne uračunava se vrijeme koje stranac izbiva iz BiH ako se radi o strancu koji … smatra se naročito korisnim za BiH, …, pod uslovom da stranac tokom svakog odobrenog privremenog boravka
boravi najmanje 90 dana na teritoriji BiH.' Where the condition is not met the exception does not apply, and st. 5 and 7 count the absence.

**The doubts.**
* *Does the law's condition of 90 days belong to tač. b too?* It stands inside tač. a, before 'ili', and tač. b has a condition of its own, the recommendation. A condition for both would stand before the list or after it. `no_collision_if_condition_for_both` is the other reading.
* *'Posebni ili iznimni razlozi'* is an `OpenTerm`, and the theorem takes it as a hypothesis. The rulebook's examples for the same words are work, treatment and illness (st. 8).
* *Čl. 96 st. 1 tač. p* lets a residence be cancelled for one absence of over 180 days that was not reported. The witness's absences are shorter.

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given.
-/

namespace BihLaw.Findings.Bih3060

open BihLaw

/-- The five years before an application for permanent residence. -/
structure Period where
  /-- days abroad for the reasons the applicant gives -/
  specialDays : Nat
  /-- all other days abroad -/
  otherDays : Nat
  /-- the fewest days present in BiH in any one of the approved temporary residences -/
  leastPresence : Nat
  /-- residence for family reunification with a citizen of BiH who has residence here (tač. a; rulebook st. 8) -/
  familyOfCitizen : Bool
  /-- in all five years residence that counts towards permanent residence -/
  countingResidence : Bool
  /-- especially useful to BiH, shown by the recommendation -/
  recommended : Bool
  /-- a holder of a blue card, with limits of its own (law st. 4; rulebook st. 10) -/
  blueCard : Bool
  deriving Repr

/-- The number of days the Service counts as absence. -/
abbrev Counted := Nat

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- `Holds`: the `specialDays` were spent abroad for such reasons. -/
def reasons : OpenTerm Period :=
  { term := "privremenih posebnih ili iznimnih razloga", source := lawSource "čl. 79 st. 3"
    decidedBy := "the Service for Foreigners' Affairs, on appeal the Ministry of Security, then the Court of BiH"
    why := "the law gives no examples; the rulebook's (čl. 73 st. 8: work, treatment, illness, a death in the family) are not exhaustive" }

/-- Čl. 79 st. 3 tač. b (quoted above). Conditions: residence that counts, the recommendation, the special reasons. Compliant: counting only the other days. -/
def notCounted : Norm Period Counted :=
  { source := lawSource "čl. 79 st. 3 tač. b"
    scope := fun s => s.countingResidence = true ∧ s.recommended = true ∧ reasons.Holds s
    deontic := .duty fun s c => c = s.otherDays }

/-- Rulebook čl. 73 st. 8: the family of a citizen of BiH, special reasons, 90 days in each residence. -/
def familyCase : Exception Period :=
  { source := rulebookSource "čl. 73 st. 8"
    holds := fun s => s.familyOfCitizen = true ∧ reasons.Holds s ∧ 90 ≤ s.leastPresence }

/-- Rulebook čl. 73 st. 9 (quoted above): the especially useful foreigner, with 90 days in each residence. -/
def usefulCase : Exception Period :=
  { source := rulebookSource "čl. 73 st. 9"
    holds := fun s => s.countingResidence = true ∧ s.recommended = true ∧ 90 ≤ s.leastPresence }

/-- Rulebook čl. 73 st. 5, 7: the time abroad counts, unless st. 8 or 9 takes it out. Conditions: not a holder of a blue card. Compliant: counting every day. -/
def counted : Norm Period Counted :=
  { source := rulebookSource "čl. 73 st. 5, 7, 9"
    scope := fun s => s.blueCard = false
    exceptions := [familyCase, usefulCase]
    deontic := .duty fun s c => c = s.specialDays + s.otherDays }

/-- Witness: a surgeon recommended by an entity government, with five residences of a year on work with a work permit. In one year two stays for treatment abroad of 140 and 145 days left 80 days in BiH; in the other years 100 days were spent abroad. -/
def witness : Period :=
  { specialDays := 285, otherDays := 100, leastPresence := 80, familyOfCitizen := false, countingResidence := true,
    recommended := true, blueCard := false }

theorem not_excepted : ∀ e ∈ [familyCase, usefulCase], ¬ e.holds witness := by
  intro e he h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.noConfusion h.1
  · exact absurd h.2.2 (by decide)

theorem collide (hr : reasons.Holds witness) : Collide notCounted counted witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hr⟩, ⟨rfl, not_excepted⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (h₁.symm.trans h₂) (by decide)

/-- A foreigner recommended by an entity government was in BiH only 80 days in one of five yearly residences, because of treatment abroad. The law does not count that absence; the rulebook does, for want of 90 days of presence. Hypothesis: treatment abroad is such a special or exceptional reason. -/
theorem conflict (hr : reasons.Holds witness) : GenuineConflict notCounted counted :=
  ⟨witness, collide hr, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails (hr : reasons.Holds witness) : Prevails notCounted counted witness :=
  (superior_beats_posterior (a := notCounted) (b := counted) rfl (by decide) (fun h => h) (fun h => h) (collide hr).1 (collide hr).2.1).2

/-- What hangs on it: counted by the law the absence stays within ten months in all (ten months are at least 303 and at most 306 days), counted by the rulebook it is longer, and the five years are broken. -/
theorem outcome_differs : witness.otherDays ≤ 303 ∧ 306 < witness.specialDays + witness.otherDays := by decide

/-- The reading not taken: the condition of 90 days closes the whole list and holds for tač. b too. -/
def notCountedIfForBoth : Norm Period Counted :=
  { notCounted with scope := fun s => notCounted.scope s ∧ 90 ≤ s.leastPresence }

/-- Control: on that reading law and rulebook take the same absences out. -/
theorem no_collision_if_condition_for_both : ¬ GenuineConflict notCountedIfForBoth counted :=
  fun ⟨_, h⟩ => h.1.2.1.2 usefulCase (List.mem_cons_of_mem _ (List.mem_cons_self _ _)) ⟨h.1.1.1.1.1, h.1.1.1.1.2.1, h.1.1.1.2⟩

/-- Control: with 90 days of presence in every residence nothing collides. -/
theorem no_collision_from_90 (s : Period) (h : 90 ≤ s.leastPresence) : ¬ Collide notCounted counted s :=
  fun hc => hc.2.1.2 usefulCase (List.mem_cons_of_mem _ (List.mem_cons_self _ _)) ⟨hc.1.1.1, hc.1.1.2.1, h⟩

end BihLaw.Findings.Bih3060
