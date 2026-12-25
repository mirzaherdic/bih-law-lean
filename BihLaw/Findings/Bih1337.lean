import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1337: proof of the number of researchers of a new research institute on the way to its entry in the register: contracts or statements of intent (state instruction 17/15) vs only proof of ten employees (Kanton Sarajevo research law čl. 19)

Formalized in MH-1290; the common question is decided as in its twins BIH-1265 (Tuzlanski kanton, MH-1266) and BIH-1717
(Unsko-sanski kanton, MH-1267, whose law has the same čl. 19 and whose model is taken over here).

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

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Kantona Sarajevo 26/16):
* čl. 19 st. 1: 'Uz zahtjev za provjeru ispunjenosti uslova za početak rada i nastavak rada osnivač naučnoistraživačkog
  instituta kao ustanove Ministarstvu dostavlja: … d) dokaz da ima najmanje deset zaposlenika iz reda naučnoistraživačkog
  osoblja od kojih najmanje 30% zaposlenika sa stepenom doktora nauka … i najmanje 30% zaposlenika sa stepenom magistra …;
  f) dokaz da su izvršeni izbori u naučna i istraživačka zvanja … (ugovori o radu; prijava PIO/MIO)';
* st. 7: 'Na osnovu rješenja o ispunjenosti uslova za početak rada novoosnovani naučnoistraživački institut kao ustanova
  upisuje se u Registar'.

Pravilnik o postupku upisa i brisanja … (Službene novine Kantona Sarajevo 22/22), made under čl. 19 st. 8 of the law:
* čl. 2: 'Upis … u Registar vrši se na osnovu rješenja … kojim se utvrđuje ispunjenost uslova za početak rada i dalji rad … na
  način i u postupku utvrđenim Zakonom … i ovim pravilnikom.' It names no application for the entry and no documents.

Modelling choices.
* **What collides is the file, not the entry**, as in BIH-1265. The instruction does not say that whoever files these documents
  must be entered, and the module writes no such duty into it.
* **Two readings the result rests on.** (1) 'Ili' in čl. 5 st. 1 tač. a of the instruction gives the applicant a choice between
  two proofs, which čl. 6 obliges the canton to keep; were it only a list to which a canton may add a stricter proof, contracts
  would honour both (`contracts_honour_both`). (2) The file of čl. 19 st. 1 is the file of the 'postupak upisa' of čl. 2 of the
  instruction, although the law calls the application one for the check before the start of work: the entry follows from the
  decision on it (čl. 19 st. 7), 'u postupku utvrđenim Zakonom' (rulebook 22/22 čl. 2), and neither the law nor the rulebook
  names another application or condition for a new institute's entry; the founding act,
  premises, equipment and staff of čl. 2 st. 2 of the instruction are asked for here; and the instruction is on the minimum
  conditions for carrying out research, which are what this check is about. Did the instruction reach only a separate
  application for entry, nothing would collide (`no_collision_if_separate`).
* Situation: the founder of a research institute as an institution ('ustanova'). Units of higher education institutions are
  left out for both norms.
  So are institutes whose founding began under the earlier rules, by which it ends (law čl. 37 st. 4).
* The 'potreban broj' is the canton's own, for both norms: the instruction leaves it to other rules. Researchers are counted by
  their highest degree, with an election to the matching title; titles are proved separately (tač. f, whose bracket names the proofs of employment).
-/

namespace BihLaw.Findings.Bih1337

/-- Research staff ('iz reda naučnoistraživačkog osoblja'). -/
structure Staff where
  /-- Doctors of science elected to a title in the field. -/
  doctors : Nat
  /-- Masters of science elected to a title in the field. -/
  masters : Nat
  /-- The other research staff. -/
  others : Nat
  deriving Repr

def Staff.total (g : Staff) : Nat := g.doctors + g.masters + g.others

def Staff.add (g h : Staff) : Staff :=
  { doctors := g.doctors + h.doctors, masters := g.masters + h.masters, others := g.others + h.others }

/-- The number the law requires, tač. d: 'najmanje deset … od kojih najmanje 30% zaposlenika sa stepenom doktora nauka i
izborom u zvanje … i najmanje 30% zaposlenika sa stepenom magistra i izborom u zvanje'. -/
def Enough (g : Staff) : Prop :=
  10 ≤ g.total ∧ 3 * g.total ≤ 10 * g.doctors ∧ 3 * g.total ≤ 10 * g.masters

/-- What the founder applies for. -/
inductive Application where
  /-- The check of the conditions for the start of work of a new institute, on whose decision its entry follows. -/
  | startOfWork
  /-- The check of the conditions for the continuation of work (čl. 19 st. 1); no entry follows from it. -/
  | continuation
  /-- An application for entry in the register and nothing else. Neither the law nor the rulebook 22/22 names one. -/
  | separateEntry
  deriving Repr, DecidableEq

structure Founder where
  application : Application
  /-- The research staff the institute employs on the day of the application. -/
  employed : Staff
  deriving Repr

