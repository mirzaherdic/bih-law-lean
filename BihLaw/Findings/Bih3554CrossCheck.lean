import BihLaw.Defeasible

/-!
# BIH-3554, second formalization (MH-2523)

Written from the claim and the articles alone. Who decides an appeal against a decision made in enforcement proceedings before the
Court of BiH? The enforcement law (čl. 10 st. 1, čl. 42 st. 1) names a panel of the Administrative Division; the law on the Court
(čl. 16 st. 1 tač. c, with čl. 9 st. 1 tač. b) names Section III of the Appellate Division for every appeal against a decision of the
Administrative Division.

**Dates.** The enforcement law is in force from 9. 7. 2003 (18/03 of 1. 7. 2003, čl. 257). The sentence on Section III was written by
Službeni glasnik BiH 61/04 čl. 10 (then čl. 26 st. 1 tač. c), published 29. 12. 2004 and in force eight days later (čl. 18), 6. 1. 2005; 49/09
only consolidates it and 74/09 corrects a reference in it. Čl. 9 st. 1 tač. b has its wording from 3/03 (in force 1. 2. 2003), adopted by 42/03; it
gives the competence to the Court and names no division. So the narrower rule is the earlier one, and the later rule is the broader.

Every situation is an appeal ('žalba') to be decided while both provisions are in force. That restriction stands in the situation type,
for both norms alike.
-/

namespace BihLaw.Findings.Bih3554CrossCheck

inductive Division where
  | criminal
  | administrative
  deriving Repr, DecidableEq

/-- The proceedings in which the appealed decision was made. -/
inductive Proceedings where
  | enforcement
  /-- 'postupak obezbjeđenja' -/
  | security
  | administrativeDispute
  | civil
  | criminal
  deriving Repr, DecidableEq

/-- Who made the appealed decision within the division. -/
inductive Maker where
  | singleJudge
  /-- For instance on an objection (čl. 10 st. 1), against which an appeal lies too (čl. 11 st. 4). -/
  | panel
  deriving Repr, DecidableEq

/-- An appeal against a decision of the Court of BiH. -/
structure Situation where
  division : Division
  proceedings : Proceedings
  maker : Maker
  /-- The decision is a 'rješenje o izvršenju' (čl. 2 tač. 8). -/
  writ : Bool
  /-- The enforcement law lets the single judge deal with the appeal (čl. 42 st. 1, second sentence; čl. 43 st. 1; čl. 45 st. 3). -/
  judgeMayDecide : Bool
  deriving Repr, DecidableEq

/-- The body that decides the appeal. One appeal is decided by one body. -/
inductive Body where
  | singleJudge
  | administrativePanel
  | appellateI
  | appellateII
  | appellateIII
  deriving Repr, DecidableEq

def enforcementAct : String := "Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine"

def generalSource : Source :=
  { jurisdiction := .state, rank := .law, act := enforcementAct, gazette := "Službeni glasnik BiH 18/03", article := "čl. 10 st. 1" }

def writSource : Source :=
  { jurisdiction := .state, rank := .law, act := enforcementAct, gazette := "Službeni glasnik BiH 18/03", article := "čl. 42 st. 1" }

def courtSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Sudu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 49/09 (prečišćeni tekst), 74/09 (ispravka), 97/09"
    article := "čl. 16 st. 1 tač. c; čl. 9 st. 1 tač. b" }

/-- Čl. 10 st. 1: "Izvršni postupak i postupak obezbjeđenja provodi i odluke donosi sudija pojedinac Upravnog odjeljenja Suda …, a po
žalbi, odnosno prigovoru odlučuje Vijeće Upravnog odjeljenja Suda, sastavljeno od trojice sudija". Here its rule on the appeal; the rule on
the objection ('prigovor') is a second rule of the sentence (`settled_if_one_rule_with_objections`). Where the law lets the single judge
deal with the appeal, that conduct is lawful too. Čl. 1 st. 1 gives way to a 'posebni zakon'; the law on the Court is a general law on its
organization, so no `yields` is set (`conflict_even_if_yields` takes the other reading). -/
def byPanel : Norm Situation Body :=
  { source := generalSource
    enacted := 20030709
    scope := fun s => s.division = .administrative ∧ (s.proceedings = .enforcement ∨ s.proceedings = .security)
    deontic := .duty fun s c => c = .administrativePanel ∨ (s.judgeMayDecide = true ∧ c = .singleJudge) }

/-- Čl. 42 st. 1: "O žalbi protiv rješenja o izvršenju odlučuje Vijeće. Povodom žalbe protiv rješenja o izvršenju sudija pojedinac ovlašten
je žalbu prihvatiti ako ocijeni da je u cijelosti osnovana …". The writ is issued by the single judge of the Administrative Division (čl. 31). -/
def byPanelOnWrit : Norm Situation Body :=
  { source := writSource
    enacted := 20030709
    scope := fun s => s.division = .administrative ∧ s.proceedings = .enforcement ∧ s.maker = .singleJudge ∧ s.writ = true
    deontic := .duty fun s c => c = .administrativePanel ∨ (s.judgeMayDecide = true ∧ c = .singleJudge) }

/-- Čl. 16 st. 1 tač. c: "Odjel III. odlučuje po žalbama na odluke Odjela III. Krivičnog odjeljenja i na odluke Upravnog odjeljenja."
Čl. 9 st. 1 tač. b: the Court decides on "žalbama protiv presuda ili odluka koje donese Upravno odjeljenje ovog Suda". No kind of
proceedings is left out and no other law reserved. The decision of a single judge of the Division counts as the Division's: the law on
civil procedure before the Court (čl. 18 st. 1 and 2) sends the appeal against a single judge 'iz Upravnog odjeljenja' to the Appellate Division
as well. The part on the Criminal Division's Section III is left out: no enforcement decision comes from it. -/
def bySectionIII : Norm Situation Body :=
  { source := courtSource
    enacted := 20050106
    scope := fun s => s.division = .administrative
    deontic := .duty fun _ c => c = .appellateIII }

