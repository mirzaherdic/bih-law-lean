import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1443, cross-check (MH-1348)

Second formalization, written without reading `BihLaw.Findings.Bih1443` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1348 and the text in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(9/13 with 11/13, 2/14 and 6/17 applied by the project; no official consolidated text).

**The texts.**

* čl. 34 st. 3 tač. b: "nezadovoljavajuća – rukovoditelj tijela državne službe razrješava dužnosti državnog službenika,
  koji gubi status državnog službenika, bez prava primanja naknade zbog prestanka radnog odnosa. Razriješeni državni
  službenik ima pravo podnijeti priziv Povjerenstvu za prizive u roku od 8 dana od dana prijema rješenja. Priziv na
  rješenje o razrješenju državnog službenika ne odlaže izvršenje rješenja."
* čl. 48 tač. f: "[Državnom službeniku prestaje radni odnos …] nezadovoljavajućim probnim periodom - na dan konačnosti
  rješenja o prestanku radnog odnosa".
* čl. 49 st. 2: "… ima pravo, u roku od 15 dana od dana prijema rješenja o prestanku radnog odnosa, podnijeti priziv
  Povjerenstvu za prizive. Priziv odlaže izvršenje rješenja osim u slučaju prestanka radnog odnosa na temelju članka
  48.b)."

**When a decision takes effect and when it is final.** Čl. 20 st. 3 sends the making and service of decisions to the
Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22). Its čl. 267 st. 2 tač. 3: a first-instance
decision becomes enforceable "dostavom stranci, ako žalba ne odgađa izvršenje". Its čl. 12: final is the decision
"protiv kojeg se ne može izjaviti redovno pravno sredstvo (žalba)". The decisions of the Povjerenstvo za prizive "su
konačne" (čl. 77 st. 4 tač. a of the Posavina law).

**Readings.**

* The dismissal of čl. 34 and the end of employment of čl. 48 tač. f are one event: čl. 34 speaks of the dismissed person's
  "prestanka radnog odnosa", takes away the status of civil servant, and has the post filled at once (st. 5).
* Čl. 34 st. 3 tač. b governs every dismissal after an unsatisfactory probation, not only an appealed one: that the appeal
  does not delay makes each such decision enforceable on service. Its conditions are those of čl. 48 tač. f, which names the
  same case, so neither is the special rule. Against čl. 49 st. 2, which covers every ground of čl. 48 but tač. b, čl. 34 is
  the special rule (`appeal_effect_settled`); the genuine conflict is with čl. 48 tač. f, and does not need čl. 49 st. 2: an
  appealed decision is not final before the appeal is decided, whether or not the appeal delays its enforcement.
-/

namespace BihLaw.Findings.Bih1443CrossCheck

open BihLaw

/-- The grounds of čl. 48 this module tells apart. -/
inductive Ground where
  /-- tač. f: "nezadovoljavajućim probnim periodom" -/
  | unsatisfactoryProbation
  /-- tač. b: the age or pension-service limit, the one ground čl. 49 st. 2 excepts -/
  | ageOrService
  /-- any other ground of čl. 48 -/
  | other
  deriving DecidableEq

/-- An appeal, by days counted like `Situation.served`. -/
structure Appeal where
  lodged : Nat
  /-- the day the decision of the Povjerenstvo za prizive refusing the appeal is served -/
  refusalServed : Nat

/-- A decision ending the employment of a civil servant (čl. 1 st. 3) in a cantonal or municipal administration body
of the Županija (čl. 1 st. 2), or in a body čl. 81 adds. Days are numbered from any starting day. -/
structure Situation where
  /-- čl. 6 st. 4: the law does not apply to police officers -/
  policeOfficer : Bool
  /-- čl. 34 st. 1: "Kada se radi o prvom upošljavanju u tijelima državne službe" -/
  firstEmployment : Bool
  /-- čl. 34 st. 6: trainees are not subject to probation -/
  trainee : Bool
  ground : Ground
  /-- čl. 34 st. 4: the probation was extended at the civil servant's justified request -/
  extensionGranted : Bool
  /-- the day the civil servant received the decision -/
  served : Nat
  appeal : Option Appeal

/-- Conduct: the day on which the body ends the employment. -/
structure Conduct where
  endDay : Nat

/-- A probation under čl. 34 st. 1 and 6, graded unsatisfactory, on which the decision was issued. -/
def FailedProbation (s : Situation) : Prop :=
  s.policeOfficer = false ∧ s.firstEmployment = true ∧ s.trainee = false ∧ s.ground = .unsatisfactoryProbation

/-- The day the decision becomes final (ZUP čl. 12; čl. 77 st. 4 tač. a) for an appeal period of `p` days: the service of
the decision on a timely appeal, otherwise the day after the period has run out. -/
def finalDay (p : Nat) (s : Situation) : Nat :=
  match s.appeal with
  | some a => if a.lodged ≤ s.served + p then a.refusalServed else s.served + p + 1
  | none => s.served + p + 1

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
    article := article }

