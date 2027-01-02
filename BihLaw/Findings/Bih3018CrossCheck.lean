import BihLaw.Defeasible

/-!
# BIH-3018, cross-check (MH-2093)

Second formalization, written from the claim and the two laws in `corpus/` without reading `BihLaw.Findings.Bih3018` or the finding's
explanation (`docs/method/cross-check.md`).

* Who: an employee ('namještenik') in an administrative body of the canton. Federal čl. 1 and 3 name the bodies of the "kantona, grada i
  općina"; cantonal čl. 1, 3 and 6 name the bodies of the canton, city and municipalities and the
  same two kinds of tasks. No group is left out.
* What: the head's decision ending the employment (federal čl. 71 st. 1, 2; cantonal čl. 54 st. 1, 2) on the ground of a disciplinary penalty of dismissal that
  has become final, and a timely appeal against that decision, not yet decided. The appeal against the disciplinary decision itself is over.
* Effect of the appeal: federal čl. 71 st. 4 takes three grounds out of the delay, item 10 (disciplinary) among them; cantonal čl. 54 st. 4 has no exception
  at all. Its čl. 53 item j) has the federal words of item 10, the day of the final penalty included; that says when the employment ends and not
  what the appeal does, and read as an exception of st. 4 it would leave the appeal without effect though st. 4 makes none.
* Two legal orders of equal `rank` `law`. No clause of the federal law gives way to a cantonal law here: čl. 73 ('ako posebnim zakonom nije
  drugačije određeno') is about other bodies than the administration, čl. 16 st. 2 only about 'ovim Zakonom', and čl. 79 orders the cantons to
  repeal their own laws on these employees. The cantonal čl. 2 sends only what it does not
  regulate to other rules, and to cantonal ones. Added after the comparison: čl. 62 ends the application of the federal law (49/05) 'na teritoriju
  Županije' (BIH-1341). A canton's law cannot end a federal law: written as `overrides`, which works only within one legal order.
  The reading in which the federal law does give way is a control (`settled_if_federal_law_gives_way`).
* Words 'odlaže izvršenje, osim …': where the appeal does not delay, the head may carry the decision out at once. An inference: st. 4 says what
  the appeal does, and a decision nothing delays may be carried out. Read as silence, it allows nothing (`no_collision_if_exception_is_silence`).
-/

namespace BihLaw.Findings.Bih3018CrossCheck

open BihLaw

/-- Where the employee works. -/
inductive Body where
  /-- an administrative body of the canton -/
  | cantonal
  /-- an administrative body of a city or municipality in the canton -/
  | localBody
  /-- any other body or service, where the laws apply only 'shodno' or not at all -/
  | other
  deriving DecidableEq

/-- What the person does there. -/
inductive Work where
  /-- supplementary tasks of the base activity ('dopunski poslovi osnovne djelatnosti'), done by an employee -/
  | supplementary
  /-- auxiliary tasks ('poslovi pomoćne djelatnosti') -/
  | auxiliary
  /-- base activity: a civil servant -/
  | base
  deriving DecidableEq

/-- The ground on which the employment ends. -/
inductive Ground where
  /-- age or years of insurance -/
  | pension
  /-- the end of a fixed term -/
  | fixedTerm
  /-- loss of the citizenship of BiH -/
  | citizenship
  /-- going to serve a prison sentence -/
  | prison
  /-- a security measure banning the work -/
  | securityMeasure
  /-- a disciplinary penalty of dismissal -/
  | disciplinary
  /-- any other ground of the laws -/
  | other
  deriving DecidableEq

/-- An employment, the head's decision ending it, and the appeal. -/
structure Case where
  body : Body
  work : Work
  ground : Ground
  /-- the disciplinary decision with the penalty is final (federal čl. 70 st. 1 item 10) -/
  penaltyFinal : Bool
  /-- the head has given the decision ending the employment -/
  decided : Bool
  /-- an appeal against that decision was filed within 15 days of its receipt -/
  appealed : Bool
  /-- the appeal has been decided -/
  appealDecided : Bool

/-- An appeal in time against the head's decision, still open. -/
def Pending (c : Case) : Prop :=
  c.decided = true ∧ c.appealed = true ∧ c.appealDecided = false

/-- FBiH Zakon o namještenicima. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := article }

/-- Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article := article }

/-- The federal law covers the case: čl. 1 "namještenika u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i općina",
čl. 3 and 6 (supplementary and auxiliary tasks). -/
def FederalCovers (c : Case) : Prop :=
  (c.body = .cantonal ∨ c.body = .localBody) ∧ (c.work = .supplementary ∨ c.work = .auxiliary)

/-- The grounds of čl. 70 st. 1 items 4, 9 and 10. Item 10: "na osnovu izrečene disciplinske kazne prestanka radnog odnosa u organu državne
službe – na dan kada rješenje o disciplinskoj kazni postane konačno". -/
def FederalNoDelay (c : Case) : Prop :=
  c.ground = .pension ∨ c.ground = .prison ∨ (c.ground = .disciplinary ∧ c.penaltyFinal = true)

