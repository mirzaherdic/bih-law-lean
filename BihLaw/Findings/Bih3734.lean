import BihLaw.Defeasible

/-!
# BIH-3734 (rejected): RS worker who fails the special health conditions of a post of increased risk: no ground for dismissal (Zakon o zaštiti na radu čl. 43 st. 4) vs dismissal for lacking the abilities needed for the job (Zakon o radu čl. 179 st. 1 tač. 1)

Rejected in MH-2471: the labour law gives way to a special law by its own words.

* Safety law čl. 43 st. 4: 'Neispunjavanje posebnih zdravstvenih uslova za rad na radnom mjestu sa povećanim rizikom ne može biti razlog za otkaz ugovora o radu.'
* Labour law čl. 179 st. 1: 'Poslodavac može radniku da otkaže ugovor o radu ako za to postoji opravdan razlog, i to: 1) ako ne ostvaruje rezultate rada ili nema potrebna znanja i sposobnosti za
  obavljanje poslova na kojima radi'. Čl. 181: only after a written warning, instructions and a reasonable time, 'ako radnik ne poboljša rad u ostavljenom roku, a poslodavac ne može da mu obezbijedi
  drugi odgovarajući posao'.
* Labour law čl. 1 st. 1: 'Ovim zakonom uređuju se radni odnosi, prava, obaveze i odgovornosti iz radnog odnosa i drugi odnosi po osnovu rada u Republici Srpskoj, ako posebnim zakonima nije
  drugačije određeno.'

**Reading taken.** The safety law is a special law for safety at work, and its čl. 43 st. 4 lays down something else for one case of dismissal. So the labour law's general article leaves that case to it:
the clause is written as an exception of the power to dismiss (`not_genuine`). An older rule that is strictly narrower is the special law such a clause makes room for (docs/method/conflicts.md, the same
treatment as for čl. 344 st. 1 of the RS law on real rights). This is an inference: the clause does not name the safety law. The practical result is that the ban stands.

**The other readings.** 'Sposobnosti' may mean skill and not health, which the warning and the time to improve of čl. 181 suggest; then nothing meets (`no_collision_if_not_health`). Without the clause the
conflict would be genuine (`genuine_without_clause`). Reduced working capacity found by the competent body (labour law čl. 117) is another fact and is not decided here.
-/

namespace BihLaw.Findings.Bih3734

/-- Why the worker can no longer do the job. -/
inductive Ground where
  /-- The periodic examination found that the health conditions of the worker's post of increased risk are not met. -/
  | unfitForRiskPost
  /-- Any other lack of ability. -/
  | otherInability
  /-- No lack of ability. -/
  | none
  deriving Repr, DecidableEq

/-- A worker the employer wants to dismiss on that ground. -/
structure Worker where
  ground : Ground
  /-- The steps of čl. 181: warning, instructions, time to improve, no other suitable work. -/
  stepsTaken : Bool
  deriving Repr, DecidableEq

inductive Step where
  | dismiss
  | keep
  deriving Repr, DecidableEq

/-- Safety law čl. 43 st. 4 (quoted above). Condition: the ground is the unfitness for a post of increased risk. Compliant: no dismissal. Published 4. 1. 2008, in force on the eighth day. -/
def noDismissal : Norm Worker Step :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti na radu",
                gazette := "Službeni glasnik Republike Srpske 1/08, 13/10", article := "čl. 43 st. 4" }
    enacted := 20080112
    scope := fun w => w.ground = .unfitForRiskPost
    deontic := .duty fun _ c => c = .keep }

def labourSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26", article }

/-- The labour law's rule (quoted above) without its clause. Condition: a lack of ability, health included. Allowed: dismissal once the steps are taken. -/
def mayDismissNoClause : Norm Worker Step :=
  { source := labourSource "čl. 179 st. 1 tač. 1, čl. 181"
    enacted := 20160120
    scope := fun w => w.ground ≠ .none
    deontic := .permission fun w c => c = .keep ∨ w.stepsTaken = true }

/-- The same rule with the clause of čl. 1 st. 1: the special law's case is taken out. -/
def mayDismiss : Norm Worker Step :=
  { mayDismissNoClause with
    exceptions := [{ source := labourSource "čl. 1 st. 1", holds := fun w => w.ground = .unfitForRiskPost }] }

/-- A crane operator fails the periodic examination; the warning and the time have passed and there is no other suitable work. -/
def witness : Worker := { ground := .unfitForRiskPost, stepsTaken := true }

theorem not_genuine : ¬ GenuineConflict mayDismiss noDismissal :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.Mem.head _) h.1.2.1.1

/-- Control: without the clause the earlier special rule and the later general one point opposite ways, and the conflict would be genuine. -/
theorem genuine_without_clause : GenuineConflict mayDismissNoClause noDismissal :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl (fun h => Ground.noConfusion h), Norm.applies_of_no_exceptions rfl rfl,
    .dismiss, .inr rfl, fun h => Step.noConfusion h⟩,
   (unsettled_specialis_posterior (a := noDismissal) (b := mayDismissNoClause)
     ⟨rfl, rfl, fun t h h' => Ground.noConfusion ((h : t.ground = .unfitForRiskPost).symm.trans h'),
      { witness with ground := .otherInability }, fun h => Ground.noConfusion h, fun h => Ground.noConfusion h⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩).symm⟩

/-- The labour law read as speaking of other abilities than health: nothing collides either. -/
def mayDismissOtherOnly : Norm Worker Step := { mayDismissNoClause with scope := fun w => w.ground = .otherInability }

theorem no_collision_if_not_health (w : Worker) : ¬ Collide mayDismissOtherOnly noDismissal w :=
  fun ⟨h, h', _⟩ => Ground.noConfusion ((h.1 : w.ground = .otherInability).symm.trans h'.1)

end BihLaw.Findings.Bih3734
