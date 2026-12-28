import BihLaw.Defeasible

/-!
# BIH-2460, second formalization (MH-2284)

Written from the claim and the articles alone. A light breach by the head of a basic organisational unit of the Indirect Taxation
Authority: the law has the measure imposed by the competent head (Zakon o Upravi za indirektno oporezivanje čl. 61 st. 1) and keeps the
first-instance disciplinary commission for serious breaches (st. 2); the rulebook gives the case to that commission (čl. 37 st. 4,
čl. 42 st. 1).

What carries the result:

* **Who carries out the procedure also decides.** Čl. 37 st. 4 and čl. 42 st. 1 say 'provodi'. In the rulebook that body also decides and
  imposes: 'lice nadležno za provođenje postupka donosi odluku o disciplinskoj odgovornosti' (čl. 38 st. 2), the decision holds the measure
  (čl. 40), and the commission declares the worker liable 'uz izricanje jedne od propisanih disciplinskih mjera' (čl. 64 tač. c, applied
  to light breaches by čl. 41). If the commission only prepared the case, nothing would collide (`no_conflict_if_only_conducts`).
* **The clause on the rulebook does not reach the choice.** Čl. 57 st. 4 lets the rulebook regulate 'organi za vođenje postupka'. Who
  imposes a measure the law itself says, in čl. 61. Read as giving way to the rulebook, the pair would be settled
  (`settled_if_law_gives_way`).
* **A commission is no 'nadležni rukovodilac'.** Čl. 61 st. 1, 2 and 4 set the two against each other.
-/

namespace BihLaw.Findings.Bih2460CrossCheck

inductive Breach where
  | light
  | serious
  deriving Repr, DecidableEq

/-- A worker of the Authority is to receive a disciplinary measure at first instance. -/
structure Situation where
  /-- Employed in the Authority, as a civil servant or an employee (law čl. 2 st. 1 tač. a, rulebook čl. 2 tač. a). -/
  worker : Bool
  /-- Head of a basic organisational unit ('rukovodilac osnovne organizacione jedinice'). -/
  headOfBasicUnit : Bool
  /-- The breach was committed through the worker's fault (law čl. 57 st. 1, rulebook čl. 16 st. 1). -/
  culpable : Bool
  breach : Breach
  /-- The director opened the procedure (rulebook čl. 37 st. 3, čl. 49 st. 1). -/
  openedByDirector : Bool
  deriving Repr, DecidableEq

/-- Who imposes the measure. -/
inductive Imposer where
  | competentHead
  | firstInstanceCommission
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 89/05", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje"
    gazette := "Službeni glasnik BiH 6/20", article }

/-- Čl. 61 st. 1: "Disciplinske mjere za lakše povrede službene dužnosti izriče nadležni rukovodilac." No worker is left out. -/
def byHead : Norm Situation Imposer :=
  { source := law "čl. 61 st. 1"
    scope := fun s => s.worker = true ∧ s.culpable = true ∧ s.breach = .light
    deontic := .duty fun _ c => c = .competentHead }

/-- Čl. 37 st. 4: "Disciplinski postupak iz stava (3) ovog člana provodi prvostepena disciplinska komisija", st. 3 being the procedure
"za lakšu povredu službene dužnosti protiv rukovodioca osnovne organizacione jedinice", which "rješenjem pokreće direktor". Čl. 42 st. 1:
"Disciplinski postupak za … lakšu povredu službene dužnosti protiv rukovodioca osnovne organizacione jedinice provodi prvostepena
disciplinska komisija." -/
def byCommission : Norm Situation Imposer :=
  { source := rulebook "čl. 37 st. 4; čl. 42 st. 1"
    scope := fun s =>
      s.worker = true ∧ s.culpable = true ∧ s.breach = .light ∧ s.headOfBasicUnit = true ∧ s.openedByDirector = true
    deontic := .duty fun _ c => c = .firstInstanceCommission }

/-- The head of a basic unit culpably commits a light breach, and the director opens the procedure. -/
def witness : Situation :=
  { worker := true, headOfBasicUnit := true, culpable := true, breach := .light, openedByDirector := true }

/-- **BIH-2460.** The law wants the measure of the witness situation from the competent head, the rulebook from the commission. It is a
light breach of a worker (čl. 61 st. 1), and the worker heads a basic unit (čl. 37 st. 4, čl. 42 st. 1). -/
theorem conflict : GenuineConflict byCommission byHead :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ h => by cases h.1.symm.trans h.2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the commission only conducts the procedure and leaves the measure to whoever the law names. -/
def onlyConducts : Norm Situation Imposer := { byCommission with deontic := .duty fun _ _ => True }

theorem no_conflict_if_only_conducts : ¬ GenuineConflict onlyConducts byHead :=
  fun ⟨_, hg⟩ => hg.1.2.2 .competentHead ⟨trivial, rfl⟩

/-- Control: čl. 57 st. 4 ('organi za vođenje postupka') read as making čl. 61 st. 1 give way to the rulebook. -/
def givesWay : Norm Situation Imposer := { byHead with yields := fun src => src.act = byCommission.source.act }

theorem settled_if_law_gives_way : Settled byCommission givesWay := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2460CrossCheck
