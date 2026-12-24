import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0780, cross-check (MH-1134)

Second formalization, written without reading `BihLaw.Findings.Bih0780` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1134 and the text in `corpus/`: KZ = Zakon o unutrašnjim
poslovima Hercegovačko-neretvanskog kantona (2/98 … 12/25), FZ = Zakon o unutrašnjim poslovima FBiH (81/14).

**Canton.** KZ čl. 8: "U slučaju sukoba nadležnosti između Ministarstva i Federalnog ministarstva, ako je neophodno hitno
postupanje, do odluke Vlade Federacije, primjenjivat će se odluka koju donose ministar unutrašnjih poslova Federacije
Bosne i Hercegovine".

**Federation.** FZ čl. 6 st. 1: "U slučaju sukoba nadležnosti u obavljanju poslova iz člana 3. st. (2) i (3) ovog zakona
između Federalnog ministarstva i kantonalnog ministarstva, Ustavni sud Federacije Bosne i Hercegovine riješit će to svojom
odlukom." St. 2: "Ako je potrebno hitno postupiti radi sprečavanja nastanka neotklonjivih štetnih posljedica, do odluke
Ustavnog suda Federacije Bosne i Hercegovine primjenjivat će se odluka koju donese ministar."

Both name the same interim decision and different events that end it. They part in two periods: the Court has decided and
the Government has not (`conflict`), and the Government has decided and the Court has not
(`conflict_after_government`, which reads 'do odluke Vlade' as ending the minister's decision when the Government's comes).

**After the comparison.** The blind version took the case of KZ čl. 8 as given in `conflict` although the Court had decided.
Whether a "sukob nadležnosti" is then still there is not said in the act; the first module leaves it open, rightly, and
`stillConflict` was added here from it, with `no_collide_if_conflict_ended`.
-/

namespace BihLaw.Findings.Bih0780CrossCheck

open BihLaw

/-- Which ministry a decision on the conflict of competence declares competent for the task. -/
inductive Ministry where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- A task over which competence is in dispute, at one moment. -/
structure Situation where
  /-- "sukob nadležnosti između Ministarstva i Federalnog ministarstva", the Ministry being that of the HNK -/
  conflictOfCompetence : Bool
  /-- a task "iz člana 3. st. (2) i (3)" FZ: joint competence of the Federation and the cantons -/
  jointTask : Bool
  /-- the conflict arose in an administrative procedure ('u upravnom postupku', ZUP čl. 28) -/
  administrativeProcedure : Bool
  /-- the decision of the federal minister, if there is one -/
  minister : Option Ministry
  /-- the decision of the Government of the Federation, if there is one yet -/
  government : Option Ministry
  /-- the decision of the Constitutional Court of the Federation, if there is one yet -/
  court : Option Ministry
  deriving DecidableEq, Repr

/-- The conduct: which of the two ministries performs the task, the other leaving it to it. -/
abbrev Conduct := Ministry

def kz : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25"
    article := "čl. 8" }

def fz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 81/14", article }

/-- KZ čl. 8, the condition of urgency. -/
def urgentCanton : OpenTerm Situation :=
  { term := "neophodno hitno postupanje", source := kz, decidedBy := "the federal minister of internal affairs"
    why := "whether action is urgently necessary depends on an assessment of the case" }

/-- FZ čl. 6 st. 2, the condition of urgency. -/
def urgentFederal : OpenTerm Situation :=
  { term := "potrebno hitno postupiti radi sprečavanja nastanka neotklonjivih štetnih posljedica"
    source := fz "čl. 6 st. 2", decidedBy := "the federal minister of internal affairs"
    why := "whether irreparable harm threatens and urgent action is needed depends on an assessment of the case" }

/-- KZ čl. 8, "U slučaju sukoba nadležnosti", once the Constitutional Court has decided (added after the comparison). -/
def stillConflict : OpenTerm Situation :=
  { term := "U slučaju sukoba nadležnosti", source := kz
    decidedBy := "the HNK Ministry of Internal Affairs applying the article, under court review"
    why := "the article ends the interim decision only with the Government's decision and does not say whether the Court's decision ends the conflict it speaks of" }

/-- FBiH Zakon o upravnom postupku čl. 28 tač. 4: a conflict of competence 'u upravnom postupku' "između federalnih organa
uprave i federalnih ustanova i kantonalnih organa uprave i kantonalnih ustanova" is resolved by the Vrhovni sud
Federacije. Taken out of FZ čl. 6 here, the reading that leaves čl. 6 the least room. -/
def administrative : Exception Situation :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
                gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 28" }
    holds := fun s => s.administrativeProcedure = true }

/-- KZ čl. 8 (quoted above). Conditions: a conflict of competence between the two ministries, still one if the Court has
decided (open), urgent action necessary, a
decision of the federal minister, and no decision of the Government yet ('do odluke Vlade Federacije'). Then the
minister's decision is applied. -/
def cantonInterim : Norm Situation Conduct :=
  { source := kz
    scope := fun s => (s.conflictOfCompetence = true ∧ (s.court = none ∨ stillConflict.Holds s)) ∧
      urgentCanton.Holds s ∧ s.minister.isSome ∧ s.government = none
    deontic := .duty fun s c => s.minister = some c }

