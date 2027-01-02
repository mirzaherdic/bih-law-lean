import BihLaw.Patterns.Numeric

/-!
# BIH-2599: restraint of a resident with an intellectual disability and a severe mental disorder who is about to destroy valuable property: not allowed (čl. 39 st. 2) vs allowed (čl. 42 st. 1)

Formalized in MH-3069. FBiH Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine, Službene novine Federacije BiH 64/22, never amended.

**The text.**
* Čl. 27 st. 1: 'zabranjuje se bilo koji oblik ili akt prisile prema smještenim licima, osim u slučajevima i na način propisan ovim zakonom …'
* Čl. 39 st. 1: the measure is 'privremeno ograničavanje kretanja i djelovanja lica sa smetnjama u intelektualnom razvoju, koje je smješteno u federalnu ustanovu socijalne zaštite'.
* Čl. 39 st. 2: it 'primjenjuje se samo izuzetno ukoliko je to jedino sredstvo kojim se može otkloniti neposredna opasnost koja proizlazi iz ponašanja lica, odnosno visoki stepen rizika
  od fizičkog povređivanja samog lica sa smetnjama u intelektualnom razvoju ili nekog drugog lica'. St. 3, 4: only as far and as long as needed. St. 5: 'tek nakon što se neprisilnim
  mjerama nije otklonila opasnost'. Čl. 40: a psychiatrist decides.
* Čl. 42 st. 1: 'Zabranjena je primjena mjere fizičkog ograničavanja lica s težim duševnim smetnjama …, osim u situacijama kada odgovorno lice procijeni da postoji neposredna opasnost da će
  korisnik svojim ponašanjem ugroziti svoj ili život drugog lica ili otuđiti, uništiti ili teže oštetiti imovinu veće vrijednosti.' St. 2: 'Izuzetna primjena mjere … utvrđena u stavu (1) ovoga
  člana, primijenit će se samo u mjeri i na način koji je neophodan …'
* Čl. 13, 14 and 16 st. 2: the residents include 'lica s kombinovanim smetnjama'. No article says which set governs them.

