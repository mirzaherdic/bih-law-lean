import BihLaw.Defeasible

/-!
# BIH-3402, cross-check (MH-2398): a worker insured through employment in Republika Srpska may not do the licensed work

Second, independent formalization, written from the claim and the articles in `corpus/` only.

One provision, two rulebooks: 'Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je … ispunilo uvjete za prestanak radnog
odnosa, odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja, radnik koji obavlja poslove direktora u drugom pravnom licu ili
radnik koji je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika Srpska.'

Who acts: the authorised organisation that decides who does the licensed work. The rulebooks bind it (čl. 5, čl. 12 / čl. 9; else its licence is
taken away), the state law binds 'sva fizička ili pravna lica' (čl. 2 st. 2). Conduct (`Bool`): the person is given the work.
No clause orders the norms: the FBiH Zakon o zaštiti na radu (79/20), under which both rulebooks were made, does not give way to other laws.

Who can be such a person although the organisation needs its own full-time staff: the specialist in occupational medicine or the psychologist, whom it
may engage by a contract with a health institution (23/21 čl. 11 st. 4, 24/21 čl. 8 st. 2). Those persons must meet the general conditions too
(čl. 11 st. 5, čl. 8 st. 5). The rulebooks do not ask that the health institution be in the Federation.

The entity of insurance is none of the grounds čl. 2 st. 1 names; the norm reaches it only as 'svaka druga okolnost', an open term here.
-/

namespace BihLaw.Findings.Bih3402CrossCheck

/-- The licensed work. -/
inductive Work where
  /-- 'stručni poslovi' of čl. 4 of the rulebook 23/21 (inspections, tests, training, risk assessment) -/
  | safety
  /-- the 'stručni nalaz' of čl. 4 of the rulebook 24/21 -/
  | finding
  deriving Repr, DecidableEq

/-- How the person would work for the organisation. -/
inductive Engagement where
  /-- employed by the organisation -/
  | ownWorker
  /-- a specialist in occupational medicine or a psychologist, through a contract with a health institution -/
  | contractWithHealthInstitution
  deriving Repr, DecidableEq

structure Assignment where
  work : Work
  engagement : Engagement
  /-- 'po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika Srpska' -/
  insuredThroughWorkInRS : Bool
  /-- Education, experience and examination are there, and the person would be given the work if registered in the Federation. -/
  chosenButForInsurance : Bool
  deriving Repr

def rulebook (work : Work) (article : String) : Source :=
  match work with
  | .safety =>
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu"
      gazette := "Službene novine Federacije BiH 23/21", article := article }
  | .finding =>
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom"
      gazette := "Službene novine Federacije BiH 24/21", article := article }

/-- In force on the day after publication: 23/21 of 24. 3. 2021 (čl. 26), 24/21 of 26. 3. 2021 (čl. 25). -/
def inForce : Work → Nat
  | .safety => 20210325
  | .finding => 20210327

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 2 st. 1, the open end of the list of grounds. `Holds`: registration for insurance through employment in the other entity, for which the
person is excluded, is such a circumstance. -/
def otherCircumstance : OpenTerm Assignment :=
  { term := "svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući ili ugrožava priznavanje, uživanje ili ostvarivanje na ravnopravnoj osnovi, prava i sloboda"
    source := stateLaw "čl. 2 st. 1"
    decidedBy := "the court in the suit of čl. 12"
    why := "the list of grounds is open; whether a ground it does not name is such a circumstance is a judgment" }

/-- Čl. 5, first sentence: 'Zakonske mjere i radnje neće se smatrati diskriminacijskim … ako su zasnovane na objektivnoj i razumnoj opravdanosti.'
`Holds`: excluding the person rests on such a justification.
Whether a minister's rulebook is a 'zakonska mjera' at all is left aside in favour of the rulebook. -/
def justified : OpenTerm Assignment :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateLaw "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable" }

/-- Čl. 5 tač. b, with the legitimate aim and the proportion its second sentence asks for. `Holds`: all of these are met. -/
def determining : OpenTerm Assignment :=
  { term := "takvo obilježje predstavlja stvarni i određujući uslov u pogledu izbora zvanja"
    source := stateLaw "čl. 5 tač. b"
    decidedBy := "the court in the suit of čl. 12"
    why := "whether the nature of the work makes the characteristic decisive, for a legitimate aim and in proportion to it, is a judgment" }

/-- Čl. 12 st. 2 (24/21: čl. 9), last case: 'radnik koji je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika Srpska'.
It holds for the organisation's own workers and, by čl. 11 st. 5 (24/21: čl. 8 st. 5), for those of the health institution. -/
def insuranceBan (w : Work) : Norm Assignment Bool :=
  { source := rulebook w (match w with | .safety => "čl. 12 st. 2, čl. 11 st. 5" | .finding => "čl. 9, čl. 8 st. 5")
    enacted := inForce w
    scope := fun s => s.work = w ∧ s.insuredThroughWorkInRS = true
    deontic := .duty fun _ c => c = false }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje'; čl. 6 tač. a: 'pristup zaposlenju, zanimanju'. Conditions encoded: the
person would be given the work but for the insurance, and that is a circumstance of čl. 2 st. 1. Exceptions: čl. 5, first sentence and tač. b. -/
def equalTreatment : Norm Assignment Bool :=
  { source := stateLaw "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.insuredThroughWorkInRS = true ∧ s.chosenButForInsurance = true ∧ otherCircumstance.Holds s
    exceptions := [{ source := stateLaw "čl. 5", holds := fun s => justified.Holds s },
      { source := stateLaw "čl. 5 tač. b", holds := fun s => determining.Holds s }]
    deontic := .duty fun _ c => c = true }

/-- A specialist in occupational medicine employed and insured in a health institution in Banja Luka, with the experience and the examination asked
for, whom the organisation wants to engage by a contract with that institution. -/
def witness (w : Work) : Assignment :=
  { work := w, engagement := .contractWithHealthInstitution, insuredThroughWorkInRS := true, chosenButForInsurance := true }

/-- The organisation may not give the doctor the work; the state law forbids refusing it for the insurance alone. If that is a circumstance of čl. 2
st. 1 and no exception of čl. 5 covers it, no conduct honours both. -/
theorem conflict_each (w : Work) (ho : Determined [otherCircumstance] (witness w)) (h0 : ¬ justified.Holds (witness w)) (h1 : ¬ determining.Holds (witness w)) :
    GenuineConflict (insuranceBan w) equalTreatment := by
  refine ⟨witness w, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl, ho _ (List.mem_singleton.mpr rfl)⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by cases w <;> decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h0 hh
  · exact h1 hh

/-- **The conflict**, for the rulebook 23/21. `conflict_each .finding` is the same for the rulebook 24/21. -/
theorem conflict (ho : Determined [otherCircumstance] (witness .safety)) (h0 : ¬ justified.Holds (witness .safety)) (h1 : ¬ determining.Holds (witness .safety)) :
    GenuineConflict (insuranceBan .safety) equalTreatment :=
  conflict_each .safety ho h0 h1

/-- Control: where čl. 5, first sentence, covers the difference, the state law forbids nothing and nothing collides. -/
theorem no_collision_if_justified (w : Work) (s : Assignment) (h : justified.Holds s) :
    ¬ Collide (insuranceBan w) equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

end BihLaw.Findings.Bih3402CrossCheck