/-- Čl. 71 st. 4: "Izjavljena žalba odlaže izvršenje rješenja, osim u slučajevima iz člana 70. stav (1) tačke 4), 9) i 10)." On these grounds
the head may carry the decision out while the appeal is open. Conduct: whether the head does so. -/
def mayCarryOut : Norm Case Bool :=
  { source := federal "čl. 71 st. 4, čl. 70 st. 1 tač. 10, čl. 1"
    scope := fun c => FederalCovers c ∧ FederalNoDelay c ∧ Pending c
    deontic := .permission fun _ _ => True }

/-- Čl. 54 st. 4: "Izjavljeni priziv odlaže izvršenje rješenja." St. 1: "O prestanku radnog odnosa iz bilo kog razloga navedenog u članku 53.
ovog Zakona donosi se rješenje." Čl. 53 item j): "na temelju izrečene stegovne kazne prestanka radnog odnosa u tijelu državne službe – na dan kada
rješenje o stegovnoj kazni postane konačno". Every ground is covered, without exception. -/
def appealDelays : Norm Case Bool :=
  { source := cantonal "čl. 54 st. 4, čl. 54 st. 1, čl. 53 tač. j"
    scope := fun c => ((c.body = .cantonal ∨ c.body = .localBody) ∧ (c.work = .supplementary ∨ c.work = .auxiliary)) ∧ Pending c
    overrides := fun src => src.act = (federal "").act
    deontic := .duty fun _ carriedOut => carriedOut = false }

/-- An employee with supplementary tasks in a cantonal ministry; a final disciplinary penalty of dismissal; the head's decision ending the
employment; an appeal in time, not decided. -/
def witness : Case := ⟨.cantonal, .supplementary, .disciplinary, true, true, true, false⟩

theorem collide : Collide mayCarryOut appealDelays witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl
      ⟨⟨Or.inl rfl, Or.inl rfl⟩, Or.inr (Or.inr ⟨rfl, rfl⟩), rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨Or.inl rfl, Or.inl rfl⟩, rfl, rfl, rfl⟩, true, trivial, fun h => nomatch h⟩

/-- While the appeal of the dismissed employee is open, the federal law lets the head carry the decision out (item 10 is excepted from the
delay) and the cantonal law forbids it (st. 4 delays on every ground). The employee and the body fall under both laws. Neither law gives way. -/
theorem conflict : GenuineConflict mayCarryOut appealDelays :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The federal exception as a command (čl. 70 st. 1 item 10 ends the employment already on the day the penalty is final): the clash is then one
of two duties. -/
def mustCarryOut : Norm Case Bool :=
  { mayCarryOut with deontic := .duty fun _ carriedOut => carriedOut = true }

theorem conflict_if_duty : GenuineConflict mustCarryOut appealDelays := by
  refine ⟨witness, ⟨collide.1, collide.2.1, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1' : c = true := h1
  have h2' : c = false := h2
  rw [h1'] at h2'
  exact nomatch h2'

/-- The federal exception read as silence: it takes away the delay and allows only what no other rule forbids, so waiting. -/
def silence : Norm Case Bool :=
  { mayCarryOut with deontic := .permission fun _ carriedOut => carriedOut = false }

theorem no_collision_if_exception_is_silence (c : Case) : ¬ Collide silence appealDelays c :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp

/-- On every ground but the three of st. 4 both laws delay and nothing collides; nor after the appeal is decided. -/
theorem no_collision_on_other_grounds (c : Case) (h : ¬ FederalNoDelay c) : ¬ Collide mayCarryOut appealDelays c :=
  fun hc => h hc.1.1.2.1

theorem no_collision_after_appeal (c : Case) (h : c.appealDecided = true) : ¬ Collide mayCarryOut appealDelays c := by
  intro hc
  have hp : c.appealDecided = false := hc.1.1.2.2.2.2
  rw [h] at hp
  exact nomatch hp

/-- The cantonal rule if item j) ('na dan kada rješenje o stegovnoj kazni postane konačno') were an exception of st. 4: nothing collides on the
disciplinary ground. -/
def delaysUnlessPenaltyFinal : Norm Case Bool :=
  { appealDelays with exceptions := [⟨cantonal "čl. 53 tač. j", fun c => c.ground = .disciplinary ∧ c.penaltyFinal = true⟩] }

theorem no_collision_if_item_j_is_exception (c : Case) (h : c.ground = .disciplinary ∧ c.penaltyFinal = true) :
    ¬ Collide mayCarryOut delaysUnlessPenaltyFinal c :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The federal norm if its law gave way to the cantonal one in the canton's bodies. -/
def federalYielding : Norm Case Bool :=
  { mayCarryOut with yields := fun src => src = appealDelays.source }

theorem settled_if_federal_law_gives_way : Settled appealDelays federalYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zapadnohercegovački" from hp.1)
  | posterior => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zapadnohercegovački" from hp.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zapadnohercegovački" from h.1)
    · exact nomatch (show Jurisdiction.fbih = Jurisdiction.state from h.1)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3018CrossCheck
