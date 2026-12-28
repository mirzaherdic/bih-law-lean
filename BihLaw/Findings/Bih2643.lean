import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2643: Appeal that disputes the Institute's assessment: the rulebook lets the second-instance finding come after the day by which the Ministry must have decided (Pravilnik o medicinskom vještačenju 63/21 čl. 27 st. 2 vs FBiH Zakon o upravnom postupku čl. 244 st. 1 with law 13/25 čl. 30 st. 1)

Formalized in MH-2678. "ZUP": 2/98, 48/99, 61/22. "Law": Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom,
13/25 with 36/26. "Rulebook": 63/21, a general act of the Institute (law on the Institute, 70/07 with amendments, čl. 7, 14, 20).

ZUP čl. 244 st. 1: 'Rješenje o žalbi mora se donijeti i dostaviti stranci što prije, a najkasnije u roku od 30 dana računajući od dana predaje
žalbe, ako posebnim propisom nije određen kraći rok.' St. 2: an appeal that is withdrawn ends by a conclusion.
Law čl. 30 st. 1: 'U drugostepenom postupku po žalbi, Ministarstvo će pribaviti nalaz, ocjenu i mišljenje Instituta, ako je predmet žalbe ocjena
Instituta.' Čl. 27: the Ministry decides appeals on the personal disability allowance, the care allowance and the orthopaedic allowance. Čl. 6:
the ZUP applies 'izuzev u dijelu postupka koji je odredbama ovog zakona posebno uređen'; no article of the Law sets a time for the appeal.
Rulebook čl. 29 st. 1: the second-instance assessment is made 'u slučaju žalbe na rješenje o ostvarivanju prava u prvostepenom postupku'.
Čl. 27 st. 2: 'Postupak medicinskog vještačenja u drugostepenom postupku traje u pravilu najduže 60 dana od dana prijema žalbe.' St. 3: longer
where circumstances beyond the Institute's influence exist.

**Permission.** As in BIH-1150, two ceilings do not clash as duties: a quick Institute keeps both. But čl. 27 st. 2 also tells the Institute that
it is in time until the 60th day. The conduct is the day on which the finding reaches the Ministry. What the two laws ask of that day: that a
decision can still be made and served in time and after it. 'U pravilu' and st. 3 let the time be longer still, never shorter, so the norm below
allows no more than the article does. The reading not taken, that the words only describe a usual length: `apart_if_only_a_ceiling`.

**Waiting.** 'Će pribaviti' is an order, and a finding obtained for the decision is obtained before it. The Law does not say 'samo poslije', as ZUP
čl. 202 st. 4 does for the opinion of another body; that the finding comes first is what obtaining evidence means (ZUP čl. 133 st. 1).
ZUP čl. 202 st. 5 frees a body whose partner is late; were the Institute such a 'drugi organ', its time, the 'drugi rok' of a special
regulation, would still run on day 30 (`never_freed`).

**Priority.** A bylaw against a law: never settled. Čl. 244 st. 1 yields only to a **shorter** period; ZUP čl. 2 and 3 let only a federal **law**
regulate a question of procedure otherwise. The Law names the Rulebook in čl. 32 st. 2 (the Institute gives its assessment 'na osnovu Pravilnika'), for
the assessment and not for the time of the appeal, so no `yields` is set; the other reading: `settled_if_law_adopts_the_time`.
-/

namespace BihLaw.Findings.Bih2643

/-- An appeal against a first-instance decision on a disability benefit. Days are counted from the handing in of the appeal (day 0). -/
structure Appeal where
  /-- The decision is on one of the three allowances of the Law, in a procedure the Law governs (čl. 52), so the Ministry decides
  the appeal (Law čl. 27). -/
  underLaw : Bool
  /-- The subject of the appeal is the Institute's assessment (Law čl. 30 st. 1). -/
  assessmentDisputed : Bool
  /-- The appeal is admissible, in time and made by an entitled person, no ground of nullity or lack of competence ends the case, and the
  first-instance body has not replaced its decision: the Ministry has to rule on what the appeal disputes (ZUP čl. 233 to 236, 238). -/
  ruledOnMerits : Bool
  /-- The appeal was withdrawn (ZUP čl. 244 st. 2). -/
  withdrawn : Bool
  /-- The procedure is stayed for a preliminary question (ZUP čl. 142, 143, applied on appeal). -/
  stayed : Bool
  /-- A special regulation sets a shorter period for the decision (ZUP čl. 244 st. 1). -/
  shorterPeriod : Bool
  /-- The day the Institute received the appeal with the file. -/
  received : Nat
  deriving Repr

