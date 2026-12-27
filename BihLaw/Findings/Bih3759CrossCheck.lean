import BihLaw.Defeasible

/-!
# BIH-3759, second formalization (MH-2562)

Written from the claim and the articles alone. In terrorism cases the criminal procedure law of Republika Srpska gives the
police 72 hours to bring an arrested person before the prosecutor (čl. 204 st. 2), and the prosecutor 24 hours more to
release the person or ask a judge for detention (st. 5). Then the judge has up to 24 hours (st. 6). The Constitution
lets a body other than a court detain for at most three days (čl. 15 st. 4).

Readings the result rests on, each with a control:
* 'Pritvor … odlukom drugog zakonom ovlašćenog organa' covers the holding of an arrested suspect by the police and the prosecutor,
  which the law calls 'лишење слободе и задржавање' and not 'притвор'. The Constitution knows no other holding of a suspect
  by a body that is no court (`no_conflict_if_not_pritvor`);
* the three days are the limit of all holding without a court decision, not of each body
  (`no_conflict_if_counted_per_body`).

How the days are counted does not matter: also with whole calendar days after the day of the arrest, 96 hours are too long
(`conflict_with_calendar_days`). The norms are of different rank, so dates decide nothing and `enacted` is left out.
-/

namespace BihLaw.Findings.Bih3759CrossCheck

inductive Offence where
  /-- 'кривичним дјелима тероризма' -/
  | terrorism
  /-- 'кривичним дјелима за која се може изрећи казна доживотног затвора' -/
  | lifeImprisonment
  | other
  deriving Repr, DecidableEq

/-- A person in the hands of the police or the prosecutor before any court decision on detention. -/
structure Situation where
  offence : Offence
  /-- 'постоје основи сумње да је то лице починило кривично дјело' (čl. 204 st. 1) -/
  suspected : Bool
  /-- 'постоји било који разлог предвиђен у члану 197.' (čl. 204 st. 1) -/
  groundOfArt197 : Bool
  /-- The minute of the day at which the person was arrested, 0 to 1439. -/
  arrestMinute : Nat
  deriving Repr, DecidableEq

/-- How long the person is held without a court decision, in minutes. -/
structure Conduct where
  /-- From the arrest until the person is brought to the prosecutor. -/
  byPolice : Nat
  /-- From then until the prosecutor asks the judge for detention. -/
  byProsecutor : Nat
  deriving Repr, DecidableEq

def hour : Nat := 60
def day : Nat := 24 * hour

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске"
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21"
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article := article }

/-- Čl. 204 st. 5: the prosecutor examines the person 'без одгађања, а најкасније у року од 24 часа'; st. 1 has the same words for
the police, and st. 2 changes the longest time. So the full time is allowed only where there was no avoidable delay. -/
def withoutDelay : OpenTerm Situation :=
  { term := "без одгађања", source := lawSource "čl. 204 st. 1, 5"
    decidedBy := "the prosecutor, then the court that reviews the deprivation of liberty"
    why := "Whether the time was needed depends on the work the case required." }

/-- The longest time for the police: čl. 204 st. 1 (24 hours) and st. 2 (48 and 72 hours). -/
def policeLimit : Offence → Nat
  | .terrorism => 72 * hour
  | .lifeImprisonment => 48 * hour
  | .other => 24 * hour

/-- Čl. 204 st. 1: "Полицијски орган може лице лишити слободе ако постоје основи сумње да је то лице починило кривично дјело
и ако постоји било који разлог предвиђен у члану 197. овог закона, …"; st. 2: "Изузетно од става 1. овог члана, … када је ријеч о
кривичним дјелима тероризма, у року од 72 часа."; st. 5: "Тужилац је дужан да лице лишено слободе испита без одгађања, а
најкасније у року од 24 часа и у том року одлучи да ли ће лице лишено слободе пустити на слободу или ће поставити
образложени приједлог за одређивање притвора …" Release is ordered only when the police miss their time (st. 4), so within
the two times the holding is allowed. The judge's 24 hours (st. 6) are left out, which only shortens what is allowed. -/
def policeAndProsecutorMayHold : Norm Situation Conduct :=
  { source := lawSource "čl. 204 st. 2, 5"
    scope := fun s => s.suspected = true ∧ s.groundOfArt197 = true ∧ withoutDelay.Holds s
    deontic := .permission fun s c => c.byPolice ≤ policeLimit s.offence ∧ c.byProsecutor ≤ 24 * hour }

