import BihLaw.Defeasible

/-!
# BIH-3681, cross-check (MH-2725)

Second formalization, made from the claim and the articles alone. RS law on courts čl. 30 tač. a) 4): the basic court
tries in first instance 'za bilo koji krivični postupak protiv maloljetnika'. RS law on children and juveniles in
criminal proceedings čl. 15 st. 2: the second-instance court 'у случајевима из члана 79. став 2. овог закона, суди у
првом степену' (joined proceedings against a juvenile and an adult).

**Read side by side the two collide and no rule orders them** (`conflict_without_clause`): the juvenile law's rule is
the narrower, the courts law the later. **But the juvenile law decides the case itself.** Its čl. 11: '… и други прописи
примјењују се ако овим законом није другачије прописано', and its čl. 13: 'У кривичним предметима малољетника поступак
воде судови одређени овим законом.' Čl. 11 was enacted again as a whole after the courts law of 2012, by 61/13 čl. 1
('члан 11. мијења се и гласи', 2013) and by 68/20 čl. 5 (2020), and the courts law is one of the 'други прописи'. So
čl. 30 does not apply where the juvenile law provides otherwise, and nothing collides (`not_genuine`).

Added after the comparison with the first module: that čl. 11 reaches the courts law is a reading. Its title is 'Сходна
примјена одредаба других закона' and the laws it names are those that fill the gaps of this one; if it reaches no
further, `conflict_without_clause` is the result. The text does not decide, so the finding stays a candidate (as BIH-2285).
-/

namespace BihLaw.Findings.Bih3681CrossCheck

/-- A criminal case before the courts of Republika Srpska. -/
structure Case where
  /-- The proceedings are against a juvenile: 14 and not yet 18 at the time of the offence (čl. 2 st. 3), and under 23
  at the trial (čl. 14). -/
  againstJuvenile : Bool
  /-- čl. 79 st. 1: the juvenile took part in the offence together with an adult. -/
  withAdult : Bool
  /-- čl. 79 st. 2: after the preparatory proceedings and on the prosecutor's reasoned motion the judge for juveniles
  joined the proceedings, finding that necessary to clarify the matter. The decision is a fact; its ground was the
  judge's to assess. -/
  joined : Bool
  deriving DecidableEq

inductive Court where
  | basic
  | secondInstance
  deriving DecidableEq

def courtsLaw : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o sudovima Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17"
    article := "čl. 30 tač. a) 4)" }

def juvenileLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20"
    article := article }

/-- The cases of čl. 79 st. 2: joined proceedings against a juvenile and an adult who acted together. -/
def joinedCase (s : Case) : Prop :=
  s.againstJuvenile = true ∧ s.withAdult = true ∧ s.joined = true

/-- Čl. 30 tač. a) 4), read alone: 'Osnovni sud nadležan je da u prvom stepenu sudi: a) u krivičnim predmetima: … 4) za
bilo koji krivični postupak protiv maloljetnika'. Unlike item 1) it has no 'ako posebnim zakonom nije određena
nadležnost drugog suda'. 37/12 was published on 27 April 2012 and in force on the eighth day after (čl. 102); no
amendment touched čl. 30. -/
def basicCourtAlone : Norm Case Court :=
  { source := courtsLaw
    enacted := 20120505
    scope := fun s => s.againstJuvenile = true
    deontic := .duty fun _ c => c = .basic }

/-- Čl. 15 st. 2 of the juvenile law with čl. 79 st. 2: 'Суд другог степена … у случајевима из члана 79. став 2. овог
закона, суди у првом степену'. In force since 1 January 2011 (čl. 201); no amendment touched čl. 15 or čl. 79. -/
def secondInstanceCourt : Norm Case Court :=
  { source := juvenileLaw "čl. 15 st. 2"
    enacted := 20110101
    scope := joinedCase
    deontic := .duty fun _ c => c = .secondInstance }

/-- Čl. 11 of the juvenile law (68/20 čl. 5): other regulations apply 'ако овим законом није другачије прописано'. It
takes out of the courts law's rule every case for which čl. 15 st. 2 names another court. -/
def art11 : Exception Case :=
  { source := juvenileLaw "čl. 11", holds := joinedCase }

/-- Čl. 30 tač. a) 4) as it applies beside čl. 11 of the juvenile law. -/
def basicCourt : Norm Case Court := { basicCourtAlone with exceptions := [art11] }

/-- A juvenile and an adult robbed a shop together; the judge for juveniles joined the proceedings. -/
def witness : Case := { againstJuvenile := true, withAdult := true, joined := true }

/-- A juvenile who acted alone: only the courts law's rule. -/
def alone : Case := { againstJuvenile := true, withAdult := false, joined := false }

theorem juvenile_narrower : MoreSpecific secondInstanceCourt basicCourtAlone :=
  ⟨fun _ h => h.1, alone, rfl, fun h => absurd h.2.1 (by decide)⟩

/-- Wherever the second-instance court tries the joined case, čl. 11 keeps the courts law's rule out. No situation falls
under both norms, so there is no conflict. -/
theorem not_genuine : ¬ GenuineConflict basicCourt secondInstanceCourt := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨art11, List.Mem.head _, hg.1.2.1.1⟩) hg

/-- Čl. 11 empties nothing: the courts law still names the basic court for a juvenile tried alone. -/
theorem basic_court_keeps_the_rest : basicCourt.applies alone := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [basicCourt] at he
  subst he
  exact fun h => absurd h.2.1 (by decide)

/-! ## Controls -/

/-- The claim, without čl. 11: the basic court and the second-instance court are both told to try the joined case in
first instance. The juvenile law's rule is narrower and the courts law later, so the priority rules point opposite
ways. -/
theorem conflict_without_clause : GenuineConflict basicCourtAlone secondInstanceCourt := by
  have h := unsettled_specialis_posterior (a := secondInstanceCourt) (b := basicCourtAlone)
    ⟨rfl, rfl, juvenile_narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, h.2, h.1⟩
  intro c ⟨h1, h2⟩
  have e1 : c = .basic := h1
  have e2 : c = .secondInstance := h2
  rw [e1] at e2; cases e2

/-- The same answer with čl. 11 as a clause of priority: dated by its last enactment (68/20, published on 13 July 2020,
in force on 21 July 2020) it is later than the courts law, and nothing points back. -/
def secondInstanceByClause : Norm Case Court :=
  { secondInstanceCourt with
    enacted := 20200721
    overrides := fun src => src.act = courtsLaw.act }

theorem settled_by_later_clause : Settled secondInstanceByClause basicCourtAlone := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 alone rfl).2.1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3681CrossCheck
