import BihLaw.Defeasible

/-!
# BIH-3283: contract of a private practitioner with secondary education to work for a health care institution (FBiH private practice rulebook čl. 5 st. 1 vs Zakon o zdravstvenoj zaštiti čl. 170 st. 1)

Formalized in MH-3120.

Rulebook (104/13, 16/14, 66/15, 1/26; čl. 2, 5 and 57 are the text of 104/13):
* čl. 2 st. 1: private practice by health workers with a faculty degree; st. 2: 'Privatnu praksu iz stava (1) ovog člana mogu obavljati i zdravstveni
  radnici sa završenom srednjom medicinskom školom - smjer medicinska sestra-tehničar svih profila, kao i srednjom zubotehničkom školom …'
* čl. 5 st. 1: 'Zdravstveni radnici kojim je rješenjem Ministarstva odobreno obavljanje privatne prakse mogu obavljati poslove iz svoje struke na
  osnovu posebnog ugovora sa zdravstvenom ustanovom.' Čl. 57 st. 1 says the same of every private practice.

Law (46/10, 75/13):
* čl. 164 st. 1: workers 'više ili srednje stručne spreme mogu obavljati privatnu praksu iz svoje stručne spreme'.
* čl. 170 st. 1: 'Zdravstveni radnici sa visokom stručnom spremom koji obavljaju privatnu praksu mogu u zdravstvenim ustanovama obavljati poslove iz
  svoje struke na osnovu posebnog ugovora sa zdravstvenom ustanovom.' St. 2: 'Uslove za obavljanje poslova iz stava 1. ovog člana uređuje pravilnikom
  federalni ministar.'
* čl. 229 st. 1 tač. 4: a fine for the private practitioner who 'obavlja privatnu praksu, a ne ispunjava uslove predviđene ovim zakonom … (čl. 162.,
  163., 164., 169. i 170. ovog zakona)'.

**The reading of čl. 170 st. 1 (`Reading`).** Taken: only those with higher education (`.exclusive`), read a contrario. The law knows practitioners
without it (čl. 164), so 'sa visokom stručnom spremom' would do nothing otherwise; and čl. 229 treats čl. 170 as a condition that can be broken. On the
other reading (`.enabling`: st. 1 says nothing of the others) nothing collides (`no_collision_if_enabling`).

Modelling choices.
* The contract is no employment and no extra work of an employee (čl. 183 to 185 speak of workers employed in an institution).
* The advertising and checks of rulebook čl. 57 st. 2 to 4 bind the institution and are taken as done.
* St. 2 lets the minister set conditions for the work 'iz stava 1', so for the workers of st. 1: no `yields` clause.
* The nursing law (43/13) čl. 33 leaves private practice to the rules on health care.
-/

namespace BihLaw.Findings.Bih3283

open BihLaw

/-- The worker's education. -/
inductive Education where
  /-- 'srednja stručna sprema' -/
  | secondary
  /-- 'viša stručna sprema' -/
  | higher
  /-- 'visoka stručna sprema', the faculty of health studies included -/
  | university
  deriving DecidableEq, Repr

/-- A health worker who considers a special contract with a health care institution. -/
structure Worker where
  education : Education
  /-- private practice approved by the cantonal ruling (rulebook čl. 61, law čl. 165 and 166) -/
  approvedPrivatePractice : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- work of the worker's own profession in the institution, on a special contract -/
  | workOnSpecialContract
  | noSuchWork
  deriving DecidableEq, Repr

inductive Reading where
  /-- only the workers čl. 170 st. 1 names -/
  | exclusive
  /-- čl. 170 st. 1 leaves the others unregulated -/
  | enabling
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom"
    gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article }

def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Rulebook čl. 5 st. 1 with čl. 2 (quoted above). Conditions: a worker of čl. 2, that is with a faculty degree or a secondary school (čl. 2 does not
name 'viša' education), and an approved private practice. -/
def contractForAll : Norm Worker Conduct :=
  { source := rulebook "čl. 5 st. 1, čl. 2 st. 1 i 2", enacted := 20140107
    scope := fun w => (w.education = .university ∨ w.education = .secondary) ∧ w.approvedPrivatePractice = true
    deontic := .permission fun _ c => c = .workOnSpecialContract }

/-- Law čl. 170 st. 1 (quoted above), for everyone with an approved private practice: work on a special contract needs 'visoka stručna sprema'. -/
def contractHigherOnly (r : Reading) : Norm Worker Conduct :=
  { source := healthLaw "čl. 170 st. 1", enacted := 20100810
    scope := fun w => w.approvedPrivatePractice = true
    deontic := .duty fun w c => c = .workOnSpecialContract → r = .exclusive → w.education = .university }

/-- A nurse-technician with secondary education and an approved private practice. -/
def nurse : Worker := { education := .secondary, approvedPrivatePractice := true }

/-- The nurse signs a special contract with a health centre and nurses patients there. Rulebook čl. 5 st. 1 allows it to every worker whose private
practice is approved, čl. 2 st. 2 counting the nurse among them; law čl. 170 st. 1 keeps such work for practitioners with higher education. A rulebook
against its law: no rule reconciles them. -/
theorem conflict : GenuineConflict contractForAll (contractHigherOnly .exclusive) :=
  ⟨nurse, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .workOnSpecialContract, rfl, fun h => Education.noConfusion (h rfl rfl)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (contractHigherOnly .exclusive) contractForAll nurse :=
  (superior_beats_posterior (a := contractHigherOnly .exclusive) (b := contractForAll) (s := nurse) rfl (by decide) (fun h => h) (fun h => h) (Norm.applies_of_no_exceptions rfl rfl)
    (Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩)).2

/-! ## Controls -/

/-- If čl. 170 st. 1 only enables, nothing collides. -/
theorem no_collision_if_enabling (w : Worker) : ¬ Collide contractForAll (contractHigherOnly .enabling) w :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ h => Reading.noConfusion h

/-- For a practitioner with higher education (a doctor, a graduate nurse) nothing collides. -/
theorem no_collision_university (r : Reading) (w : Worker) (h : w.education = .university) :
    ¬ Collide contractForAll (contractHigherOnly r) w :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ _ => h

end BihLaw.Findings.Bih3283
