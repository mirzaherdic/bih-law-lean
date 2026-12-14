import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0036, cross-check (MH-266)

Second formalization, written without reading `BihLaw.Findings.Bih0036` or the finding's
explanation (docs/method.md, "Cross-check").

Zakon o opštem upravnom postupku of Republika Srpska (Službeni glasnik Republike Srpske 13/02,
87/07 (ispravka), 50/10, 66/18; amendments applied by hand, see the corpus meta), čl. 269 (RS
numbers no paragraphs: st. N is the N-th), execution of a non-monetary obligation by coercion
(izvršenje prinudom):

* st. 1 (13/02): where the obligor must allow or suffer something and acts against it, or must
  perform an act no one else can perform in his place, "organ koji sprovodi izvršenje prinudiće
  izvršenika na ispunjavanje obaveza novčanom kaznom".
* st. 2 (13/02): the organ first threatens a fine; if the obligor acts against the obligation in
  the time left or the time passes in vain, "zaprećena novčana kazna će se odmah izvršiti, a ujedno
  će se odrediti novi rok za izvršenje radnje i zapretiti strožijom novčanom kaznom". Each time a
  fine is executed, the next one threatened must be stricter, i.e. higher; when its own time passes
  in vain it is executed as threatened.
* st. 3 (replaced by 50/10 čl. 30 st. 1): "Novčana kazna koja se na osnovu stava 1. ovog člana
  izriče prvi put ne može biti manja od 100 KM. Svaka kasnije izrečena novčana kazna mora se izreći
  u većem iznosu, ali ne većem od 300 KM."

Once a fine of 300 KM (or more: the first fine has a floor and no ceiling) has been executed and
the obligation is still not met, st. 2 requires a new, higher fine to be threatened (and, if the
new time passes in vain, executed as threatened), and st. 3 forbids any later fine above 300 KM.
No amount honours both (`conflict`).

čl. 270: "Ako se izvršenje nenovčane obaveze ne može uopšte ili ne može na vreme sprovesti
primenom sredstava predviđenih u članu 268. i 269. ovog zakona, izvršenje će se prema prirodi
obaveze sprovesti i neposrednom prinudom, ukoliko propisima nije drukčije određeno." Read as
written, it adds immediate coercion ("i neposrednom prinudom") and does not lift the duty of st. 2,
so `conflict` does not model it. Read as taking the case out of st. 2 once fines are exhausted, it
can do so only where the nature of the obligation admits immediate coercion, which is for the organ
to judge (for a personal act of the obligor it typically does not). `conflict_if_art270_excepts`
proves the conflict for any such exception that does not hold in the witness.
-/

namespace BihLaw.Findings.Bih0036CrossCheck

open BihLaw

/-- The moment a fine is executed under čl. 269 st. 2 in an execution conducted by a body bound by
the act (čl. 1: republic organs of administration, city and municipal organs doing state
administration, and companies, institutions and other organisations with public authority), and
the next fine is threatened.

* `mustTolerateAndActsAgainst`: the obligor must allow or suffer something and acts against that
  obligation (st. 1, first case).
* `nonSubstitutableAct`: the subject of execution is an act of the obligor that another person
  cannot perform in his place (st. 1, second case).
* `finesImposed`: how many fines have been imposed in this execution, the one executed now
  included.
* `lastFine`: the amount (KM) of the fine executed now.
* `timeLapsed`: the time left passed in vain or the obligor acted against the obligation in it
  (st. 2 sentence 2), which is why that fine is executed and a new time is set. -/
structure Stage where
  mustTolerateAndActsAgainst : Bool
  nonSubstitutableAct : Bool
  finesImposed : Nat
  lastFine : Nat
  timeLapsed : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- The conditions both paragraphs share. St. 1: "Ako je izvršenik dužan da nešto dopusti ili da
trpi, pa postupa protivno toj obavezi, ili ako je predmet izvršenja izvršenikova radnja koju ne
može umesto njega da izvrši drugo lice". St. 2: "ako izvršenik u tom roku preduzme radnju protivno
svojoj obavezi, ili ako ostavljeni rok bezuspešno protekne", a fine is executed and the next one
threatened. St. 3: the next fine is imposed after the first ("Svaka kasnije izrečena"). -/
def Scope (s : Stage) : Prop :=
  (s.mustTolerateAndActsAgainst = true ∨ s.nonSubstitutableAct = true) ∧
    1 ≤ s.finesImposed ∧ s.timeLapsed = true

