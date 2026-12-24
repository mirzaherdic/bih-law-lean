import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1265: proof of the number of researchers filed with an application for entry in the register of research organisations: contracts or statements of intent (state instruction 17/15) vs only proof of full-time employment (Tuzlanski kanton rulebook 15/18, 18/22)

Formalized in MH-1266.

Uputstvo o metodološkim okvirima i principima za izradu pravilnika o minimalnim uvjetima za obavljanje naučnoistraživačke
djelatnosti i bavljenje naučnoistraživačkim radom (Službeni glasnik BiH 17/15):
* čl. 2 st. 1: 'Nadležna ministarstva za nauku u entitetima i kantonima … provode postupak upisa u odgovarajuće registre
  naučnoistraživačkih organizacija.' St. 2: 'Uz zahtjev za upis u registar dostavlja se sljedeće: … d) dokaze o osiguranom
  potrebnom broju naučnih radnika u skladu sa članom 5. ovog uputstva.'
* čl. 5 st. 1: 'Dokazi o osiguranom potrebnom broju naučnih radnika sadrže: a) ugovore o radu naučnih radnika sa naučnom
  organizacijom ili iskaze namjere o zasnivanju radnog odnosa sa naučnom organizacijom; b) biografije i bibliografije naučnih
  radnika.'
* čl. 6: the ministries, those of the cantons included, 'donijet će ili uskladiti postojeće propise o uvjetima za obavljanje
  naučne djelatnosti, u skladu sa ovim uputstvom'. Framework law 43/09 čl. 12 st. 2: the cantons 'dužni su, sukladno
  naputcima … donijeti svoje pravilnike'.

Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih organizacija (Službene
novine Tuzlanskog kantona 15/18, 18/22):
* čl. 4 st. 3: 'Uz zahtjev se prilaže sljedeća dokumentacija: … - dokaz da naučnoistraživačka organizacija u radnom odnosu sa
  punim radnim vremenom ima potreban broj naučnih radnika u skladu sa članom 3. stav (2) tačka c), odnosno stav (3) ovog
  pravilnika'; čl. 3 st. 2 tač. c and st. 3 give the numbers;
* čl. 5 st. 2–4: a file that is not complete is to be supplemented within at most 30 days, or the application is rejected.

Modelling choices.
* **What collides is the file, not the entry.** The instruction does not say that whoever files these documents must be entered,
  and the module writes no such duty into it. Both acts say what goes with the same application ('Uz zahtjev …'), and that is
  the conduct here.
* **The reading of the instruction.** 'Ili' in čl. 5 st. 1 tač. a is read as the applicant's choice between two proofs, which
  čl. 6 and framework čl. 12 st. 2 oblige the canton's rulebook to keep. Were the instruction only a list to which a canton
  may add a stricter proof, contracts would honour both (`contracts_honour_both`) and nothing would collide.
* Situation: an institute that applies to the Ministry of Tuzlanski kanton. Centres and associations are left out of the
  situation type, for both norms: which number of čl. 3 applies to them is doubtful (BIH-1722, BIH-1723).
* The 'potreban broj' is the canton's own, for both norms: the instruction leaves it to other rules.
-/

namespace BihLaw.Findings.Bih1265

/-- The institutes for which rulebook čl. 3 gives a number of researchers. -/
inductive Institute where
  /-- Naučnoistraživački institut: st. 2 tač. c, before the slash (law čl. 39 st. 1 tač. c). -/
  | research
  /-- Istraživačkorazvojni institut: st. 2 tač. c, after the slash (law čl. 41 st. 1 tač. c). -/
  | development
  /-- Naučnoistraživački institut in the social sciences and humanities: st. 3 (law čl. 39 st. 2). -/
  | socialSciences
  deriving Repr, DecidableEq

/-- Researchers competent for the institute's field, counted by title. -/
structure Staff where
  /-- 'u naučnom zvanju'. -/
  titled : Nat
  /-- Below a scientific title, 'u zvanju istraživač saradnik' or another research title not lower than it. -/
  associates : Nat
  /-- The other researchers. -/
  others : Nat
  deriving Repr

def Staff.total (g : Staff) : Nat := g.titled + g.associates + g.others

def Staff.add (g h : Staff) : Staff :=
  { titled := g.titled + h.titled, associates := g.associates + h.associates, others := g.others + h.others }

/-- The 'potreban broj' of rulebook čl. 3 st. 2 tač. c and st. 3. A person in a scientific title beyond the first two also
counts as one 'u zvanju istraživač saradnik ili višem zvanju'. -/
def Enough : Institute → Staff → Prop
  /- 'najmanje četiri naučna radnika …, od kojih dva istraživača u naučnom zvanju i dva istraživača u zvanju istraživač
  saradnik ili višem zvanju' -/
  | .research, g => 4 ≤ g.total ∧ 2 ≤ g.titled ∧ 4 ≤ g.titled + g.associates
  /- 'najmanje pet naučnih radnika …, od kojih najmanje dva naučna radnika u naučnom zvanju i najmanje tri naučna radnika u
  zvanju istraživač saradnik ili višem zvanju' -/
  | .development, g => 5 ≤ g.total ∧ 2 ≤ g.titled ∧ 5 ≤ g.titled + g.associates
  /- 'najmanje dva naučna radnika, … od kojih najmanje jednog istraživača u naučnom zvanju' -/
  | .socialSciences, g => 2 ≤ g.total ∧ 1 ≤ g.titled

