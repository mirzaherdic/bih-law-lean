import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0663: employment contract of academic staff for a fixed term, the period of election (Okvirni zakon o visokom obrazovanju čl. 33 st. 4) vs a contract of indefinite duration at the staff member's request (Tuzlanski kanton Zakon o visokom obrazovanju čl. 85 st. 3–4)

Formalized in MH-734.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 33:
* st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.'
* st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na
  koji je izabran. Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa svakim članom
  akademskog osoblja koji je izabran u isto ili više akademsko zvanje.'

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25; the amending laws applied to the consolidated text), čl. 85:
* st. 2: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme i to na period za koji
  je izabrano. …'
* st. 3: 'Ako je to za njega povoljnije, sa licem iz stava (2) ovog člana, na njegov zahtjev, zaključit će se ugovor o radu
  na neodređeno vrijeme, s tim da takav ugovor prestaje ukoliko lice nije steklo uslove za napredovanje u više akademsko
  zvanje ili nije reizabrano u isto zvanje.'
* st. 4: 'Po zahtjevu za zaključivanje ugovora o radu na neodređeno vrijeme iz stava (3) ovog člana, rektor/direktor javne
  visokoškolske ustanove dužan je isti zaključiti najkasnije u roku od tri mjeseca od dana podnošenja zahtjeva.' 

Modelling choices.
* Situation: a member of the academic staff concluding an employment contract with an institution in the canton: the
  period of election, whether elected permanently, whether the institution is public, whether the person asks for a
  contract of indefinite duration.
* Conduct: the contract concluded: its term in months (`none`: indefinite duration), whether it ends when the person is
  not promoted or re-elected, and the months from the request to its conclusion.
* **'na određeno vrijeme' is the legal form of the contract** (`FormReading.legalForm`, the reading the theorem rests on).
  The framework uses the pair of labour-law terms in one article: 'na neodređeno vrijeme' for the full professor (st. 2),
  'na određeno vrijeme' for the rest (st. 4), and adds the length separately ('i to na period na koji je izabran'); if
  only the tie to the period mattered, the first words would be idle. Its second sentence draws the consequence of the
  form: the contract ends with the period and the institution concludes a new one after an election. The TK law opposes
  the same two terms (st. 2 against st. 3), and its indefinite contract runs on after a re-election without a new one.
  On the other reading (`tieToElection`: a contract that ends without re-election is enough)
  `no_collision_tieToElection` proves that nothing collides, so the finding depends on this choice.
* 'Ako je to za njega povoljnije' is an `OpenTerm`: the law does not say how the two contracts are compared.
* Permanent election: the framework's st. 2 (full professor) is an `Exception` of st. 4, written for everyone elected
  permanently, so also the college professor of st. 3 (BIH-0366); this only narrows the framework norm. TK st. 3 speaks of
  the person of st. 2, elected for a period.
* Theological institutions are outside both laws (framework čl. 65 st. 1, TK čl. 160 st. 1): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0663

/-- A member of the academic staff concluding a contract with an institution in Tuzlanski kanton. -/
structure Staff where
  /-- The period of election in months (a docent: 60). -/
  electedMonths : Nat
  /-- Elected permanently ('trajno'). -/
  permanent : Bool
  /-- The institution is public ('javne visokoškolske ustanove', TK čl. 85 st. 4). -/
  publicInstitution : Bool
  /-- The person has asked for a contract of indefinite duration. -/
  requested : Bool
  /-- The institution is a theological faculty or school. -/
  theological : Bool
  deriving Repr

/-- The contract concluded. -/
structure Contract where
  /-- Its term in months; `none` is a contract of indefinite duration ('na neodređeno vrijeme'). -/
  term : Option Nat
  /-- It ends if the person is not promoted or re-elected (TK čl. 85 st. 3). -/
  endsWithoutElection : Bool
  /-- Months from the request to its conclusion. -/
  concludedAfter : Nat
  deriving Repr

