import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3293: night work of a minor in an interest of the canton: allowed (ŽZH čl. 42 st. 4) vs forbidden (FBiH čl. 42 st. 1, 4)

Formalized in MH-2301. Acts: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"). Both are the corpus's consolidations, not official ones.

* Čl. 42 st. 1 of both: 'Zabranjen je noćni rad maloljetnih radnika.' St. 2 and 3 of both: the same night hours (19 to 7 in industry, 20 to 6 elsewhere).
* ŽZH čl. 42 st. 4: 'Iznimno, maloljetni radnici privremeno mogu biti izuzeti od zabrane noćnog rada u slučaju havarija, više sile i zaštite
  interesa Županije, na temelju suglasnosti inspekcije rada Županije Zapadnohercegovačke'.
* FBiH čl. 42 st. 4: the same with 'zaštite interesa Federacije, na osnovu saglasnosti inspekcije rada kantona'.

**Readings.** (1) The three cases of st. 4 are alternatives in both laws: a breakdown need not also be force majeure. If all three were needed
together, an interest of the canton alone would open neither exception and nothing would collide (`no_collision_if_cumulative`). (2) They are the
whole list. (3) 'Interes Županije' and 'interes Federacije' are open terms and name different communities. The theorem therefore takes two
determinations: that an interest of the canton calls for the work, and that no interest of the Federation does. If every interest of a canton were
one of the Federation too, nothing would collide (`no_collision_if_federal_interest`).

**Priority (čl. 1 of both laws).** Each law applies 'ako drugim zakonom ili međunarodnim ugovorom' does not provide otherwise. As decided in
MH-1001 (`BihLaw/Findings/Bih1320.lean`), the clause covers special laws (an exception to both norms here); neither general labour law is a
'drugi zakon' for the other, so neither norm `yields`. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices: the consent is that of the cantonal inspectorate, the same body in both laws. Čl. 27 st. 4 (directors) is left out: a minor.
-/

namespace BihLaw.Findings.Bih3293

/-- One night's work of a worker. -/
structure Case where
  /-- Under 18 (čl. 20 st. 2 of ŽZH). -/
  minor : Bool
  /-- Within the night hours of čl. 42 st. 2 or 3, the same in both laws. -/
  night : Bool
  /-- 'privremeno' -/
  temporary : Bool
  /-- 'u slučaju havarija' -/
  breakdown : Bool
  /-- 'više sile' -/
  forceMajeure : Bool
  /-- The cantonal labour inspectorate consented. -/
  consent : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- ŽZH čl. 42 st. 4: 'zaštite interesa Županije'. -/
def cantonalInterest : OpenTerm Case :=
  { term := "zaštite interesa Županije", source := zzhSrc "čl. 42 st. 4",
    decidedBy := "the cantonal labour inspectorate when it decides on the consent, under court review",
    why := "the act does not say what an interest of the canton is" }

/-- FBiH čl. 42 st. 4: 'zaštite interesa Federacije'. -/
def federalInterest : OpenTerm Case :=
  { term := "zaštite interesa Federacije", source := fbihSrc "čl. 42 st. 4",
    decidedBy := "the cantonal labour inspectorate when it decides on the consent, under court review",
    why := "the act does not say what an interest of the Federation is" }

/-- ŽZH čl. 42 st. 4 (quoted above). Conduct: whether the minor works that night.

Conditions encoded: a minor, night work, for a time, with the inspectorate's consent, and one of the three cases. Exception: čl. 1. Allowed: the work. -/
def cantonalException : Norm Case Bool :=
  { source := zzhSrc "čl. 42 st. 4"
    enacted := 20170811
    scope := fun s => s.minor = true ∧ s.night = true ∧ s.temporary = true ∧ s.consent = true ∧
      (s.breakdown = true ∨ s.forceMajeure = true ∨ cantonalInterest.Holds s)
    exceptions := [specialLaw (zzhSrc "čl. 1")]
    deontic := .permission fun _ works => works = true }

/-- FBiH čl. 42 st. 4 (quoted above), with all its conditions, as an exception to st. 1. -/
def federalException : Exception Case :=
  { source := fbihSrc "čl. 42 st. 4"
    holds := fun s => s.temporary = true ∧ s.consent = true ∧
      (s.breakdown = true ∨ s.forceMajeure = true ∨ federalInterest.Holds s) }

/-- FBiH čl. 42 st. 1 (quoted above).

Conditions encoded: a minor, night work. Exceptions: st. 4, with all its conditions, and čl. 1. Compliant: the minor does not work. -/
def federalBan : Norm Case Bool :=
  { source := fbihSrc "čl. 42 st. 1"
    scope := fun s => s.minor = true ∧ s.night = true
    exceptions := [federalException, specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun _ works => works = false }

/-- A minor of 17 works a few nights with the inspectorate's consent; no breakdown, no force majeure. -/
def witness : Case :=
  { minor := true, night := true, temporary := true, breakdown := false, forceMajeure := false, consent := true, specialLaw := false }

theorem collision (h : Determined [cantonalInterest] witness) (hf : ¬ federalInterest.Holds witness) :
    Collide cantonalException federalBan witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl, Or.inr (Or.inr (h _ (List.Mem.head _)))⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, true, rfl, ?_⟩
  · simp [cantonalException, specialLaw, witness]
  · intro e he
    simp only [federalBan, List.mem_cons, List.mem_nil_iff, or_false] at he
    rcases he with rfl | rfl
    · rintro ⟨_, _, h | h | h⟩
      · exact Bool.noConfusion h
      · exact Bool.noConfusion h
      · exact hf h
    · exact fun h => Bool.noConfusion h
  · exact fun h => Bool.noConfusion h

/-- A worker of 17 in Široki Brijeg is to work after 20.00 for a few days. The inspectorate finds that an interest of the canton calls for it
and consents; no interest of the Federation is at stake, and there is no breakdown or force majeure. The cantonal law allows the work; no case
of the federal st. 4 is met, so the federal ban stands. -/
theorem conflict (h : Determined [cantonalInterest] witness) (hf : ¬ federalInterest.Holds witness) :
    GenuineConflict cantonalException federalBan :=
  ⟨witness, collision h hf, unsettled_of_order_ne (by simp [cantonalException, federalBan, zzhSrc, fbihSrc]) (fun h => h) (fun h => h)⟩

/-- Control: where an interest of the Federation, a breakdown or force majeure calls for the work, the federal exception opens too. -/
theorem no_collision_if_federal_interest (s : Case)
    (h : s.breakdown = true ∨ s.forceMajeure = true ∨ federalInterest.Holds s) : ¬ Collide cantonalException federalBan s :=
  fun ⟨⟨⟨_, _, ht, hc, _⟩, _⟩, ⟨_, hb⟩, _⟩ => hb _ (List.Mem.head _) ⟨ht, hc, h⟩

/-- The reading not taken: if st. 4 needed all three cases together, a night without a breakdown would fall under no cantonal permission. -/
theorem no_collision_if_cumulative (s : Case) (h : s.breakdown = false) :
    ¬ Collide { cantonalException with
      scope := fun s => s.minor = true ∧ s.night = true ∧ s.temporary = true ∧ s.consent = true ∧
        (s.breakdown = true ∧ s.forceMajeure = true ∧ cantonalInterest.Holds s) } federalBan s := by
  rintro ⟨⟨⟨_, _, _, _, hb, _⟩, _⟩, _⟩
  rw [h] at hb
  exact Bool.noConfusion hb

end BihLaw.Findings.Bih3293
