import BihLaw.Defeasible

/-!
# BIH-3909, blind cross-check (MH-2605)

Independent second formalization, from the claim and the corpus text only. A limited company in Republika Srpska raises its capital from
its own reserves by a decision taken outside the annual meeting. The conduct judged is when the company reports the change and applies
for its registration.
-/

namespace BihLaw.Findings.Bih3909CrossCheck

/-- What changes in the registered company. -/
inductive Change where
  /-- capital raised from the company's own means: reserves turned into capital (čl. 108 st. 1) -/
  | increaseFromOwnMeans
  | decrease
  /-- capital raised by new contributions -/
  | increaseByContributions
  /-- another registered datum important for legal transactions (seat, name, person authorised to act, …) -/
  | otherImportantDatum
  /-- a fact the register does not hold -/
  | notRegistered
  deriving DecidableEq

structure Situation where
  /-- the registered entity is a limited company ('друштво са ограниченом одговорношћу') -/
  limitedCompany : Bool
  change : Change
  /-- the day the decision on the change became final (čl. 72 st. 1, second sentence) -/
  changed : Nat
  /-- the days on which annual meetings of the members are held -/
  annualMeetings : List Nat

/-- What the company does, on complete papers. -/
structure Conduct where
  /-- the day it reports the change to the court through the Agency -/
  reported : Nat
  /-- the day of the application that leads to the entry -/
  applied : Nat
  /-- days the court takes: 'Nadležni registarski sud je dužan, u roku od dva dana od dana prijema prijave, … donijeti odluku o upisu'
  (Zakon o registraciji čl. 10) -/
  courtDays : Fin 3

def Conduct.entered (c : Conduct) : Nat := c.applied + c.courtDays.val

/-- RS law on companies, čl. 108 st. 6: 'Регистрација повећања из средстава друштва и смањења основног капитала друштва са ограниченом
одговорношћу врши се једном годишње и то у року од 30 дана од дана одржавања годишње скупштине чланова друштва.'
The paragraph has stood unchanged but for its number since 127/08 (31 December 2008, in force on the eighth day, čl. 446). -/
def onlyAfterAnnualMeeting : Norm Situation Conduct where
  source :=
    { jurisdiction := .rs, rank := .law
      act := "Закон о привредним друштвима"
      gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25"
      article := "čl. 108 st. 6" }
  enacted := 20090108
  scope s := s.limitedCompany = true ∧ (s.change = .increaseFromOwnMeans ∨ s.change = .decrease)
  deontic := .duty fun s c => ∃ m ∈ s.annualMeetings, m ≤ c.entered ∧ c.entered ≤ m + 30

/-- RS law on registration, čl. 72 st. 1: 'Registrovani poslovni subjekt putem Agencije prijavljuje nadležnom registarskom sudu sve izmjene
podataka od značaja za pravni promet u roku od 30 dana od dana nastanka tih promjena. Smatra se da je izmjena nastala danom pravosnažnosti
odluke o izmjeni.'
The capital is a registered datum (čl. 22 k), l); čl. 49 on the papers for its increase and decrease). A change is reported by the
application that starts the registration (čl. 6 st. 1). In force since 1 December 2013 (čl. 91), not amended. -/
def within30DaysOfChange : Norm Situation Conduct where
  source :=
    { jurisdiction := .rs, rank := .law
      act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj"
      gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26"
      article := "čl. 72 st. 1" }
  enacted := 20131201
  scope s := s.change ≠ .notRegistered
  deontic := .duty fun s c => s.changed ≤ c.reported ∧ c.reported ≤ s.changed + 30 ∧ c.applied = c.reported

/-- Annual meetings on 15 April of two years (days 105 and 470 from 1 January of the first); an extraordinary meeting turns reserves into
capital, and the decision is final on day 270, at the end of September. -/
def witness : Situation :=
  { limitedCompany := true, change := .increaseFromOwnMeans, changed := 270, annualMeetings := [105, 470] }

/-- The rule on capital is narrower. -/
theorem specialis : PrevailsBy .specialis onlyAfterAnnualMeeting within30DaysOfChange := by
  refine ⟨rfl, rfl, ?_, { witness with change := .otherImportantDatum }, by simp [within30DaysOfChange], by simp [onlyAfterAnnualMeeting]⟩
  intro t h
  rcases h.2 with h | h <;> simp [within30DaysOfChange, h]

