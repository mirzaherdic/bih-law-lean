import BihLaw.Defects

/-!
# BIH-0731: the offence of a school that "поступи супротно одредби члана 70. став 2.", an article deleted by 5/16

Bosansko-podrinjski kanton Goražde, Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona
Goražde 10/11, 5/16, 9/20, 4/24, 6/25; the amending laws applied in `corpus/`, no official consolidated text), čl. 171
st. 1 tač. 17, as printed in 10/11 and never amended: "Новчаном казном од 1.000 до 4.000 КМ казниће се за прекршај школа,
ако: … 17) поступи супротно одредби члана 70. став 2.);". St. 2 fines the responsible person in the school for the same
offence. Formalized in MH-761.

5/16 čl. 6 (in force 6 May 2016): "Дио VIII. СРЕДЊЕ СТРУЧНО ОБРАЗОВАЊЕ И ОБУКА ОДРАСЛИХ са члановима 70,71, 72, 73, 74.
и 75. се брише." The articles were not renumbered, so čl. 70 has no text and no other provision took its number.

Modelling choices.
* The norm is read as it stands since 6 May 2016, and a situation is something a school or another person does since then.
  Conduct before the deletion was governed by the earlier version and is not claimed.
* A provision is the list of rules it states (`Provision`), each a condition on conduct. Conduct is "супротно одредби" when
  it breaches one of them (`Contrary`). Deleted, čl. 70 st. 2 states no rule (`art70par2`). Its former text is not in the
  corpus and is not used.
* Adult education now rests on čl. 5 st. 2–6; tač. 17 does not cite them.
-/

namespace BihLaw.Findings.Bih0731

open BihLaw

/-- Something done since 6 May 2016. -/
structure Situation where
  /-- The actor is a secondary school ("школа"). -/
  school : Bool
  /-- It runs an adult-education programme. -/
  adultProgramme : Bool
  /-- The Ministry consented to the programme (čl. 5 st. 5). -/
  consent : Bool

/-- A provision, as the rules it states: each says which conduct respects it. -/
abbrev Provision := List (Situation → Prop)

/-- "супротно одредби": the conduct breaches a rule the provision states. -/
def Contrary (p : Provision) (s : Situation) : Prop := ∃ r ∈ p, ¬ r s

/-- čl. 70 st. 2 since 5/16 čl. 6 ("се брише"): no rule. -/
def art70par2 : Provision := []

/-- čl. 5 st. 5, as a control: adult-education programmes are adopted "уз сагласност Министарства". -/
def art5par5 : Provision := [fun s => s.adultProgramme = true → s.consent = true]

/-- čl. 171 st. 1 tač. 17 (quoted above), with the provision it cites as a parameter: `offence art70par2` is the rule as
it stands.

Conditions encoded: the actor is a school; it acts contrary to the cited provision. No exception is written elsewhere.
Conduct: whether the school is fined ("казниће се"). -/
def offence (p : Provision) : Norm Situation Bool :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25",
        article := "čl. 171 st. 1 tač. 17" },
    scope := fun s => s.school = true ∧ Contrary p s,
    deontic := .duty fun _ fined => fined = true }

/-- The deleted paragraph states no rule, so nothing a school does is contrary to it. -/
theorem defect : DeadRule (offence art70par2) := by
  intro _ ⟨_, _, hr, _⟩
  exact nomatch hr

/-- Control: citing a provision in force, the offence lives: a school that runs an adult programme without the Ministry's
consent. -/
theorem repaired_live : ¬ DeadRule (offence art5par5) :=
  not_deadRule_of_scope (s := ⟨true, true, false⟩)
    ⟨rfl, _, List.mem_singleton.mpr rfl, fun h => Bool.noConfusion (h rfl)⟩

end BihLaw.Findings.Bih0731
