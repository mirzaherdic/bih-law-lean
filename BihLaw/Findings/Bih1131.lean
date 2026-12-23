import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1131: advisory council of a vocational school: chosen from representatives of the local labour market (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 18 st. 1) vs with permanent members for the school and the town or municipality too (Zapadnohercegovački kanton Zakon o srednjem strukovnom obrazovanju i obuci čl. 16 st. 2)

Formalized in MH-928.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), 'framework':
* čl. 18 st. 1: 'Svaka škola formira savjetodavno vijeće. Savjetodavno vijeće izabrano je od predstavnika lokalnog tržišta
  rada koje je u vezi sa obrazovanjem određenih profila zanimanja.' st. 2: 'Savjetodavno vijeće pomaže školi u planiranju
  sadržaja njenih programa, savjetuje školu o svim pitanjima koja se tiču obuke i pomaže jačanju veza između škole i lokalnog
  tržišta rada. Sastav savjetodavnog vijeća i procedure imenovanja njegovih članova regulira se statutom škole.'
* čl. 2 tač. b: a 'škola' is an institution of secondary vocational education and training.

Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke
2/25), 'ŽZH':
* čl. 16 st. 1: 'svaka ustanova za srednje strukovno obrazovanje i obuku osniva općinsko/gradsko savjetodavno vijeće.'
  st. 2: 'Općinsko/gradsko savjetodavno vijeće sastavljeno je od predstavnika ustanove za srednje strukovno obrazovanje i
  obuku, grada/općine i predstavnika lokalnog tržišta rada kao stalnih članova te predstavnika svih zainteresiranih strana,
  kada se za to pokaže potreba, kao privremeni članovi.'

**A full rule or a minimum?** (`Reading`)
* Taken (`full`): the council is chosen from ('izabrano je od') representatives of the local labour market, so each of its
  members is one. The sentence says of whom the council consists, not who must be among its members. Where the same law wants
  a mixed body it lists the groups: čl. 16 st. 2 has the school board chosen 'među uposlenima u školi, osnivačima škole,
  roditeljima, predstavnicima lokalne zajednice i tržišta rada'. St. 2 of čl. 18 leaves the 'sastav' to the statute: how many
  members and from which trades, within st. 1.
* Not taken (`minimum`): the labour market must be represented and others may be added. `compatible_minimum` shows that a
  council of all three groups then honours both laws.

Other choices.
* **One council, not two.** Each law has every school found the council, and the tasks and the rule on the statute are the
  same (framework čl. 18 st. 2, ŽZH čl. 16 st. 3); the canton's name for it ('općinsko/gradsko') does not make it another
  body. A school that founded two councils would honour both laws, but neither law asks for two.
* A seat counts for the group its holder represents. An official of the town who sits for a town enterprise as employer
  represents the labour market and holds a `labourMarket` seat; the canton then still wants a seat for the town.
* Temporary members (ŽZH st. 2, 'kada se za to pokaže potreba') are not required and are left out of the canton's norm;
  `other` counts them.
* Binding force: framework čl. 24 obliged the cantons to align their laws within six months. No provision in corpus ranks
  the framework law above cantonal law; whether the State may bind the cantons in education is not decided here. No clause
  of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1131

/-- A secondary school in Županija Zapadnohercegovačka that forms its advisory council. -/
structure School where
  /-- An institution of vocational education and training (framework čl. 2 tač. b, ŽZH čl. 3 st. 1 tač. b). -/
  vocational : Bool
  deriving Repr

/-- The seats of the council, by the group each member represents. -/
structure Council where
  labourMarket : Nat
  school : Nat
  town : Nat
  other : Nat
  deriving Repr

/-- The two readings of framework čl. 18 st. 1. -/
inductive Reading where
  /-- Every member is a representative of the local labour market (taken). -/
  | full
  /-- The labour market is represented; others may be members too. -/
  | minimum
  deriving DecidableEq, Repr

/-- Framework čl. 18 st. 1: 'Savjetodavno vijeće izabrano je od predstavnika lokalnog tržišta rada koje je u vezi sa
obrazovanjem određenih profila zanimanja.' Conditions encoded: a vocational school. Compliant: the council has members from
the labour market and, on `Reading.full`, no others. -/
def framework (r : Reading) : Norm School Council :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 18 st. 1" }
    scope := fun s => s.vocational = true
    deontic := .duty fun _ c =>
      1 ≤ c.labourMarket ∧ (r = .full → c.school = 0 ∧ c.town = 0 ∧ c.other = 0) }

/-- ŽZH čl. 16 st. 2 with st. 1 (quoted above). Conditions encoded: a vocational school of the canton. Compliant: the
school, the town or municipality and the local labour market each have a permanent member. -/
def cantonLaw : Norm School Council :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article := "čl. 16 st. 2" }
    scope := fun s => s.vocational = true
    deontic := .duty fun _ c => 1 ≤ c.school ∧ 1 ≤ c.town ∧ 1 ≤ c.labourMarket }

/-- Witness: a technical school in Široki Brijeg forms its advisory council in 2026. -/
def witness : School := { vocational := true }

/-- The technical school falls under both articles: each has every vocational school form the council. The framework law has
it chosen from representatives of the local labour market; the cantonal law requires a permanent member for the school and
one for the town. No council honours both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .full) cantonLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.state ≠ .canton "Zapadnohercegovački"; decide)
      (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h0 : c.school = 0 := (h1.2 rfl).1
  have h3 : 1 ≤ c.school := h2.1
  omega

/-- Not taken: on the minimum reading a council with one member from each group honours both laws. -/
theorem compatible_minimum (s : School) : ¬ Collide (framework .minimum) cantonLaw s :=
  fun hc => hc.2.2 ⟨1, 1, 1, 0⟩
    ⟨⟨Nat.le_refl 1, fun h => Reading.noConfusion h⟩, Nat.le_refl 1, Nat.le_refl 1, Nat.le_refl 1⟩

/-- Control: a school that is not vocational (a gymnasium) is under neither article. -/
theorem no_collision_other_school (r : Reading) : ¬ Collide (framework r) cantonLaw { vocational := false } :=
  fun hc => Bool.noConfusion hc.1.1

end BihLaw.Findings.Bih1131
