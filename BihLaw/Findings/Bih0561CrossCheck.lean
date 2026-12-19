import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0561, cross-check (MH-608)

Second formalization, written without reading `BihLaw.Findings.Bih0561` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije
Posavske 8/08, 10/16, 11/22, 6/26), čl. 49:

* st. 1: "Ako se na raspisani i ponovljeni natječaj za odgojitelja ne javi osoba koja ispunjava uvjete iz članka
  45. ovoga Zakona, sa osoba koja ne ispunjava uvjete može se sklopiti ugovor o vanjskoj suradnji uz suglasnost
  Upravnog vijeća."
* st. 2: "S osobom iz stavka (2) ovoga članka zaključuje se ugovor o vanjskoj suradnji do popune radnog mjesta
  osobom koja ispunjava propisane uvjete, a najdulje do 90 dana."

*Reading.* Čl. 45 is on supervision; the conditions for an educator are in čl. 46 (st. 1: the prescribed
qualification, the professional exam, health fitness; st. 2: educators "imaju visoku stručnu spremu"). The
reference is read as to čl. 46, and st. 2's "iz stavka (2)" as "iz stavka (1)". St. 1 allows the institution to
engage, as educator, a person who does not meet those conditions, when a competition and a repeated competition
for an educator drew no qualified applicant and the governing board consents; st. 2 limits the contract to the
filling of the post and at most 90 days. All conditions are encoded.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
88/07):

* čl. 54 st. 1: "Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu
  moraju imati visoku stručnu spremu u oblasti predškolskog odgoja."
* čl. 54 st. 2: "Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati u
  odgojno-obrazovnom procesu do odlaska u penziju." (an exception, encoded as one)
* čl. 54 st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde
  nadležne obrazovne vlasti."
* čl. 30: "U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom
  stručnom spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera."

*Reading.* St. 1 binds every educator working with children, whatever the legal form of the engagement. St. 3
lets the cantons set a transitional period for employees ("zaposlene") whose qualification was inadequate when the
act came in: it is read as reaching staff in post, not a standing rule for new engagements on an external
contract, so it is no clause by which st. 1 yields to cantonal law. Čl. 30 admits less qualified persons only as
assistants and volunteers; cantonal čl. 49 engages the person "za odgojitelja", in the educator's post, so the
witness is engaged as educator, not as assistant.

**Priority.** A cantonal and a state law: different legal orders; neither text yields to the other.

**Conduct.** Whether the institution engages the candidate as educator working with children.
-/

namespace BihLaw.Findings.Bih0561CrossCheck

open BihLaw

/-- The candidate's education. -/
inductive Education where
  /-- higher education ("visoka stručna sprema") in preschool education -/
  | higherPreschool
  /-- higher education in another field -/
  | higherOther
  /-- 'viša' education -/
  | visa
  /-- secondary education -/
  | secondary
  deriving Repr, DecidableEq

/-- A preschool institution in Županija Posavska filling an educator's post. -/
structure Situation where
  /-- a competition and a repeated competition for an educator were held ("raspisani i ponovljeni natječaj za
  odgojitelja") -/
  repeatedCompetition : Bool
  /-- no applicant meeting the conditions came forward ("ne javi osoba koja ispunjava uvjete") -/
  noQualifiedApplicant : Bool
  /-- the governing board consents ("uz suglasnost Upravnog vijeća") -/
  boardConsent : Bool
  /-- the contract runs until the post is filled and for at most 90 days (st. 2) -/
  daysOfContract : Nat
  /-- the candidate is engaged as educator working with children in the educational process (not as assistant or
  volunteer) -/
  asEducator : Bool
  education : Education
  /-- the candidate meets the cantonal conditions for an educator (čl. 46: qualification, exam, health) -/
  meetsCantonConditions : Bool
  /-- the candidate is an educator with more than 20 years of service with 'viša' or secondary education, staying
  in the process (state čl. 54 st. 2) -/
  over20YearsStaying : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the institution engages the candidate -/
  engages : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- State čl. 54 st. 2: educators with more than 20 years of service with 'viša' or secondary education "mogu
ostati u odgojno-obrazovnom procesu do odlaska u penziju". -/
def over20Exception : Exception Situation :=
  { source := okvirni "čl. 54 st. 2", holds := fun s => s.over20YearsStaying = true }

/-- State čl. 54 st. 1: "odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja". Condition: the person works as educator with children. Duty: engage only a
person with higher education in preschool education. Exception: st. 2. -/
def stateQualification : Norm Situation Conduct :=
  { source := okvirni "čl. 54 st. 1",
    scope := fun s => s.asEducator = true,
    exceptions := [over20Exception],
    deontic := .duty fun s c => c.engages = true → s.education = .higherPreschool }

/-- Cantonal čl. 49 st. 1–2: after a competition and a repeated competition for an educator with no qualified
applicant, "sa osoba koja ne ispunjava uvjete može se sklopiti ugovor o vanjskoj suradnji uz suglasnost Upravnog
vijeća", until the post is filled "a najdulje do 90 dana". Conditions: all of them, the person engaged as
educator and not meeting the conditions. Permission: engage. -/
def cantonContract : Norm Situation Conduct :=
  { source := zakon "čl. 49 st. 1",
    scope := fun s => s.repeatedCompetition = true ∧ s.noQualifiedApplicant = true ∧ s.boardConsent = true ∧
      s.daysOfContract ≤ 90 ∧ s.asEducator = true ∧ s.meetsCantonConditions = false,
    deontic := .permission fun _ c => c.engages = true }

/-- A holder of a secondary-school diploma engaged for 60 days as educator after two competitions drew no
qualified applicant. -/
def witness : Situation :=
  { repeatedCompetition := true, noQualifiedApplicant := true, boardConsent := true, daysOfContract := 60,
    asEducator := true, education := .secondary, meetsCantonConditions := false, over20YearsStaying := false }

theorem state_applies : stateQualification.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [stateQualification, List.mem_singleton] at he
  subst he
  simp [over20Exception, witness]

theorem clash : Deontic.Clash cantonContract.deontic stateQualification.deontic witness :=
  ⟨⟨true⟩, rfl, fun h => absurd (h rfl) (by decide)⟩

theorem unsettled :
    ¬ Settled cantonContract stateQualification ∧ ¬ Settled stateQualification cantonContract :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a preschool institution in Županija Posavska advertised an educator's post twice and no applicant
met the conditions; with the governing board's consent it engages a person with secondary education as educator on
an external contract for 60 days. Cantonal čl. 49 allows it; state čl. 54 st. 1 requires every educator working
with children to have higher education in preschool education, and st. 2 (long-serving educators staying in post)
does not reach the witness. Different legal orders, no yielding clause: genuine. -/
theorem conflict : GenuineConflict cantonContract stateQualification :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, rfl, rfl⟩, state_applies, clash⟩,
    unsettled⟩

/-- Control: a person engaged only as assistant is outside both; no collision. -/
theorem no_collision_assistant :
    ¬ Collide cantonContract stateQualification { witness with asEducator := false } := by
  intro ⟨⟨⟨_, _, _, _, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: a contract beyond 90 days is outside čl. 49; no collision. -/
theorem no_collision_long_contract :
    ¬ Collide cantonContract stateQualification { witness with daysOfContract := 120 } := by
  intro ⟨⟨⟨_, _, _, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0561CrossCheck
