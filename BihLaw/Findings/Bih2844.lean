import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2844: ritual slaughter in a slaughterhouse without stunning: allowed (čl. 16 st. 1) vs every animal must be stunned (čl. 17 st. 1 tač. d)

State Zakon o zaštiti i dobrobiti životinja (Službeni glasnik BiH 25/09, 9/18; 9/18 changed only čl. 9 and 43). Formalized in MH-2011.

* Čl. 16 st. 1: 'Životinja se smije klati samo ako je prije iskrvarenja bila omamljena, osim ako se radi o posebnom postupku klanja
  određenim vjerskim obredom ili ako je životinja u agoniji.' St. 4: 'Detaljne uslove za obavljanje ritualnog klanja propisat će Ured.'
* Čl. 17 st. 1: 'U klaonici se sa životinjama mora postupati na sljedeći način: … d) životinje moraju biti omamljene odgovarajućim
  postupcima neposredno prije klanja, kojim se moraju dovesti u stanje neosjetljivosti i u tom stanju usmrtiti.'
* Čl. 17 st. 5: 'Životinja se ne može zaklati ako nije izvršen veterinarski pregled prije klanja i ako nije omamljena na propisan i
  stručan način.'

Modelling choices.
* Situation: an animal is to be slaughtered. Conduct: whether it is slaughtered stunned, unstunned, or not at all.
* The exception of čl. 16 st. 1 is read as allowing slaughter without stunning in its two cases ('smije se klati samo ako …, osim
  ako'); st. 4 confirms it for the rite. The conditions of st. 4 are in a bylaw that is not in the corpus; the witness is taken to meet them.
* Čl. 17 st. 1 tač. d is limited to slaughterhouses and names no exception. The conditions cross: the rite outside a slaughterhouse,
  an ordinary slaughter inside one. So nothing orders the two (`conflict`).
* Čl. 17 st. 5 is not limited to slaughterhouses. Against it čl. 16 st. 1 is strictly narrower and prevails (`settled_st5`), and if 'ako
  nije … i ako nije' asks for both defects, an examined animal is not reached at all (`no_collision_st5_if_both`). The finding
  therefore rests on tač. d alone.

What the result rests on. No words say how the two articles of one chapter are joined:
* if the exception of čl. 16 st. 1 belongs to the duty to stun wherever the chapter repeats it, nothing collides (`no_conflict_if_exception_extends`);
* if čl. 16 st. 1 is compared whole, rule and exception together, tač. d is the special rule for slaughterhouses and prevails
  (`settled_if_article16_whole`).
-/

namespace BihLaw.Findings.Bih2844

/-- An animal is to be slaughtered. -/
structure Slaughter where
  /-- By a special procedure laid down by a religious rite (čl. 16 st. 1). -/
  rite : Bool
  /-- The animal is in agony (čl. 16 st. 1). -/
  agony : Bool
  /-- It takes place in a slaughterhouse ('U klaonici', čl. 17 st. 1). -/
  slaughterhouse : Bool
  /-- The veterinary examination before slaughter was made (čl. 17 st. 5). -/
  examined : Bool
  deriving Repr

inductive Act where
  | stunned
  | unstunned
  | notSlaughtered
  deriving Repr, DecidableEq

def zdz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- Čl. 16 st. 1, the exception (quoted above). Conditions: the religious rite, or an animal in agony. Allowed: slaughter without stunning. -/
def riteAllowed : Norm Slaughter Act :=
  { source := zdz "čl. 16 st. 1"
    enacted := 20090408
    scope := fun s => s.rite = true ∨ s.agony = true
    deontic := .permission fun _ c => c = .unstunned }

/-- Čl. 17 st. 1 tač. d (quoted above). Condition: in a slaughterhouse. Compliant: the animal is not slaughtered unstunned. -/
def stunInSlaughterhouse : Norm Slaughter Act :=
  { source := zdz "čl. 17 st. 1 tač. d"
    enacted := 20090408
    scope := fun s => s.slaughterhouse = true
    deontic := .duty fun _ c => c ≠ .unstunned }

/-- Witness: a sheep, examined by the veterinarian, slaughtered in a slaughterhouse by a religious rite. -/
def witness : Slaughter := { rite := true, agony := false, slaughterhouse := true, examined := true }

/-- The same rite outside a slaughterhouse: čl. 16 st. 1 only. -/
def riteElsewhere : Slaughter := { witness with slaughterhouse := false }

/-- An ordinary slaughter in a slaughterhouse: čl. 17 st. 1 tač. d only. -/
def ordinary : Slaughter := { witness with rite := false }

theorem collide : Collide riteAllowed stunInSlaughterhouse witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl rfl,
    ⟨.unstunned, rfl, fun h => h rfl⟩⟩

theorem ordinary_not_excepted : ¬ riteAllowed.scope ordinary := by
  intro h
  cases h with
  | inl h => exact Bool.noConfusion h
  | inr h => exact Bool.noConfusion h

/-- The witness in words: a sheep is slaughtered in a slaughterhouse by the procedure of a religious rite, without stunning. Čl. 16 st. 1
excepts that procedure from stunning; čl. 17 st. 1 tač. d has every animal in a slaughterhouse stunned before slaughter. One act, no
clause, and the conditions cross (the rite elsewhere; an ordinary slaughter in a slaughterhouse). -/
theorem conflict : GenuineConflict riteAllowed stunInSlaughterhouse :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := riteElsewhere) (Or.inl rfl) (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ordinary) rfl ordinary_not_excepted)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Čl. 17 st. 5 -/

