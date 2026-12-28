import BihLaw.Defeasible

/-!
# BIH-2643, cross-check (MH-2758): sixty days for the finding, thirty for the decision

Second formalization, written from the corpus text and the claim, without the first module.

* Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja (Službene
  novine Federacije BiH 63/21) čl. 27 st. 2: "Postupak medicinskog vještačenja u drugostepenom postupku traje u pravilu
  najduže 60 dana od dana prijema žalbe."
* Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22) čl. 244 st. 1: "Rješenje o žalbi mora se
  donijeti i dostaviti stranci što prije, a najkasnije u roku od 30 dana računajući od dana predaje žalbe, ako posebnim
  propisom nije određen kraći rok."
* Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine
  (Službene novine Federacije BiH 13/25, 36/26) čl. 30 st. 1: "U drugostepenom postupku po žalbi, Ministarstvo će
  pribaviti nalaz, ocjenu i mišljenje Instituta, ako je predmet žalbe ocjena Instituta."

The conduct is the day the second-instance finding is ready, counted from the day the appeal was handed in (that day is
not counted, ZUP čl. 98 st. 2). The day the decision is served is not part of it, because the rulebook says nothing of
it: the duty asks whether a lawful serving day is left once the finding is there.
The two provisions speak to two bodies, the Institute and the Ministry; čl. 30 st. 1 ties them together, since the
Ministry cannot decide such an appeal before the Institute has given its finding.
-/

namespace BihLaw.Findings.Bih2643CrossCheck

open BihLaw

/-- An appeal against a first-instance decision, with the facts the provisions name. -/
structure Appeal where
  /-- decided under the FBiH law on administrative procedure (ZUP čl. 1; law 13/25 čl. 6) -/
  underZup : Bool
  /-- the decision is on personal disability benefit, the supplement for care and help or the orthopaedic
  supplement (law 13/25 čl. 27: the Ministry decides the appeal) -/
  onRightUnderLaw13_25 : Bool
  /-- the proceedings began after the law 13/25 entered into force (čl. 52 st. 1), 1 March 2025 -/
  begunUnderLaw13_25 : Bool
  /-- "ako je predmet žalbe ocjena Instituta" (law 13/25 čl. 30 st. 1) -/
  disputesInstituteAssessment : Bool
  /-- allowed, in time and by an authorised person; otherwise it is rejected (ZUP čl. 231 st. 2, 236 st. 1) -/
  admissible : Bool
  /-- the first-instance decision is void or by a body without competence, so that it is set aside without looking
  at the assessment (ZUP čl. 238) -/
  voidOrIncompetent : Bool
  /-- the party withdrew the appeal (ZUP čl. 244 st. 2) -/
  withdrawn : Bool
  /-- the first-instance body replaced its decision itself (ZUP čl. 232 to 234) -/
  replacedByFirstInstance : Bool
  /-- a special regulation sets a shorter time limit for the decision (ZUP čl. 244 st. 1, last clause) -/
  shorterLimitSet : Bool
  /-- a second-instance medical assessment is carried out by the Institute in this appeal (rulebook čl. 3, 29 st. 1) -/
  secondInstanceAssessment : Bool
  /-- the assessment was requested after the rulebook entered into force (čl. 41 st. 1 and 2) -/
  requestedUnderRulebook : Bool
  /-- a control proceeding under the law 82/09 on veterans' benefits, left to special rules (rulebook čl. 41 st. 3) -/
  veteransControl : Bool
  /-- days from the handing in of the appeal to its receipt, from which the rulebook counts -/
  receivedAfter : Nat

/-- The day the second-instance finding is ready, in calendar days from the handing in of the appeal. -/
abbrev FindingDay := Nat

/-- The law's last day for making and serving the decision (ZUP čl. 244 st. 1). -/
def lastServingDay : Nat := 30

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja"
    gazette := "Službene novine Federacije BiH 63/21", article }

/-- Law 13/25 čl. 30 st. 1 orders the Ministry to obtain the Institute's finding: a benefit of that law (čl. 27),
proceedings under it (čl. 52), an appeal whose subject is the Institute's assessment. An appeal that is rejected, or a
decision set aside under ZUP čl. 238, is left out in favour of compliance: there the assessment is never reached. -/
def FindingNeeded (s : Appeal) : Prop :=
  s.onRightUnderLaw13_25 = true ∧ s.begunUnderLaw13_25 = true ∧ s.disputesInstituteAssessment = true ∧
    s.admissible = true ∧ s.voidOrIncompetent = false

