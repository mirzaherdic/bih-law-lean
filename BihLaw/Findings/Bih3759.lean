import BihLaw.Findings.Bih3756

/-!
# BIH-3759: a terrorism suspect held for up to 96 hours before a request to a judge (RS Zakon o krivičnom postupku čl. 204 st. 2, 5) vs at most three days without a court decision (Ustav Republike Srpske čl. 15 st. 4)

Formalized in MH-2479.

**The code**, čl. 204: st. 1 the police may deprive a person of liberty on grounds for suspicion and a ground of čl. 197, and bring them to the prosecutor within 24 hours. St. 2 'Изузетно …, када је ријеч о кривичним дјелима за која се може изрећи казна
доживотног затвора, лице се мора спровести тужиоцу најкасније у року од 48 часова, а када је ријеч о кривичним дјелима тероризма, у року од 72 часа.' St. 4: a person not brought in time is released. St. 5 'Тужилац је дужан да лице лишено слободе
испита без одгађања, а најкасније у року од 24 часа и у том року одлучи да ли ће лице лишено слободе пустити на слободу или ће поставити образложени приједлог за одређивање притвора'. St. 6 gives the judge 24 hours more, not counted here.

**The Constitution**, čl. 15 st. 4: 'Pritvor se određuje odlukom suda, a samo izuzetno, pod uslovima određenim zakonom, odlukom drugog zakonom ovlašćenog organa – najduže do tri dana.'

**Readings** (`Reading`):
* `.hours`: three days are 72 hours from the deprivation of liberty, the theorem's reading.
* `.calendarDays`: the day of the arrest is not counted and the third day runs to midnight, so 96 hours less the hour of the arrest. The witness passes that limit too (`conflict_calendar_days`).
* `.fromProsecutor`: the days run from the bringing to the prosecutor. Nothing collides (`no_collision_if_from_prosecutor`). Not taken: the text knows 'drugi … organ' and one period, and names no start other than the detention.
* `.courtMeasure`: 'pritvor' means only what the code calls so, the court's measure, and the code's 'лишење слободе и задржавање' falls outside. Nothing collides (`no_collision_if_court_measure`). This is the main objection. Not taken: st. 4 speaks
  precisely of 'pritvor' by the decision of a body that is no court, and the code gives no such body any 'притвор' (čl. 196 st. 2, 199 st. 1), so the words would have no object; a constitution's term is not narrowed by a later law's.

For the other offences the periods stay within 72 hours (`others_within_limit`).
-/

namespace BihLaw.Findings.Bih3759

open Bih3756 (zkpSource ustavSource unsettled prevails)

inductive Offence where
  | ordinary
  /-- life imprisonment may be imposed -/
  | life
  | terrorism
  deriving Repr, DecidableEq

/-- The hours within which the police bring the person to the prosecutor (čl. 204 st. 1, 2). -/
def Offence.policeHours : Offence → Nat
  | .ordinary => 24
  | .life => 48
  | .terrorism => 72

structure Case where
  offence : Offence
  /-- grounds for suspicion and a ground of čl. 197 (čl. 204 st. 1) -/
  grounds : Bool
  /-- full hours from the deprivation of liberty to the bringing to the prosecutor -/
  broughtAfter : Nat
  /-- the hour of the day at which liberty was taken (0 to 23) -/
  hourOfDay : Nat
  deriving Repr

/-- For how many hours from the deprivation of liberty the person is held without a court decision. -/
abbrev Held := Nat

inductive Reading where
  | hours
  | calendarDays
  | fromProsecutor
  | courtMeasure
  deriving Repr, DecidableEq

/-- Whether a holding without a court decision respects 'najduže do tri dana'. -/
def Reading.within : Reading → Case → Held → Prop
  | .hours, _, c => c ≤ 72
  | .calendarDays, s, c => c + s.hourOfDay ≤ 96
  | .fromProsecutor, s, c => c ≤ s.broughtAfter + 72
  | .courtMeasure, _, _ => True

/-- ZKP čl. 204 st. 1, 2, 4 and 5 (quoted above): grounds, and the person was brought to the prosecutor in time. Allowed: to hold them until the prosecutor's 24 hours have run. -/
def mayHold : Norm Case Held :=
  { source := zkpSource "čl. 204 st. 2, st. 5"
    scope := fun s => s.grounds = true ∧ s.broughtAfter ≤ s.offence.policeHours
    deontic := .permission fun s c => c ≤ s.broughtAfter + 24 }

/-- Constitution čl. 15 st. 4 (quoted above): detention by a body that is no court, as every holding here is. -/
def threeDays (r : Reading) : Norm Case Held :=
  { source := ustavSource "čl. 15 st. 4"
    scope := fun _ => True
    deontic := .duty fun s c => r.within s c }

/-- Terrorism; arrested at 10 in the morning; brought to the prosecutor in the 72nd hour. -/
def witness : Case := ⟨.terrorism, true, 72, 10⟩

theorem law_applies : mayHold.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 72⟩

theorem const_applies (r : Reading) (s : Case) : (threeDays r).applies s := Norm.applies_of_no_exceptions rfl trivial

theorem allowed : (90 : Nat) ≤ witness.broughtAfter + 24 := by decide

/-- The witness in words: a person suspected of terrorism is arrested on Monday at 10, brought to the prosecutor on Thursday at 10 and still held on Friday at 4 in the morning, in the 90th hour, when the prosecutor asks a judge for detention. The code
allows each step. The Constitution lets a body other than a court detain for at most three days. -/
theorem conflict : GenuineConflict mayHold (threeDays .hours) :=
  ⟨witness, ⟨law_applies, const_applies _ _, (90 : Nat), allowed, by show ¬ (90 : Nat) ≤ 72; decide⟩, unsettled rfl rfl id id⟩

/-- The same holding passes the limit when the day of the arrest is not counted. -/
theorem conflict_calendar_days : GenuineConflict mayHold (threeDays .calendarDays) :=
  ⟨witness, ⟨law_applies, const_applies _ _, (90 : Nat), allowed, by show ¬ (90 : Nat) + 10 ≤ 96; decide⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails : Prevails (threeDays .hours) mayHold witness :=
  prevails rfl rfl rfl id id (const_applies _ _) law_applies

/-! ## Controls -/

/-- For every other offence the hours of the police and the prosecutor stay within three days. -/
theorem others_within_limit (s : Case) (h : s.offence ≠ .terrorism) : ¬ Collide mayHold (threeDays .hours) s := by
  rintro ⟨⟨⟨_, hb⟩, _⟩, _, c, hc, hn⟩
  have hp : s.offence.policeHours ≤ 48 := by
    cases ho : s.offence with
    | ordinary => decide
    | life => decide
    | terrorism => exact absurd ho h
  have hc' : c ≤ s.broughtAfter + 24 := hc
  exact hn (Nat.le_trans hc' (Nat.add_le_add_right (Nat.le_trans hb hp) 24))

/-- If the days run from the bringing to the prosecutor, nothing collides. -/
theorem no_collision_if_from_prosecutor (s : Case) : ¬ Collide mayHold (threeDays .fromProsecutor) s := by
  rintro ⟨_, _, c, hc, hn⟩
  have hc' : c ≤ s.broughtAfter + 24 := hc
  exact hn (Nat.le_trans hc' (Nat.add_le_add_left (by decide) _))

/-- If 'pritvor' means only the court's measure, nothing collides. -/
theorem no_collision_if_court_measure (s : Case) : ¬ Collide mayHold (threeDays .courtMeasure) s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn trivial

end BihLaw.Findings.Bih3759