/-- Čl. 17 st. 5 (quoted above), with stunning as a condition of its own. It names no place, so it reaches every slaughter. -/
def stunEverywhere : Norm Slaughter Act :=
  { source := zdz "čl. 17 st. 5"
    enacted := 20090408
    scope := fun _ => True
    deontic := .duty fun s c => (s.examined = false → c = .notSlaughtered) ∧ c ≠ .unstunned }

/-- Every case of the exception is a case of st. 5, which keeps the other slaughters: the exception prevails. -/
theorem settled_st5 : Settled riteAllowed stunEverywhere :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨ordinary, trivial, ordinary_not_excepted⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 17 st. 5 read as forbidding slaughter only where both the examination and the stunning are missing. -/
def stunOrExamine : Norm Slaughter Act :=
  { stunEverywhere with deontic := .duty fun s c => s.examined = false → c ≠ .unstunned }

/-- On that reading an examined animal is not reached. -/
theorem no_collision_st5_if_both (s : Slaughter) (h : s.examined = true) : ¬ Collide riteAllowed stunOrExamine s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

/-! ## The readings of tač. d not taken -/

/-- Čl. 17 st. 1 tač. d, were the exception of čl. 16 st. 1 to hold for it too. -/
def stunUnlessExcepted : Norm Slaughter Act :=
  { stunInSlaughterhouse with
    exceptions := [{ source := zdz "čl. 16 st. 1", holds := fun s => s.rite = true ∨ s.agony = true }] }

theorem no_conflict_if_exception_extends : ¬ GenuineConflict riteAllowed stunUnlessExcepted := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact hb.2 _ (List.mem_singleton.2 rfl) ha.1

/-- Čl. 16 st. 1 as one rule on every slaughter: stunned, or unstunned in the two excepted cases. -/
def article16Whole : Norm Slaughter Act :=
  { source := zdz "čl. 16 st. 1"
    enacted := 20090408
    scope := fun _ => True
    deontic := .permission fun s c => c = .stunned ∨ (c = .unstunned ∧ (s.rite = true ∨ s.agony = true)) }

/-- Compared so, tač. d is the narrower rule (slaughterhouses) and prevails: the rite without stunning would be left to other places. -/
theorem settled_if_article16_whole : Settled stunInSlaughterhouse article16Whole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨riteElsewhere, trivial, fun h => Bool.noConfusion h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2844
