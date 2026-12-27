import BihLaw.Defeasible

/-!
# BIH-3885: a late appeal against an enforcement order of the Court of BiH: decided by the panel (state Zakon o izvršnom postupku pred Sudom BiH čl. 45 st. 2) vs by the single judge (čl. 45 st. 3)

Formalized in MH-2590. Službeni glasnik BiH 18/03.

* Čl. 44 st. 1: for the reasons of čl. 41 st. 2 tač. 7 to 11 the debtor may appeal until the end of the proceedings, also after the order is final, if the reason could not be raised before.
* Čl. 45 st. 1: that appeal is sent to the creditor, who has eight days to answer.
* Čl. 45 st. 2: 'Kad primi odgovor na žalbu ili kad protekne rok za odgovor, Vijeće će, prema okolnostima slučaja, zakazati ročište za raspravljanje o žalbi ili će donijeti rješenje bez određivanja ročišta, osim u slučaju iz člana 46. ovog zakona.'
* Čl. 45 st. 3: 'Rješenjem o žalbi sudija pojedinac će žalbu odbaciti, odbiti ili prihvatiti osim u slučaju iz člana 46. ovog zakona. Ako žalbu prihvati, sudija pojedinac obustavit će izvršenje i ukinuti provedene radnje.'
* Čl. 46 st. 1: where the decision depends on a disputed fact, the single judge sends the debtor to a lawsuit, 'osim ako dužnik opravdanost svoje žalbe ne dokaže javnom ovjerenom privatnom ili drugom ispravom, koja ima značenje javne isprave'.
* Čl. 10 st. 1: the single judge ('sudija pojedinac') conducts the proceedings, 'a po žalbi, odnosno prigovoru odlučuje Vijeće …, sastavljeno od trojice sudija'. Čl. 42 st. 1: 'O žalbi protiv rješenja o izvršenju odlučuje Vijeće. Povodom žalbe … sudija pojedinac
  ovlašten je žalbu prihvatiti ako ocijeni da je u cijelosti osnovana'.

**What collides.** An unfounded late appeal has to be dismissed by one decision. St. 2 has the panel give it, st. 3 the single judge.

**Choices.**
1. *The stage.* Every situation is one where the answer has come or its time has passed: st. 1 has every such appeal answered first, and st. 3 follows st. 2. If that were a condition of st. 2 alone, st. 2 would be the narrower rule and would prevail: `settled_if_stage_only_in_st2`.
   Not taken: st. 3 names no earlier stage, and st. 1 leaves none in which the appeal could be decided.
2. *The wholly founded appeal.* Čl. 42 st. 1 lets the single judge grant it; written as an exception of st. 2, in favour of the other side (`no_collision_if_wholly_founded`).
3. *St. 3 limited by čl. 42 st. 1.* If st. 3 only gave the single judge what čl. 42 st. 1 gives, nothing would collide (`no_collision_if_only_granting`). Not taken: st. 3 also says 'odbaciti, odbiti', which would then mean nothing. This is the main objection, with the thought that 'sudija pojedinac'
   in st. 3 is a slip; čl. 43 st. 2, which čl. 46 st. 3 applies to 'ovoj žalbi', also has the judge who finds an appeal unfounded send it to the panel. These show which of the two the act may have meant; no clause says that st. 3 gives way.
4. *Čl. 10 st. 1 and 42 st. 1 alone.* They speak of every appeal, so against them st. 3 would be the special rule (`settled_against_general_rule`). The conflict rests on st. 2, which has the same conditions as st. 3.

Whether the panel of this division or Section III of the Appellate Division decides is another finding (BIH-3554).
-/

namespace BihLaw.Findings.Bih3885

/-- An appeal against an enforcement order based on an enforceable title. -/
structure Appeal where
  /-- a late appeal of čl. 44 st. 1 -/
  late : Bool
  /-- the creditor has answered, or the eight days have passed -/
  answered : Bool
  /-- wholly founded -/
  whollyFounded : Bool
  /-- the decision depends on a disputed fact -/
  disputedFact : Bool
  /-- the debtor proves the appeal by a public, certified or equivalent document -/
  provedByDocument : Bool
  deriving Repr