/-- Rulebook čl. 27 st. 2, for every second-instance assessment of the Institute (čl. 1, 3, 29 st. 1: "u slučaju žalbe na
rješenje o ostvarivanju prava u prvostepenom postupku") requested since the rulebook applies (čl. 41 st. 2). It lets the
Institute finish on any day up to the sixtieth from receipt of the appeal. St. 3 lengthens that time for hindrances
outside the Institute's control and takes nothing away, so it is not needed. Čl. 40 makes room for other rules on
medical assessment only "ako nisu u suprotnosti s ovim Pravilnikom", so it does not yield to a shorter limit. -/
def assessment60 : Norm Appeal FindingDay where
  source := rulebook "čl. 27 st. 2"
  scope s := s.secondInstanceAssessment = true ∧ s.requestedUnderRulebook = true
  exceptions := [{ source := rulebook "čl. 41 st. 3", holds := fun s => s.veteransControl = true }]
  deontic := .permission fun s f => f ≤ s.receivedAfter + 60

/-- ZUP čl. 244 st. 1: the decision on an appeal is made and served by the thirtieth day from the handing in. It applies
to benefits of the law 13/25 by čl. 6 of that law, which sets no time limit of its own for the appeal. Where čl. 30 st. 1
of that law orders the finding to be obtained, a decision keeps the law only if the finding is there when it is made. So
the day of the finding is lawful when some serving day `n` is left that keeps both.
Only a shorter special time limit displaces the thirty days; a longer one, above all in a bylaw, does not (ZUP čl. 2
leaves departures to a federal law). -/
def decide30 : Norm Appeal FindingDay where
  source := zup "čl. 244 st. 1"
  scope s := s.underZup = true
  exceptions :=
    [ { source := zup "čl. 244 st. 1 (ako posebnim propisom nije određen kraći rok)"
        holds := fun s => s.shorterLimitSet = true },
      { source := zup "čl. 244 st. 2", holds := fun s => s.withdrawn = true },
      { source := zup "čl. 232 do 234", holds := fun s => s.replacedByFirstInstance = true } ]
  deontic := .duty fun s f => ∃ n, n ≤ lastServingDay ∧ (FindingNeeded s → f ≤ n)

/-- A person refused the supplement for care and help in 2026 appeals in time, on the ground that the Institute put the
damage too low. The appeal is received on the day it is handed in. -/
def witness : Appeal where
  underZup := true
  onRightUnderLaw13_25 := true
  begunUnderLaw13_25 := true
  disputesInstituteAssessment := true
  admissible := true
  voidOrIncompetent := false
  withdrawn := false
  replacedByFirstInstance := false
  shorterLimitSet := false
  secondInstanceAssessment := true
  requestedUnderRulebook := true
  veteransControl := false
  receivedAfter := 0

theorem permission_applies : assessment60.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [assessment60, List.mem_singleton] at he
  subst he
  simp [witness]

theorem duty_applies : decide30.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [decide30, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-- Wherever the finding is needed, a finding the rulebook still counts as timely leaves no lawful day for the decision:
the clash does not depend on when the appeal was received. -/
theorem clash_of_needed {s : Appeal} (h : FindingNeeded s) :
    Deontic.Clash assessment60.deontic decide30.deontic s := by
  refine ⟨s.receivedAfter + 60, Nat.le_refl _, ?_⟩
  intro ⟨n, hn, hf⟩
  have h1 : s.receivedAfter + 60 ≤ n := hf h
  have h2 : n ≤ 30 := hn
  omega

/-- **Conflict.** The witness appeal disputes the Institute's assessment, so the Ministry must obtain a new finding. The
rulebook lets the Institute give it on the sixtieth day; the decision that waits for it had to be served by the
thirtieth. The norms differ in rank and neither gives way to the other, so no rule reconciles them. -/
theorem conflict : GenuineConflict assessment60 decide30 :=
  ⟨witness, ⟨permission_applies, duty_applies, clash_of_needed ⟨rfl, rfl, rfl, rfl, rfl⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply: the rulebook's longer time does not excuse a late decision. -/
theorem law_prevails : Prevails decide30 assessment60 witness := by
  refine ⟨duty_applies, permission_applies, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => cases (show Rank.bylaw = Rank.law from hp.2.1)
  | posterior => cases (show Rank.bylaw = Rank.law from hp.2.1)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

/-! ## Controls -/

/-- Control: čl. 27 st. 2 read only as an outer limit on the Institute, a duty to finish by the sixtieth day that
grants nothing. -/
def assessmentLimit : Norm Appeal FindingDay :=
  { assessment60 with deontic := .duty fun s f => f ≤ s.receivedAfter + 60 }

/-- Read so, nothing collides: a finding and a decision within thirty days honour both. -/
theorem no_collision_if_only_a_limit (s : Appeal) : ¬ Collide assessmentLimit decide30 s :=
  fun h => h.2.2 0 ⟨Nat.zero_le _, 0, Nat.zero_le _, fun _ => Nat.le_refl _⟩

/-- Control: the conflict needs čl. 30 st. 1. Where the finding is not needed for the decision, nothing collides. -/
theorem no_collision_if_not_needed {s : Appeal} (h : ¬ FindingNeeded s) : ¬ Collide assessment60 decide30 s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn ⟨0, Nat.zero_le _, fun hf => absurd hf h⟩

/-- Control: a finding ready by the thirtieth day is always lawful, so a rulebook that allowed no more would not
collide. -/
theorem in_time_is_lawful (s : Appeal) (f : FindingDay) (hf : f ≤ 30) :
    ∃ n, n ≤ lastServingDay ∧ (FindingNeeded s → f ≤ n) :=
  ⟨30, Nat.le_refl _, fun _ => hf⟩

end BihLaw.Findings.Bih2643CrossCheck