/-- čl. 269 st. 2: "… zaprećena novčana kazna će se odmah izvršiti, a ujedno će se odrediti novi
rok za izvršenje radnje i zapretiti strožijom novčanom kaznom." The conduct is the amount (KM) of
the next fine: the one threatened now, which st. 2 executes as threatened if the new time passes
in vain. It must be higher than the fine executed now. -/
def stricter : Norm Stage Nat :=
  { source := src "čl. 269 st. 2", scope := Scope,
    deontic := .duty fun s c => s.lastFine < c }

/-- čl. 269 st. 3 sentence 2 (50/10): "Svaka kasnije izrečena novčana kazna mora se izreći u većem
iznosu, ali ne većem od 300 KM." The next fine must be higher than the one before and at most
300 KM. -/
def capped : Norm Stage Nat :=
  { source := src "čl. 269 st. 3", scope := Scope,
    deontic := .duty fun s c => s.lastFine < c ∧ c ≤ 300 }

/-- The two paragraphs collide exactly when, in a stage they govern, the fine executed now is
already 300 KM or more. -/
theorem collide_iff (s : Stage) : Collide stricter capped s ↔ Scope s ∧ 300 ≤ s.lastFine := by
  constructor
  · intro ⟨ha, _, hc⟩
    refine ⟨ha.1, Nat.le_of_not_lt fun hlt => hc 300 ⟨hlt, hlt, Nat.le_refl _⟩⟩
  · intro ⟨hs, hge⟩
    refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, ?_⟩
    intro c h
    have h₁ : s.lastFine < c := h.1
    have h₂ : c ≤ 300 := h.2.2
    omega

/-- The witness: the obligor must perform an act only he can perform. Fines of 100 KM (the floor
of st. 3 for the first) and 200 KM were threatened and executed in turn; then 300 KM was
threatened, the time passed in vain, and the 300 KM fine is executed now, its third. -/
def witness : Stage :=
  { mustTolerateAndActsAgainst := false, nonSubstitutableAct := true, finesImposed := 3,
    lastFine := 300, timeLapsed := true }

/-- In the witness, st. 2 requires the organ to threaten (and, if the new time passes in vain, to
execute) a fine higher than 300 KM, and st. 3 forbids every later fine above 300 KM. Both
paragraphs are in one article of one act (st. 3 as consolidated with 50/10) with the same
conditions, and neither gives way to the other, so no priority rule settles the collision. -/
theorem conflict : GenuineConflict stricter capped :=
  ⟨witness, (collide_iff witness).2 ⟨⟨.inr rfl, by decide, rfl⟩, by decide⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- st. 2 read with čl. 270 as an exception: where `natureAdmits` holds (the obligation's nature
admits immediate coercion, "prema prirodi obaveze"; čl. 270 also needs that fines cannot carry out
execution, which this broader exception leaves out), st. 2 no longer requires a stricter fine. -/
def stricterExcept (natureAdmits : Stage → Prop) : Norm Stage Nat :=
  { stricter with
    exceptions := [{ source := src "čl. 270", holds := natureAdmits }] }

/-- Under that reading the conflict remains wherever the organ finds that the nature of the
obligation does not admit immediate coercion (as for the witness's personal act). -/
theorem conflict_if_art270_excepts (natureAdmits : Stage → Prop) (h : ¬ natureAdmits witness) :
    GenuineConflict (stricterExcept natureAdmits) capped := by
  refine ⟨witness, ⟨⟨⟨.inr rfl, by decide, rfl⟩, ?_⟩,
      Norm.applies_of_no_exceptions rfl ⟨.inr rfl, by decide, rfl⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    simp [stricterExcept] at he
    subst he
    exact h
  · intro c hc
    have h₁ : 300 < c := hc.1
    have h₂ : c ≤ 300 := hc.2.2
    omega

end BihLaw.Findings.Bih0036CrossCheck
