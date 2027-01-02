import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4088: who may be elected rector: a full professor who meets the conditions of the university applied to (Okvirni zakon o visokom obrazovanju čl. 18 st. 2) vs only one already permanently employed there (Brčko Zakon o visokom obrazovanju čl. 54 st. 2)

Formalized in MH-3552, on a stated reading of the framework; the other reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 18 st. 1: 'Rektora javnog univerziteta bira senat na osnovu javnog konkursa.'
* čl. 18 st. 2: 'Za rektora može biti izabran nastavnik u naučnonastavnom zvanju redovnog profesora koji ispunjava uslove za
  to zvanje na univerzitetu na kojem se prijavljuje.'
* čl. 22: institutions, 'u skladu s odredbama ovog zakona', have the right 'izabrati svoja upravna i rukovodna tijela'.

Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni
tekst), 4/26; 4/26 did not change these provisions):
* čl. 54 st. 2: the framework's sentence, 'i koji se na tom univerzitetu nalazi u radnom odnosu na neodređeno vrijeme'.
* čl. 55 st. 2, 4: the senate elects the rector of a university founded by the District, 'na osnovu javnog konkursa'.

Modelling choices.
* Situation: the senate of a university founded by the District elects its rector after a public competition; one applicant.
  Framework čl. 18 st. 1 speaks of public universities, so private ones are left out of the situation type, for both norms
  alike.
* Conduct: whether the senate elects the applicant (`Bool`).
* The framework (`Reading`), the finding's main doubt:
  - `.whoever`, on which the theorem rests: st. 2 says who may be elected, with all the conditions. It measures the applicant by
    the conditions 'na univerzitetu na kojem se prijavljuje', which someone already holding the title there has met, and
    st. 1 asks for a public competition; both expect applicants from elsewhere. The right of čl. 22 is the institution's,
    not the legislator's.
  - `.minimum`: st. 2 states the least a rector must be, and a law may ask for more. Then the framework lets someone be
    elected only where the law's further condition is met too, and `no_collision_minimum` proves that nothing collides.
* Theological institutions are outside both laws (framework čl. 65 st. 1, District čl. 163 st. 1): an `Exception` of each.
* Binding force: framework čl. 63 names only Republika Srpska and the cantons; for the District the duty to conform rests on
  Statut čl. 1 st. 4 ('Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija
  Bosne i Hercegovine'), which does not make the collision disappear (as in the certified BIH-0333, 0334). Whether the State
  may regulate higher education in this detail is not decided here. District čl. 158 calls in the framework law only for
  matters the District law does not regulate. No clause orders the norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4088

/-- An applicant in the public competition for rector of a university founded by the District. -/
structure Applicant where
  /-- Holds the scientific-teaching title of full professor. -/
  fullProfessor : Bool
  /-- Meets the conditions for that title at the university applied to. -/
  meetsConditions : Bool
  /-- Employed at that university for an indefinite time. -/
  permanentThere : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- How framework čl. 18 st. 2 is read. -/
inductive Reading where
  /-- It says who may be elected, with all the conditions. -/
  | whoever
  /-- It states the least a rector must be; a law may add conditions. -/
  | minimum
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Applicant :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- District čl. 163 st. 1: 'Ovaj zakon ne primjenjuje se na teološke fakultete, visoke teološke škole i akademije.' -/
def brckoTheological : Exception Applicant :=
  { source := brckoSource "čl. 163 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 18 st. 2 (quoted above). Conditions encoded: a full professor who meets the conditions for that title at the
university applied to; on `.minimum` also the condition the law adds. Exception: čl. 65 st. 1. Allowed: the senate elects the
applicant. -/
def framework (r : Reading) : Norm Applicant Bool :=
  { source := frameworkSource "čl. 18 st. 2"
    scope := fun s => s.fullProfessor = true ∧ s.meetsConditions = true ∧ (r = .minimum → s.permanentThere = true)
    exceptions := [frameworkTheological]
    deontic := .permission fun _ elected => elected = true }

/-- District čl. 54 st. 2 (quoted above). Conditions encoded: none beyond the situation type (every applicant for rector).
Exception: čl. 163 st. 1. Compliant: nobody is elected but a full professor who meets the conditions and is permanently
employed at that university. -/
def brckoLaw : Norm Applicant Bool :=
  { source := brckoSource "čl. 54 st. 2"
    scope := fun _ => True
    exceptions := [brckoTheological]
    deontic := .duty fun s elected =>
      elected = true → s.fullProfessor = true ∧ s.meetsConditions = true ∧ s.permanentThere = true }

/-- Witness: a full professor of a university in another city, who meets the conditions for the title at a university founded
by the District, applies to its public competition for rector (a hypothetical case). -/
def witness : Applicant :=
  { fullProfessor := true, meetsConditions := true, permanentThere := false, theological := false }

theorem framework_applies : (framework .whoever).applies witness :=
  ⟨⟨rfl, rfl, fun h => Reading.noConfusion h⟩, by simp [framework, frameworkTheological, witness]⟩

theorem brcko_applies : brckoLaw.applies witness :=
  ⟨trivial, by simp [brckoLaw, brckoTheological, witness]⟩

/-- The framework lets the senate elect the professor from the other city; the District law does not, for want of permanent
employment at the university. Different legal orders and no clause that gives way: genuine, on the reading `.whoever`. -/
theorem conflict : GenuineConflict (framework .whoever) brckoLaw :=
  ⟨witness, ⟨framework_applies, brcko_applies, true, rfl, fun h => Bool.noConfusion (h rfl).2.2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading nothing collides in any situation. -/
theorem no_collision_minimum (s : Applicant) : ¬ Collide (framework .minimum) brckoLaw s :=
  fun ⟨⟨⟨h1, h2, h3⟩, _⟩, _, _, _, hn⟩ => hn fun _ => ⟨h1, h2, h3 rfl⟩

/-- Control: an applicant permanently employed at the university may be elected under both laws. -/
theorem no_collision_employed (r : Reading) (s : Applicant) (h : s.permanentThere = true) :
    ¬ Collide (framework r) brckoLaw s :=
  fun ⟨⟨⟨h1, h2, _⟩, _⟩, _, _, _, hn⟩ => hn fun _ => ⟨h1, h2, h⟩

end BihLaw.Findings.Bih4088
