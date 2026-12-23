import BihLaw.Defects

/-!
# BIH-0844: the founder of a university must enclose proof of accreditation of five study programmes (Kanton Sarajevo Zakon o visokom obrazovanju čl. 45 st. 1), which a founder that is not a higher education institution cannot have

Formalized in MH-818.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25).

**The duty.** Čl. 45 st. 1: 'Osnivač uz zahtjev za osnivanje nove visokoškolske ustanove mora priložiti … dokaz o akreditaciji
pet studijskih programa za univerzitet u skladu sa članom 35. ovog zakona.' Čl. 35 st. 1: a university runs at least five
academic study programmes in at least three scientific areas.

**Who may found.** Čl. 40 st. 2: a domestic higher education institution registered for at least five years; an 'ustanova
registrovana za obavljanje djelatnosti u oblasti obrazovanja', for at least ten; a foreign legal person registered in
education for at least ten. The second is not a higher education institution: the article names that one separately. Colleges
have their own rule on founders in st. 5 (any legal or natural person with ten years of experience), so st. 2 is not only
about colleges, and reading čl. 45 st. 1 as silently barring its second kind of founder from universities would leave that
part of st. 2 little to do.

**What the law makes possible.**
* Čl. 3 tač. e: accreditation is a 'nezavisna vanjska ocjena sistema kvaliteta visokoškolske ustanove'. Čl. 81 st. 1–2: it
  covers institutions and study programmes, and 'Svaka visokoškolska ustanova' applies for both. Čl. 79 st. 1: the institution
  files the request. Framework law čl. 49 (Službeni glasnik BiH 59/07, 59/09): 'visokoškolskih ustanova, odnosno njihovih
  studijskih programa'. The Agency's criteria for study programmes ask throughout what the 'visokoškolska ustanova' has in
  place. So only a programme of a higher education institution is accredited.
* The new university is none yet: it needs the consent of the Government and the Assembly (čl. 45 st. 3, čl. 46) and entry in
  the Registar, and may begin work only then (čl. 47 st. 4, čl. 53). Its accreditation follows (čl. 49 st. 3, čl. 78 st. 1).
* Čl. 80 st. 4, 'Inicijalnu akreditaciju vrši visokoškolska ustanova kroz proces usvajanja elaborata novog studijskog
  programa': also an act of an existing institution.

**The reading** (`Reading`).
* `.own`, on which the theorem rests: the five programmes are the founder's or the new university's ('za univerzitet').
  Čl. 41 st. 1 likewise asks for the 'postojećih studijskih programa na osnivaču'.
* `.anyones`: programmes of an unrelated institution would do. `anyones_meetable` proves the duty can then be met. The proof
  would say nothing about the university being founded.

Modelling choices.
* Situation: a founder under čl. 40 st. 2 applying to found an institution. The Canton (st. 1), founders of colleges (st. 5),
  long-established foreign universities (st. 4) and a foreign person together with a domestic institution are left out.
* Conduct: how many accredited programmes the founder proves, by whose programmes they are.
* A foreign person that is itself a higher education institution is one here too, with its foreign accreditations; the witness
  is domestic.
-/

namespace BihLaw.Findings.Bih0844

/-- The kinds of founder of čl. 40 st. 2. -/
inductive Founder where
  /-- 'domaća visokoškolska ustanova' -/
  | domesticHigherEducation
  /-- 'ustanova registrovana za obavljanje djelatnosti u oblasti obrazovanja' -/
  | educationInstitution
  /-- a foreign legal person registered in education that is a higher education institution -/
  | foreignHigherEducation
  /-- another foreign legal person registered in education -/
  | foreignOther
  deriving Repr, DecidableEq

/-- The founder is itself a higher education institution. -/
def Founder.higherEducation : Founder → Bool
  | .domesticHigherEducation => true
  | .foreignHigherEducation => true
  | _ => false

/-- Years of registration čl. 40 st. 2 asks for. -/
def Founder.minYears : Founder → Nat
  | .domesticHigherEducation => 5
  | _ => 10

