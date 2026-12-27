import BihLaw.Defeasible

/-!
# BIH-3293, second formalization (MH-2423)

Written from the claim and the articles, before the first module was opened.

Čl. 42 of both laws: st. 1 forbids night work of minors; st. 2 and 3 say which hours are night (19 to 7 in industry, 20 to 6 elsewhere);
st. 4 lets the labour inspectorate's consent exempt them 'privremeno' 'u slučaju havarija, više sile i zaštite interesa Županije'
(canton), '… interesa Federacije' (Federation). The list is read as three separate grounds: a breakdown is a ground by itself, and
nothing suggests that all three must meet. If all three had to, the conflict would stand too (`conflict_if_cumulative`).

**Čl. 1 of both laws** ('ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno') is read as reaching special laws and
treaties, not the other general labour law: the federal law writes 'propisom kantona' where it gives way to a canton (čl. 33, 40, 53,
63, 81) and orders the cantons to align their regulations with it (čl. 181); the cantonal law names the federal labour law where it
means it (čl. 160). It is an exception to both norms. If each law yielded to the other the conflict would stand
(`conflict_if_both_yield`).
-/

namespace BihLaw.Findings.Bih3293CrossCheck

/-- An hour of work of a worker in the canton. -/
structure Case where
  /-- The worker's age in years; a minor is 15 to 17 (čl. 20 st. 2 of both). -/
  age : Nat
  /-- The hour of the day the work is done in (0 to 23). -/
  hour : Nat
  /-- Industry by the rulebook of the cantonal minister (ŽZH čl. 42 st. 5). -/
  industryCanton : Bool
  /-- Industry by the rulebook of the federal minister (FBiH čl. 42 st. 5). -/
  industryFederal : Bool
  /-- 'havarija' -/
  breakdown : Bool
  /-- 'viša sila' -/
  forceMajeure : Bool
  temporary : Bool
  /-- Consent of the canton's labour inspectorate. Both laws name the same body. -/
  inspectorateConsent : Bool
  specialLaw : Bool

inductive Act where
  | work
  | rest
  deriving DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: 'ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno'. A special law or a treaty regulates
the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

def Minor (s : Case) : Prop := 15 ≤ s.age ∧ s.age < 18

/-- Čl. 42 st. 2 and 3. -/
def Night (industry : Bool) (h : Nat) : Prop :=
  (industry = true ∧ (19 ≤ h ∨ h < 7)) ∨ (industry = false ∧ (20 ≤ h ∨ h < 6))

def cantonInterest : OpenTerm Case :=
  { term := "zaštite interesa Županije", source := zzhSrc "čl. 42 st. 4"
    decidedBy := "the canton's labour inspectorate, when it gives consent"
    why := "the law does not say which interests of the canton justify night work of minors" }

def federationInterest : OpenTerm Case :=
  { term := "zaštite interesa Federacije", source := fbihSrc "čl. 42 st. 4"
    decidedBy := "the canton's labour inspectorate, when it gives consent"
    why := "the law does not say which interests are the Federation's, nor when an interest of one canton is also one" }

/-- ŽZH čl. 42 st. 4: night work of a minor, for a time, with the inspectorate's consent, on one of the three grounds. -/
def cantonal : Norm Case Act :=
  { source := zzhSrc "čl. 42 st. 4"
    scope := fun s => Minor s ∧ Night s.industryCanton s.hour ∧ s.temporary = true ∧ s.inspectorateConsent = true ∧
      (s.breakdown = true ∨ s.forceMajeure = true ∨ cantonInterest.Holds s)
    exceptions := [specialLaw (zzhSrc "čl. 1")]
    deontic := .permission fun _ c => c = .work }

/-- FBiH čl. 42 st. 4, the exception to st. 1. -/
def federalExemption : Exception Case :=
  { source := fbihSrc "čl. 42 st. 4"
    holds := fun s => s.temporary = true ∧ s.inspectorateConsent = true ∧
      (s.breakdown = true ∨ s.forceMajeure = true ∨ federationInterest.Holds s) }

/-- FBiH čl. 42 st. 1: 'Zabranjen je noćni rad maloljetnih radnika.' -/
def federal : Norm Case Act :=
  { source := fbihSrc "čl. 42 st. 1"
    scope := fun s => Minor s ∧ Night s.industryFederal s.hour
    exceptions := [specialLaw (fbihSrc "čl. 1"), federalExemption]
    deontic := .duty fun _ c => c ≠ .work }