/-- How framework čl. 33 st. 4 'na određeno vrijeme, i to na period na koji je izabran' is read. -/
inductive FormReading where
  /-- The contract itself is a fixed-term one, for the period of election. -/
  | legalForm
  /-- It is enough that employment depends on the election. -/
  | tieToElection
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Staff :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- TK čl. 160 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole.' -/
def tkTheological : Exception Staff :=
  { source := tkSource "čl. 160 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 33 st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.' Written for everyone
elected permanently. -/
def permanentlyElected : Exception Staff :=
  { source := frameworkSource "čl. 33 st. 2", holds := fun s => s.permanent = true }

/-- 'Ako je to za njega povoljnije' (TK čl. 85 st. 3). -/
def moreFavourable : OpenTerm Staff :=
  { term := "Ako je to za njega povoljnije"
    source := tkSource "čl. 85 st. 3"
    decidedBy := "the rector or director deciding on the request, under review by the court in an employment dispute"
    why := "the law gives no measure for comparing the fixed-term and the indefinite contract" }

/-- What the framework asks of the contract under each reading. -/
def FormReading.meets : FormReading → Staff → Contract → Prop
  | .legalForm, s, c => c.term = some s.electedMonths
  | .tieToElection, s, c => c.term = some s.electedMonths ∨ c.endsWithoutElection = true

/-- Framework čl. 33 st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to
na period na koji je izabran.'

Conditions encoded: a member of the academic staff concluding a contract (the situation type). Exceptions: permanent
election (st. 2), čl. 65. Compliant: as the reading says. -/
def frameworkFixedTerm (r : FormReading) : Norm Staff Contract :=
  { source := frameworkSource "čl. 33 st. 4"
    scope := fun _ => True
    exceptions := [permanentlyElected, frameworkTheological]
    deontic := .duty fun s c => r.meets s c }

/-- TK čl. 85 st. 3 with st. 4: 'na njegov zahtjev, zaključit će se ugovor o radu na neodređeno vrijeme, s tim da takav
ugovor prestaje ukoliko lice nije steklo uslove za napredovanje … ili nije reizabrano'; 'najkasnije u roku od tri mjeseca'.

Conditions encoded: elected for a period ('lice iz stava (2)'); a public institution (st. 4); the request; the
indefinite contract more favourable to the person (open term). Exception: čl. 160 st. 1. Compliant: a contract of
indefinite duration with that ground for ending, concluded within three months. -/
def tkIndefinite : Norm Staff Contract :=
  { source := tkSource "čl. 85 st. 3, 4"
    scope := fun s => s.permanent = false ∧ s.publicInstitution = true ∧ s.requested = true ∧ moreFavourable.Holds s
    exceptions := [tkTheological]
    deontic := .duty fun _ c => c.term = none ∧ c.endsWithoutElection = true ∧ c.concludedAfter ≤ 3 }

/-- Witness: a docent elected for five years at the University of Tuzla (a hypothetical case) who asks for a contract of
indefinite duration. -/
def witness : Staff :=
  { electedMonths := 60, permanent := false, publicInstitution := true, requested := true, theological := false }

theorem framework_applies (r : FormReading) : (frameworkFixedTerm r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  rcases List.mem_cons.mp he with h | h
  · subst h; exact Bool.noConfusion
  · cases List.mem_singleton.mp h
    exact Bool.noConfusion

theorem tk_applies (h : Determined [moreFavourable] witness) : tkIndefinite.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, h moreFavourable (List.mem_singleton.mpr rfl)⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness, if the indefinite contract is the more favourable one for the docent, the TK law obliges the rector to
conclude a contract of indefinite duration within three months; the framework asks for a contract for the five years of
the election. No contract has a term of 60 months and none. Different legal orders and no deferring clause: genuine, on
the reading that 'na određeno vrijeme' is the form of the contract. -/
theorem conflict (h : Determined [moreFavourable] witness) :
    GenuineConflict (frameworkFixedTerm .legalForm) tkIndefinite := by
  refine ⟨witness, ⟨framework_applies _, tk_applies h, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨hf, ht, _⟩
  have hf' : c.term = some witness.electedMonths := hf
  rw [ht] at hf'
  cases hf'

/-- On the other reading the TK contract meets the framework too, in every situation: nothing collides. -/
theorem no_collision_tieToElection (s : Staff) :
    ¬ Collide (frameworkFixedTerm .tieToElection) tkIndefinite s := by
  intro ⟨_, _, h⟩
  exact h { term := none, endsWithoutElection := true, concludedAfter := 0 }
    ⟨Or.inr rfl, rfl, rfl, by decide⟩

/-- Control: without a request TK čl. 85 st. 3 does not govern (st. 2 asks for the fixed term, as the framework does). -/
theorem no_collision_without_request (r : FormReading) :
    ¬ Collide (frameworkFixedTerm r) tkIndefinite { witness with requested := false } := by
  intro ⟨_, ⟨⟨_, _, h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0663