/-- The debtor appeals against a writ of execution issued by the single judge, who does not find the appeal well founded. -/
def witness : Situation :=
  { division := .administrative, proceedings := .enforcement, maker := .singleJudge, writ := true, judgeMayDecide := false }

/-- An appeal in an administrative dispute: under the law on the Court only. -/
def dispute : Situation :=
  { division := .administrative, proceedings := .administrativeDispute, maker := .panel, writ := false, judgeMayDecide := false }

/-- The bodies differ, also where the single judge may deal with the appeal. -/
theorem no_common_body (s : Situation) (c : Body) :
    ¬ ((c = .administrativePanel ∨ (s.judgeMayDecide = true ∧ c = .singleJudge)) ∧ c = .appellateIII) := by
  intro ⟨h, h'⟩
  subst h'
  rcases h with h | ⟨_, h⟩ <;> cases h

theorem panel_specialis : PrevailsBy .specialis byPanel bySectionIII :=
  ⟨rfl, rfl, fun _ h => h.1, dispute, rfl, fun h => by rcases h.2 with h | h <;> cases h⟩

theorem writ_specialis : PrevailsBy .specialis byPanelOnWrit bySectionIII :=
  ⟨rfl, rfl, fun _ h => h.1, dispute, rfl, fun h => by cases h.2.1⟩

theorem sectionIII_posterior : PrevailsBy .posterior bySectionIII byPanel :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem sectionIII_posterior_writ : PrevailsBy .posterior bySectionIII byPanelOnWrit :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **BIH-3554.** The witness is an appeal in enforcement proceedings (čl. 10 st. 1) and an appeal against a decision of the
Administrative Division (čl. 16 st. 1 tač. c). The first asks for that Division's own panel, the second for Section III of the Appellate
Division. The enforcement law is the narrower and earlier rule, the law on the Court the broader and later one: the two priority rules
point opposite ways and nothing settles the pair. -/
theorem conflict : GenuineConflict byPanel bySectionIII :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl, no_common_body witness⟩,
    unsettled_specialis_posterior panel_specialis sectionIII_posterior⟩

/-- The same with čl. 42 st. 1, which speaks of the appeal alone. -/
theorem conflict_writ : GenuineConflict byPanelOnWrit bySectionIII :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, no_common_body witness⟩,
    unsettled_specialis_posterior writ_specialis sectionIII_posterior_writ⟩

/-- Control: if čl. 1 st. 1 of the enforcement law ('ako posebnim zakonom neko pitanje nije drugačije uređeno') were read as giving way to the
law on the Court, *specialis* would still point the other way, so the pair stays unsettled. -/
theorem conflict_even_if_yields :
    GenuineConflict { byPanel with yields := fun src => src.act = courtSource.act } bySectionIII :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl, no_common_body witness⟩,
    fun h => h.2 .posterior sectionIII_posterior, fun h => h.2 .specialis panel_specialis⟩

/-! ## Controls: what the result rests on -/

/-- If the rule on Section III is dated by čl. 9 st. 1 tač. b (1. 2. 2003), the enforcement law is both later and narrower and
prevails: the conflict rests on 61/04 having written čl. 16 anew. -/
theorem settled_if_dated_by_cl9 : Settled byPanel { bySectionIII with enacted := 20030201 } := by
  refine ⟨⟨.specialis, rfl, panel_specialis⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact panel_specialis.2.2.2.elim fun t ht => ht.2 (hp.2.2.1 t ht.1)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id And.left
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h

/-- The other reading of 'odluke Upravnog odjeljenja': decisions of its panels only (čl. 13 st. 4, 'Odjeljenja sude u vijećima'). -/
def panelsOnly : Norm Situation Body :=
  { bySectionIII with scope := fun s => s.division = .administrative ∧ s.maker = .panel }

/-- On that reading the appeal against a single judge's decision, the ordinary case, meets no second rule. -/
theorem no_collision_if_panels_only (s : Situation) (h : s.maker = .singleJudge) : ¬ Collide byPanel panelsOnly s := by
  intro hc
  have h' : s.maker = .panel := hc.2.1.1.2
  rw [h] at h'; cases h'

/-- An appeal or an objection, for the reading of čl. 10 st. 1 as one rule on both remedies. -/
structure Remedy where
  appeal : Situation
  objection : Bool

def panelBoth : Norm Remedy Body :=
  { source := generalSource, enacted := 20030709, scope := fun r => byPanel.scope r.appeal
    deontic := .duty fun r c => c = .administrativePanel ∨ (r.appeal.judgeMayDecide = true ∧ c = .singleJudge) }

def sectionIIIAppeals : Norm Remedy Body :=
  { source := courtSource, enacted := 20050106
    scope := fun r => r.appeal.division = .administrative ∧ r.objection = false, deontic := .duty fun _ c => c = .appellateIII }

/-- Read as one rule on both remedies, čl. 10 st. 1 is not strictly narrower (the law on the Court knows no objection here), and the
later law would prevail. Čl. 42 st. 1 speaks of the appeal alone, so `conflict_writ` does not depend on this. -/
theorem settled_if_one_rule_with_objections : Settled sectionIIIAppeals panelBoth := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 ⟨witness, true⟩ ⟨rfl, Or.inl rfl⟩).2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id And.left
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h

end BihLaw.Findings.Bih3554CrossCheck
