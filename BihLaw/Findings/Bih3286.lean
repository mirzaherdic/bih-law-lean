import BihLaw.Defeasible

/-!
# BIH-3286: private practice of a general nurse-technician in patient nursing: contract with a supervising doctor (FBiH private practice rulebook čl. 58 st. 3) vs 'samostalno' (Zakon o zdravstvenoj zaštiti čl. 164 st. 3)

Formalized in MH-3120.

Rulebook (104/13, 16/14, 66/15, 1/26; čl. 58 and 60 are the text of 104/13):
* čl. 58 st. 3: 'Ukoliko se podnosi zahtjev za obavljanje privatne prakse u stručnom nazivu medicinske sestre-tehničara svih profila, kao i zubnog
  tehničara, potrebno je priložiti i ugovor zaključen sa doktorom medicine odnosno doktorom stomatologije pod čijim uputama i stručnim nadzorom se
  obavlja posao medicinske sestre-tehničara, kao i zubnog tehničara u privatnoj praksi, a u smislu člana 164. stav 4. Zakona.'
* čl. 60 st. 1: the commission is appointed on receipt of 'uredno dokumentiranih zahtjeva'; čl. 61 st. 1: approval or refusal.

Law (46/10, 75/13) čl. 164:
* st. 1: workers 'više ili srednje stručne spreme mogu obavljati privatnu praksu …: … medicinska sestra - tehničar svih profila; zubni tehničari'.
* st. 3: 'Medicinske sestre - tehničari opšteg smjera iz stava 1. ovog člana poslove zdravstvene njege bolesnika obavljaju samostalno.'
* st. 4: 'Medicinske sestre - tehničari i zubni tehničari iz stava 1. ovog člana poslove privatne prakse obavljaju prema uputama i stručnom nadzoru
  doktora medicine ili doktora stomatologije, na način i pod uslovima utvrđenim posebnim ugovorom.'

Zakon o sestrinstvu i primaljstvu (43/13, in force 13. 6. 2013) čl. 11 st. 4: 'Djelovanje i učestvovanje u dijagnostičko-terapeutskom procesu vrši se
prema uputama i stručnom nadzoru doktora medicine, a sam rad zdravstvene, odnosno primaljske njege samostalno.' Čl. 13 st. 1: nursing is also carried
out in private practice; čl. 33: private practice follows the rules on health care.

**The readings.**
* 'Samostalno' (`Independence`). Taken: without a doctor's instructions and supervision. St. 3 would add nothing to st. 4 otherwise, and the nursing law
  sets the same word against 'prema uputama i stručnom nadzoru doktora medicine'. St. 3 is the special rule beside st. 4. On the other reading
  (professional independence of every licensed worker, law čl. 148 st. 2) nothing collides.
* 'U smislu člana 164. stav 4. Zakona' (`ContractScope`). Taken: it says what contract is meant, the words 'svih profila' saying who must enclose it. Read
  as 'only where st. 4 asks for it', it would leave out the general nurse who only nurses, and nothing collides.

Modelling choice. The conduct is whether the practice applied for is under such a contract: the document shows that the work is done under supervision.
-/

namespace BihLaw.Findings.Bih3286

open BihLaw

inductive Profession where
  /-- 'medicinska sestra - tehničar opšteg smjera' of secondary education -/
  | generalNurse
  /-- a nurse-technician of another profile -/
  | otherNurse
  | dentalTechnician
  | otherWorker
  deriving DecidableEq, Repr

/-- An application for a private practice. -/
structure Application where
  profession : Profession
  /-- the practice is to cover only 'poslovi zdravstvene njege bolesnika' -/
  nursingOnly : Bool
  /-- the conditions of law čl. 164 st. 2 and 162 st. 1 tač. 2 to 9 are met and shown (rulebook čl. 58 st. 2) -/
  otherConditionsMet : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- practice under a contract with a doctor who instructs and supervises, the contract enclosed with the application -/
  | supervisedByContract
  /-- practice applied for and carried on without such a contract -/
  | withoutContract
  deriving DecidableEq, Repr

inductive Independence where
  | unsupervised
  | professional
  deriving DecidableEq, Repr

inductive ContractScope where
  | allProfiles
  | onlyWhereSt4Asks
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom"
    gazette := "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26", article }

def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Rulebook čl. 58 st. 3 (quoted above). Conditions: an application in the professional title of a nurse-technician of any profile or of a dental
technician; on `.onlyWhereSt4Asks` not that of a general nurse for nursing alone. -/
def enclosedContract (k : ContractScope) : Norm Application Conduct :=
  { source := rulebook "čl. 58 st. 3", enacted := 20140107
    scope := fun a => (a.profession = .generalNurse ∨ a.profession = .otherNurse ∨ a.profession = .dentalTechnician) ∧
      (k = .onlyWhereSt4Asks → ¬ (a.profession = .generalNurse ∧ a.nursingOnly = true))
    deontic := .duty fun _ c => c = .supervisedByContract }

/-- Law čl. 164 st. 3 with st. 1 and 2 (quoted above). Conditions: a nurse-technician of the general profile, nursing of patients, the personal and
material conditions of st. 2. -/
def independentNursing (r : Independence) : Norm Application Conduct :=
  { source := healthLaw "čl. 164 st. 3", enacted := 20100810
    scope := fun a => a.profession = .generalNurse ∧ a.nursingOnly = true ∧ a.otherConditionsMet = true
    deontic := .permission fun _ c => c = .supervisedByContract ∨ r = .unsupervised }

/-- A general nurse who meets all other conditions applies for a practice limited to nursing. -/
def witness : Application := { profession := .generalNurse, nursingOnly := true, otherConditionsMet := true }

/-- The general nurse applies without a contract with a doctor. Law čl. 164 st. 3 lets the nurse do that work independently; rulebook čl. 58 st. 3 asks
nurses of all profiles for a contract under a doctor's instructions and supervision. A rulebook against its law: no rule reconciles them. -/
theorem conflict : GenuineConflict (independentNursing .unsupervised) (enclosedContract .allProfiles) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, fun h => ContractScope.noConfusion h⟩,
    .withoutContract, Or.inr rfl, fun h => Conduct.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (independentNursing .unsupervised) (enclosedContract .allProfiles) witness :=
  (superior_beats_posterior (a := independentNursing .unsupervised) (b := enclosedContract .allProfiles) rfl (by decide) (fun h => h) (fun h => h) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, fun h => ContractScope.noConfusion h⟩)).2

/-! ## Controls -/

/-- If 'samostalno' means only professional independence, nothing collides. -/
theorem no_collision_professional (k : ContractScope) (a : Application) :
    ¬ Collide (independentNursing .professional) (enclosedContract k) a :=
  fun ⟨_, _, _, hp, hn⟩ => hp.elim hn fun h => Independence.noConfusion h

/-- If the contract is asked only where st. 4 asks for it, nothing collides. -/
theorem no_collision_if_st4_limits (r : Independence) (a : Application) :
    ¬ Collide (independentNursing r) (enclosedContract .onlyWhereSt4Asks) a :=
  fun ⟨hp, hd, _⟩ => hd.1.2 rfl ⟨hp.1.1, hp.1.2.1⟩

/-- A practice that goes beyond nursing is outside st. 3. -/
theorem no_collision_other_work (r : Independence) (k : ContractScope) (a : Application) (h : a.nursingOnly = false) :
    ¬ Collide (independentNursing r) (enclosedContract k) a :=
  fun ⟨hp, _, _⟩ => Bool.noConfusion (h.symm.trans hp.1.2.1)

end BihLaw.Findings.Bih3286
