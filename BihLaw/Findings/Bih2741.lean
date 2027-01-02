import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2741: threatened pollution of a drinking water source: the inspector orders measures at once (čl. 188 st. 2, 3) vs measures only on the results of a laboratory analysis (čl. 64 st. 4)

Formalized in MH-1975. FBiH Zakon o vodama, Službene novine Federacije BiH 70/06 (no amendment found).

**The text.**
* čl. 64 st. 4 (chapter VI, 'Zaštita voda'): 'Nadzor nad provođenjem odredbi o zaštiti voda utvrđenih ovim Zakonom, preduzimanje mjera i izricanje kazni zbog njihove povrede
  može se vršiti samo na osnovu rezultata analize referentne, odnosno ovlaštene laboratorije.'
* čl. 188 st. 2: 'Federalni vodni inspektor donosi pisano rješenje i odmah naređuje njegovo izvršenje, ako: … 4. postoji neposredna opasnost za zagađenje izvora vode namijenjenog
  snabdijevanju vodom za piće;'
* čl. 188 st. 3: for tač. 1, 3, 4, 7 and 10 the inspector 'može donijeti usmeno rješenje i narediti njegovo izvršenje bez odlaganja', with the written one within eight days.
* čl. 61 st. 1 (also chapter VI): whoever caused a danger of pollution 'mora odmah preduzeti sve potrebne mjere'. čl. 193 st. 1: in an accident the inspector must act 'odmah po saznanju'.

**Modelling choices.**
* Situation: what the inspector finds, and after how many hours the results of an analysis can be there (0: they are in hand). Conduct: the hour at which the inspector
  orders a measure, or no order.
* Both are duties: čl. 188 st. 2 says 'donosi … i odmah naređuje', for the written decision; st. 3 only lets it be oral first. 'Može … samo' in čl. 64 is a limit on every measure.
* Čl. 188 st. 2 is compared with all its points ('the danger'); the witness is a case of tač. 4. Compared through tač. 4 alone the conditions still cross (`conflict_point_4_alone`).
* Čl. 64 st. 4 is about measures for a breach ('zbog njihove povrede') of the provisions on water protection. Čl. 61 st. 1 is one of them, and the witness breaches it.
* No clause orders the two articles: čl. 188 does not say 'bez obzira na član 64', and čl. 64 has 'samo' and no exception.
-/

namespace BihLaw.Findings.Bih2741

open BihLaw

structure Case where
  /-- čl. 188 st. 2 tač. 4: immediate danger of pollution of a source of drinking water. -/
  sourceInDanger : Bool
  /-- Another case of čl. 188 st. 2 (flood, shortage of water, landslide, …). -/
  otherUrgentCase : Bool
  /-- A provision of the act on the protection of waters is breached. -/
  protectionBreached : Bool
  /-- The breached provision sets a limit value (used in a control only). -/
  limitValue : Bool
  /-- Hours until the results of an analysis by the reference or an authorised laboratory can be there. -/
  resultsAfter : Nat
  deriving DecidableEq, Repr

/-- The hour at which the inspector orders a measure; `none`: no order. -/
abbrev Conduct := Option Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vodama",
    gazette := "Službene novine Federacije BiH 70/06", article }

/-- čl. 188 st. 2 (quoted above): in an urgent case the inspector decides and orders execution at once. -/
def orderAtOnce : Norm Case Conduct :=
  { source := src "čl. 188 st. 2, 3"
    scope := fun s => s.sourceInDanger = true ∨ s.otherUrgentCase = true
    deontic := .duty fun _ c => c = some 0 }

/-- čl. 64 st. 4 (quoted above): a measure for a breach of the provisions on water protection, only on the results of an analysis, so not before they are there. -/
def onlyOnAnalysis : Norm Case Conduct :=
  { source := src "čl. 64 st. 4"
    scope := fun s => s.protectionBreached = true
    deontic := .duty fun s c => ∀ h, c = some h → s.resultsAfter ≤ h }

/-- A leaking tank above a spring; its owner does nothing; an analysis takes three days. -/
def witness : Case :=
  { sourceInDanger := true, otherUrgentCase := false, protectionBreached := true, limitValue := false, resultsAfter := 72 }

/-- The same danger from a natural slide: no one breached anything. -/
def naturalDanger : Case := { witness with protectionBreached := false }

/-- A breach without any urgency. -/
def quietBreach : Case := { witness with sourceInDanger := false }

theorem collide : Collide orderAtOnce onlyOnAnalysis witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h₁, h₂⟩ => absurd (h₂ 0 h₁) (by decide : ¬ (72 ≤ 0))⟩

/-- The witness in words: a tank of fuel leaks above a spring that supplies drinking water, its owner does nothing (a breach of čl. 61 st. 1), and nothing has reached the
water yet. Čl. 188 has the inspector decide and order execution at once. Čl. 64 st. 4 lets a measure for that breach be taken only on the results of an analysis, which come
after three days. Čl. 188 also covers dangers without a breach and floods, čl. 64 also breaches without urgency, so neither is the special rule. -/
theorem conflict : GenuineConflict orderAtOnce onlyOnAnalysis :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := naturalDanger) (Or.inl rfl) (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := quietBreach) rfl (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Čl. 188 st. 2 cut down to tač. 4. -/
def orderAtOncePoint4 : Norm Case Conduct := { orderAtOnce with scope := fun s => s.sourceInDanger = true }

/-- Compared through tač. 4 alone the conditions still cross. -/
theorem conflict_point_4_alone : GenuineConflict orderAtOncePoint4 onlyOnAnalysis :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := naturalDanger) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := quietBreach) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The main objection: čl. 188 as an unwritten exception of čl. 64 for urgent cases. -/
def onlyOnAnalysisUnlessUrgent : Norm Case Conduct :=
  { onlyOnAnalysis with
    exceptions := [{ source := src "čl. 188 st. 2, 3", holds := fun s => s.sourceInDanger = true ∨ s.otherUrgentCase = true }] }

/-- Then nothing collides. -/
theorem not_genuine_if_urgency_excepted : ¬ GenuineConflict orderAtOnce onlyOnAnalysisUnlessUrgent :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (List.Mem.head _) h.1.1

/-- Čl. 64 st. 4 if it reached only breaches of limit values, which an analysis can show. -/
def onlyForLimitValues : Norm Case Conduct :=
  { onlyOnAnalysis with scope := fun s => s.protectionBreached = true ∧ s.limitValue = true }

/-- Then it does not govern the leaking tank. -/
theorem no_collision_if_limit_values : ¬ Collide orderAtOnce onlyForLimitValues witness :=
  fun h => Bool.noConfusion h.2.1.1.2

/-- With the results in hand both duties can be met. -/
theorem no_collision_with_results (s : Case) (h : s.resultsAfter = 0) : ¬ Collide orderAtOnce onlyOnAnalysis s :=
  fun hc => hc.2.2 (some 0) ⟨rfl, fun k _ => h ▸ Nat.zero_le k⟩

end BihLaw.Findings.Bih2741
