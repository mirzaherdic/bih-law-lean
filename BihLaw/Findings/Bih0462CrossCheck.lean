import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0462, cross-check (MH-594)

Second formalization, written without reading `BihLaw.Findings.Bih0462` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26), which
governs health care "na području Županije Posavske" (čl. 1); paragraphs cited by position:

* čl. 41 st. 1: "Ravnatelj zdravstvene ustanove imenuje se na temelju javnoga oglasa sukladno zakonu."
* čl. 42 st. 1: "Za ravnatelja zdravstvene ustanove može se imenovati osoba koja ima najmanje VII. stupanj stručne
  spreme-zdravstvene, ekonomske ili pravne struke i pet godina radnog iskustva u struci."
* čl. 42 st. 2, as amended by 7/26 čl. 16 (which deleted ', ali najviše za još jedno mandatno razdoblje'): "Po
  isteku mandata ista osoba može, na temelju javnoga oglasa, ponovno biti imenovana za ravnatelja u istoj
  zdravstvenoj ustanovi."

*Reading.* After any mandate the same person may be re-appointed on a public notice, with no limit on the number
of mandates. The deletion by 7/26 (issue of 5 June 2026) removed the limit on purpose. Čl. 41 st. 1's "sukladno
zakonu" governs the appointment procedure (the public notice); čl. 42 st. 2 itself does not give way to the
federal law, and reading the deleted limit back in through čl. 41 st. 1 would undo the amendment.

**Federal law.** Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), which governs health
care "na teritoriji Federacije Bosne i Hercegovine" (čl. 1), čl. 66:

* st. 11: "Mandat direktora traje četiri godine."
* st. 12: "Po isteku mandata isto lice može, na osnovu javnog oglasa, ponovo biti imenovano za direktora u istoj
  zdravstvenoj ustanovi, ali najviše za još jedan mandatni period."

*Reading.* Re-appointment is allowed for one further mandate at most; a person who has served a mandate and the
one further mandate in the same institution may not be appointed again ('najviše': a prohibition beyond it).

**Witness.** The director of a health institution in Županija Posavska (a canton of the Federation, so also on
federal territory) who meets the cantonal qualifications has finished a first and a second consecutive mandate
there; the board re-appoints them on a public notice for a third. The cantonal law allows it; the federal law
forbids it.

**Priority.** Two legal orders (canton and Federation): specialis, posterior and an `overrides` clause do not reach
across them, and neither text yields: genuine.
-/

namespace BihLaw.Findings.Bih0462CrossCheck

open BihLaw

structure Situation where
  /-- a health institution on the territory of Županija Posavska (so also of the Federation) -/
  healthInstitutionInPosavina : Bool
  /-- the director's mandate has expired ("po isteku mandata") -/
  mandateExpired : Bool
  /-- the appointment is made on a public notice ("na temelju javnoga oglasa") -/
  publicNotice : Bool
  /-- the person meets the cantonal qualifications (ZP čl. 42 st. 1) -/
  meetsCantonalQualifications : Bool
  /-- consecutive mandates the person has already served as director of that institution -/
  mandatesServed : Nat
  deriving Repr, DecidableEq

/-- Whether the same person is appointed director of the same institution for another mandate. -/
abbrev Conduct := Bool

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- ZP čl. 42 st. 2 (7/26): "Po isteku mandata ista osoba može, na temelju javnoga oglasa, ponovno biti imenovana
za ravnatelja u istoj zdravstvenoj ustanovi." Conditions: an institution in the Županija, the mandate expired, a
public notice, the qualifications of st. 1. Permission: re-appoint (any number of times). -/
def cantonalPermission : Norm Situation Conduct :=
  { source := zp "čl. 42 st. 2",
    scope := fun s => s.healthInstitutionInPosavina = true ∧ s.mandateExpired = true ∧ s.publicNotice = true ∧
      s.meetsCantonalQualifications = true,
    deontic := .permission fun _ c => c = true }

/-- FBiH čl. 66 st. 12: "… isto lice može, na osnovu javnog oglasa, ponovo biti imenovano za direktora u istoj
zdravstvenoj ustanovi, ali najviše za još jedan mandatni period." Conditions: an institution in the Federation, the
mandate expired, the person has served two mandates there (the first and the one further). Duty: no further
appointment. -/
def federalLimit : Norm Situation Conduct :=
  { source := fbih "čl. 66 st. 12",
    scope := fun s => s.healthInstitutionInPosavina = true ∧ s.mandateExpired = true ∧ 2 ≤ s.mandatesServed,
    deontic := .duty fun _ c => c = false }

/-- A qualified director at the end of a second consecutive mandate, re-appointed on a public notice. -/
def witness : Situation :=
  { healthInstitutionInPosavina := true, mandateExpired := true, publicNotice := true,
    meetsCantonalQualifications := true, mandatesServed := 2 }

theorem cantonal_applies : cantonalPermission.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem federal_applies : federalLimit.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

/-- The cantonal law allows the third appointment the federal law forbids. -/
theorem clash : Deontic.Clash cantonalPermission.deontic federalLimit.deontic witness :=
  ⟨true, rfl, Bool.noConfusion⟩

/-- Two legal orders, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled cantonalPermission federalLimit ∧ ¬ Settled federalLimit cantonalPermission :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A director of a health institution in Županija Posavska re-appointed on a public notice after a second
mandate: allowed by the cantonal law since 7/26 deleted its limit (čl. 42 st. 2), forbidden by the federal law
(čl. 66 st. 12, at most one further mandate). Canton and Federation, neither yielding: genuine. -/
theorem conflict : GenuineConflict cantonalPermission federalLimit :=
  ⟨witness, ⟨cantonal_applies, federal_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- After the first mandate both laws allow the re-appointment: no collision. -/
theorem no_collision_first_reappointment :
    ¬ Collide cantonalPermission federalLimit { witness with mandatesServed := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h.2.2 (by decide)

end BihLaw.Findings.Bih0462CrossCheck
