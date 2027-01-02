import BihLaw.Patterns.Numeric

/-!
# BIH-3190: temporary suspension of a judge or prosecutor unable to do the work because of a mental, emotional or physical state: decided by the Council (Poslovnik VSTV čl. 110 st. 1) vs by the First-instance Disciplinary Commission (Zakon o VSTV čl. 79 st. 1, 77 tač. e)

Formalized in MH-2198.

* Poslovnik čl. 110 st. 1: 'U slučajevima nesposobnosti sudije ili tužioca iz člana 75. stav (1) Zakona, Ured disciplinskog tužioca iznijet će predmet za privremeno udaljenje od vršenja dužnosti Vijeću koje donosi odluku.'
* Zakon čl. 79 st. 1: 'Odluku o privremenom udaljenju od vršenja dužnosti u skladu s odredbama čl. 76. i 77. ovog zakona donosi Prvostepena disciplinska komisija Vijeća.' Čl. 77 tač. e: 'ako je vršenje službenih dužnosti otežano zbog
  njegovog mentalnog, emocionalnog ili fizičkog stanja.'
* Zakon čl. 75 st. 1: 'Ured disciplinskog tužioca istražuje i zastupa pred Vijećem predmete koji se odnose na fizičku, emocionalnu, mentalnu ili drugu nesposobnost sudije ili tužioca koja zahtijeva trajno ili privremeno udaljavanje …'

**One case under both.** Work that the state of health makes impossible is made harder by it: the case is one of čl. 77 tač. e and of čl. 75 st. 1. The scopes cross: work made harder but still possible is only in čl. 77; 'druga nesposobnost'
(no matter of health) only in čl. 75.

**Is čl. 75 a regime of its own?** It says before whom the Office presents the case, not who decides on a temporary suspension; čl. 79 st. 1 says that, for every ground of čl. 77, and čl. 79 st. 2 builds the appeal to the Second-instance
Commission on it. Čl. 75 st. 1 also covers permanent removal and the end of the term, which are for the Council. So no exception of čl. 79 is read into it. This is an inference: čl. 75 st. 3 gives the Council 'široka ovlaštenja'. On the other
reading nothing collides (`apart_if_own_regime`).

**'Vijeću koje donosi odluku'.** The law uses 'Vijeće' also for what its bodies do (čl. 17 tač. 6, čl. 55). In čl. 110 it is read as the Council itself: st. 2 names the First-instance Commission where it means it, and čl. 108 writes
'Vijeće/Disciplinska komisija' for two who may decide. But st. 2 has the Commission 'ponovo' consider the case, which fits the other reading too; then nothing collides (`apart_if_through_bodies`).

**First decision only.** Extensions are left out: čl. 110 st. 2 gives one to the Commission, čl. 76 st. 2 of the law another to the Council.

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16 and 62 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision (`unsettled_of_rank_ne`).
Neither article gives way to the other.
-/

namespace BihLaw.Findings.Bih3190

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- Why the suspension is asked for. -/
inductive Ground where
  /-- the mental, emotional or physical state makes the work impossible for a time -/
  | healthUnable
  /-- that state makes the work harder, but not impossible -/
  | healthHarder
  /-- another incapacity, not a state of health -/
  | otherIncapacity
  /-- custody, criminal investigation, indictment, dismissal or disciplinary proceedings (čl. 76 st. 1, 77 tač. a–d) -/
  | proceedings
  deriving DecidableEq, Repr

/-- A temporary suspension of a judge or prosecutor that is to be decided on. -/
structure Suspension where
  ground : Ground
  /-- the first decision, not an extension -/
  firstDecision : Bool
  deriving DecidableEq, Repr

/-- Who decides. -/
inductive Body where
  | council
  | firstInstanceCommission
  deriving DecidableEq, Repr

/-- Čl. 110 st. 1 with čl. 75 st. 1 of the law (quoted above). Conditions: first decision; the ground is an incapacity of čl. 75 st. 1. Compliant: the Council decides. -/
def councilDecides : Norm Suspension Body :=
  { source := rules "čl. 110 st. 1"
    scope := fun s => s.firstDecision = true ∧ (s.ground = .healthUnable ∨ s.ground = .otherIncapacity)
    deontic := .duty fun _ b => b = .council }

/-- Čl. 79 st. 1 with čl. 76 and 77 (quoted above). Conditions: first decision; a ground of čl. 76 or 77. Compliant: the First-instance Disciplinary Commission decides. -/
def commissionDecides : Norm Suspension Body :=
  { source := lawOnCouncil "čl. 79 st. 1; čl. 77 tač. e"
    scope := fun s => s.firstDecision = true ∧ s.ground ≠ .otherIncapacity
    deontic := .duty fun _ b => b = .firstInstanceCommission }

def illJudge : Suspension := { ground := .healthUnable, firstDecision := true }

theorem council_applies : councilDecides.applies illJudge := Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩
theorem commission_applies : commissionDecides.applies illJudge := Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩

/-- Witness: a judge whose mental illness makes the work impossible for a time; the Office asks for a temporary suspension. The rules of procedure have the Council decide, the law the First-instance Commission. -/
theorem conflict : GenuineConflict councilDecides commissionDecides :=
  ⟨illJudge, ⟨council_applies, commission_applies, fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails commissionDecides councilDecides illJudge :=
  (superior_beats_posterior (a := commissionDecides) (b := councilDecides) rfl (by decide) (fun h => h) (fun h => h) commission_applies council_applies).2

/-- The law on the reading not taken: čl. 75 takes every incapacity out of čl. 79. -/
def commissionExceptIncapacity : Norm Suspension Body :=
  { commissionDecides with exceptions := [⟨lawOnCouncil "čl. 75 st. 1", fun s => s.ground = .healthUnable⟩] }

/-- Control: on that reading nothing collides. -/
theorem apart_if_own_regime (s : Suspension) : ¬ Collide councilDecides commissionExceptIncapacity s := by
  intro ⟨h1, h2, _⟩
  rcases h1.1.2 with h | h
  · exact h2.2 _ (List.mem_singleton.mpr rfl) h
  · exact h2.1.2 h

/-- The rules of procedure on the other reading not taken: the Council decides itself or through its disciplinary bodies. -/
def councilOrItsBodies : Norm Suspension Body :=
  { councilDecides with deontic := .duty fun _ _ => True }

/-- Control: on that reading the Commission's decision honours both. -/
theorem apart_if_through_bodies (s : Suspension) : ¬ Collide councilOrItsBodies commissionDecides s :=
  fun h => h.2.2 .firstInstanceCommission ⟨trivial, rfl⟩

end BihLaw.Findings.Bih3190