structure Applicant where
  institute : Institute
  /-- It applies for entry in the register kept by the cantonal Ministry. -/
  appliesForEntry : Bool
  /-- The researchers it employs full time on the day of the application. -/
  employed : Staff
  deriving Repr

/-- What the applicant files to prove the number of its researchers. -/
structure File where
  /-- Researchers with a contract of full-time employment with the applicant. -/
  fullTime : Staff
  /-- Researchers with a contract of part-time employment with the applicant. -/
  partTime : Staff
  /-- Researchers not employed, with a statement of intent to enter employment with the applicant. -/
  intents : Staff
  /-- Biographies and bibliographies of all these researchers. -/
  biographies : Bool
  deriving Repr

def stateSource : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o metodološkim okvirima i principima za izradu pravilnika o minimalnim uvjetima za obavljanje naučnoistraživačke djelatnosti i bavljenje naučnoistraživačkim radom",
    gazette := "Službeni glasnik BiH 17/15",
    article := "čl. 2 st. 2 tač. d, čl. 5 st. 1" }

def cantonSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .bylaw,
    act := "Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih organizacija",
    gazette := "Službene novine Tuzlanskog kantona 15/18, 18/22",
    article := "čl. 4 st. 3" }

/-- Instruction čl. 2 st. 2 tač. d with čl. 5 st. 1. Condition: 'Uz zahtjev za upis u registar', in the procedure a cantonal
ministry conducts (čl. 2 st. 1). Allowed: to prove the required number by 'ugovore o radu … ili iskaze namjere o zasnivanju
radnog odnosa' (tač. a, which does not ask for full time), with 'biografije i bibliografije' (tač. b). In force 3 March 2015
(čl. 7). -/
def intentsProve : Norm Applicant File :=
  { source := stateSource
    enacted := 20150303
    scope := fun s => s.appliesForEntry = true
    deontic := .permission fun s f =>
      Enough s.institute ((f.fullTime.add f.partTime).add f.intents) ∧ f.biographies = true }

/-- Rulebook čl. 4 st. 3, sixth indent, with čl. 3 st. 2 tač. c and st. 3. Condition: an application for entry (čl. 4 st. 1).
Duty: to file proof that the organisation has the required number 'u radnom odnosu sa punim radnim vremenom'. The indent was
written by 18/22, in force 30 September 2022. -/
def employmentProof : Norm Applicant File :=
  { source := cantonSource
    enacted := 20220930
    scope := fun s => s.appliesForEntry = true
    deontic := .duty fun s f => Enough s.institute f.fullTime }

def nobody : Staff := { titled := 0, associates := 0, others := 0 }

/-- A newly founded institute of chemistry that employs no researcher yet. -/
def newInstitute : Applicant :=
  { institute := .research, appliesForEntry := true, employed := nobody }

/-- It files statements of intent of two researchers in a scientific title and two research associates. -/
def statements : File :=
  { fullTime := nobody, partTime := nobody, intents := { titled := 2, associates := 2, others := 0 },
    biographies := true }

theorem collide : Collide intentsProve employmentProof newInstitute := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, statements, ?_, ?_⟩
  · exact ⟨by simp [Enough, newInstitute, statements, nobody, Staff.add, Staff.total], rfl⟩
  · simp [employmentProof, Enough, newInstitute, statements, nobody, Staff.total]

/-- **BIH-1265.** A newly founded institute in Tuzla applies for entry and files signed statements of intent, with biographies
and bibliographies, of two researchers in a scientific title and two research associates who will leave their present
employers. By the instruction these are the proof of the required number that goes with the application; by the rulebook the
file lacks the proof it must contain, and the application is rejected unless it is supplied. The acts belong to two legal
orders and neither yields in its text, so no rule reconciles them. -/
theorem conflict : GenuineConflict intentsProve employmentProof :=
  ⟨newInstitute, collide, unsettled_of_order_ne (by simp [intentsProve, employmentProof, stateSource, cantonSource]) id id⟩

/-- A file is truthful about full-time staff: it shows no more of them than the applicant employs. -/
def Truthful (s : Applicant) (f : File) : Prop :=
  f.fullTime.total ≤ s.employed.total

/-- The new institute cannot cure the file by other documents: no truthful file meets the rulebook before it employs its
researchers, while the statements are a truthful file that the instruction accepts. -/
theorem new_institute_cannot_comply :
    Truthful newInstitute statements ∧
    ∀ f, Truthful newInstitute f → ¬ Enough newInstitute.institute f.fullTime := by
  refine ⟨Nat.le_refl 0, fun f ht he => ?_⟩
  have h4 : 4 ≤ f.fullTime.total := he.1
  have h0 : f.fullTime.total ≤ 0 := ht
  omega

/-- What the conflict rests on: the instruction gives a choice. An institute that already employs the researchers can file
their contracts and honour both, so if the instruction only listed documents to which a canton may add, nothing would collide. -/
theorem contracts_honour_both (s : Applicant) (f : File) (hb : f.biographies = true)
    (hf : Enough s.institute f.fullTime) :
    Enough s.institute ((f.fullTime.add f.partTime).add f.intents) ∧ f.biographies = true := by
  refine ⟨?_, hb⟩
  cases hi : s.institute <;> rw [hi] at hf <;>
    simp only [Enough, Staff.add, Staff.total] at hf ⊢ <;> omega

end BihLaw.Findings.Bih1265
