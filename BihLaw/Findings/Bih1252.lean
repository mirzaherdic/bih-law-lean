import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1252: independent research by a person without a scientific title in Kanton 10: a natural person may do research only with a scientific title (Zakon o znanstvenoistraživačkoj djelatnosti čl. 9 st. 2) vs scientific work is subject to no formal requirements except on four grounds (state framework law on scientific research čl. 4)

Formalized in MH-965. Family of BIH-0924 (Tuzlanski kanton), whose reading of framework čl. 4 is kept.

Framework law (Službeni glasnik BiH 43/09, Croatian edition) čl. 4: 'Znanstveni rad ne podliježe nikakvim ograničenjima ili formalnim
zahtjevima, osim onih koji proizlaze iz poštovanja standarda i etičnosti u znanstvenoistraživačkom radu, zaštite ljudskih prava,
zaštiti osobne i opće sigurnosti na radu, te zaštiti okoliša.' čl. 21 leaves the cantons 'pitanja koja nisu propisana ovim Zakonom'.

Cantonal law ("ZND", Narodne novine Hercegbosanske županije 5/99) čl. 9 st. 2: 'Znanstvenoistraživačkim radom može se baviti i
fizička osoba samostalno osobnim radom, odnosno osobnim radom i sredstvima u vlasništvu građana, ako ima znanstveno zvanje.' čl. 8:
'Znanstvenoistraživački rad obavljaju znanstvenici i istraživači, koji su izabrani u odgovarajuće znanstveno odnosno istraživačko
zvanje, u skladu sa Zakonom.' čl. 24: the titles are gained by election, with a doctorate and reviewed papers.

**Two readings the result rests on.**

1. ZND čl. 9 st. 2 (`TitleRule`). `.condition`, taken: a person without the title may not do independent research. 'Može … ako ima'
   states the condition, and čl. 8 says who does research at all: persons elected to a title. `.standingOnly`: the paragraph only says
   who has standing under the act (funds, records), and leaves private research alone. For it: čl. 45 fines no natural person, and
   čl. 39 st. 4 repeats the condition of the title for funds. Then nothing collides (`no_collision_standing`).
2. Framework čl. 12 (`AccessRule`), under which the cantons adopt, 'sukladno naputcima', a rulebook on minimum conditions 'za obavljanje
   znanstvenotehnološke djelatnosti i bavljenje znanstvenoistraživačkim radom'. `.underInstruction`, taken: it lets the cantons set
   the conditions the state instruction provides for. That instruction (Službeni glasnik BiH 17/15) čl. 2–5 has conditions for
   organisations that ask to be registered (founding act, study, premises, number of researchers) and none for a natural person.
   `.anyCondition`: čl. 12 shows that the framework accepts whatever conditions of access a canton sets, in a law of 1999 too; then nothing
   collides (`no_collision_any_condition`). MH-835 dropped a like pair of the Tuzlanski kanton law on that ground, before the instruction
   was in the corpus.

Other choices.
* Situation: a natural person and a piece of independent research. Conduct: whether the person carries it out.
* Framework čl. 4 is a permission: research may be carried out without meeting a formal requirement. A title gained by election is one.
* The ground 'poštovanja standarda i etičnosti' is an `OpenTerm`, as in BIH-0924: a body might find that standards call for a qualified
  researcher. The theorem takes as its hypothesis that the requirement does not arise from it in the witness.
* Unlike BIH-0924 the restriction is one the public authority sets, so the main doubt of that finding does not arise.
* A person with only a research title (ZND čl. 26) may not work independently either: čl. 9 st. 2 asks for a scientific one.
* No clause of either act orders the norms. Whether the State may bind the cantons in this field is not decided.
-/

namespace BihLaw.Findings.Bih1252

/-- Two readings of ZND čl. 9 st. 2. -/
inductive TitleRule where
  | condition
  | standingOnly
  deriving DecidableEq, Repr

/-- Two readings of framework čl. 12 st. 2 beside its čl. 4. -/
inductive AccessRule where
  | underInstruction
  | anyCondition
  deriving DecidableEq, Repr

/-- A piece of research a natural person is about to carry out in Kanton 10. -/
structure Research where
  /-- The work is scientific research ('znanstveni', 'znanstvenoistraživački rad'). -/
  scientific : Bool
  /-- The person works independently, by personal work and means owned by citizens (ZND čl. 9 st. 2), not for a research organisation. -/
  independent : Bool
  /-- The person holds a scientific title ('znanstveno zvanje', ZND čl. 23–24). -/
  scientificTitle : Bool
  /-- A condition adopted in line with the state instruction under framework čl. 12 asks for the title. -/
  instructedCondition : Bool
  /-- Asking for the title here arises from the protection of human rights. -/
  humanRights : Bool
  /-- It arises from the protection of personal and general safety at work. -/
  safetyAtWork : Bool
  /-- It arises from the protection of the environment. -/
  environment : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne znanstvenoistraživačke suradnje Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 43/09", article := article }

def cantonSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o znanstvenoistraživačkoj djelatnosti",
    gazette := "Narodne novine Hercegbosanske županije 5/99", article := "čl. 9 st. 2" }

/-- Framework čl. 4: the requirement arises from 'poštovanja standarda i etičnosti u znanstvenoistraživačkom radu'. -/
def standardsAndEthics : OpenTerm Research :=
  { term := "poštovanja standarda i etičnosti u znanstvenoistraživačkom radu"
    source := frameworkSource "čl. 4"
    decidedBy := "the authority competent for science, under court review"
    why := "the law names no standards and gives no criteria; a body might count the researcher's qualification under it" }

/-- The four grounds from which framework čl. 4 lets a formal requirement arise. -/
def Ground (k : Research) : Prop :=
  standardsAndEthics.Holds k ∨ k.humanRights = true ∨ k.safetyAtWork = true ∨ k.environment = true

/-- Framework čl. 12 st. 2: minimum conditions for engaging in research, on the reading `a`. -/
def accessConditions (a : AccessRule) : Exception Research :=
  { source := frameworkSource "čl. 12 st. 2"
    holds := fun k => a = .anyCondition ∨ k.instructedCondition = true }

/-- Framework čl. 4 (quoted above). Conditions: scientific work, and the requirement arises from none of the four grounds. Exception:
čl. 12 st. 2. Allowed: carrying the research out, or not. -/
def frameworkFreedom (a : AccessRule) : Norm Research Bool :=
  { source := frameworkSource "čl. 4"
    scope := fun k => k.scientific = true ∧ ¬ Ground k
    exceptions := [accessConditions a]
    deontic := .permission fun _ _ => True }

/-- ZND čl. 9 st. 2 with čl. 8 (quoted above). Conditions: independent scientific research of a natural person without a scientific
title. Compliant: the person does not carry it out, on the reading `.condition`; anything, on `.standingOnly`. -/
def titleRequired (t : TitleRule) : Norm Research Bool :=
  { source := cantonSource
    scope := fun k => k.scientific = true ∧ k.independent = true ∧ k.scientificTitle = false
    deontic := .duty fun _ carriesOut => t = .condition → carriesOut = false }

/-- Witness: a retired teacher in Livno with a university degree and no title carries out, at their own cost, a study of the local
dialect that raises no question of human rights, safety or the environment. -/
def witness : Research :=
  { scientific := true, independent := true, scientificTitle := false, instructedCondition := false,
    humanRights := false, safetyAtWork := false, environment := false }

theorem witness_no_ground (h : ¬ standardsAndEthics.Holds witness) : ¬ Ground witness := by
  rintro (h' | h' | h' | h')
  · exact h h'
  all_goals exact Bool.noConfusion h'

/-- In the witness both norms govern: independent scientific research without a title (čl. 9 st. 2), and scientific work for which none
of the four grounds asks for a title (framework čl. 4), provided standards and ethics are not determined to do so. The framework law allows
the study, the cantonal law does not. Different legal orders and no deferring clause: genuine, on the two readings stated above. -/
theorem conflict (h : ¬ standardsAndEthics.Holds witness) :
    GenuineConflict (frameworkFreedom .underInstruction) (titleRequired .condition) := by
  refine ⟨witness, ⟨⟨⟨rfl, witness_no_ground h⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, true, trivial, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [frameworkFreedom, List.mem_singleton] at he
    subst he
    rintro (h' | h')
    · exact AccessRule.noConfusion h'
    · exact Bool.noConfusion h'
  · exact fun h' => Bool.noConfusion (h' rfl)

/-- The other reading of čl. 9 st. 2: it forbids nothing, and nothing collides. -/
theorem no_collision_standing (a : AccessRule) (k : Research) :
    ¬ Collide (frameworkFreedom a) (titleRequired .standingOnly) k :=
  fun ⟨_, _, _, _, hd⟩ => hd fun h => TitleRule.noConfusion h

/-- The other reading of framework čl. 12: it accepts any condition of access a canton sets, and nothing collides. -/
theorem no_collision_any_condition (t : TitleRule) (k : Research) :
    ¬ Collide (frameworkFreedom .anyCondition) (titleRequired t) k :=
  not_collide_of_defeated_left ⟨accessConditions .anyCondition, List.mem_singleton.mpr rfl, Or.inl rfl⟩

/-- Control: the requirement arises from one of the four grounds. -/
theorem no_collision_on_ground (a : AccessRule) (t : TitleRule) (k : Research) (h : Ground k) :
    ¬ Collide (frameworkFreedom a) (titleRequired t) k :=
  fun ⟨hf, _⟩ => hf.1.2 h

/-- Control: a person with a scientific title. -/
theorem no_collision_with_title (a : AccessRule) (t : TitleRule) (k : Research) (h : k.scientificTitle = true) :
    ¬ Collide (frameworkFreedom a) (titleRequired t) k :=
  fun ⟨_, hc, _⟩ => Bool.noConfusion (h.symm.trans hc.1.2.2)

end BihLaw.Findings.Bih1252