/-- The law on registration is later. -/
theorem posterior : PrevailsBy .posterior within30DaysOfChange onlyAfterAnnualMeeting := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [within30DaysOfChange, onlyAfterAnnualMeeting]

/-- The company must report by day 300, and an application of that time is decided by day 302. The register takes such a change only on
days 105 to 135 and 470 to 500. The earlier rule is the special one, the later the general one, so neither gives way. -/
theorem conflict : GenuineConflict onlyAfterAnnualMeeting within30DaysOfChange := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (by simp [within30DaysOfChange, witness]),
    ?_⟩, unsettled_specialis_posterior specialis posterior⟩
  intro c ⟨⟨m, hm, h1, h2⟩, h3, h4, h5⟩
  have hc := c.courtDays.isLt
  simp only [witness, List.mem_cons, List.not_mem_nil, or_false] at hm h3 h4
  simp only [Conduct.entered] at h1 h2
  rcases hm with rfl | rfl <;> omega

/-! ## The other readings and controls -/

/-- Control: a decision final on the day of the annual meeting can be reported and registered in time under both. -/
theorem no_collision_at_annual_meeting (s : Situation) (h : s.changed ∈ s.annualMeetings) :
    ¬ Collide onlyAfterAnnualMeeting within30DaysOfChange s := by
  intro hc
  refine hc.2.2 ⟨s.changed, s.changed, 0⟩ ⟨⟨s.changed, h, ?_, ?_⟩, ?_, ?_, rfl⟩ <;> simp [Conduct.entered]

/-- Čl. 72 st. 1 met by any report, also one the court must refuse, with a second application for the entry later. -/
def anyReport : Norm Situation Conduct :=
  { within30DaysOfChange with deontic := .duty fun s c => s.changed ≤ c.reported ∧ c.reported ≤ s.changed + 30 }

/-- Control: on that reading nothing collides. The law knows no report apart from the application for registration (čl. 2 j), 6 st. 1), and an
application against a special law is refused (čl. 11 st. 3 a), 13 st. 3), so the report would serve nothing: an inference. -/
theorem no_collision_if_any_report : ¬ Collide onlyAfterAnnualMeeting anyReport witness := by
  intro h
  refine h.2.2 ⟨270, 470, 0⟩ ⟨⟨470, ?_, ?_, ?_⟩, ?_, ?_⟩ <;> simp [witness, Conduct.entered]

/-- Čl. 9 of the law on companies: 'Регистрација података о привредном друштву и објављивање регистрације врши се у складу са законом којим се
уређује регистрација пословних субјеката.' Read as giving way to that law on time limits too. -/
def referredToRegistrationLaw : Norm Situation Conduct :=
  { onlyAfterAnnualMeeting with yields := fun src => src.act = "Zakon o registraciji poslovnih subjekata u Republici Srpskoj" }

/-- Control: on that reading čl. 108 st. 6 gives way by an express clause, and only *lex specialis* points back. So it is not settled either:
the rules point in opposite directions. -/
theorem unsettled_even_if_referred :
    ¬ Settled referredToRegistrationLaw within30DaysOfChange ∧ ¬ Settled within30DaysOfChange referredToRegistrationLaw :=
  ⟨fun h => h.2 .express (Or.inl rfl), fun h => h.2 .specialis specialis⟩

/-- Čl. 9 as an exception of čl. 108 st. 6 for whatever the registration law lays down a time for. -/
def exceptedByReference : Norm Situation Conduct :=
  { onlyAfterAnnualMeeting with
    exceptions := [{ source := { onlyAfterAnnualMeeting.source with article := "čl. 9" }, holds := fun s => s.change ≠ .notRegistered }] }

/-- Control: then čl. 108 st. 6 would never apply, so čl. 9 is not read so. -/
theorem reference_would_empty_rule (s : Situation) : ¬ exceptedByReference.applies s := by
  intro ⟨⟨_, h⟩, he⟩
  refine he _ (List.mem_singleton.mpr rfl) ?_
  rcases h with h | h <;> simp [h]

end BihLaw.Findings.Bih3909CrossCheck
