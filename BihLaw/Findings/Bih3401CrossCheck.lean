import BihLaw.Defeasible

/-!
# BIH-3401, cross-check (MH-2398): a licence only for a company or institution with its seat in the Federation

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Who acts: the Federal minister, on an application for a licence (čl. 4, 18, 19 of 23/21; čl. 4, 12 of 24/21). Conduct (`Bool`): the licence is
issued. The state law binds 'sve javne organe' (čl. 2 st. 2) of the entities (čl. 6). It protects 'bilo koje lice', and čl. 6 tač. k names 'odnose
između preduzeća i države', so a company is protected too.

The seat is none of the grounds čl. 2 st. 1 names. The norm reaches it only as 'svaka druga okolnost', which is an open term here.
-/

namespace BihLaw.Findings.Bih3401CrossCheck

/-- The licensed work. -/
inductive Work where
  /-- 'stručni poslovi' of čl. 4 of the rulebook 23/21 (inspections, tests, training, risk assessment) -/
  | safety
  /-- the 'stručni nalaz' of čl. 4 of the rulebook 24/21 -/
  | finding
  deriving Repr, DecidableEq

/-- Where the applicant has its seat. A branch in the Federation does not change the seat (čl. 7 of both rulebooks). -/
inductive Seat where
  | federation
  | republikaSrpska
  | brcko
  deriving Repr, DecidableEq

structure Application where
  work : Work
  seat : Seat
  /-- 'privrednom društvu ili ustanovi' -/
  companyOrInstitution : Bool
  /-- The staff, equipment, premises and methodology the rulebook asks for are there: with a seat in the Federation the licence would be issued. -/
  meetsAllOtherConditions : Bool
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

/-- Čl. 2 st. 1, the open end of the list of grounds. `Holds`: the seat of a company in the other entity or in Brčko, for which the licence is
refused, is such a circumstance. -/
def otherCircumstance : OpenTerm Application :=
  { term := "svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući ili ugrožava priznavanje, uživanje ili ostvarivanje na ravnopravnoj osnovi, prava i sloboda"
    source := stateLaw "čl. 2 st. 1"
    decidedBy := "the court in the suit of čl. 12"
    why := "the list of grounds is open; whether a ground it does not name is such a circumstance is a judgment" }

/-- Čl. 5, first sentence: 'Zakonske mjere i radnje neće se smatrati diskriminacijskim … ako su zasnovane na objektivnoj i razumnoj opravdanosti.'
`Holds`: refusing the licence for the seat rests on such a justification.
Whether a minister's rulebook is a 'zakonska mjera' at all is left aside in favour of the rulebook. -/
def justified : OpenTerm Application :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateLaw "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable" }

/-- Čl. 6 of each rulebook: 'Dozvola … može se izdati privrednom društvu ili ustanovi sa sjedištem na teritoriji Federacije Bosne i Hercegovine'.
Read with čl. 5 and čl. 21 st. 1 tač. a (24/21: čl. 14 st. 1 tač. a), a condition of the licence: without it the minister must refuse. -/
def seatRule (w : Work) : Norm Application Bool :=
  { source := rulebook w (match w with | .safety => "čl. 6" | .finding => "čl. 6")
    enacted := inForce w
    scope := fun s => s.work = w ∧ s.companyOrInstitution = true ∧ s.seat ≠ .federation
    deontic := .duty fun _ c => c = false }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje …'; st. 2: 'obavljanja privrednih aktivnosti'; čl. 6
tač. k: 'obavljanja privredne djelatnosti, uključujući pravo o tržišnoj konkurenciji, odnose između preduzeća i odnose između preduzeća i države'.
Conditions encoded: the applicant would have the licence but for a circumstance of čl. 2 st. 1. Exception: čl. 5, first sentence. Its tač. b is about
the choice of a profession and tač. a about temporary measures; the others are foreign to a seat. -/
def equalTreatment : Norm Application Bool :=
  { source := stateLaw "čl. 2 st. 1 i 2, čl. 6 tač. k"
    enacted := 20090805
    scope := fun s => s.companyOrInstitution = true ∧ s.meetsAllOtherConditions = true ∧ otherCircumstance.Holds s
    exceptions := [{ source := stateLaw "čl. 5", holds := fun s => justified.Holds s }]
    deontic := .duty fun _ c => c = true }

/-- A company with its seat in Banja Luka that has the staff, equipment, laboratory and methodology asked for. -/
def witness (w : Work) : Application :=
  { work := w, seat := .republikaSrpska, companyOrInstitution := true, meetsAllOtherConditions := true }

/-- The minister must refuse the company from Banja Luka; the state law has the same company licensed, since only its seat stands in the way. If the
seat is a circumstance of čl. 2 st. 1 and the exclusion has no objective and reasonable justification, no decision honours both. -/
theorem conflict_each (w : Work) (ho : Determined [otherCircumstance] (witness w)) (h0 : ¬ justified.Holds (witness w)) :
    GenuineConflict (seatRule w) equalTreatment := by
  refine ⟨witness w, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by simp [witness]⟩, ⟨⟨rfl, rfl, ho _ (List.mem_singleton.mpr rfl)⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by cases w <;> decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h0 hh

/-- **The conflict**, for the rulebook 23/21. `conflict_each .finding` is the same for the rulebook 24/21. -/
theorem conflict (ho : Determined [otherCircumstance] (witness .safety)) (h0 : ¬ justified.Holds (witness .safety)) :
    GenuineConflict (seatRule .safety) equalTreatment :=
  conflict_each .safety ho h0

/-- Control: where čl. 5, first sentence, covers the difference, the state law forbids nothing and nothing collides. -/
theorem no_collision_if_justified (w : Work) (s : Application) (h : justified.Holds s) :
    ¬ Collide (seatRule w) equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Control: a seat in the Federation is never refused under čl. 6. -/
theorem federation_not_excluded (w : Work) (s : Application) (h : s.seat = .federation) : ¬ (seatRule w).applies s :=
  fun ha => ha.1.2.2 h

end BihLaw.Findings.Bih3401CrossCheck