/-- What the founder files to prove the number of researchers. -/
structure File where
  /-- Researchers shown to be employed by the institute, with their contracts. -/
  contracts : Staff
  /-- Entries in pension and disability insurance ('prijava PIO/MIO') of the employed researchers. -/
  insurance : Bool
  /-- Researchers not employed, with a statement of intent to enter employment with the institute. -/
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
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Kantona Sarajevo 26/16",
    article := "čl. 19 st. 1 tač. d, f, st. 7" }

/-- Instruction čl. 2 st. 2 tač. d with čl. 5 st. 1. Condition: 'Uz zahtjev za upis u registar', in the 'postupak upisa' a
cantonal ministry conducts (čl. 2 st. 1), read as reaching the application on whose decision the entry follows. Allowed: to
prove the required number by 'ugovore o radu … ili iskaze namjere o zasnivanju radnog odnosa' (tač. a), with 'biografije i
bibliografije' (tač. b). In force 3 March 2015 (čl. 7). -/
def intentsProve : Norm Founder File :=
  { source := stateSource
    enacted := 20150303
    scope := fun s => s.application = .startOfWork ∨ s.application = .separateEntry
    deontic := .permission fun _ f => Enough (f.contracts.add f.intents) ∧ f.biographies = true }

/-- Čl. 19 st. 1 tač. d and f. Condition: an application of the founder for the check of the conditions 'za početak rada i nastavak
rada'. Duty: to file proof that the institute has the ten employees of tač. d; tač. f names the contracts and the insurance
entries. In force on the eighth day after publication on 30 June 2016 (čl. 39). -/
def employeesProof : Norm Founder File :=
  { source := cantonSource
    enacted := 20160708
    scope := fun s => s.application = .startOfWork ∨ s.application = .continuation
    deontic := .duty fun _ f => Enough f.contracts ∧ f.insurance = true }

def nobody : Staff := { doctors := 0, masters := 0, others := 0 }

/-- The founder of a new institute that employs no researcher yet. -/
def newInstitute : Founder := { application := .startOfWork, employed := nobody }

/-- The file holds statements of intent of four doctors, three masters and three other researchers. -/
def statements : File :=
  { contracts := nobody, insurance := false, intents := { doctors := 4, masters := 3, others := 3 }, biographies := true }

theorem collide : Collide intentsProve employeesProof newInstitute := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl), statements, ?_, ?_⟩
  · exact ⟨by simp [Enough, statements, nobody, Staff.add, Staff.total], rfl⟩
  · simp [employeesProof, Enough, statements, nobody, Staff.total]

/-- **BIH-1337.** A newly founded institute in Sarajevo has its premises, equipment and statute, and its founder files signed
statements of intent, with biographies and bibliographies, of ten elected researchers (four doctors, three masters) who will
leave their present employers. By the instruction these prove the required number in the procedure that leads to the register; by
the law the file lacks the proof it must contain, that the institute has ten employees. The acts belong to two legal orders and
neither yields in its text, so no rule reconciles them. -/
theorem conflict : GenuineConflict intentsProve employeesProof :=
  ⟨newInstitute, collide, unsettled_of_order_ne (by simp [intentsProve, employeesProof, stateSource, cantonSource]) id id⟩

/-- A truthful file shows no more employees than the institute has. -/
def Truthful (s : Founder) (f : File) : Prop :=
  f.contracts.total ≤ s.employed.total

/-- The new institute cannot cure the file by other documents before it employs its researchers, while the statements are a
truthful file. -/
theorem new_institute_cannot_comply :
    Truthful newInstitute statements ∧ ∀ f, Truthful newInstitute f → ¬ Enough f.contracts := by
  refine ⟨Nat.le_refl 0, fun f ht he => ?_⟩
  have h10 : 10 ≤ f.contracts.total := he.1
  have h0 : f.contracts.total ≤ 0 := ht
  omega

/-- Reading (1): contracts of the required staff alone honour both norms, so without the choice nothing would collide. -/
theorem contracts_honour_both (f : File) (hb : f.biographies = true) (hi : f.intents = nobody)
    (hf : Enough f.contracts) : Enough (f.contracts.add f.intents) ∧ f.biographies = true := by
  refine ⟨?_, hb⟩
  rw [hi]
  simpa [Enough, Staff.add, Staff.total, nobody] using hf

/-- The instruction read as reaching only an application for entry and nothing else. -/
def intentsProveSeparate : Norm Founder File :=
  { intentsProve with scope := fun s => s.application = .separateEntry }

/-- Reading (2): on that narrower reading the two norms never govern the same application. -/
theorem no_collision_if_separate (s : Founder) : ¬ Collide intentsProveSeparate employeesProof s := by
  rintro ⟨⟨ha, _⟩, ⟨hb, _⟩, _⟩
  have ha' : s.application = .separateEntry := ha
  have hb' : s.application = .startOfWork ∨ s.application = .continuation := hb
  simp [ha'] at hb'

end BihLaw.Findings.Bih1337