/-- Who gives the decision on the appeal. -/
inductive Body where
  | panel
  | singleJudge
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine", gazette := "Službeni glasnik BiH 18/03", article }

/-- 'osim u slučaju iz člana 46.', in both paragraphs. -/
def lawsuit : Exception Appeal :=
  { source := law "čl. 46 st. 1", holds := fun a => a.disputedFact = true ∧ a.provedByDocument = false }

/-- Čl. 42 st. 1, second sentence. -/
def judgeMayGrant : Exception Appeal :=
  { source := law "čl. 42 st. 1", holds := fun a => a.whollyFounded = true }

/-- Čl. 45 st. 2 (quoted above): a late appeal, answered or the time passed; the panel decides, with or without a hearing. -/
def panelDecides : Norm Appeal Body :=
  { source := law "čl. 45 st. 2"
    scope := fun a => a.late = true ∧ a.answered = true
    exceptions := [lawsuit, judgeMayGrant]
    deontic := .duty fun _ c => c = .panel }

/-- Čl. 45 st. 3 (quoted above): a late appeal, at the same stage; the single judge rejects, dismisses or grants it. -/
def judgeDecides : Norm Appeal Body :=
  { source := law "čl. 45 st. 3"
    scope := fun a => a.late = true ∧ a.answered = true
    exceptions := [lawsuit]
    deontic := .duty fun _ c => c = .singleJudge }

/-- Late, answered, unfounded, no disputed fact. -/
def witness : Appeal := ⟨true, true, false, false, false⟩

theorem panel_applies : panelDecides.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  simp only [panelDecides, List.mem_cons, List.not_mem_nil, or_false] at he
  cases he with
  | inl h => subst h; exact fun h => Bool.noConfusion h.1
  | inr h => subst h; exact fun h => Bool.noConfusion h

theorem judge_applies : judgeDecides.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  simp only [judgeDecides, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h.1

/-- The witness in words: after the order is final, the debtor appeals because the claim is time-barred, a reason of čl. 41 st. 2 tač. 11 they could not raise before. The creditor answers. The facts are not in dispute and the appeal is unfounded. It is an appeal of čl. 44, answered, and no case
of čl. 46, so both paragraphs govern it: the panel is to give the decision, and the single judge is to dismiss the appeal. -/
theorem conflict : GenuineConflict panelDecides judgeDecides :=
  ⟨witness, ⟨panel_applies, judge_applies, fun _ h => Body.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Where čl. 46 applies, neither paragraph does. -/
theorem no_collision_in_lawsuit_case (a : Appeal) (h : lawsuit.holds a) : ¬ Collide panelDecides judgeDecides a :=
  not_collide_of_defeated_right ⟨lawsuit, List.mem_singleton.2 rfl, h⟩

/-- A wholly founded appeal may be granted by the single judge. -/
theorem no_collision_if_wholly_founded (a : Appeal) (h : a.whollyFounded = true) : ¬ Collide panelDecides judgeDecides a :=
  not_collide_of_defeated_left ⟨judgeMayGrant, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

/-- Choice 3, not taken: st. 3 only for the appeal the single judge may grant under čl. 42 st. 1. -/
def judgeOnlyGrants : Norm Appeal Body :=
  { judgeDecides with scope := fun a => a.late = true ∧ a.answered = true ∧ a.whollyFounded = true }

theorem no_collision_if_only_granting (a : Appeal) : ¬ Collide panelDecides judgeOnlyGrants a :=
  fun h => not_collide_of_defeated_left ⟨judgeMayGrant, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h.2.1.1.2.2⟩ h

/-- Choice 1, not taken: st. 3 without the stage. -/
def judgeAtAnyStage : Norm Appeal Body :=
  { judgeDecides with scope := fun a => a.late = true }

theorem settled_if_stage_only_in_st2 : Settled panelDecides judgeAtAnyStage :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨true, false, false, false, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 10 st. 1, 42 st. 1: the panel decides on appeals of every kind. -/
def panelInGeneral : Norm Appeal Body :=
  { panelDecides with source := law "čl. 10 st. 1, čl. 42 st. 1", scope := fun _ => True }

/-- Choice 4: against that general rule alone st. 3 would be the special one. -/
theorem settled_against_general_rule : Settled judgeDecides panelInGeneral :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, true, false, false, false⟩, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3885
