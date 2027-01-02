import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3247: probation of an SBK police officer absent through illness: prolonged by the days of absence (KU čl. 13) vs 12 months in all (ZPS čl. 63 st. 1)

Formalized in MH-2240, on the readings of its twin BIH-2451 (Bosansko-podrinjski kanton).

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog
kantona 7/25; "KU"):
* čl. 13: 'Ako policijski službenik u toku probnog rada mora odsustvovati sa posla zbog bolesti ili drugog opravdanog razloga, trajanje probnog rada će se produžiti za onoliko dana koliko
  je bio opravdano odsutan.'
* čl. 11: 'Provjera radnih i stručnih sposobnosti kao i drugih pitanja koja se odnose na zaposlene na probnom radu vršit će se u skladu sa zakonom i podzakonskim aktima.'

Zakon o policijskim službenicima Kantona Središnja Bosna (Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24; amendments
applied in `corpus/`, not an official consolidation; "ZPS"):
* čl. 63 st. 1: 'Nakon preuzimanju dužnosti policijski službenik je na probnome radu. Probni rad policijskih službenika obuhvača uvođenje u posao i radno razdoblje koje ukupno traje
  12 mjeseci, osim ako nije drugačije određeno ovim zakonom.'
* čl. 63 st. 3: on the assessment the police body confirms the employment, or dismisses the officer ('ne zadovoljava').
* 'Osim ako … ovim zakonom': the law was searched for probation and absence (čl. 49, 63, 70, 89, 101 to 104, 114, 122); no provision prolongs probation. The clause keeps exceptions to the law
  itself, so none is encoded.

Readings the proof rests on.
* 'Ukupno 12 mjeseci' is calendar time from taking up duty. 'Ukupno' leaves no additions, and where the law means time spent at work it says so (čl. 104: 'svakih efektivno provedenih
  12 mjeseci na poslovima i zadacima'). If 'radno razdoblje' meant time actually worked, absence would not run and the texts would agree (`no_collision_if_time_worked`).
* KU čl. 11 has the checking of abilities, and other questions of those on probation, carried out according to the law. It is read as a rule on the check, which the next article, on the
  assessment, continues; how long probation lasts after an absence has an article of its own, which would say nothing if čl. 11 put it behind the law. Read as giving way, čl. 13 is settled for the
  law (`settled_if_yields`). The words 'i drugih pitanja' make this doubt stronger than in the twin.

Priority (`docs/method/conflicts--pay-and-collective-agreements.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law. Its clause for the more favourable right (KU čl. 5 st. 3)
  stands in the lower act and settles nothing against a law.
* ZPS čl. 97: the labour law and agreements apply to police officers 'ako nije drugačije određeno ovim zakonom'. It names the law's rule as the one to apply and leaves the lower rule in the text
  as one that collides. Read as an exception that takes the case out of the agreement, nothing collides (`not_genuine_if_excluded`).

Time: KU applies from 1. 5. 2025 (čl. 80) for one year and 90 days more (čl. 74), to 29. 7. 2026. An officer who took up duty on 2. 5. 2025 and was ill for 60 days ends probation on 1. 5. 2026 by
the law and on 30. 6. 2026 by the agreement: all in that time, so the finding does not rest on the extension in 8/26 (BIH-3249).

Modelling choices.
* Situation: an officer on probation while KU applies, by the days of absence through illness. The 'other justified reason' of čl. 13 is a judgment and is not needed; the witness is ill.
* Conduct: by how many calendar days the probation goes on after its twelfth month.
-/

namespace BihLaw.Findings.Bih3247

open BihLaw BihLaw.Patterns

/-- A police officer on probation, who has taken up duty. -/
structure Officer where
  /-- days of absence 'zbog bolesti' during the probation -/
  sickDays : Nat
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Kantona Središnja Bosna"

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 7/25", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := lawAct,
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

/-- KU čl. 13 (quoted above).

Conditions: on probation (the situation type); absent through illness. Compliant: the probation is prolonged by exactly the days of absence. -/
def agreement : Norm Officer (Qty .calendarDay) :=
  { source := kuSource "čl. 13"
    enacted := 20250501
    scope := fun o => 0 < o.sickDays
    deontic := exactly fun o => days o.sickDays }

/-- ZPS čl. 63 st. 1 (quoted above). Its day of entry into force (12/06) is not in the corpus and no rule needs it: `enacted` is left out.

Conditions: on probation (the situation type). Compliant: it lasts 12 months in all, no day more. -/
def law : Norm Officer (Qty .calendarDay) :=
  { source := zpsSource "čl. 63 st. 1"
    scope := fun _ => True
    deontic := exactly fun _ => days 0 }

def witness : Officer := { sickDays := 60 }

theorem collide_of_absence (o : Officer) (h : 0 < o.sickDays) : Collide agreement law o :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    clash_exactly (Qty.ne_of_val_ne (by show o.sickDays ≠ 0; omega))⟩

/-- An officer is on sick leave for 60 days during the probation: by the law it ends after 12 months in all and the assessment is due, by the agreement it goes on for 60 days more.
The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_absence witness (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of 'radno razdoblje': 12 months of work done, so absence does not run. -/
def lawTimeWorked : Norm Officer (Qty .calendarDay) :=
  { law with deontic := exactly fun o => days o.sickDays }

theorem no_collision_if_time_worked (o : Officer) : ¬ Collide agreement lawTimeWorked o := fun h => h.2.2 _ ⟨rfl, rfl⟩

/-- Control, the other reading of KU čl. 11: čl. 13 gives way to the law on probation. -/
def agreementYields : Norm Officer (Qty .calendarDay) :=
  { agreement with yields := fun src => src.act = lawAct }

theorem settled_if_yields : Settled law agreementYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | posterior => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control, the other reading of ZPS čl. 97: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Officer (Qty .calendarDay) :=
  { agreement with exceptions := [{ source := zpsSource "čl. 97", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih3247
