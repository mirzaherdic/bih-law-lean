import BihLaw.Defeasible

/-!
# BIH-2015, cross-check (MH-1785)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

An organisation lost its licence for expert tasks of safety at work on one of the grounds b) to e) and now meets
all conditions. The law gives the licence to whoever meets them; the rulebook bars the application for 12 months.
-/

namespace BihLaw.Findings.Bih2015CrossCheck

inductive LegalForm where
  /-- 'privredno društvo' -/
  | company
  /-- 'ustanova' -/
  | institution
  | other
  deriving DecidableEq

/-- The grounds of withdrawal, by their letters (law čl. 64 st. 4; rulebook čl. 21 st. 1). -/
inductive Ground where
  /-- a) 'više ne ispunjava uvjete za dobijanje dozvole' -/
  | conditionsLost
  /-- b) 'dozvola izdata na osnovu neistinitih podataka' -/
  | untrueData
  /-- c) the supervision found the tasks not done under the law -/
  | supervision
  /-- d) 'na prijedlog inspekcije rada' -/
  | inspectorate
  /-- e) the obligations to report to the minister were not kept -/
  | reporting
  deriving DecidableEq

/-- An earlier withdrawal: its ground and the full months since the day of the decision. -/
structure Withdrawal where
  ground : Ground
  fullMonthsSince : Nat

/-- An organisation that wants a licence today. -/
structure Applicant where
  form : LegalForm
  /-- rulebook čl. 6: 'sa sjedištem na teritoriji Federacije' -/
  seatInFederation : Bool
  /-- čl. 8 to 12 of the rulebook -/
  staffConditions : Bool
  /-- čl. 13 to 17 of the rulebook -/
  technicalConditions : Bool
  /-- the other conditions for doing the tasks, as the 'odgovarajuća metodologija' of čl. 5 of the rulebook -/
  otherConditions : Bool
  withdrawn : Option Withdrawal

/-- Whether the organisation files an application for a licence now. -/
structure Conduct where
  files : Bool

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article }

def rulebookArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article }

/-- 'ispunjava kadrovske, organizacijske, tehničke i druge uvjete' (law čl. 64 st. 1), as the minister prescribed them
under čl. 66 st. 3. -/
def MeetsConditions (s : Applicant) : Prop :=
  s.seatInFederation = true ∧ s.staffConditions = true ∧ s.technicalConditions = true ∧ s.otherConditions = true

/-- čl. 64 st. 1: 'Privrednom društvu ili ustanovi koja ispunjava kadrovske, organizacijske, tehničke i druge uvjete …
federalni ministar izdaje dozvolu'. Whoever meets the conditions is entitled to the licence, so it may ask for it: the
licence is given by a decision (čl. 65 st. 1) on an application (rulebook čl. 18 st. 1). Neither čl. 64 st. 4 nor
čl. 65 attaches a waiting time to a withdrawal. -/
def licenceForWhoeverQualifies : Norm Applicant Conduct :=
  { source := lawArt "čl. 64 st. 1"
    enacted := 20201107
    scope := fun s => (s.form = .company ∨ s.form = .institution) ∧ MeetsConditions s
    deontic := .permission fun _ c => c.files = true }

/-- čl. 21 st. 3: the licence was withdrawn 'iz razloga navedenih u stavu (1) tač. b) do e)', and less than '12 mjeseci
od dana donošenja rješenja' have passed. -/
def Barred (s : Applicant) : Prop :=
  ∃ w, s.withdrawn = some w ∧ w.ground ≠ .conditionsLost ∧ w.fullMonthsSince < 12

/-- čl. 21 st. 3: 'Organizacija kojoj je dozvola … oduzeta iz razloga navedenih u stavu (1) tač. b) do e) ovog člana, ne
može podnijeti novi zahtjev za izdavanje dozvole u roku od 12 mjeseci od dana donošenja rješenja'. No exception for one
that meets the conditions. -/
def noApplicationForAYear : Norm Applicant Conduct :=
  { source := rulebookArt "čl. 21 st. 3"
    enacted := 20210325
    scope := Barred
    deontic := .duty fun _ c => c.files = false }

/-- A company seated in the Federation lost its licence four months ago because it had not sent the yearly
documentation; it has the staff, the equipment and the method. -/
def lateReporter : Applicant :=
  { form := .company, seatInFederation := true, staffConditions := true, technicalConditions := true,
    otherConditions := true, withdrawn := some ⟨.reporting, 4⟩ }

/-- The law gives this company the licence on its application; the rulebook forbids the application. A bylaw against
the law it executes: not settled. -/
theorem conflict : GenuineConflict licenceForWhoeverQualifies noApplicationForAYear := by
  refine ⟨lateReporter, ⟨?_, ?_, ⟨true⟩, rfl, by simp [noApplicationForAYear]⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨.inl rfl, rfl, rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨_, rfl, by decide, by decide⟩
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- Ground a) carries no bar. -/
theorem no_bar_after_lost_conditions (s : Applicant) (n : Nat) (h : s.withdrawn = some ⟨.conditionsLost, n⟩) :
    ¬ noApplicationForAYear.applies s := by
  rintro ⟨⟨w, hw, hg, _⟩, _⟩
  rw [h] at hw
  cases hw
  exact hg rfl

/-- The other reading: 'i druge uvjete' would include that no licence was withdrawn in the last 12 months. Then
nothing collides. The rulebook does not write the bar so: it stands in the part on procedure, forbids the filing and
not the issue, and is not among the conditions of parts three to five; and čl. 66 st. 3 of the law has the minister
prescribe conditions and 'postupak i način utvrđivanja tih uvjeta', no penalty for an earlier breach. -/
def barAsCondition : Norm Applicant Conduct :=
  { licenceForWhoeverQualifies with scope := fun s => licenceForWhoeverQualifies.scope s ∧ ¬ Barred s }

theorem no_conflict_if_condition : ¬ GenuineConflict barAsCondition noApplicationForAYear :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.1.2 hb.1

end BihLaw.Findings.Bih2015CrossCheck