/-- KZ čl. 8 after the Government's decision: 'do odluke' ends the application of the minister's decision, and the
Government's is applied. The article says this only by its 'do'. -/
def cantonAfterGovernment : Norm Situation Conduct :=
  { source := kz
    scope := fun s => s.conflictOfCompetence = true ∧ urgentCanton.Holds s ∧ s.minister.isSome ∧ s.government.isSome
    deontic := .duty fun s c => s.government = some c }

/-- FZ čl. 6 st. 1 (quoted above). Conditions: a conflict of competence between the Federal and a cantonal ministry in a
task of čl. 3 st. 2–3, decided by the Court. The Court's decision settles it (also Ustav FBiH čl. IV.C.12: "Sve strane u
sporu moraju poštovati tu odluku"). -/
def courtResolves : Norm Situation Conduct :=
  { source := fz "čl. 6 st. 1"
    scope := fun s => s.conflictOfCompetence = true ∧ s.jointTask = true ∧ s.court.isSome
    exceptions := [administrative]
    deontic := .duty fun s c => s.court = some c }

/-- FZ čl. 6 st. 2 (quoted above). Conditions: those of st. 1, urgent action needed to prevent irreparable harm, a decision
of the minister, and no decision of the Court yet. Then the minister's decision is applied. -/
def federalInterim : Norm Situation Conduct :=
  { source := fz "čl. 6 st. 2"
    scope := fun s => s.conflictOfCompetence = true ∧ s.jointTask = true ∧ urgentFederal.Holds s ∧
      s.minister.isSome ∧ s.court = none
    exceptions := [administrative]
    deontic := .duty fun s c => s.minister = some c }

/-- Police measures in a case of domestic violence (joint competence, FZ čl. 3 st. 2 'provođenje određenih mjera i radnji
koje se odnose na područje nasilja u porodici'; police tasks of the canton, KZ čl. 2 tač. 2), outside an administrative
procedure. The minister gave them to the Federal Ministry; the Court has since decided for the canton's; the Government
has decided nothing. -/
def witness : Situation :=
  { conflictOfCompetence := true, jointTask := true, administrativeProcedure := false
    minister := some .federal, government := none, court := some .cantonal }

/-- The same case earlier: the Government has decided for the canton's Ministry, the Court has not decided. -/
def beforeCourt : Situation := { witness with government := some .cantonal, court := none }

theorem not_administrative {s : Situation} (h : s.administrativeProcedure = false) :
    ∀ e ∈ [administrative], ¬ e.holds s := by
  intro e he hs
  cases he with
  | head => exact absurd (h.symm.trans hs) (by decide)
  | tail _ h => cases h

/-- In `witness` KZ čl. 8 still has the minister's decision applied, since the Government has not decided; FZ čl. 6 st. 1
has the Court's applied, which is the opposite. Conditional on two open terms: the urgency, and that čl. 8 still has its
case after the Court's decision. Two legal orders, no clause of either law yields to the other: genuine. -/
theorem conflict (h : Determined [urgentCanton, stillConflict] witness) :
    GenuineConflict cantonInterim courtResolves :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inr (h _ (.tail _ (.head _)))⟩, h _ (.head _), rfl, rfl⟩,
      ⟨⟨rfl, rfl, rfl⟩, not_administrative rfl⟩,
      fun c ⟨hm, hc⟩ => by cases c <;> first | exact absurd hm (by decide) | exact absurd hc (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In `beforeCourt` KZ čl. 8 has ended the minister's decision, and FZ čl. 6 st. 2 keeps it until the Court decides. -/
theorem conflict_after_government (h : Determined [urgentCanton, urgentFederal] beforeCourt) :
    GenuineConflict cantonAfterGovernment federalInterim :=
  ⟨beforeCourt,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (.head _), rfl, rfl⟩,
      ⟨⟨rfl, rfl, h _ (.tail _ (.head _)), rfl, rfl⟩, not_administrative rfl⟩,
      fun c ⟨hg, hm⟩ => by cases c <;> first | exact absurd hm (by decide) | exact absurd hg (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: while neither body has decided, both laws have the minister's decision applied, and nothing collides. -/
theorem no_collide_while_both_pending (s : Situation) : ¬ Collide cantonInterim federalInterim s := by
  intro ⟨ha, _, h⟩
  obtain ⟨_, _, hm, _⟩ := ha.1
  obtain ⟨c, hc⟩ := Option.isSome_iff_exists.mp hm
  exact h c ⟨hc, hc⟩

/-- Control: if the Court's decision ends the "sukob nadležnosti" of KZ čl. 8, nothing collides with it. -/
theorem no_collide_if_conflict_ended (s : Situation) (h : ¬ stillConflict.Holds s) :
    ¬ Collide cantonInterim courtResolves s := by
  intro ⟨ha, hb, _⟩
  cases ha.1.1.2 with
  | inl hn => exact absurd (hn ▸ hb.1.2.2) (by decide)
  | inr hs => exact h hs

/-- Control: where the Court confirms the minister's decision, nothing collides either. -/
theorem no_collide_when_confirmed (s : Situation) (he : s.court = s.minister) :
    ¬ Collide cantonInterim courtResolves s := by
  intro ⟨ha, _, h⟩
  obtain ⟨_, _, hm, _⟩ := ha.1
  obtain ⟨c, hc⟩ := Option.isSome_iff_exists.mp hm
  exact h c ⟨hc, he.trans hc⟩

end BihLaw.Findings.Bih0780CrossCheck
