import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0281 (rejected): vacancy in a public secondary school that the Ministry's list of surplus staff cannot fill: advertised by public competition (Zakon o srednjem obrazovanju čl. 126 st. 6) vs by an internal notice first, and by public competition if that does not fill it (čl. 127 st. 5, 9)

Rejected in MH-646.

Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25, original), čl. 126 st. 2–3: a vacancy in a
school that is a public institution is first filled from the 'jedinstvene rang-liste uposlenika za čijim radom je
potpuno ili djelimično prestala potreba … koja se vodi u Ministarstvu'. st. 6: 'Ukoliko se popunjavanje upražnjenog
radnog mjesta u skladu sa stavom (2) ovog člana ne može realizirati, upražnjeno mjesto oglašava se putem javnog
konkursa nakon prethodno pribavljene saglasnosti Ministarstva za raspisivanje javnog konkursa.' čl. 127 st. 4: a public
secondary school must first take over a person from the same Ministry list; st. 5: 'Ukoliko se popunjavanje
upražnjenog radnog mjesta u skladu sa stavom (4) ovog člana ne može realizirati, upražnjeno mjesto se oglašava putem
internog oglasa za prijem u radni odnos, uz saglasnost Ministarstva, koji se oglašava na stranici Ministarstva.' st. 6:
permanent staff of the canton's primary and secondary schools who meet the conditions may apply; st. 7: open at least
seven days; st. 9: 'Ukoliko se upražnjeno radno mjesto u školi ne popuni internim oglasom, radno mjesto se popunjava
putem javnog konkursa.'

**Why it is no defect.** Both provisions are duties to advertise the vacancy in a certain way after the list fails;
neither sets a time limit, and neither obliges the school to hire an applicant to the internal notice. čl. 127 st. 9
is conditional ('Ukoliko se … ne popuni internim oglasom'): it says what follows when the notice does not fill the
post, not that an eligible applicant must be taken. A school that advertises the internal notice (čl. 127 st. 5),
does not fill the post from it, and then advertises the public competition (čl. 127 st. 9, and so čl. 126 st. 6) meets
both, in every case (`no_collision`, `not_genuine`). The internal applicants may answer the public competition too.

**The other reading.** If čl. 127 obliged the school to hire an eligible internal applicant, the public competition
čl. 126 st. 6 requires would never come for that post, and the two would collide (`collide_on_hiring_duty_reading`).
The text has no such duty ('dužna je' appears in čl. 127 st. 4, for the list, and not for the internal notice), so the
reading is not taken.
-/

namespace BihLaw.Findings.Bih0281

/-- A vacancy in a public secondary school in the canton. -/
structure Vacancy where
  /-- It cannot be filled from the Ministry's list of surplus staff (čl. 126 st. 2–3, čl. 127 st. 4). -/
  listFails : Bool
  /-- A permanent employee of a school in the canton who meets the conditions answers the internal notice. -/
  eligibleInternalApplicant : Bool
  deriving Repr

/-- How the school proceeds. -/
structure Procedure where
  /-- It advertises an internal notice (čl. 127 st. 5). -/
  internalNotice : Bool
  /-- It fills the post from the internal notice. -/
  filledInternally : Bool
  /-- It advertises a public competition for the post (čl. 126 st. 6, čl. 127 st. 9). -/
  publicCompetition : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25",
    article := article }

/-- čl. 126 st. 6: 'Ukoliko se popunjavanje upražnjenog radnog mjesta u skladu sa stavom (2) ovog člana ne može realizirati,
upražnjeno mjesto oglašava se putem javnog konkursa …'

Conditions encoded: the list cannot fill the vacancy. Compliant: the post is advertised by public competition (and so
was not filled before it). -/
def publicCompetition : Norm Vacancy Procedure :=
  { source := lawSource "čl. 126 st. 6"
    scope := fun v => v.listFails = true
    deontic := .duty fun _ p => p.publicCompetition = true ∧ p.filledInternally = false }

/-- čl. 127 st. 5 and 9: 'upražnjeno mjesto se oglašava putem internog oglasa …'; 'Ukoliko se upražnjeno radno mjesto u
školi ne popuni internim oglasom, radno mjesto se popunjava putem javnog konkursa.'

Conditions encoded: the list cannot fill the vacancy. Compliant: an internal notice is advertised; a post filled from it
gets no public competition; a post it does not fill gets one. -/
def internalFirst : Norm Vacancy Procedure :=
  { source := lawSource "čl. 127 st. 5"
    scope := fun v => v.listFails = true
    deontic := .duty fun _ p => p.internalNotice = true ∧
      (p.filledInternally = true → p.publicCompetition = false) ∧
      (p.filledInternally = false → p.publicCompetition = true) }

/-- Internal notice, the post not filled from it, then the public competition. -/
def bothSteps : Procedure := { internalNotice := true, filledInternally := false, publicCompetition := true }

/-- In every case `bothSteps` meets both duties, so the two never collide. -/
theorem no_collision (v : Vacancy) : ¬ Collide publicCompetition internalFirst v :=
  fun ⟨_, _, h⟩ => h bothSteps ⟨⟨rfl, rfl⟩, ⟨rfl, fun h => Bool.noConfusion h, fun _ => rfl⟩⟩

/-- No genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict publicCompetition internalFirst :=
  fun ⟨v, h, _⟩ => no_collision v h

/-- The reading not taken: a duty to fill the post from the internal notice when an eligible employee applies (no such
words in čl. 127). -/
def hireInternalReading : Norm Vacancy Procedure :=
  { source := lawSource "čl. 127 st. 5"
    scope := fun v => v.listFails = true ∧ v.eligibleInternalApplicant = true
    deontic := .duty fun _ p => p.internalNotice = true ∧ p.filledInternally = true }

/-- On that reading, with an eligible internal applicant, the duties collide. -/
theorem collide_on_hiring_duty_reading :
    Collide publicCompetition hireInternalReading { listFails := true, eligibleInternalApplicant := true } :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun p ⟨⟨_, h1⟩, ⟨_, h2⟩⟩ => by rw [h1] at h2; exact Bool.noConfusion h2⟩

end BihLaw.Findings.Bih0281
