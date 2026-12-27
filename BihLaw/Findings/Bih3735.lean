import BihLaw.Defeasible

/-!
# BIH-3735 (rejected): Brčko worker who fails the health conditions of a post of increased risk: no ground for dismissal (Zakon o sigurnosti i zaštiti zdravlja radnika na radu čl. 43 st. 4) vs dismissal of a worker unable to perform the duties of employment (Zakon o radu čl. 112 st. 1 tač. b)

Rejected in MH-2471: the labour law gives way to a special law by its own words.

* Safety law čl. 43 st. 4: 'Neispunjavanje potrebnih zdravstvenih uslova za rad na radnom mjestu s povećanim rizikom ne može biti razlog za otkaz ugovora o radu.'
* Labour law čl. 112 st. 1: 'Poslodavac može, uz propisani otkazni rok, otkazati radniku ugovor o radu ako za to postoje opravdani razlozi i to: … b) ako radnik nije u mogućnosti da izvršava svoje
  obaveze iz radnog odnosa'. St. 2: only if the worker was told at least fifteen days before 'i ako se ne može osnovano očekivati od poslodavca da zaposli radnika na druge poslove ili da ga
  prekvalifikuje i dokvalifikuje za rad na drugim poslovima'.
* Labour law čl. 1: 'Ovim zakonom propisuju se prava, obaveze i odgovornosti iz radnog odnosa i drugi odnosi po osnovu rada u Brčko distriktu Bosne i Hercegovine (u daljnjem tekstu: Distrikt), ako
  posebnim zakonom nije drugačije određeno.' In force since 1. 1. 2020 (čl. 181).

**Reading taken.** The safety law is a special law for safety at work, and its čl. 43 st. 4 lays down something else for one case of dismissal. So the labour law's general article leaves that case to it:
the clause is written as an exception of the power to dismiss (`not_genuine`). An older rule that is strictly narrower is the special law such a clause makes room for (docs/method/conflicts.md, the same
treatment as for čl. 344 st. 1 of the RS law on real rights). This is an inference: the clause does not name the safety law. The practical result is that the ban stands.

**The other readings.** 'Nije u mogućnosti' covers ill health more easily than the RS words do, so here the result rests on the clause. If the item is read without health, nothing meets
(`no_collision_if_not_health`). Without the clause the conflict would be genuine (`genuine_without_clause`). Changed working capacity found by the assessment body (labour law čl. 87) is another fact and is
not decided here.
-/

namespace BihLaw.Findings.Bih3735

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
  /-- The conditions of čl. 112 st. 2: told fifteen days before, no other work or retraining can be expected. -/
  stepsTaken : Bool
  deriving Repr, DecidableEq

inductive Step where
  | dismiss
  | keep
  deriving Repr, DecidableEq

/-- Safety law čl. 43 st. 4 (quoted above). Condition: the ground is the unfitness for a post of increased risk. Compliant: no dismissal. Adopted 24. 7. 2013; the day of publication was not found, so the last day of that year is taken. -/
def noDismissal : Norm Worker Step :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o sigurnosti i zaštiti zdravlja radnika na radu",
                gazette := "Službeni glasnik Brčko distrikta BiH 20/13, 7/21", article := "čl. 43 st. 4" }
    enacted := 20131231
    scope := fun w => w.ground = .unfitForRiskPost
    deontic := .duty fun _ c => c = .keep }

def labourSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)", article }

/-- The labour law's rule (quoted above) without its clause. Condition: a lack of ability, health included. Allowed: dismissal once the steps are taken. -/
def mayDismissNoClause : Norm Worker Step :=
  { source := labourSource "čl. 112 st. 1 tač. b, st. 2"
    enacted := 20200101
    scope := fun w => w.ground ≠ .none
    deontic := .permission fun w c => c = .keep ∨ w.stepsTaken = true }

/-- The same rule with the clause of čl. 1: the special law's case is taken out. -/
def mayDismiss : Norm Worker Step :=
  { mayDismissNoClause with
    exceptions := [{ source := labourSource "čl. 1", holds := fun w => w.ground = .unfitForRiskPost }] }

/-- A welder fails the periodic examination; the employer told them fifteen days before and cannot be expected to give other work or retraining. -/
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

end BihLaw.Findings.Bih3735
