import BihLaw.Defeasible

/-!
# BIH-3885, cross-check (MH-2614)

Second formalization, written from the claim and the articles in `corpus/` only.

A debtor appeals late (čl. 44) against an enforcement order of the Court of BiH. Čl. 45 st. 2 has the panel ('Vijeće') give the decision;
čl. 45 st. 3 has the single judge ('sudija pojedinac') reject, dismiss or grant the appeal in it.

* `conflict`: st. 2, read with čl. 10 st. 1 and 42 st. 1, against st. 3.
* `conflict_to_the_letter`: st. 2 alone also collides, as the panel may decide without a hearing.
* `conflict_if_unfounded_goes_to_panel`: the conflict stays for an inadmissible appeal if čl. 46 st. 3 is an exception of st. 3.
* `no_collision_if_wholly_founded`, `no_collision_if_disputed_fact`, `no_collision_if_slip`, `general_rule_alone_gives_way`: controls.
-/

namespace BihLaw.Findings.Bih3885CrossCheck

inductive Merits where
  /-- The ground could have been raised in time, or the appeal is otherwise not allowed ('odbaciti'). -/
  | inadmissible
  | unfounded
  /-- 'u cijelosti osnovana' in the single judge's assessment (čl. 42 st. 1). -/
  | whollyFounded
  | partlyFounded
  deriving DecidableEq

/-- An appeal in an enforcement procedure, ready for decision: it was served on the creditor (čl. 45 st. 1) and the answer has come or the eight
days are over. This is a limit of the type, for both paragraphs alike: st. 1 orders service of every such appeal, so none is decided before. -/
structure Situation where
  /-- Enforcement under this law before the Court of BiH, not under a special law (čl. 1). -/
  underThisLaw : Bool
  /-- The appeal is the debtor's, against an order made on an enforceable document ('izvršna isprava'); čl. 47 has the objection for the others. -/
  debtorAgainstOrder : Bool
  /-- Filed after the order became final and before the procedure ended (čl. 44 st. 1). -/
  late : Bool
  /-- It invokes a ground of čl. 41 st. 2 tač. 7 to 11 (čl. 44 st. 1). -/
  ground7to11 : Bool
  /-- The decision depends on a disputed fact the debtor has not proved by a public or equivalent document (čl. 46 st. 1). -/
  disputedFact : Bool
  merits : Merits

inductive Body where
  /-- 'sudija pojedinac' -/
  | judge
  /-- 'Vijeće', three judges -/
  | panel
  deriving DecidableEq

structure Conduct where
  /-- The panel holds a hearing on the appeal. -/
  panelHearing : Bool
  /-- Who gives the decision on the appeal ('rješenje o žalbi'). -/
  decidedBy : Body

def law (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 18/03"
    article := article }

/-- 'Žalba iz člana 44. ovog zakona' (čl. 45 st. 1): čl. 44 st. 1 'Zbog razloga iz člana 41. stava 2. tač. 7. do 11. ovog zakona dužnik može sve do
završetka izvršnog postupka podnijeti žalbu protiv rješenja o izvršenju i nakon njegove pravosnažnosti, uz uslov da taj razlog nije mogao iz
opravdanih razloga istaknuti već u žalbi protiv tog rješenja.' An appeal that fails the last condition is still decided on: st. 3 has it rejected. -/
def lateAppeal (s : Situation) : Prop :=
  s.underThisLaw = true ∧ s.debtorAgainstOrder = true ∧ s.late = true ∧ s.ground7to11 = true

/-- 'osim u slučaju iz člana 46. ovog zakona', in st. 2 and in st. 3. -/
def article46 : Exception Situation :=
  { source := law "čl. 46 st. 1", holds := fun s => s.disputedFact = true }

/-- čl. 42 st. 1, second sentence: 'Povodom žalbe protiv rješenja o izvršenju sudija pojedinac ovlašten je žalbu prihvatiti ako ocijeni da je u
cijelosti osnovana'. It stands among the rules on the timely appeal; taken here for the late one too, against the conflict. -/
def article42 : Exception Situation :=
  { source := law "čl. 42 st. 1", holds := fun s => s.merits = .whollyFounded }

/-- čl. 45 st. 2: 'Kad primi odgovor na žalbu ili kad protekne rok za odgovor, Vijeće će, prema okolnostima slučaja, zakazati ročište za raspravljanje
o žalbi ili će donijeti rješenje bez određivanja ročišta, osim u slučaju iz člana 46. ovog zakona.' With čl. 10 st. 1 ('po žalbi, odnosno prigovoru
odlučuje Vijeće') and čl. 42 st. 1 ('O žalbi protiv rješenja o izvršenju odlučuje Vijeće'): also after a hearing the panel decides. -/
def panelDecides : Norm Situation Conduct :=
  { source := law "čl. 45 st. 2, čl. 10 st. 1, čl. 42 st. 1"
    enacted := 20030709
    scope := lateAppeal
    exceptions := [article46, article42]
    deontic := .duty fun _ c => c.decidedBy = .panel }