/-- čl. 34 st. 4: "Iznimno od stavka (3)b) ovog članka, državnom službeniku može se produžiti probni rad do šest mjeseci". -/
def extension : Exception Situation :=
  { source := src "čl. 34 st. 4", holds := fun s => s.extensionGranted = true }

/-- čl. 34 st. 3 tač. b: the dismissal takes effect although an appeal is open or lodged. Employment ends when the
decision becomes enforceable, on service, or at the latest `g` days after it (`g = 0` is the rule; the parameter shows
that a period for carrying the decision out does not change the result). -/
def dismissalWithin (g : Nat) : Norm Situation Conduct :=
  { source := src "čl. 34 st. 3 tač. b"
    enacted := 20131128
    scope := FailedProbation
    exceptions := [extension]
    deontic := .duty fun s c => s.served ≤ c.endDay ∧ c.endDay ≤ s.served + g }

def dismissal : Norm Situation Conduct := dismissalWithin 0

/-- čl. 48 tač. f: the employment ends "na dan konačnosti rješenja o prestanku radnog odnosa". The probation it speaks of
is that of čl. 34, the only one the law gives a civil servant, so čl. 34 st. 4 defers this ground as well. -/
def endOnFinality (p : Nat) : Norm Situation Conduct :=
  { source := src "čl. 48 tač. f"
    enacted := 20131128
    scope := FailedProbation
    exceptions := [extension]
    deontic := .duty fun s c => c.endDay = finalDay p s }

/-- First employment, unsatisfactory probation, no extension; the decision is received on day 0, appealed on day 5 (in time
under the 8 days of čl. 34 and the 15 of čl. 49), and the refusal of the appeal is served on day 60. -/
def witness : Situation :=
  { policeOfficer := false, firstEmployment := true, trainee := false, ground := .unsatisfactoryProbation
    extensionGranted := false, served := 0, appeal := some ⟨5, 60⟩ }

theorem governs {n : Norm Situation Conduct} (hs : n.scope = FailedProbation) (he : n.exceptions = [extension]) :
    n.applies witness := by
  refine ⟨by rw [hs]; exact ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  rw [he]
  intro e h
  simp only [List.mem_singleton] at h
  subst h
  simp [extension, witness]

/-- The collision for every appeal period of at least 5 days and every period for carrying the decision out under 60. -/
theorem conflict_of {p g : Nat} (hp : 5 ≤ p) (hg : g < 60) :
    GenuineConflict (dismissalWithin g) (endOnFinality p) := by
  refine ⟨witness, ⟨governs rfl rfl, governs rfl rfl, ?_⟩, ?_⟩
  · intro c ⟨⟨_, h1⟩, h2⟩
    have hf : finalDay p witness = 60 := by simp [finalDay, witness, hp]
    have hs : witness.served = 0 := rfl
    replace h2 : c.endDay = finalDay p witness := h2
    rw [hf] at h2
    rw [hs] at h1
    omega
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The civil servant of `witness` loses the employment on the day the dismissal is served (day 0) under čl. 34 st. 3
tač. b, and only on the day it becomes final (day 60) under čl. 48 tač. f. Both provisions name the unsatisfactory
probation, stand in one act, and neither says which prevails. The appeal period is the 8 days of čl. 34. -/
theorem conflict : GenuineConflict dismissal (endOnFinality 8) := conflict_of (by omega) (by omega)

/-- The same with the 15 days of čl. 49 st. 2, and with the 15 days ZUP čl. 267 st. 4 gives for an act a decision orders. -/
theorem conflict_generous : GenuineConflict (dismissalWithin 15) (endOnFinality 15) :=
  conflict_of (by omega) (by omega)

/-- čl. 49 st. 2: an appeal delays the enforcement, on every ground but čl. 48 tač. b; the employment does not end
before the decision is final. -/
def appealDelays : Norm Situation Conduct :=
  { source := src "čl. 49 st. 2"
    enacted := 20131128
    scope := fun s => s.policeOfficer = false ∧ s.ground ≠ .ageOrService
    deontic := .duty fun s c => finalDay 15 s ≤ c.endDay }

/-- Čl. 49 st. 2 alone would give way to čl. 34 st. 3 tač. b as the special rule: the finding rests on čl. 48 tač. f. -/
theorem appeal_effect_settled : Settled dismissal appealDelays := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t h
    exact ⟨h.1, by rw [h.2.2.2]; decide⟩
  · exact ⟨{ witness with ground := .other }, ⟨rfl, by decide⟩, fun h => by cases h.2.2.2⟩

end BihLaw.Findings.Bih1443CrossCheck
