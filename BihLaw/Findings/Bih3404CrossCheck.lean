import BihLaw.Defeasible

/-!
# BIH-3404, cross-check (MH-2398): persons with changed working capacity may not do the licensed work

Second, independent formalization, written from the claim and the articles in `corpus/` only.

One provision, two rulebooks: 'Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je … ispunilo uvjete za prestanak radnog
odnosa, odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja, radnik koji obavlja poslove direktora u drugom pravnom licu ili
radnik koji je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika Srpska.'

Who acts: the authorised organisation that decides who does the licensed work. The rulebooks bind it (čl. 5, čl. 12 / čl. 9; else its licence is
taken away), the state law binds 'sva fizička ili pravna lica' (čl. 2 st. 2). Conduct (`Bool`): the person is given the work.
No clause orders the norms: the FBiH Zakon o zaštiti na radu (79/20), under which both rulebooks were made, does not give way to other laws.

Disability: 'prava iz penzijskog i invalidskog osiguranja' are those of the FBiH pension law čl. 4 st. 1, among them tač. c, 'prava osiguranika sa
promijenjenom radnom sposobnošću' (another post, retraining, pay compensation: čl. 52 to 55). Whoever is found to have a changed working capacity (čl. 48
st. 2) meets the conditions for them (čl. 52 st. 1), although able to work full time in another post. So the ban, read as written, reaches that person.

The other reading. The ban may mean only rights that go with the end of employment (the pensions): 'uvjete za prestanak radnog odnosa, odnosno uvjete za
sticanje prava …'. The words 'prava iz penzijsko-invalidskog osiguranja' name no such limit, but 'odnosno' can explain the first condition by the second.
`Reading` carries both; `no_collision_if_pension_only` shows that the conflict rests on the first.
-/

namespace BihLaw.Findings.Bih3404CrossCheck

/-- The licensed work. -/
inductive Work where
  /-- 'stručni poslovi' of čl. 4 of the rulebook 23/21 (inspections, tests, training, risk assessment) -/
  | safety
  /-- the 'stručni nalaz' of čl. 4 of the rulebook 24/21 -/
  | finding
  deriving Repr, DecidableEq

/-- What 'uvjete za sticanje prava iz penzijsko-invalidskog osiguranja' covers. -/
inductive Reading where
  /-- every right of čl. 4 st. 1 of the pension law -/
  | anyRight
  /-- only the old-age and invalidity pension, which go with the end of employment -/
  | pensionOnly
  deriving Repr, DecidableEq

structure Assignment where
  work : Work
  /-- Čl. 48 st. 2: permanent changes in health, not able to do the former post, able to work full time in another that fits the person's training. -/
  changedCapacity : Bool
  /-- Čl. 40 or čl. 58: the conditions for an old-age or invalidity pension are met. -/
  meetsPensionConditions : Bool
  /-- The person's health allows the licensed work ('radnim naporom koji ne ugrožava njegovo zdravstveno stanje'). -/
  ableToDoTheWork : Bool
  /-- Education, experience and examination are there, and the person would be given the work without the disability. -/
  chosenButForDisability : Bool
  deriving Repr

/-- The conditions for a right from the insurance are met. -/
def meetsRightConditions (r : Reading) (s : Assignment) : Prop :=
  s.meetsPensionConditions = true ∨ (r = .anyRight ∧ s.changedCapacity = true)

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

/-- Čl. 12 st. 2 (24/21: čl. 9), first case: 'lice koje je … ispunilo uvjete za prestanak radnog odnosa, odnosno uvjete za sticanje prava iz
penzijsko-invalidskog osiguranja', on the reading `r`. It makes no exception for a person able to do the work. -/
def capacityBan (r : Reading) (w : Work) : Norm Assignment Bool :=
  { source := rulebook w (match w with | .safety => "čl. 12 st. 2" | .finding => "čl. 9")
    enacted := inForce w
    scope := fun s => s.work = w ∧ meetsRightConditions r s
    deontic := .duty fun _ c => c = false }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje … invaliditet'; čl. 6 tač. a: 'pristup zaposlenju, zanimanju'. The state
law does not define 'invaliditet'; the pension law calls changed working capacity from permanent changes in health 'invalidnost' (čl. 48 st. 1).
Conditions encoded: a person with such a disability, not in line for a pension, able to do this work, who would be given it otherwise. Exceptions:
čl. 5, first sentence and tač. b. Tač. f is about accommodations in favour of the person. -/
def equalTreatment : Norm Assignment Bool :=
  { source := stateLaw "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.changedCapacity = true ∧ s.meetsPensionConditions = false ∧ s.ableToDoTheWork = true ∧ s.chosenButForDisability = true
    exceptions := [{ source := stateLaw "čl. 5", holds := fun s => justified.Holds s },
      { source := stateLaw "čl. 5 tač. b", holds := fun s => determining.Holds s }]
    deontic := .duty fun _ c => c = true }

/-- An electrical engineer found unable to go on working at heights, with full capacity for office and laboratory work, who applies to do the licensed work
and meets every other condition. -/
def witness (w : Work) : Assignment :=
  { work := w, changedCapacity := true, meetsPensionConditions := false, ableToDoTheWork := true, chosenButForDisability := true }

/-- The organisation may not give the engineer the work; the state law forbids refusing it for the disability. If no exception of čl. 5 covers the ban, no
conduct honours both. -/
theorem conflict_each (w : Work) (h0 : ¬ justified.Holds (witness w)) (h1 : ¬ determining.Holds (witness w)) :
    GenuineConflict (capacityBan .anyRight w) equalTreatment := by
  refine ⟨witness w, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by cases w <;> decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h0 hh
  · exact h1 hh

/-- **The conflict**, for the rulebook 23/21. `conflict_each .finding` is the same for the rulebook 24/21. -/
theorem conflict (h0 : ¬ justified.Holds (witness .safety)) (h1 : ¬ determining.Holds (witness .safety)) :
    GenuineConflict (capacityBan .anyRight .safety) equalTreatment :=
  conflict_each .safety h0 h1

/-- Control: where čl. 5, first sentence, covers the difference, the state law forbids nothing and nothing collides. -/
theorem no_collision_if_justified (w : Work) (s : Assignment) (h : justified.Holds s) :
    ¬ Collide (capacityBan .anyRight w) equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Control: if the ban reaches only those who meet the conditions for a pension, the two norms never meet. -/
theorem no_collision_if_pension_only (w : Work) (s : Assignment) : ¬ Collide (capacityBan .pensionOnly w) equalTreatment s := by
  intro h
  have hn : s.meetsPensionConditions = false := h.2.1.1.2.1
  rcases h.1.1.2 with hp | ⟨hr, _⟩
  · exact Bool.noConfusion (hn.symm.trans hp)
  · cases hr

end BihLaw.Findings.Bih3404CrossCheck