/-- The last day of the 60 (Rulebook čl. 27 st. 2), without the extensions of st. 3. -/
def lastDay (s : Appeal) : Nat := s.received + 60

/-- The finding has to be obtained before the decision (Law čl. 30 st. 1, with čl. 27). -/
def FindingNeeded (s : Appeal) : Prop :=
  s.underLaw = true ∧ s.assessmentDisputed = true ∧ s.ruledOnMerits = true

/-- With the finding given on day `o`, a decision made and served on day `d` keeps both laws: it comes within 30 days (ZUP čl. 244 st. 1) and,
where a finding is needed, not before it (Law čl. 30 st. 1). -/
def Lawful (s : Appeal) (o d : Nat) : Prop := d ≤ 30 ∧ (FindingNeeded s → o ≤ d)

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := "čl. 30 st. 1" }

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja",
    gazette := "Službene novine Federacije BiH 63/21", article := "čl. 27 st. 2" }

/-- A withdrawn appeal needs no decision on it; a stay; a shorter period of a special regulation. -/
def zupExceptions : List (Exception Appeal) :=
  [{ source := zupSource "čl. 244 st. 2", holds := fun s => s.withdrawn = true },
   { source := zupSource "čl. 142, 143", holds := fun s => s.stayed = true },
   { source := zupSource "čl. 244 st. 1", holds := fun s => s.shorterPeriod = true }]

/-- ZUP čl. 244 st. 1, with Law čl. 30 st. 1 (quoted above). It governs every appeal. The day of the finding must leave a day on which the
decision keeps both. -/
def thirtyDays : Norm Appeal Nat :=
  { source := zupSource "čl. 244 st. 1"
    scope := fun _ => True
    exceptions := zupExceptions
    deontic := .duty fun s o => ∃ d, Lawful s o d }

/-- Rulebook čl. 27 st. 2 with čl. 29 st. 1 (quoted above). Conditions: a second-instance assessment, made on an appeal that disputes the
assessment and on which the Ministry has to rule. Allowed: a finding up to the 60th day from receipt. -/
def sixtyDays : Norm Appeal Nat :=
  { source := rulebookSource
    scope := FindingNeeded
    deontic := .permission fun s o => o ≤ lastDay s }

/-- A finding after day 30 leaves the Ministry no lawful day. -/
theorem no_lawful_day (s : Appeal) (o : Nat) (hn : FindingNeeded s) (ho : 30 < o) : ¬ ∃ d, Lawful s o d := by
  intro ⟨d, hd, h⟩
  have := h hn
  omega

