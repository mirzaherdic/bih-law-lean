import BihLaw.Defeasible

/-!
# BIH-3284: team of a private practitioner with secondary education (FBiH private practice rulebook čl. 13 st. 6 vs Zakon o zdravstvenoj zaštiti čl. 168 st. 3 and 5)

Formalized in MH-3120.

Rulebook (104/13, 16/14, 66/15, 1/26; čl. 2 and 13 are the text of 104/13):
* čl. 2 st. 1: workers with a faculty degree; st. 2: 'Privatnu praksu iz stava (1) ovog člana mogu obavljati i zdravstveni radnici sa završenom srednjom
  medicinskom školom - smjer medicinska sestra-tehničar svih profila, kao i srednjom zubotehničkom školom …'
* čl. 13 st. 6: 'Zdravstveni radnici iz člana 2. ovog pravilnika mogu obavljati privatnu praksu u timu sa jednim ili više zdravstvenih radnika srednje
  ili više stručne spreme.'

Law (46/10, 75/13) čl. 168:
* st. 1: the workers of čl. 163 and those of čl. 164 (among them nurses-technicians of secondary education); st. 2: 'Zdravstveni radnici iz stava 1. ovoga
  člana obavljaju poslove privatne prakse lično.'
* st. 3: 'Zdravstveni radnik iz stava 1. ovog člana može primiti u radni odnos jednog zdravstvenog radnika iste struke …'
* st. 4: two teams of one profession in shifts, in one 'ordinacija, apoteka, odnosno medicinsko-biohemijska laboratorija'.
* st. 5: 'Zdravstveni radnici iz člana 162. ovog zakona mogu obavljati privatnu praksu u timu sa jednim ili više zdravstvenih radnika srednje ili više
  stručne spreme.' Čl. 162 st. 1: 'zdravstveni radnik sa visokom stručnom spremom'.
* st. 6: 'Odobrenje za obavljanje privatne prakse predviđene u st. 3., 4. i 5. ovog člana izdaje rješenjem nadležni kantonalni ministar.'
* čl. 176 st. 2 tač. 3: the approval may be ended if the practitioner 'ne obavlja poslove lično ili ako koristi rad drugih lica suprotno odobrenju i zakonu'.

**The reading of čl. 168 (`Reading`).** Taken: st. 3 to 5 list the forms in which others may work in the practice (`.closedList`). The rule is personal
work (st. 2); each of the three forms needs an approval (st. 6) and st. 5 names its circle; using others' work against the law ends the approval. On the
other reading (`.openList`) nothing collides (`no_collision_if_open`). The rulebook copies st. 5 and changes only the circle.

Modelling choices.
* Only health workers are counted. Whether the members of a team are employees does not matter: st. 3 allows one, and st. 5 is not open to the nurse.
* St. 4 speaks of two holders and of the premises of čl. 163: not modelled.
* Čl. 164 st. 2 applies conditions of čl. 162 to the workers of čl. 164; it does not make them workers 'sa visokom stručnom spremom'.
-/

namespace BihLaw.Findings.Bih3284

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

/-- A health worker who runs a private practice. -/
structure Practitioner where
  education : Education
  /-- private practice approved by the cantonal ruling (rulebook čl. 61, law čl. 165 and 166) -/
  approvedPrivatePractice : Bool
  deriving DecidableEq, Repr

/-- The other health workers who work in the practice beside its holder. -/
structure Staffing where
  others : Nat
  /-- all of them are of the holder's profession -/
  sameProfession : Bool
  /-- all of them have 'srednja ili viša stručna sprema' -/
  secondaryOrHigher : Bool
  deriving DecidableEq, Repr

inductive Reading where
  /-- čl. 168 st. 3 to 5 list every form -/
  | closedList
  /-- other forms are left unregulated -/
  | openList
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom"
    gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article }

def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Rulebook čl. 13 st. 6 with čl. 2 (quoted above). Conditions: a worker of čl. 2 (a faculty degree or a secondary school) with an approved practice.
Allows a team with one or more workers of secondary or 'viša' education. -/
def teamForAll : Norm Practitioner Staffing :=
  { source := rulebook "čl. 13 st. 6, čl. 2 st. 1 i 2", enacted := 20140107
    scope := fun p => (p.education = .university ∨ p.education = .secondary) ∧ p.approvedPrivatePractice = true
    deontic := .permission fun _ c => 1 ≤ c.others ∧ c.secondaryOrHigher = true }

/-- Law čl. 168 st. 2, 3, 5 and 6 (quoted above), for every holder: the practice is run alone (st. 2), with one health worker of the same profession
(st. 3), or, by a worker of čl. 162, in a team with workers of secondary or 'viša' education (st. 5). -/
def staffingForms (r : Reading) : Norm Practitioner Staffing :=
  { source := healthLaw "čl. 168 st. 2, 3, 5 i 6", enacted := 20100810
    scope := fun p => p.approvedPrivatePractice = true
    deontic := .duty fun p c => r = .closedList →
      c.others = 0 ∨ (c.others = 1 ∧ c.sameProfession = true) ∨ (p.education = .university ∧ c.secondaryOrHigher = true) }

/-- A nurse-technician with secondary education and an approved private practice. -/
def nurse : Practitioner := { education := .secondary, approvedPrivatePractice := true }

/-- Three more nurse-technicians with secondary education. -/
def threeNurses : Staffing := { others := 3, sameProfession := true, secondaryOrHigher := true }

/-- The nurse practises in a team with three other nurse-technicians. Rulebook čl. 13 st. 6 allows it to every worker of its čl. 2; law čl. 168 allows a
nurse of čl. 164 one employee of the same profession and keeps teams for workers with higher education. A rulebook against its law: no rule
reconciles them. -/
theorem conflict : GenuineConflict teamForAll (staffingForms .closedList) := by
  refine ⟨nurse, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    threeNurses, ⟨by decide, rfl⟩, fun h => ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  rcases h rfl with h | ⟨h, _⟩ | ⟨h, _⟩
  · exact absurd h (by decide)
  · exact absurd h (by decide)
  · exact Education.noConfusion h

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (staffingForms .closedList) teamForAll nurse :=
  (superior_beats_posterior (a := staffingForms .closedList) (b := teamForAll) (s := nurse) rfl (by decide) (fun h => h) (fun h => h) (Norm.applies_of_no_exceptions rfl rfl)
    (Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩)).2

/-! ## Controls -/

/-- If čl. 168 leaves other forms unregulated, nothing collides. -/
theorem no_collision_if_open (p : Practitioner) : ¬ Collide teamForAll (staffingForms .openList) p :=
  fun ⟨_, _, _, _, hn⟩ => hn fun h => Reading.noConfusion h

/-- For a practitioner with higher education the rulebook repeats the law. -/
theorem no_collision_university (r : Reading) (p : Practitioner) (h : p.education = .university) :
    ¬ Collide teamForAll (staffingForms r) p :=
  fun ⟨_, _, _, ha, hn⟩ => hn fun _ => Or.inr (Or.inr ⟨h, ha.2⟩)

end BihLaw.Findings.Bih3284
