import BihLaw.Defects

/-!
# BIH-3990 (rejected): an education institution founding a university in Unsko-sanski kanton, and proof that five study programmes exist (Zakon o visokom obrazovanju čl. 36 st. 2, čl. 35 st. 2, čl. 30)

Recorded as an `impossible_duty` (MH-3021), rejected in MH-3216. Zakon o visokom obrazovanju na području Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 26/24.

**The text.**
* čl. 36 st. 2: 'Osnivač uz zahtjev za osnivanje nove visokoškolske ustanove mora priložiti … dokaz o postojanju najmanje pet studijskih programa za univerzitet u skladu sa članom 30. ovog Zakona.'
* čl. 30 st. 1: 'Univerzitet je visokoškolska ustanova koja provodi najmanje pet različitih akademskih studijskih programa iz najmanje tri naučne oblasti.'
* čl. 35 st. 2 admits as founder an 'ustanova registrovana za obavljanje djelatnosti u oblasti obrazovanja', for at least ten years, beside a domestic higher education institution.
* čl. 2 tač. bbb: a study programme is 'zaokruženu cjelinu učenja koja vodi ka konkretnoj kvalifikaciji', a 'fleksibilan skup obaveznih i izbornih predmeta/modula'. čl. 57 st. 1, 2: 'skup obaveznih, izbornih i fakultativnih
  predmeta', and what it lays down (name, aims, list of subjects, hours, points).
* čl. 37 st. 7: the commission that assesses the application reports on the 'predloženi studijski program'. čl. 38 tač. e: the elaborate itself gives only the 'predviđeni broj studijskih programa'.

**Why the candidate is rejected** (`Reading.written`). By the law's own definition a study programme is a set of subjects with what čl. 57 st. 2 lays down: it exists once it is written, before anyone carries it out. The law keeps
the two apart ('provodi' in čl. 30; 'početak izvođenja studijskog programa' and the licence for it in čl. 45 st. 4, 5). The commission has to assess the proposed programme of an institution not yet founded, so the programmes
must be in the file, and the elaborate asks only for their number: 'dokaz o postojanju … za univerzitet' is how they get there. Any founder can have five programmes written (`not_impossible`). An inference, no clause.

**What speaks against it.** st. 1 says 'postojećih' programmes, and čl. 37 'predloženi'; and under the rulebook (19/26) čl. 12 st. 4 tač. a the founding commission adopts the 'nastavni plan i program' only after the Assembly's
consent, so at the time of the application the programmes are drafts.

**Controls.** If the programmes had to be carried out already, a founder that is not a higher education institution could not comply (`impossible_if_carried_out`): the university may begin only after its entry in the register
(čl. 40 st. 4). A higher education institution could, since čl. 35 st. 3 has it run five programmes first (`carried_out_met_by_higher_education`).

**The mirror.** BIH-0844 (Kanton Sarajevo čl. 45 st. 1, certified) asks for 'dokaz o akreditaciji' of the five programmes. Accreditation is a decision only a higher education institution can obtain; existence is not.

Modelling choices. Founders of čl. 35 st. 2 only, for a university. A joint founder and a foreign person are left out: they add no case.
-/

namespace BihLaw.Findings.Bih3990

inductive Founder where
  /-- 'domaća visokoškolska ustanova', at least five years -/
  | higherEducation
  /-- 'ustanova registrovana za obavljanje djelatnosti u oblasti obrazovanja', at least ten years -/
  | educationInstitution
  deriving DecidableEq, Repr

def Founder.minYears : Founder → Nat
  | .higherEducation => 5
  | .educationInstitution => 10

/-- An application to found an institution. -/
structure Application where
  founder : Founder
  /-- whole years since registration -/
  years : Nat
  /-- the institution is to be a university -/
  university : Bool
  /-- academic programmes the founder carries out itself -/
  carriedOut : Nat
  deriving DecidableEq, Repr

/-- The programmes proved with the application. -/
structure Proof where
  /-- written for the university, with what čl. 57 st. 2 lays down -/
  written : Nat
  /-- already carried out by the founder -/
  byFounder : Nat
  /-- already carried out by the university to be founded -/
  byUniversity : Nat
  deriving DecidableEq, Repr

inductive Reading where
  /-- a programme exists once it is written -/
  | written
  /-- it exists only when it is carried out -/
  | carriedOut
  deriving DecidableEq, Repr

def Reading.count : Reading → Proof → Nat
  | .written, p => p.written + p.byFounder + p.byUniversity
  | .carriedOut, p => p.byFounder + p.byUniversity

/-- The proof can exist: only a higher education institution carries out academic programmes, and the university not yet in the register none (čl. 40 st. 4). -/
def Proof.Possible (p : Proof) (a : Application) : Prop :=
  p.byFounder ≤ (if a.founder = .higherEducation then a.carriedOut else 0) ∧ p.byUniversity = 0

/-- čl. 36 st. 2 (quoted above). Conditions encoded: a founder čl. 35 st. 2 admits by the years of registration, with the five programmes of st. 3 where it is a higher education institution, applies to found a university.
Compliant: a proof that can exist, of at least five programmes that count. -/
def proveProgrammes (r : Reading) : Norm Application Proof :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article := "čl. 36 st. 2" }
    scope := fun a => a.university = true ∧ a.founder.minYears ≤ a.years ∧ (a.founder = .higherEducation → 5 ≤ a.carriedOut)
    deontic := .duty fun a p => p.Possible a ∧ 5 ≤ r.count p }

/-- **The rejection.** A programme exists once it is written, so every founder can prove five. -/
theorem not_impossible : ¬ ImpossibleDuty (proveProgrammes .written) :=
  not_impossibleDuty_of_meetable (n := proveProgrammes .written) rfl fun _ _ => ⟨⟨5, 0, 0⟩, ⟨Nat.zero_le _, rfl⟩, by decide⟩

/-- An adult education institution, registered for twelve years, applies to found a university. -/
def adultEducation : Application := { founder := .educationInstitution, years := 12, university := true, carriedOut := 0 }

/-- Control, the reading **not** taken: if the programmes had to be carried out already, the adult education institution could not comply. -/
theorem impossible_if_carried_out : ImpossibleDuty (proveProgrammes .carriedOut) := by
  refine (impossibleDuty_iff (n := proveProgrammes .carriedOut) rfl).2
    ⟨adultEducation, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, fun h => Founder.noConfusion h⟩, ?_⟩
  intro p ⟨⟨h1, h2⟩, h5⟩
  have h1' : p.byFounder ≤ 0 := h1
  have h5' : 5 ≤ p.byFounder + p.byUniversity := h5
  omega

/-- Control: even then a higher education institution could comply, with the programmes čl. 35 st. 3 has it run first. -/
theorem carried_out_met_by_higher_education (a : Application) (h : a.founder = .higherEducation) :
    ¬ ImpossibleDutyAt (proveProgrammes .carriedOut) a := fun hi =>
  hi.2 ⟨0, 5, 0⟩ ⟨⟨by rw [if_pos h]; exact hi.1.1.2.2 h, rfl⟩, by decide⟩

end BihLaw.Findings.Bih3990