/-- Čl. 15 st. 4: "Pritvor se određuje odlukom suda, a samo izuzetno, pod uslovima određenim zakonom, odlukom drugog
zakonom ovlašćenog organa – najduže do tri dana." The situation type holds only persons held without a court decision, for
all of whom the limit is written. 'Pod uslovima određenim zakonom' leaves the law the conditions, not the longest time. -/
def threeDays : Norm Situation Conduct :=
  { source := constitutionSource "čl. 15 st. 4"
    scope := fun _ => True
    deontic := .duty fun _ c => c.byPolice + c.byProsecutor ≤ 3 * day }

/-- A person suspected of terrorism, who might flee, arrested at ten in the morning. -/
def witness : Situation :=
  { offence := .terrorism, suspected := true, groundOfArt197 := true, arrestMinute := 10 * hour }

/-- The police use 72 hours and the prosecutor 24. -/
def ninetySixHours : Conduct := { byPolice := 72 * hour, byProsecutor := 24 * hour }

theorem permission_applies (h : Determined [withoutDelay] witness) : policeAndProsecutorMayHold.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (by simp)⟩

theorem allowed : ninetySixHours.byPolice ≤ policeLimit witness.offence ∧ ninetySixHours.byProsecutor ≤ 24 * hour := by
  decide

/-- **BIH-3759.** A terrorism suspect is held for 72 hours by the police and 24 by the prosecutor, who then asks a judge for
detention. The law allows it if none of the time was avoidable; by the Constitution holding without a court decision ends after
three days. The law ranks below the Constitution, so its special case does not settle the collision. -/
theorem conflict (h : Determined [withoutDelay] witness) : GenuineConflict policeAndProsecutorMayHold threeDays :=
  ⟨witness, ⟨permission_applies h, Norm.applies_of_no_exceptions rfl trivial, ninetySixHours, allowed,
      show ¬ (ninetySixHours.byPolice + ninetySixHours.byProsecutor ≤ 3 * day) by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails (h : Determined [withoutDelay] witness) :
    Prevails threeDays policeAndProsecutorMayHold witness :=
  (superior_beats_posterior (a := threeDays) (b := policeAndProsecutorMayHold) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (permission_applies h)).2

/-- The longest count of 'tri dana': the day of the arrest is not counted and the third day after it runs to midnight. -/
def threeCalendarDays : Norm Situation Conduct :=
  { threeDays with deontic := .duty fun s c => s.arrestMinute + c.byPolice + c.byProsecutor ≤ 4 * day }

/-- The norms collide on that count too. -/
theorem conflict_with_calendar_days (h : Determined [withoutDelay] witness) :
    GenuineConflict policeAndProsecutorMayHold threeCalendarDays :=
  ⟨witness, ⟨permission_applies h, Norm.applies_of_no_exceptions rfl trivial, ninetySixHours, allowed,
      show ¬ (witness.arrestMinute + ninetySixHours.byPolice + ninetySixHours.byProsecutor ≤ 4 * day) by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Other reading: every body has three days of its own. -/
def threeDaysPerBody : Norm Situation Conduct :=
  { threeDays with deontic := .duty fun _ c => c.byPolice ≤ 3 * day ∧ c.byProsecutor ≤ 3 * day }

/-- Control: nothing collides on that reading. -/
theorem no_conflict_if_counted_per_body : ¬ GenuineConflict policeAndProsecutorMayHold threeDaysPerBody := by
  intro ⟨s, hc, _⟩
  obtain ⟨c, ⟨hp, hq⟩, hn⟩ := hc.2.2
  apply hn
  have hl : policeLimit s.offence ≤ 3 * day := by cases s.offence <;> decide
  exact ⟨Nat.le_trans hp hl, Nat.le_trans hq (by decide)⟩

/-- Other reading: the holding after an arrest is no 'pritvor', so čl. 15 st. 4 does not govern it. -/
def onlyPritvor : Norm Situation Conduct := { threeDays with scope := fun _ => False }

/-- Control: nothing collides on that reading. -/
theorem no_conflict_if_not_pritvor : ¬ GenuineConflict policeAndProsecutorMayHold onlyPritvor :=
  fun ⟨_, hc, _⟩ => hc.2.1.1

/-- Control: for all other offences the two times together stay within three days. -/
theorem no_conflict_without_terrorism (s : Situation) (h : s.offence ≠ .terrorism) :
    ¬ GenuineConflictAt policeAndProsecutorMayHold threeDays s := by
  intro ⟨hc, _⟩
  obtain ⟨c, ⟨hp, hq⟩, hn⟩ := hc.2.2
  apply hn
  have hl : policeLimit s.offence ≤ 48 * hour := by
    cases ho : s.offence
    · exact absurd ho h
    all_goals decide
  exact Nat.le_trans (Nat.add_le_add (Nat.le_trans hp hl) hq) (by decide)

end BihLaw.Findings.Bih3759CrossCheck
