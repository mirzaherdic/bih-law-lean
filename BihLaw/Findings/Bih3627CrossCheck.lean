import BihLaw.Defeasible

/-!
# BIH-3627, cross-check (MH-2719)

Krivični zakon Brčko distrikta BiH (19/20 consolidated, 3/24, 14/24): a lewd act without consent on a child under čl. 205
st. 1 (with čl. 200 st. 1) and under čl. 207e st. 3 (child of 15 to 17) or čl. 207d st. 6 (child under 15). Written from
the articles only, before the first formalization was opened. Sentences in months.
-/

namespace BihLaw.Findings.Bih3627CrossCheck

/-- One intended lewd act ('bludna radnja') of one person on another. -/
structure Case where
  /-- Age of the victim in full years. Čl. 2 st. 13: 'Dijete je lice koje nije navršilo 18 godina života.' -/
  age : Nat
  /-- The victim consented: 'ako je lice svojom voljom odlučilo … i bilo je sposobno donijeti i izraziti takvu odluku'
  (čl. 200 st. 5). -/
  consent : Bool
  /-- Another case of čl. 200 (force or threat), 201 (a helpless person), 202 (abuse of position) or 203 (coercion). -/
  otherCase : Bool
  /-- Intercourse or an equal sexual act was at least attempted. -/
  intercourseAttempted : Bool
  /-- The offender is a relative, step-parent, guardian, teacher, doctor, cleric or other person to whom the child is
  entrusted for care, teaching or upbringing (čl. 207e st. 1, 207d st. 2). -/
  entrusted : Bool
  /-- The offender used the child's 'psihičku nezrelost ili lakomislenost ili stanje nemoći' (čl. 207e st. 2). -/
  weaknessUsed : Bool
  /-- A circumstance of čl. 207d st. 3 (force, threat, helplessness, cruelty, several persons, grave injury). -/
  graver207d : Bool
  /-- Avoidable mistake about the child's age (čl. 207d st. 8). -/
  mistakenAge : Bool
  /-- The ages of the two differ by at most three years (čl. 207d st. 9). -/
  closeInAge : Bool

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24",
    article := article }

/-- Čl. 205 st. 1: 'Ko u slučajevima iz člana 200 (Silovanje), 201 …, 202 … i 203 … ovoga zakona, kad nije učinjen ni
pokušaj tog krivičnog djela, počini samo bludnu radnju, kaznit će se kaznom zatvora od tri mjeseca do tri godine.' The
case of čl. 200 st. 1 is 's drugim licem bez njegovog pristanka', whatever the other's age. -/
def lewdAct : Norm Case Nat where
  source := src "čl. 205 st. 1"
  scope s := (s.consent = false ∨ s.otherCase = true) ∧ s.intercourseAttempted = false
  deontic := .duty fun _ months => 3 ≤ months ∧ months ≤ 36

/-- Čl. 207e st. 3: 'Ko pod uslovima iz stavova 1 i 2 ovog člana učini bludnu radnju, kaznit će se kaznom zatvora od šest
mjeseci do pet godina.' St. 1: the child 'koje je navršilo 15 godina' entrusted to the offender; st. 2: 'i ko … s
djetetom starijim od 15 godina, iskoristivši njegovu psihičku nezrelost …'. The two paragraphs name different offenders,
so either suffices. Consent plays no part. -/
def olderChild : Norm Case Nat where
  source := src "čl. 207e st. 3"
  scope s := 15 ≤ s.age ∧ s.age < 18 ∧ (s.entrusted = true ∨ s.weaknessUsed = true)
  deontic := .permission fun _ months => 6 ≤ months ∧ months ≤ 60

/-- Čl. 207d st. 7: the lewd act 'pod uslovima iz stavova 2, 3 i 4' has its own band, one to eight years. -/
def graverForm : Exception Case where
  source := src "čl. 207d st. 7"
  holds s := s.entrusted = true ∨ s.graver207d = true

/-- Čl. 207d st. 8: an avoidable mistake about the age has its own band. -/
def mistake : Exception Case where
  source := src "čl. 207d st. 8"
  holds s := s.mistakenAge = true

/-- Čl. 207d st. 9: 'Neće se kazniti učinilac za djelo iz stavova 1 i 6 ovoga člana ako razlika u dobi … nije veća od tri
godine.' -/
def closeAges : Exception Case where
  source := src "čl. 207d st. 9"
  holds s := s.closeInAge = true