/-- A request to found a higher education institution. -/
structure Request where
  founder : Founder
  /-- Whole years since the founder's registration. -/
  years : Nat
  /-- 'ima urednu finansijsku i poslovnu istoriju' -/
  orderlyHistory : Bool
  /-- The institution is to be a university; otherwise a college. -/
  university : Bool
  /-- Accredited programmes of the founder, where it is a higher education institution. -/
  accredited : Nat
  deriving Repr

/-- The accredited programmes proved, by whose they are. -/
structure Proof where
  founders : Nat
  newUniversitys : Nat
  unrelated : Nat
  deriving Repr

/-- The proof can exist: the founder has accredited programmes only as a higher education institution (čl. 3 tač. e, čl. 79
st. 1, čl. 81 st. 1–2), and the university not yet entered in the Registar has none (čl. 47 st. 4, čl. 53, čl. 78 st. 1). -/
def Proof.Possible (p : Proof) (s : Request) : Prop :=
  p.founders ≤ (if s.founder.higherEducation then s.accredited else 0) ∧ p.newUniversitys = 0

/-- Whose programmes count. -/
inductive Reading where
  /-- the founder's or the new university's -/
  | own
  /-- any institution's -/
  | anyones
  deriving Repr, DecidableEq

def Reading.count : Reading → Proof → Nat
  | .own, p => p.founders + p.newUniversitys
  | .anyones, p => p.founders + p.newUniversitys + p.unrelated

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- Čl. 45 st. 1: 'Osnivač uz zahtjev za osnivanje nove visokoškolske ustanove mora priložiti … dokaz o akreditaciji pet
studijskih programa za univerzitet u skladu sa članom 35. ovog zakona.' Conditions encoded: a founder čl. 40 st. 2 admits
(years of registration, orderly history) asks to found a university. Complying: a proof that can exist, of at least five
accredited programmes that count. -/
def encloseAccreditation (r : Reading) : Norm Request Proof :=
  { source := ksSource "čl. 45 st. 1"
    scope := fun s => s.university = true ∧ s.founder.minYears ≤ s.years ∧ s.orderlyHistory = true
    deontic := .duty fun s p => p.Possible s ∧ 5 ≤ r.count p }

/-- Witness: a domestic adult education institution, registered for twelve years, asks to found a university (a hypothetical
case). -/
def witness : Request :=
  { founder := .educationInstitution, years := 12, orderlyHistory := true, university := true, accredited := 0 }

theorem witness_governed (r : Reading) : (encloseAccreditation r).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩

/-- A founder that is not a higher education institution has no accredited programme, nor has the university it wants to
found; so it can prove none that count, whatever its other data. -/
theorem none_available {s : Request} {p : Proof} (hf : s.founder.higherEducation = false) (h : p.Possible s) :
    Reading.own.count p = 0 := by
  obtain ⟨h1, h2⟩ := h
  rw [hf] at h1
  have h1' : p.founders ≤ 0 := by simpa using h1
  show p.founders + p.newUniversitys = 0
  omega

/-- The duty governs the adult education institution, a founder čl. 40 st. 2 admits, and nothing it can enclose complies. -/
theorem defect : ImpossibleDuty (encloseAccreditation .own) := by
  refine (impossibleDuty_iff (n := encloseAccreditation .own) rfl).2 ⟨witness, witness_governed _, ?_⟩
  intro p ⟨hp, h5⟩
  rw [none_available rfl hp] at h5
  exact absurd h5 (by decide)

/-- Control: a higher education institution with five accredited programmes can comply. -/
theorem higher_education_meetable (s : Request) (hf : s.founder.higherEducation = true) (h : 5 ≤ s.accredited) :
    ∃ p : Proof, p.Possible s ∧ 5 ≤ Reading.own.count p :=
  ⟨⟨5, 0, 0⟩, ⟨by rw [hf]; exact h, rfl⟩, by decide⟩

/-- If programmes of an unrelated institution counted, the duty could always be met. -/
theorem anyones_meetable : ¬ ImpossibleDuty (encloseAccreditation .anyones) :=
  not_impossibleDuty_of_meetable (n := encloseAccreditation .anyones) rfl
    fun _ _ => ⟨⟨0, 0, 5⟩, ⟨Nat.zero_le _, rfl⟩, by decide⟩

end BihLaw.Findings.Bih0844