**Modelling choices.**
* The assessment of the danger under čl. 42 is a fact of the case (the 'odgovorno lice' has made it), so the value of the property is not decided here.
* Everything else čl. 39 and 40 ask is met in the witness (sole means, other measures tried, the psychiatrist's decision): only the kind of danger is in question.
* Čl. 42 st. 1 is read as allowing the measure in the excepted cases: čl. 27 st. 1 lets coercion be used 'u slučajevima i na način propisan ovim zakonom', and čl. 42 st. 2 speaks of the
  measure 'utvrđena u stavu (1)'. An inference; the other reading, a limit that only leaves the case unforbidden, is `no_conflict_if_only_a_limit`.
* 'Neposredna opasnost …, odnosno visoki stepen rizika od fizičkog povređivanja' is read as one condition, the second part saying what the danger is. Čl. 39 names no property, while čl. 42
  of the same law does. Read as two alternatives, it covers the witness too: `no_collision_if_any_danger_suffices`.
-/

namespace BihLaw.Findings.Bih2599

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 64/22", article }

/-- The risk of physical injury to the resident or another person. -/
inductive Risk where
  | none
  | some
  | high
  deriving DecidableEq, Repr

/-- A resident of a federal institution of social protection, at the moment the staff must act. -/
structure Case where
  /-- 'lice sa smetnjama u intelektualnom razvoju' -/
  intellectualDisability : Bool
  /-- 'lice s težim duševnim smetnjama' -/
  severeMentalDisorder : Bool
  injuryRisk : Risk
  /-- the 'odgovorno lice' has assessed an immediate danger to the life of the resident or another -/
  assessedDangerToLife : Bool
  /-- the 'odgovorno lice' has assessed an immediate danger that the resident will take, destroy or gravely damage property of greater value -/
  assessedDangerToProperty : Bool
  /-- restraint is the only means against the danger (čl. 39 st. 2) -/
  soleMeans : Bool
  /-- measures without coercion have been tried and failed (čl. 39 st. 5) -/
  otherMeasuresFailed : Bool
  /-- the psychiatrist has decided on it (čl. 40) -/
  psychiatristDecided : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | noRestraint
  /-- restraint only as far and as long as needed (čl. 39 st. 3 and 4, čl. 42 st. 2) -/
  | neededRestraint
  | excessiveRestraint
  deriving DecidableEq, Repr

/-- What čl. 39 and 40 ask of a restraint besides the danger. -/
def OtherConditions (s : Case) : Prop := s.soleMeans = true ∧ s.otherMeasuresFailed = true ∧ s.psychiatristDecided = true

/-- Čl. 39 st. 2 (quoted above). Scope: a resident with an intellectual disability. A restraint complies only against a high risk of injury, with the other conditions met. -/
def onlyAgainstInjury : Norm Case Conduct :=
  { source := law "čl. 39 st. 2"
    enacted := 20220820
    scope := fun s => s.intellectualDisability = true
    deontic := .duty fun s c => c = .noRestraint ∨ (c = .neededRestraint ∧ s.injuryRisk = .high ∧ OtherConditions s) }

/-- The excepted cases of čl. 42 st. 1. -/
def ExceptedByCl42 (s : Case) : Prop :=
  s.severeMentalDisorder = true ∧ (s.assessedDangerToLife = true ∨ s.assessedDangerToProperty = true)

/-- Čl. 42 st. 1 and 2 (quoted above). Scope: a resident with a severe mental disorder and a danger to life or valuable property, as assessed. Allowed: the needed restraint. -/
def alsoForProperty : Norm Case Conduct :=
  { source := law "čl. 42 st. 1"
    enacted := 20220820
    scope := ExceptedByCl42
    deontic := .permission fun _ c => c = .neededRestraint }

/-- A resident with both disorders, alone in a room, is about to destroy costly medical equipment; nobody can be hurt. -/
def resident : Case :=
  { intellectualDisability := true, severeMentalDisorder := true, injuryRisk := .none, assessedDangerToLife := false, assessedDangerToProperty := true
    soleMeans := true, otherMeasuresFailed := true, psychiatristDecided := true }

theorem collides : Collide alsoForProperty onlyAgainstInjury resident :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .neededRestraint, rfl, by
    rintro (h | ⟨_, h, _⟩) <;> cases h⟩

/-- **BIH-2599.** The resident above has an intellectual disability (čl. 39) and a severe mental disorder (čl. 42), and the responsible person has assessed a danger to valuable property only.
Čl. 42 allows the needed restraint, čl. 39 does not. One law, one date; the two groups of residents cross (each has members the other lacks), and no clause orders the two sets. -/
theorem conflict : GenuineConflict alsoForProperty onlyAgainstInjury :=
  genuine_of_one_act collides rfl
    (t₁ := { resident with intellectualDisability := false }) (t₂ := { resident with severeMentalDisorder := false })
    ⟨rfl, Or.inr rfl⟩ (by simp [onlyAgainstInjury]) rfl (by simp [alsoForProperty, ExceptedByCl42])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 39 st. 2 with 'odnosno' as 'or': any immediate danger from the resident's conduct is enough. -/
def againstAnyDanger : Norm Case Conduct :=
  { onlyAgainstInjury with
    deontic := .duty fun s c => c = .noRestraint ∨
      (c = .neededRestraint ∧ (s.injuryRisk = .high ∨ s.assessedDangerToLife = true ∨ s.assessedDangerToProperty = true) ∧ OtherConditions s) }

/-- Control: on that reading nothing collides in the witness. -/
theorem no_collision_if_any_danger_suffices : ¬ Collide alsoForProperty againstAnyDanger resident := by
  rintro ⟨_, _, c, hc, hn⟩
  exact hn (Or.inr ⟨hc, Or.inr (Or.inr rfl), rfl, rfl, rfl⟩)

/-- Čl. 42 st. 1 only as a ban that stops short of the excepted cases, without allowing anything there. -/
def banOutsideExceptions : Norm Case Conduct :=
  { alsoForProperty with
    scope := fun s => s.severeMentalDisorder = true
    deontic := .duty fun s c => c = .noRestraint ∨ (c = .neededRestraint ∧ ExceptedByCl42 s) }

/-- Control: two limits on one measure never collide, since using no restraint keeps both. -/
theorem no_conflict_if_only_a_limit : ¬ GenuineConflict banOutsideExceptions onlyAgainstInjury :=
  fun ⟨_, h⟩ => h.1.2.2 .noRestraint ⟨Or.inl rfl, Or.inl rfl⟩

end BihLaw.Findings.Bih2599