theorem governed (s : Appeal) (h1 : s.withdrawn = false) (h2 : s.stayed = false) (h3 : s.shorterPeriod = false) : thirtyDays.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [thirtyDays, zupExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · simp [h1]
  · simp [h2]
  · simp [h3]

/-- Every appeal of this kind collides, whenever the Institute received it: day 31 is always within its 60 days. -/
theorem collide_of (s : Appeal) (hn : FindingNeeded s) (h1 : s.withdrawn = false) (h2 : s.stayed = false) (h3 : s.shorterPeriod = false) :
    Collide sixtyDays thirtyDays s :=
  ⟨Norm.applies_of_no_exceptions rfl hn, governed s h1 h2 h3, 31, (by show 31 ≤ s.received + 60; omega), no_lawful_day s 31 hn (by decide)⟩

/-- An appeal handed in on 1 March, saying that the Institute set the percentage of damage too low, and with the Institute on 5 March (day 4). -/
def witness : Appeal :=
  { underLaw := true, assessmentDisputed := true, ruledOnMerits := true, withdrawn := false, stayed := false, shorterPeriod := false,
    received := 4 }

/-- The witness: the Institute gives its finding on 25 April (day 55), in time under čl. 27 st. 2 (until day 64). By 31 March (day 30) the
Ministry had to decide and serve; until 25 April it lacks the finding the Law orders it to obtain. -/
theorem conflict : GenuineConflict sixtyDays thirtyDays :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, governed _ rfl rfl rfl, 55,
    (by decide : 55 ≤ 4 + 60), no_lawful_day witness 55 ⟨rfl, rfl, rfl⟩ (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A finding given by day 30 leaves a lawful day. -/
theorem in_time (s : Appeal) (o : Nat) (h : o ≤ 30) : ∃ d, Lawful s o d :=
  ⟨30, Nat.le_refl _, fun _ => h⟩

/-- An appeal that does not dispute the assessment needs no finding: any day of a finding leaves a lawful day. -/
theorem apart_if_not_disputed (s : Appeal) (o : Nat) (h : s.assessmentDisputed = false) : ∃ d, Lawful s o d :=
  ⟨30, Nat.le_refl _, fun hn => Bool.noConfusion (h.symm.trans hn.2.1)⟩

/-- ZUP čl. 202 st. 5 would free the Ministry only after the Institute's own time, which never ends by day 30. -/
theorem never_freed (s : Appeal) (d : Nat) (h : d ≤ 30) : ¬ lastDay s < d := by
  simp only [lastDay]; omega

/-- The reading not taken: if čl. 27 st. 2 only set a ceiling (or described a usual length) and allowed nothing, one day of the finding would
keep both. -/
theorem apart_if_only_a_ceiling (s : Appeal) : ∃ o, o ≤ lastDay s ∧ ∃ d, Lawful s o d :=
  ⟨30, by simp only [lastDay]; omega, in_time s 30 (Nat.le_refl _)⟩

/-- The reading not taken: if the 30 days ran only from the day of the finding, every day of it would leave a lawful day. Čl. 244 st. 1 counts
'od dana predaje žalbe'. -/
theorem apart_if_time_runs_from_finding (o : Nat) : ∃ d, d ≤ o + 30 ∧ o ≤ d :=
  ⟨o, Nat.le_add_right _ _, Nat.le_refl _⟩

/-- The reading not taken: if Law čl. 32 st. 2, by naming the Rulebook, made its 60 days a rule of the special law to which the ZUP gives way
(ZUP čl. 3, Law čl. 6), the Rulebook would prevail and nothing would be left of the conflict. -/
theorem settled_if_law_adopts_the_time :
    Settled sixtyDays { thirtyDays with yields := fun src => src.act = rulebookSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion (show Rank.law = Rank.bylaw from hp.2.1)
  | posterior => exact Rank.noConfusion (show Rank.law = Rank.bylaw from hp.2.1)
  | superior => exact hp.2 rfl
  | express => rcases hp with h | ⟨h, _⟩ <;> exact h

/-! ## The same case seen from the Ministry alone

The day of the finding is now a fact, the conduct is the day of the decision. -/

/-- ZUP čl. 244 st. 1 for the Ministry. -/
def decideInTime : Norm (Appeal × Nat) Nat :=
  { source := zupSource "čl. 244 st. 1", enacted := 19980128
    scope := fun s => s.1.withdrawn = false ∧ s.1.stayed = false ∧ s.1.shorterPeriod = false
    deontic := .duty fun _ d => d ≤ 30 }

/-- Law čl. 30 st. 1 for the Ministry (in force 1 March 2025; not touched by 36/26). -/
def waitForFinding : Norm (Appeal × Nat) Nat :=
  { source := lawSource, enacted := 20250301
    scope := fun s => FindingNeeded s.1
    deontic := .duty fun s d => s.2 ≤ d }

/-- When the finding comes on day 55 the Ministry cannot keep both duties. -/
theorem ministry_caught : Collide decideInTime waitForFinding (witness, 55) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro d ⟨h1, h2⟩
  have h1' : d ≤ 30 := h1
  have h2' : 55 ≤ d := h2
  omega

/-- Control, the main objection: between these two duties alone the later Law prevails, so the Ministry would do no wrong by waiting. This does not
touch `conflict`: čl. 30 st. 1 names no time, and what makes the Ministry wait past day 30 is the time of the Rulebook, which cannot
lengthen the period of a law. -/
theorem wait_prevails : Settled waitForFinding decideInTime := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have : false = true := (hp.2.2.1 ({ witness with underLaw := false }, 0) ⟨rfl, rfl, rfl⟩).1
    cases this
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih2643
