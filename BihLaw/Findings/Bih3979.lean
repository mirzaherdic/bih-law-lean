import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3979 (rejected): personal support plan for a child with difficulties in Unsko-sanski kanton: drawn up at most six months after entry in the register (Pedagoški standardi i normativi za osnovno obrazovanje čl. 37 st. 1 tač. c) vs issued only after at least six months of assessment (čl. 35 st. 3)

Formalized in MH-3213. Act: Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24).

* čl. 37 st. 1 tač. c: 'izrada lično usmjerenog plana podrške najkasnije do 6 mjeseci nakon upisa u Registar procjene'.
* čl. 35 st. 3: 'Stručna tijela … izdaju lično usmjereni plan podrške nakon najmanje 6 mjeseci procjene djeteta'.

The Pravilnik o procjeni, praćenju i upućivanju djece s teškoćama ili invaliditetom (13/25), made under čl. 23 st. 9 of the primary law on the work of
the same body, repeats both rules (čl. 24 st. 1 tač. 3, čl. 21 st. 3) and says when the assessment starts:

* čl. 4 st. 1: 'Proces procjene djeteta formalno započinje prvom detekcijom razvojnih rizika kod djeteta od strane stručnjaka'; st. 2 has that expert then
  inform the body or send the parent to it with a request.
* čl. 30: 'Evidenciju o djeci koja su u procesu procjene vodi stručno tijelo u vidu Registra.'

So a child is entered in the register when the assessment is already running, and at the end of the sixth month after the entry at least six months of
assessment have passed. Nothing collides, for two separate reasons:

1. Drawing up ('izrada') and issuing ('izdavanje') are two steps with their own time limits: a latest day for the first, an earliest for the second
   (`not_genuine`, for every start of the assessment).
2. Even if they are one act, a plan made on the last day of the time limit meets both (`no_collision_single_act`).

Both are inferences from the words. The collision the candidate described needs one act and an assessment that starts after the entry
(`conflict_if_single_act_and_late_start`). Days are counted from any fixed day; six months are `sixMonths` days from either start, and the proofs do not
depend on the number.
-/

namespace BihLaw.Findings.Bih3979

def sixMonths : Nat := 183

structure Child where
  /-- The day the assessment started. -/
  assessmentStart : Nat
  /-- The day of entry in the register. -/
  registered : Nat
  deriving Repr

structure Plan where
  drawnUp : Nat
  issued : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- čl. 37 st. 1 tač. c, quoted above: a latest day for drawing up the plan. -/
def drawUp : Norm Child Plan :=
  { source := src "čl. 37 st. 1 tač. c"
    enacted := 20240619
    scope := fun _ => True
    deontic := .duty fun s c => c.drawnUp ≤ s.registered + sixMonths }

/-- čl. 35 st. 3, quoted above: an earliest day for issuing the plan, which has been drawn up by then. -/
def issue : Norm Child Plan :=
  { source := src "čl. 35 st. 3"
    enacted := 20240619
    scope := fun _ => True
    deontic := .duty fun s c => s.assessmentStart + sixMonths ≤ c.issued ∧ c.drawnUp ≤ c.issued }

/-- Two steps: a plan drawn up on the last day allowed and issued once six months of assessment have passed honours both, whenever the
assessment started. -/
theorem not_genuine : ¬ GenuineConflict drawUp issue := fun ⟨s, ⟨_, _, h⟩, _⟩ =>
  h { drawnUp := s.registered + sixMonths, issued := s.assessmentStart + sixMonths + (s.registered + sixMonths) }
    ⟨Nat.le_refl _, Nat.le_add_right _ _, Nat.le_add_left _ _⟩

/-- čl. 35 st. 3 with drawing up and issuing read as one act. -/
def issueSingleAct : Norm Child Plan :=
  { issue with deontic := .duty fun s c => s.assessmentStart + sixMonths ≤ c.issued ∧ c.drawnUp = c.issued }

/-- One act: where the assessment did not start after the entry in the register (rulebook 13/25 čl. 4 st. 1, čl. 30), a plan made on the last
day allowed honours both. -/
theorem no_collision_single_act (s : Child) (h : s.assessmentStart ≤ s.registered) : ¬ Collide drawUp issueSingleAct s :=
  fun hc => hc.2.2 { drawnUp := s.registered + sixMonths, issued := s.registered + sixMonths }
    ⟨Nat.le_refl _, Nat.add_le_add_right h _, rfl⟩

/-- Control, the candidate's case: one act, and an assessment that starts a month after the entry. -/
theorem conflict_if_single_act_and_late_start : GenuineConflict drawUp issueSingleAct :=
  ⟨{ assessmentStart := 31, registered := 0 },
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, by
      intro c ⟨h1, h2, h3⟩
      simp only [sixMonths] at h1 h2
      omega⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3979