/-- čl. 45 st. 3: 'Rješenjem o žalbi sudija pojedinac će žalbu odbaciti, odbiti ili prihvatiti osim u slučaju iz člana 46. ovog zakona. Ako žalbu
prihvati, sudija pojedinac obustavit će izvršenje i ukinuti provedene radnje.' -/
def judgeDecides : Norm Situation Conduct :=
  { source := law "čl. 45 st. 3"
    enacted := 20030709
    scope := lateAppeal
    exceptions := [article46]
    deontic := .duty fun _ c => c.decidedBy = .judge }

/-- The debtor appeals after the order is final, claiming the debt is time-barred, and could have said so in time. -/
def witness : Situation :=
  { underThisLaw := true, debtorAgainstOrder := true, late := true, ground7to11 := true, disputedFact := false, merits := .inadmissible }

theorem unsettled : ¬ Settled panelDecides judgeDecides ∧ ¬ Settled judgeDecides panelDecides :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem panel_applies : panelDecides.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [panelDecides, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [article46, article42, witness]

theorem judge_applies : judgeDecides.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [judgeDecides, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he; simp [article46, witness]

/-- The witness's appeal must be rejected. St. 2 has the panel give the decision, st. 3 the single judge. Both speak of the same appeals with the
same exception, in one act, and no clause orders them. -/
theorem conflict : GenuineConflict panelDecides judgeDecides := by
  refine ⟨witness, ⟨panel_applies, judge_applies, ?_⟩, unsettled⟩
  rintro c ⟨h1, h2⟩
  have h1' : c.decidedBy = .panel := h1
  have h2' : c.decidedBy = .judge := h2
  rw [h1'] at h2'; cases h2'

/-- st. 2 without the general articles: the panel may, by the circumstances, decide without a hearing. -/
def panelMayDecide : Norm Situation Conduct :=
  { panelDecides with source := law "čl. 45 st. 2", deontic := .permission fun _ c => c.panelHearing = false ∧ c.decidedBy = .panel }

/-- The conflict does not hang on čl. 10 and 42: st. 2 by itself lets the panel decide, st. 3 has the judge do so. -/
theorem conflict_to_the_letter : GenuineConflict panelMayDecide judgeDecides :=
  ⟨witness, ⟨panel_applies, judge_applies, ⟨false, .panel⟩, ⟨rfl, rfl⟩, fun h => nomatch (h : Body.panel = Body.judge)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 46 st. 3: 'U postupku po ovoj žalbi primijenit će se odredbe člana 43. stav 2. ovog zakona', by which the judge who finds the appeal unfounded
sends the file to the panel. Read here as an exception of čl. 45 st. 3, although it stands in the article on referral to a lawsuit. -/
def judgeUnlessUnfounded : Norm Situation Conduct :=
  { judgeDecides with exceptions := [article46, { source := law "čl. 46 st. 3", holds := fun s => s.merits = .unfounded }] }

/-- Even so the two collide where the appeal has to be rejected as inadmissible. -/
theorem conflict_if_unfounded_goes_to_panel : GenuineConflict panelDecides judgeUnlessUnfounded := by
  refine ⟨witness, ⟨panel_applies, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he
    simp only [judgeUnlessUnfounded, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [article46, witness]
  · rintro c ⟨h1, h2⟩
    have h1' : c.decidedBy = .panel := h1
    have h2' : c.decidedBy = .judge := h2
    rw [h1'] at h2'; cases h2'

/-- Control: a wholly founded appeal the judge may grant (čl. 42 st. 1), so nothing collides there. -/
theorem no_collision_if_wholly_founded (s : Situation) (h : s.merits = .whollyFounded) : ¬ Collide panelDecides judgeDecides s :=
  not_collide_of_defeated_left (a := panelDecides) (b := judgeDecides) ⟨article42, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

/-- Control: where čl. 46 sends the debtor to a lawsuit, neither paragraph applies. -/
theorem no_collision_if_disputed_fact (s : Situation) (h : s.disputedFact = true) : ¬ Collide panelDecides judgeDecides s :=
  not_collide_of_defeated_left (a := panelDecides) (b := judgeDecides) ⟨article46, List.mem_cons_self .., h⟩

/-- st. 3 with 'Vijeće' put in place of 'sudija pojedinac', as if the text had a slip. -/
def panelInParagraph3 : Norm Situation Conduct :=
  { judgeDecides with deontic := .duty fun _ c => c.decidedBy = .panel }

/-- Control: only a correction of the text removes the collision. -/
theorem no_collision_if_slip (s : Situation) : ¬ Collide panelDecides panelInParagraph3 s :=
  fun h => h.2.2 ⟨false, .panel⟩ ⟨rfl, rfl⟩

/-- čl. 10 st. 1 alone, for every appeal under this law. -/
def panelOnEveryAppeal : Norm Situation Conduct :=
  { source := law "čl. 10 st. 1"
    enacted := 20030709
    scope := fun s => s.underThisLaw = true
    deontic := .duty fun _ c => c.decidedBy = .panel }

/-- Control: against čl. 10 st. 1 alone, st. 3 would be the special rule and prevail. The conflict rests on st. 2, which is as special as st. 3. -/
theorem general_rule_alone_gives_way : Settled judgeDecides panelOnEveryAppeal :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨{ witness with late := false }, rfl, fun h => nomatch h.2.2.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3885CrossCheck
