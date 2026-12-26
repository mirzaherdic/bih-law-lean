import BihLaw.Defeasible

/-!
# BIH-3183 (rejected): half-time work of a father only while the mother works full time (FBiH Zakon o radu čl. 63) vs no different treatment by sex in working conditions (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2188. Rejected on two grounds, each enough.

**1. Čl. 63 orders no refusal (`not_genuine`).** It gives rights: to the mother (st. 1), and to the father 'ako žena za to vrijeme radi u punom radnom vremenu'
(st. 2). For the other fathers it is silent. It does not forbid the employer to grant them the same, and čl. 19 st. 2 lets a collective agreement, work rules or
a contract give 'povoljnija prava od prava utvrđenih ovim zakonom'. An employer that grants the father half-time work honours both laws. The pay compensation for the other
half (čl. 68 st. 3) follows 'posebni zakon'; that law is not part of this pair and sets no duty of the employer to refuse.

**2. If a duty to refuse were read into st. 2, čl. 1 would settle the pair (`settled`, `not_genuine_strict`).**

**Čl. 1 of the Zakon o radu.** 'Ovim zakonom uređuje se … druga pitanja iz radnog odnosa, ako drugim zakonom ili međunarodnim ugovorom nije drugačije
određeno.' Read as giving way to the state law:
* The words name any other law, without the 'posebni' the act uses where it means a special law (čl. 68, 158), and set treaties beside it, which are general.
* The state law speaks of employment itself (čl. 6 tač. a), binds private employers (čl. 2 st. 2), and expects other laws to differ from it (čl. 24).
* Where the state law forbids the difference, it determines the matter 'drugačije'. Where its čl. 5 excepts the difference, it forbids nothing and nothing
  collides. Either way no genuine conflict is left.
* BIH-1320 (MH-1001) read the clause as not reaching a cantonal labour law, because the federal law names 'propisom kantona' where it gives way to a canton and
  the cantonal law copies the clause. Neither ground holds for a state law.
The clause is general and does not name the state law, so this is a reading; `genuine_if_not_yielding` shows what rests on it.

Modelling choice. Who acts: the employer, on a parent's request for half-time work. The conduct is whether it is granted.
-/

namespace BihLaw.Findings.Bih3183

open BihLaw

inductive Parent where
  | mother
  | father
  deriving Repr, DecidableEq

structure Request where
  parent : Parent
  /-- Maternity leave is over and the child is within the age of čl. 63 st. 1. -/
  childWithinAge : Bool
  /-- 'ako žena za to vrijeme radi u punom radnom vremenu' (st. 2) -/
  motherWorksFullTime : Bool
  deriving Repr

def labourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 5, first sentence. `Holds`: the refusal rests on an objective and reasonable justification. -/
def justified : OpenTerm Request :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable" }

/-- Čl. 63 st. 1: 'žena sa djetetom najmanje do jedne godine života ima pravo da radi polovinu punog radnog vremena'; st. 2: 'Pravo iz stava 1. ovog člana može
koristiti i radnik - otac djeteta, ako žena za to vrijeme radi u punom radnom vremenu.' Whoever has the right must be granted it. -/
def halfTimeRight : Norm Request Bool :=
  { source := labourSource "čl. 63 st. 1 i 2"
    enacted := 20160414
    scope := fun s => s.childWithinAge = true ∧ (s.parent = .mother ∨ s.motherWorksFullTime = true)
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ granted => granted = true }

/-- The reading not taken: st. 2 obliges the employer to refuse every other father. -/
def refusalRead : Norm Request Bool :=
  { source := labourSource "čl. 63 st. 2"
    enacted := 20160414
    scope := fun s => s.childWithinAge = true ∧ s.parent = .father ∧ s.motherWorksFullTime = false
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ granted => granted = false }

/-- Čl. 2 st. 1 ('spola') and čl. 6 tač. a ('rada i radnih uslova'). A mother in the same position has the right, so a father may not be refused it for his sex.
Exception: čl. 5. -/
def equalTreatment : Norm Request Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.childWithinAge = true ∧ s.parent = .father
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s }]
    deontic := .duty fun _ granted => granted = true }

/-- Granting the request honours both norms in every case. -/
theorem no_collision (s : Request) : ¬ Collide halfTimeRight equalTreatment s :=
  fun hc => hc.2.2 true ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict halfTimeRight equalTreatment :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- On the strict reading the Zakon o radu gives way by its own clause, and no rule points the other way. -/
theorem settled : Settled equalTreatment refusalRead := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

theorem not_genuine_strict : ¬ GenuineConflict refusalRead equalTreatment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- A father of a child under one year whose wife is unemployed. -/
def father : Request := { parent := .father, childWithinAge := true, motherWorksFullTime := false }

/-- Control: only with both readings turned, a duty to refuse and no way through čl. 1, would the pair be a genuine conflict, unless čl. 5 excepts it. -/
theorem genuine_if_not_yielding (hj : ¬ justified.Holds father) :
    GenuineConflict { refusalRead with yields := fun _ => False } equalTreatment := by
  refine ⟨father, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  cases List.mem_singleton.mp he
  exact hj hh

end BihLaw.Findings.Bih3183
