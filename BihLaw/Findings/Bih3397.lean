import BihLaw.Findings.Bih3183

/-!
# BIH-3397 (rejected): half-time work of a father only while the mother works full time (Zapadnohercegovački kanton Zakon o radu čl. 63) vs no different treatment by sex in working conditions (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2397, decided like its FBiH twin BIH-3183 (`BihLaw/Findings/Bih3183.lean`), whose situation, state norm and open term are used here. Twin: BIH-3395.
For twins, a third and every further child the age is two years instead of one, or longer by a regulation of the canton; `childWithinAge` covers all.

**1. Čl. 63 orders no refusal (`not_genuine`).** It gives rights, to the mother (st. 1) and to the father 'ako žena za to vrijeme radi u punom radnom vremenu' (st. 2), and is silent
on the other fathers. Čl. 19 st. 2 lets a collective agreement, work rules or a contract give 'povoljnija prava'. An employer that grants him half-time work honours both laws. The
pay compensation (čl. 68 st. 3) follows a 'posebni zakon' outside this pair.

**2. However st. 2 is read, čl. 1 settles the pair.** 'Ovim se Zakonom uređuju radni odnosi …, ako drugim zakonom ili međunarodnim ugovorom, a koji je na snazi, nije drukčije određeno'. The state law is in force. The words name any other law, not the special law the act writes elsewhere (čl. 68, 156); see BIH-3165. So the pair is settled for the
state law if st. 2 is read as a duty to refuse (`not_genuine_strict`), and also if it is read as leaving the employer free to refuse (`not_genuine_permission`), the reading on which BIH-3168
is a conflict: the state labour law of that finding has no such clause.
-/

namespace BihLaw.Findings.Bih3397

open BihLaw BihLaw.Findings.Bih3183

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu", gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article := article }

/-- Čl. 63 st. 1: 'žena s djetetom najmanje do jedne godine života ima pravo raditi polovinu punog radnog vremena'; st. 2: the father too, 'ako žena za to vrijeme radi u
punom radnom vremenu'. Whoever has the right must be granted it. In force on 11. 8. 2017 (čl. 177). -/
def halfTimeRight : Norm Request Bool :=
  { source := cantonSource "čl. 63 st. 1 i 2"
    enacted := 20170811
    scope := fun s => s.childWithinAge = true ∧ (s.parent = .mother ∨ s.motherWorksFullTime = true)
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ granted => granted = true }

/-- What st. 2 could say of the other fathers, on the two readings not taken: that the employer must refuse, or that it may. -/
def otherFathers (d : Deontic Request Bool) : Norm Request Bool :=
  { source := cantonSource "čl. 63 st. 2"
    enacted := 20170811
    scope := fun s => s.childWithinAge = true ∧ s.parent = .father ∧ s.motherWorksFullTime = false
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := d }

def mustRefuse : Deontic Request Bool := .duty fun _ granted => granted = false
def mayRefuse : Deontic Request Bool := .permission fun _ _ => True

/-- Granting the request honours both norms in every case. -/
theorem no_collision (s : Request) : ¬ Collide halfTimeRight equalTreatment s :=
  fun hc => hc.2.2 true ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict halfTimeRight equalTreatment :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- On either other reading the canton's law gives way by its own clause, and no rule points the other way. -/
theorem settled (d : Deontic Request Bool) : Settled equalTreatment (otherFathers d) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; simp [equalTreatment, otherFathers, cantonSource, stateSource])
  | posterior => exact absurd hp.1 (by unfold SameOrder; simp [equalTreatment, otherFathers, cantonSource, stateSource])
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; simp [equalTreatment, otherFathers, cantonSource, stateSource])
    · exact absurd h (by simp [otherFathers, cantonSource])
    · exact h

theorem not_genuine_strict : ¬ GenuineConflict (otherFathers mustRefuse) equalTreatment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr (settled _)) h

theorem not_genuine_permission : ¬ GenuineConflict (otherFathers mayRefuse) equalTreatment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr (settled _)) h

/-- Control: with the clause of čl. 1 left out, either reading is a genuine conflict for a father whose wife is unemployed, unless čl. 5 of the state law excepts the difference. -/
theorem genuine_if_not_yielding (hj : ¬ justified.Holds father) :
    GenuineConflict { otherFathers mustRefuse with yields := fun _ => False } equalTreatment ∧
      GenuineConflict { otherFathers mayRefuse with yields := fun _ => False } equalTreatment := by
  have hs : equalTreatment.applies father := by
    refine ⟨⟨rfl, rfl⟩, ?_⟩
    intro e he hh
    cases List.mem_singleton.mp he
    exact hj hh
  constructor
  · exact ⟨father, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, hs, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
      unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨father, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, hs, false, trivial, fun h => Bool.noConfusion h⟩,
      unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3397
