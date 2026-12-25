import BihLaw.Defeasible

/-!
# BIH-1337, cross-check (MH-1585)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

The state instruction lets a research organisation prove its staff, for the entry in the register, by employment
contracts or by statements of intent to enter employment. The law of Kanton Sarajevo asks a new institute, on its
only way into the cantonal Register, for proof that it has ten employees.
-/

namespace BihLaw.Findings.Bih1337CrossCheck

inductive Body where
  /-- a newly founded 'naučnoistraživački institut kao ustanova' -/
  | newInstitute
  /-- an institute that exists already and is checked again (law, čl. 19 st. 1 tač. i, čl. 37 st. 11) -/
  | existingInstitute
  /-- an organisational unit of a higher education institution -/
  | universityUnit
  deriving DecidableEq

/-- An application to the cantonal ministry for science. -/
structure Application where
  body : Body
  inKantonSarajevo : Bool
  /-- the founding began under the earlier rules (law, čl. 37 st. 4) -/
  begunUnderEarlierLaw : Bool
  /-- the application is the one on which the entry in the register of research organisations is decided -/
  leadsToEntry : Bool

/-- The researchers the enclosed documents show. -/
structure StaffProof where
  /-- researchers with an employment contract with the institute -/
  contracts : Nat
  /-- of these, registered with the pension insurance ('prijava PIO/MIO') -/
  pensionEntries : Nat
  /-- researchers who gave a statement of intent to enter employment and have no contract -/
  intents : Nat
  /-- employed researchers with a doctorate and election to a rank in the field -/
  employedDoctors : Nat
  /-- employed researchers with a master's degree and election to a rank in the field -/
  employedMasters : Nat
  /-- the elections to ranks were carried out under the law and the statute -/
  electionsDone : Bool
  /-- biographies and bibliographies are enclosed -/
  biographies : Bool

/-- 'najmanje deset zaposlenika' (law, čl. 19 st. 1 tač. d). The instruction leaves the number open ('potrebnom broju
naučnih radnika'), so the canton's number is used for both norms. -/
def neededStaff : Nat := 10

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
    gazette := "Službene novine Kantona Sarajevo 26/16", article }

def instruction (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o metodološkim okvirima i principima za izradu pravilnika o minimalnim uvjetima za obavljanje naučnoistraživačke djelatnosti i bavljenje naučnoistraživačkim radom",
    gazette := "Službeni glasnik BiH 17/15", article }

/-- Instruction čl. 2 st. 1: 'Nadležna ministarstva za nauku u entitetima i kantonima … provode postupak upisa u
odgovarajuće registre naučnoistraživačkih organizacija'; st. 2: 'Uz zahtjev za upis u registar dostavlja se …
d) dokaze o osiguranom potrebnom broju naučnih radnika u skladu sa članom 5.' čl. 5 st. 1: these 'sadrže: a) ugovore
o radu naučnih radnika sa naučnom organizacijom ili iskaze namjere o zasnivanju radnog odnosa sa naučnom
organizacijom; b) biografije i bibliografije naučnih radnika.' 'ili': each researcher may be shown either way.

It binds the canton: 'Entiteti, kantoni i Brčko Distrikt … dužni su, sukladno naputcima …, donijeti svoje …
pravilnik o minimalnim uvjetima' (framework law, čl. 12 st. 2); the cantonal ministries 'donijet će ili uskladiti
postojeće propise o uvjetima za obavljanje naučne djelatnosti, u skladu sa ovim uputstvom' (čl. 6).

It speaks of every research organisation asking for entry, with no exception. -/
def contractsOrIntents : Norm Application StaffProof :=
  { source := instruction "čl. 2 st. 2 tač. d, čl. 5 st. 1"
    enacted := 20150303
    scope := fun s => s.leadsToEntry = true
    deontic := .permission fun _ c => neededStaff ≤ c.contracts + c.intents ∧ c.biographies = true }

/-- Law čl. 19 st. 1: 'Uz zahtjev za provjeru ispunjenosti uslova za početak rada i nastavak rada osnivač … dostavlja:
… d) dokaz da ima najmanje deset zaposlenika iz reda naučnoistraživačkog osoblja od kojih najmanje 30% zaposlenika sa
stepenom doktora nauka i izborom u zvanje … i najmanje 30% zaposlenika sa stepenom magistra i izborom u zvanje …;
f) dokaz da su izvršeni izbori u naučna i istraživačka zvanja … (ugovori o radu; prijava PIO/MIO)'.

The request for the check is the application for entry: 'Na osnovu rješenja o ispunjenosti uslova za početak rada
novoosnovani … institut kao ustanova upisuje se u Registar' (st. 7; rulebook 22/22, čl. 2 and čl. 3 st. 2), and
neither act knows another request. A person who only intends to enter employment is no 'zaposlenik'. -/
def tenEmployees : Norm Application StaffProof :=
  { source := law "čl. 19 st. 1 tač. d, f, st. 7"
    enacted := 20160708
    scope := fun s => s.body = .newInstitute ∧ s.inKantonSarajevo = true ∧ s.begunUnderEarlierLaw = false ∧
      s.leadsToEntry = true
    deontic := .duty fun _ c =>
      neededStaff ≤ c.contracts ∧ c.contracts ≤ c.pensionEntries ∧
      30 * c.contracts ≤ 100 * c.employedDoctors ∧ 30 * c.contracts ≤ 100 * c.employedMasters ∧
      c.electionsDone = true }

/-- A new institute in Kanton Sarajevo applies for the check that leads to its entry. -/
def application : Application :=
  { body := .newInstitute, inKantonSarajevo := true, begunUnderEarlierLaw := false, leadsToEntry := true }

/-- Six researchers under contract and insured (two doctors, two masters), four with statements of intent. All that
the law asks is there except that four of the ten are not employed yet. -/
def sixAndFour : StaffProof :=
  { contracts := 6, pensionEntries := 6, intents := 4, employedDoctors := 2, employedMasters := 2,
    electionsDone := true, biographies := true }

/-- The founder of `application` encloses `sixAndFour`. The instruction accepts it (contracts or statements of intent
for the ten needed); the law does not (six employees, not ten). State and cantonal norms are of different legal
orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict contractsOrIntents tenEmployees := by
  refine ⟨application, ⟨?_, ?_, sixAndFour, by decide, by decide⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl rfl
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩
  · exact unsettled_of_order_ne (by decide) id id

/-! ## Controls: what the finding rests on -/

/-- The clash is about the statements of intent alone: proof the law accepts always shows enough staff for the
instruction, so a founder who has employed all ten meets both. -/
theorem law_proof_enough_for_instruction (s : Application) (c : StaffProof) (hb : c.biographies = true)
    (f g : Application → StaffProof → Prop)
    (hf : contractsOrIntents.deontic = .permission f) (hg : tenEmployees.deontic = .duty g) (h : g s c) : f s c := by
  cases hf
  cases hg
  exact ⟨Nat.le_trans h.1 (Nat.le_add_right _ _), hb⟩

/-- If the request for the check were not the application for entry, the norms would govern different applications.
The law has no separate request for entry (čl. 19 st. 7), so this is not its case. -/
theorem no_collision_if_separate (s : Application) (h : s.leadsToEntry = false) :
    ¬ Collide contractsOrIntents tenEmployees s := by
  intro hc
  have h1 : s.leadsToEntry = true := hc.1.1
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih1337CrossCheck
