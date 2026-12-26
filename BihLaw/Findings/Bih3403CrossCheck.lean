import BihLaw.Defeasible

/-!
# BIH-3403, cross-check (MH-2398): persons who meet the conditions for an old-age pension may not do the licensed work

Second, independent formalization, written from the claim and the articles in `corpus/` only.

One provision, two rulebooks: 'Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je … ispunilo uvjete za prestanak radnog
odnosa, odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja, radnik koji obavlja poslove direktora u drugom pravnom licu ili
radnik koji je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika Srpska.'

Who acts: the authorised organisation that decides who does the licensed work. The rulebooks bind it (čl. 5, čl. 12 / čl. 9; else its licence is
taken away), the state law binds 'sva fizička ili pravna lica' (čl. 2 st. 2). Conduct (`Bool`): the person is given the work.
No clause orders the norms: the FBiH Zakon o zaštiti na radu (79/20), under which both rulebooks were made, does not give way to other laws.

Age: the FBiH pension law čl. 40 gives the pension at 65 with 15 years of insurance (or 20 years of pension service), or with 40 years of insurance at
any age. The Zakon o radu čl. 94 tač. c and d end the contract at the same points, unless the parties agree otherwise. Only the first limb turns on age, so
the equal treatment norm here covers only persons whom that limb alone excludes.
-/

namespace BihLaw.Findings.Bih3403CrossCheck

/-- The licensed work. -/
inductive Work where
  /-- 'stručni poslovi' of čl. 4 of the rulebook 23/21 (inspections, tests, training, risk assessment) -/
  | safety
  /-- the 'stručni nalaz' of čl. 4 of the rulebook 24/21 -/
  | finding
  deriving Repr, DecidableEq

structure Assignment where
  work : Work
  age : Nat
  /-- 'staž osiguranja', full years -/
  insuranceYears : Nat
  /-- 'penzijski staž', full years -/
  pensionYears : Nat
  /-- Years by which insurance counted with increased duration lowers the age limit (pension law čl. 41). -/
  increase : Nat
  /-- Education, experience and examination are there, and the person would be given the work if younger. -/
  chosenButForAge : Bool
  deriving Repr

/-- The age limit: 65, lowered by the increase (čl. 41), 'najviše do 45 godina života' (čl. 42 st. 2). -/
def ageLimit (s : Assignment) : Nat := max 45 (65 - s.increase)

/-- Pension law čl. 40, first limb: 'kada navrši 65 godina života i najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina penzijskog staža'. -/
def byAge (s : Assignment) : Prop := ageLimit s ≤ s.age ∧ (15 ≤ s.insuranceYears ∨ 20 ≤ s.pensionYears)

/-- Second limb: 'ili kada navrši 40 godina staža osiguranja bez obzira na godine života'. -/
def byInsurance (s : Assignment) : Prop := 40 ≤ s.insuranceYears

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

/-- Čl. 5 tač. d, with the legitimate aim and the proportion its second sentence asks for. `Holds`: the ban is such a measure. By its words it is not:
it ends no employment and gives no pension, it forbids certain work to a person who may go on working (Zakon o radu čl. 94 tač. c). -/
def retirementAge : OpenTerm Assignment :=
  { term := "određuju maksimalnu starosnu dob najprimjereniju za prekid radnog odnosa i određuju starosnu dob kao uslov za penzionisanje"
    source := stateLaw "čl. 5 tač. d"
    decidedBy := "the court in the suit of čl. 12"
    why := "the exception needs a legitimate aim and a reasonable proportion, and whether a ban on certain work is an age for ending employment is a judgment" }

/-- Čl. 12 st. 2 (24/21: čl. 9), first case: 'lice koje je u skladu sa propisima iz oblasti radnih odnosa i penzijskog i invalidskog osiguranja
ispunilo uvjete za prestanak radnog odnosa, odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja'. Meeting the conditions is
enough; the pension need not be claimed. Only the old-age pension is modelled. -/
def pensionBan (w : Work) : Norm Assignment Bool :=
  { source := rulebook w (match w with | .safety => "čl. 12 st. 2" | .finding => "čl. 9")
    enacted := inForce w
    scope := fun s => s.work = w ∧ (byAge s ∨ byInsurance s)
    deontic := .duty fun _ c => c = false }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje … starosna dob'; čl. 6 tač. a: 'pristup zaposlenju, zanimanju'.
Conditions encoded: only the age limit excludes the person (a younger one with the same insurance is not excluded), and the person would be given the
work if younger. Exceptions: čl. 5, first sentence, tač. b and d. -/
def equalTreatment : Norm Assignment Bool :=
  { source := stateLaw "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => byAge s ∧ ¬ byInsurance s ∧ s.chosenButForAge = true
    exceptions := [{ source := stateLaw "čl. 5", holds := fun s => justified.Holds s },
      { source := stateLaw "čl. 5 tač. b", holds := fun s => determining.Holds s },
      { source := stateLaw "čl. 5 tač. d", holds := fun s => retirementAge.Holds s }]
    deontic := .duty fun _ c => c = true }

/-- An engineer of 66 with 30 years of insurance, whose contract goes on by agreement. -/
def witness (w : Work) : Assignment :=
  { work := w, age := 66, insuranceYears := 30, pensionYears := 30, increase := 0, chosenButForAge := true }

theorem witness_byAge (w : Work) : byAge (witness w) := by
  simp only [byAge, ageLimit, witness]; decide

theorem witness_not_byInsurance (w : Work) : ¬ byInsurance (witness w) := by
  simp [byInsurance, witness]

/-- The organisation may not give the engineer the work; the state law forbids refusing it for age. If no exception of čl. 5 covers the ban, no conduct
honours both. -/
theorem conflict_each (w : Work) (h0 : ¬ justified.Holds (witness w)) (h1 : ¬ determining.Holds (witness w)) (h2 : ¬ retirementAge.Holds (witness w)) :
    GenuineConflict (pensionBan w) equalTreatment := by
  refine ⟨witness w, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (witness_byAge w)⟩, ⟨⟨witness_byAge w, witness_not_byInsurance w, rfl⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by cases w <;> decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h0 hh
  · exact h1 hh
  · exact h2 hh

/-- **The conflict**, for the rulebook 23/21. `conflict_each .finding` is the same for the rulebook 24/21. -/
theorem conflict (h0 : ¬ justified.Holds (witness .safety)) (h1 : ¬ determining.Holds (witness .safety)) (h2 : ¬ retirementAge.Holds (witness .safety)) :
    GenuineConflict (pensionBan .safety) equalTreatment :=
  conflict_each .safety h0 h1 h2

/-- Control: where čl. 5, first sentence, covers the difference, the state law forbids nothing and nothing collides. -/
theorem no_collision_if_justified (w : Work) (s : Assignment) (h : justified.Holds s) :
    ¬ Collide (pensionBan w) equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Control: the same engineer at 60 is not excluded, so it is the age that decides. -/
theorem younger_not_excluded (w : Work) : ¬ (pensionBan w).applies { witness w with age := 60 } := by
  intro h
  have := h.1.2
  simp only [byAge, byInsurance, ageLimit, witness] at this
  revert this; decide

end BihLaw.Findings.Bih3403CrossCheck