def witness : Case :=
  { age := 17, hour := 22, industryCanton := false, industryFederal := false, breakdown := false, forceMajeure := false,
    temporary := true, inspectorateConsent := true, specialLaw := false }

theorem collision (hz : Determined [cantonInterest] witness) (hf : ¬ federationInterest.Holds witness) :
    Collide cantonal federal witness := by
  have hz' : cantonInterest.Holds witness := hz _ (by simp)
  refine ⟨⟨⟨?_, ?_, rfl, rfl, Or.inr (Or.inr hz')⟩, ?_⟩, ⟨⟨?_, ?_⟩, ?_⟩, .work, rfl, fun hn => hn rfl⟩
  · simp [Minor, witness]
  · simp [Night, witness]
  · simp [cantonal, specialLaw, witness]
  · simp [Minor, witness]
  · simp [Night, witness]
  · intro e he
    simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [specialLaw, witness]
    · intro ⟨_, _, h⟩
      rcases h with h | h | h
      · exact Bool.noConfusion h
      · exact Bool.noConfusion h
      · exact hf h

/-- A 17-year-old works at 22 o'clock for some days at an event the canton holds to protect an interest of its own. There is no
breakdown or force majeure; the inspectorate has consented. The cantonal law allows the work. The federal law forbids it, if the
interest is the canton's and not the Federation's: that is a determination, and both hypotheses state it. -/
theorem conflict (hz : Determined [cantonInterest] witness) (hf : ¬ federationInterest.Holds witness) :
    GenuineConflict cantonal federal :=
  ⟨witness, collision hz hf, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the interest is also the Federation's, both laws allow the work. -/
theorem no_collision_if_federal_interest (s : Case) (h : federationInterest.Holds s) : ¬ Collide cantonal federal s := by
  intro ⟨ha, hb, _⟩
  obtain ⟨_, _, ht, hc, _⟩ := ha.1
  exact hb.2 federalExemption (by simp [federal]) ⟨ht, hc, Or.inr (Or.inr h)⟩

/-! The other reading of 'i': all three grounds together. -/

def cantonalCumulative : Norm Case Act :=
  { cantonal with
    scope := fun s => Minor s ∧ Night s.industryCanton s.hour ∧ s.temporary = true ∧ s.inspectorateConsent = true ∧
      s.breakdown = true ∧ s.forceMajeure = true ∧ cantonInterest.Holds s }

def federalCumulative : Norm Case Act :=
  { federal with
    exceptions := [specialLaw (fbihSrc "čl. 1"),
      { source := fbihSrc "čl. 42 st. 4"
        holds := fun s => s.temporary = true ∧ s.inspectorateConsent = true ∧ s.breakdown = true ∧ s.forceMajeure = true ∧
          federationInterest.Holds s }] }

def witnessCumulative : Case := { witness with breakdown := true, forceMajeure := true }

theorem conflict_if_cumulative (hz : cantonInterest.Holds witnessCumulative) (hf : ¬ federationInterest.Holds witnessCumulative) :
    GenuineConflict cantonalCumulative federalCumulative := by
  refine ⟨witnessCumulative, ⟨⟨⟨?_, ?_, rfl, rfl, rfl, rfl, hz⟩, ?_⟩, ⟨⟨?_, ?_⟩, ?_⟩, .work, rfl, fun hn => hn rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [Minor, witnessCumulative, witness]
  · simp [Night, witnessCumulative, witness]
  · simp [cantonalCumulative, cantonal, specialLaw, witnessCumulative, witness]
  · simp [Minor, witnessCumulative, witness]
  · simp [Night, witnessCumulative, witness]
  · intro e he
    simp only [federalCumulative, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [specialLaw, witnessCumulative, witness]
    · exact fun h => hf h.2.2.2.2

/-- Control: if 'drugi zakon' in čl. 1 reached the other labour law in both laws, neither would be settled over the other. -/
theorem conflict_if_both_yield (hz : Determined [cantonInterest] witness) (hf : ¬ federationInterest.Holds witness) :
    GenuineConflict { cantonal with yields := fun _ => True } { federal with yields := fun _ => True } :=
  ⟨witness, collision hz hf, fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

end BihLaw.Findings.Bih3293CrossCheck
