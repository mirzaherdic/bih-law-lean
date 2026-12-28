import BihLaw.Defeasible

/-!
# BIH-2463, second formalization (MH-2284)

Written from the claim and the articles alone. A worker of the Indirect Taxation Authority does entrusted work late and carelessly. The law
lists that among the serious breaches (Zakon o Upravi za indirektno oporezivanje čl. 58 st. 2 tač. b); the rulebook calls late and
disorderly performance that may have lighter consequences a light one (čl. 19 tač. a). The class decides the measures (law čl. 60) and who
imposes them (law čl. 61).

What carries the result:

* **One performance can meet both descriptions.** The law asks for work done 'nesavjesno, nepravovremeno i nemarno', all three; the
  rulebook for 'neblagovremeno i neuredno' with possibly lighter consequences. The words differ, so each stays a condition of its own.
  Whether work was unconscientious and negligent, and whether it may have lighter consequences, only the disciplinary body can say: two
  open terms, taken as hypotheses.
* **The law asks for no weight of consequences.** Where it wants only the graver cases it says so ('teži oblici', tač. e; 'veće materijalne
  štete', tač. j; 'dužem od dva dana', tač. d).
* **The clause on light breaches** (čl. 58 st. 1, 'utvrđuju se Pravilnikom') lets the rulebook add light breaches; it does not say the
  rulebook may lower one of st. 2. Read so, it would settle the pair (`settled_if_law_gives_way`).
* If čl. 19 tač. a left out what is also a serious breach, nothing would collide (`no_conflict_if_residual`); it has no such words.
-/

namespace BihLaw.Findings.Bih2463CrossCheck

/-- A worker of the Authority and one piece of entrusted work. -/
structure Situation where
  worker : Bool
  /-- Entrusted to the worker ('povjerenih poslova'). -/
  entrusted : Bool
  /-- The work was done at all. -/
  performed : Bool
  /-- Not in time ('neblagovremeno', 'nepravovremeno'). -/
  late : Bool
  /-- Disorderly ('neuredno'). -/
  disorderly : Bool
  /-- Through the worker's fault (law čl. 57 st. 1, rulebook čl. 16 st. 1). -/
  culpable : Bool
  deriving Repr, DecidableEq

/-- The class of the breach on which the decision rests. -/
inductive Class where
  | light
  | serious
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 89/05", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 6/20", article }

def careless : OpenTerm Situation :=
  { term := "nesavjesno, nepravovremeno i nemarno vršenje povjerenih poslova"
    source := law "čl. 58 st. 2 tač. b"
    decidedBy := "the body that decides on disciplinary liability (Zakon o Upravi za indirektno oporezivanje čl. 61)"
    why := "neither act says when work is done unconscientiously and negligently" }

def lighterConsequences : OpenTerm Situation :=
  { term := "koje može imati lakše posljedice u vršenju službene dužnosti"
    source := rulebook "čl. 19 tač. a"
    decidedBy := "the body that decides on disciplinary liability (Pravilnik čl. 37, 42)"
    why := "the rulebook gives no measure of lighter consequences" }

/-- Čl. 58 st. 2 tač. b: "Teže povrede službene dužnosti su: … neizvršavanje ili nesavjesno, nepravovremeno i nemarno vršenje povjerenih
poslova". -/
def seriousByLaw : Norm Situation Class :=
  { source := law "čl. 58 st. 2 tač. b"
    scope := fun s => s.worker = true ∧ s.culpable = true ∧ s.entrusted = true ∧
      (s.performed = false ∨ (s.performed = true ∧ s.late = true ∧ careless.Holds s))
    deontic := .duty fun _ c => c = .serious }

/-- Čl. 19 tač. a: "Lakšom povredom službene dužnosti smatra se: … neblagovremeno i neuredno izvršavanje povjerenih poslova koje može
imati lakše posljedice u vršenju službene dužnosti". -/
def lightByRulebook : Norm Situation Class :=
  { source := rulebook "čl. 19 tač. a"
    scope := fun s => s.worker = true ∧ s.culpable = true ∧ s.entrusted = true ∧
      s.performed = true ∧ s.late = true ∧ s.disorderly = true ∧ lighterConsequences.Holds s
    deontic := .duty fun _ c => c = .light }

/-- Entrusted work done late and disorderly, through the worker's fault. -/
def witness : Situation :=
  { worker := true, entrusted := true, performed := true, late := true, disorderly := true, culpable := true }

/-- **BIH-2463.** If the disciplinary body finds the late and disorderly work of the witness situation unconscientious and negligent, and
such that it may have lighter consequences, the law makes it a serious breach and the rulebook a light one. -/
theorem conflict (h : Determined [careless, lighterConsequences] witness) : GenuineConflict lightByRulebook seriousByLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, h _ (by simp)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr ⟨rfl, rfl, h _ (by simp)⟩⟩,
    fun _ hc => by cases hc.1.symm.trans hc.2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: čl. 19 tač. a read as leaving out what the law makes a serious breach. -/
def residual : Norm Situation Class :=
  { lightByRulebook with exceptions := [{ source := law "čl. 58 st. 2 tač. b", holds := seriousByLaw.scope }] }

theorem no_conflict_if_residual : ¬ GenuineConflict residual seriousByLaw :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.2.1.1⟩) hg

/-- Control: čl. 58 st. 1 read as making st. 2 give way to the rulebook's list of light breaches. -/
def givesWay : Norm Situation Class := { seriousByLaw with yields := fun src => src.act = lightByRulebook.source.act }

theorem settled_if_law_gives_way : Settled lightByRulebook givesWay := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2463CrossCheck