/-- Čl. 207d st. 6: 'Ko nad djetetom mlađim od 15 godina učini bludnu radnju …, kaznit će se kaznom zatvora od šest
mjeseci do pet godina.' Consent plays no part. -/
def youngerChild : Norm Case Nat where
  source := src "čl. 207d st. 6"
  scope s := s.age < 15
  exceptions := [graverForm, mistake, closeAges]
  deontic := .permission fun _ months => 6 ≤ months ∧ months ≤ 60

/-- A teacher touches a pupil of 16 entrusted to them, without the pupil's consent and without attempting more. -/
def pupil : Case :=
  { age := 16, consent := false, otherCase := false, intercourseAttempted := false, entrusted := true,
    weaknessUsed := false, graver207d := false, mistakenAge := false, closeInAge := false }

/-- The same with the pupil's consent: čl. 207e st. 3 alone. -/
def consenting : Case := { pupil with consent := true }

/-- The same act on an adult without consent: čl. 205 st. 1 alone. -/
def adult : Case := { pupil with age := 30 }

/-- An adult stranger does such an act on a child of 12, without consent, force or any other graver circumstance. -/
def child12 : Case := { pupil with age := 12, entrusted := false }

theorem unsettled_older : ¬ Settled olderChild lewdAct ∧ ¬ Settled lewdAct olderChild := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    have := h.1 consenting (by simp [olderChild, consenting, pupil])
    simp [lewdAct, consenting, pupil] at this
  · intro h
    have := h.1 adult (by simp [lewdAct, adult, pupil])
    simp [olderChild, adult] at this

theorem unsettled_younger : ¬ Settled youngerChild lewdAct ∧ ¬ Settled lewdAct youngerChild := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    have := h.1 { child12 with consent := true } (by simp [youngerChild, child12])
    simp [lewdAct, child12, pupil] at this
  · intro h
    have := h.1 adult (by simp [lewdAct, adult, pupil])
    simp [youngerChild, adult] at this

/-- A teacher commits a lewd act on a pupil of 16 entrusted to them, without consent: a case of čl. 200 st. 1 with only a
lewd act (čl. 205 st. 1) and of čl. 207e st. 3 with st. 1. Four years of prison are within the second band and above the
ceiling of the first; mitigation (čl. 50, 51) lowers floors only. -/
theorem conflict : GenuineConflict olderChild lewdAct := by
  refine ⟨pupil, ⟨?_, ?_, 48, ?_, ?_⟩, unsettled_older⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [olderChild, pupil])
  · exact Norm.applies_of_no_exceptions rfl (by simp [lewdAct, pupil])
  · simp
  · simp

/-- The same with a child of 12 and čl. 207d st. 6. Added after the comparison with the first module: the conditions cross
here only if a child under 15 can agree in fact (čl. 200 st. 5); if none can, čl. 207d st. 6 is the narrower rule and
prevails. The finding rests on `conflict`. -/
theorem conflict_younger : GenuineConflict youngerChild lewdAct := by
  refine ⟨child12, ⟨?_, ?_, 48, ?_, ?_⟩, unsettled_younger⟩
  · simp [Norm.applies, youngerChild, graverForm, mistake, closeAges, child12, pupil]
  · exact Norm.applies_of_no_exceptions rfl (by simp [lewdAct, child12, pupil])
  · simp
  · simp

/-! ## Controls -/

/-- If čl. 205 left every child to chapter XIXa, nothing would collide. Law 14/24 took the paragraph on lewd acts on
children out of čl. 205, but left its reference to čl. 200, whose st. 3 names the 'dijete starije od 15 godina'. -/
theorem no_collision_if_205_adults_only (s : Case) :
    ¬ Collide olderChild { lewdAct with scope := fun s => lewdAct.scope s ∧ 18 ≤ s.age } s ∧
    ¬ Collide youngerChild { lewdAct with scope := fun s => lewdAct.scope s ∧ 18 ≤ s.age } s := by
  constructor
  · intro ⟨ha, hb, _⟩
    have h1 := ha.1.2.1
    have h2 := hb.1.2
    omega
  · intro ⟨ha, hb, _⟩
    have h1 : s.age < 15 := ha.1
    have h2 := hb.1.2
    omega

/-- If the one act were two offences (čl. 54 st. 1), each band would bound its own sentence, and both can be kept:
`c.1` for čl. 205 st. 1, `c.2` for čl. 207e st. 3. Here the act, the child and the harm are the same, so one offence is
described twice. -/
theorem no_collision_if_two :
    ∃ c : Nat × Nat, (3 ≤ c.1 ∧ c.1 ≤ 36) ∧ (6 ≤ c.2 ∧ c.2 ≤ 60) := ⟨(12, 48), by decide⟩

end BihLaw.Findings.Bih3627CrossCheck
