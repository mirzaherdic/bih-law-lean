import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3292: dismissal of a union representative: with the cantonal minister's consent (ŽZH čl. 97 st. 1, 103 st. 1) vs the federal ministry's (FBiH čl. 103 st. 1)

Formalized in MH-2301 after its twin for Kanton 10, BIH-1327. Acts: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"). Both are the corpus's consolidations, not official ones.

* ŽZH čl. 97 st. 1: 'Poslodavac može otkazati ugovor o radu radniku, bez obveze poštivanja otkaznog roka, u slučaju da je radnik odgovoran za
  teži prijestup ili za težu povredu radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca
  da nastavi radni odnos.' St. 4: agreements or work rules list the breaches. Čl. 100: within 60 days of learning of the fact and a year of the
  breach. Čl. 101: the worker is enabled to answer.
* ŽZH čl. 103 st. 1: 'Sindikalnom povjereniku, čiji sindikat je organiziran za područje Županije, za vrijeme obnašanja njegove dužnosti i šest
  mjeseci nakon prestanka obnašanja te dužnosti, poslodavac, bez prethodne suglasnosti županijskog ministra, ne može: a) otkazati ugovor …'
* FBiH čl. 103 st. 1: '… poslodavac, bez prethodne saglasnosti federalnog ministarstva nadležnog za rad, ne može: a. otkazati ugovor o radu …',
  for every union representative. St. 3 of both: a judgment may replace the consent.

**What collides.** The two čl. 103 are both prohibitions and can both be honoured (`no_collision_with_federal_consent`). The clash is between
the dismissal ŽZH čl. 97 allows once its own bar is lifted and the federal ban. The cantonal bar is narrower than in Kanton 10: it protects only
representatives of a union organised for the canton. For another union the cantonal law asks for no consent at all (`conflict_other_union`).

**Priority (čl. 1 of both laws).** Each law applies 'ako drugim zakonom ili međunarodnim ugovorom' does not provide otherwise. As decided in
MH-1001 (`BihLaw/Findings/Bih1320.lean`), the clause covers special laws (an exception to both norms here); neither general labour law is a
'drugi zakon' for the other, so neither norm `yields`. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices: a dismissal for conduct; čl. 60 (pregnancy, maternity) is an exception to the cantonal permission. Čl. 103 st. 1 b (other
disadvantages) is not modelled. The weight of the breach is an `OpenTerm`, taken as determined in the witness.
-/

namespace BihLaw.Findings.Bih3292

/-- A worker and the facts of a dismissal for conduct. -/
structure Case where
  /-- A union representative in office, or out of it for at most six months (čl. 103 st. 1 of both). -/
  unionRepresentative : Bool
  /-- 'čiji sindikat je organiziran za područje Županije' (ŽZH čl. 103 st. 1). -/
  unionForCanton : Bool
  /-- 'odgovoran za teži prijestup ili za težu povredu radnih obveza', of a listed kind (ŽZH čl. 97 st. 1 and 4). -/
  responsibleForSeriousBreach : Bool
  /-- Days since the employer learned of the fact (ŽZH čl. 100). -/
  daysSinceLearned : Nat
  /-- Days since the breach (ŽZH čl. 100). -/
  daysSinceBreach : Nat
  /-- The worker was enabled to answer (ŽZH čl. 101). -/
  heard : Bool
  /-- The cantonal minister consented, or a judgment replaces the consent (ŽZH čl. 103 st. 1 and 3). -/
  cantonalConsent : Bool
  /-- The federal ministry consented, or a judgment replaces the consent (FBiH čl. 103 st. 1 and 3). -/
  federalConsent : Bool
  /-- Pregnancy, maternity leave or the use of the rights of čl. 63 to 65 (ŽZH čl. 60 st. 1). -/
  protectedStatus : Bool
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

/-- ŽZH čl. 97 st. 1: the breach is so grave that going on with the employment cannot be expected. -/
def unreasonable : OpenTerm Case :=
  { term := "a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos",
    source := zzhSrc "čl. 97 st. 1",
    decidedBy := "the employer, under review by the court in a dismissal dispute",
    why := "a judgement of the weight of the breach in the circumstances; the act gives no criteria" }

/-- ŽZH čl. 103 st. 1 (quoted above) as an exception to čl. 97. -/
def cantonalBar : Exception Case :=
  { source := zzhSrc "čl. 103 st. 1",
    holds := fun s => s.unionRepresentative = true ∧ s.unionForCanton = true ∧ s.cantonalConsent = false }

/-- ŽZH čl. 97 st. 1 with čl. 100 and 101 (quoted above). Conduct: whether the employer dismisses the worker.

Conditions encoded: a serious breach, the open term, the periods of čl. 100 (a year as 365 days), the worker heard. Exceptions: čl. 1,
čl. 103 st. 1 and čl. 60 st. 1. Allowed: the dismissal. -/
def cantonalDismissal : Norm Case Bool :=
  { source := zzhSrc "čl. 97 st. 1"
    enacted := 20170811
    scope := fun s => s.responsibleForSeriousBreach = true ∧ unreasonable.Holds s ∧ s.daysSinceLearned ≤ 60 ∧
      s.daysSinceBreach ≤ 365 ∧ s.heard = true
    exceptions := [specialLaw (zzhSrc "čl. 1"), cantonalBar,
      { source := zzhSrc "čl. 60 st. 1", holds := fun s => s.protectedStatus = true }]
    deontic := .permission fun _ dismisses => dismisses = true }

/-- FBiH čl. 103 st. 1 (quoted above).

Conditions encoded: a union representative, in office or within six months after. Exception: čl. 1. Compliant: no dismissal without the federal
ministry's consent or the judgment of st. 3. -/
def federalBar : Norm Case Bool :=
  { source := fbihSrc "čl. 103 st. 1"
    scope := fun s => s.unionRepresentative = true
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun s dismisses => dismisses = true → s.federalConsent = true }

/-- A representative of a cantonal union who stole from the employer; heard; the cantonal minister consented, the federal ministry was not asked. -/
def witness : Case :=
  { unionRepresentative := true, unionForCanton := true, responsibleForSeriousBreach := true, daysSinceLearned := 40, daysSinceBreach := 45,
    heard := true, cantonalConsent := true, federalConsent := false, protectedStatus := false, specialLaw := false }

/-- The same for a union not organised for the canton; nobody was asked for consent. -/
def otherUnion : Case := { witness with unionForCanton := false, cantonalConsent := false }

theorem unsettled : ¬ Settled cantonalDismissal federalBar ∧ ¬ Settled federalBar cantonalDismissal :=
  unsettled_of_order_ne (by simp [cantonalDismissal, federalBar, zzhSrc, fbihSrc]) (fun h => h) (fun h => h)

theorem collision (h : Determined [unreasonable] witness) : Collide cantonalDismissal federalBar witness := by
  refine ⟨⟨⟨rfl, h unreasonable (List.Mem.head _), by decide, by decide, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, true, rfl, ?_⟩
  · simp [cantonalDismissal, specialLaw, cantonalBar, witness]
  · simp [federalBar, specialLaw, witness]
  · intro hc
    exact Bool.noConfusion (hc rfl)

/-- A union representative in Grude, whose union is organised for the canton, stole the employer's property, a breach after which the
employment cannot be expected to go on. The employer heard the worker and has the cantonal minister's consent; the federal ministry has not
consented. The cantonal law allows the dismissal, the federal law forbids it. -/
theorem conflict (h : Determined [unreasonable] witness) : GenuineConflict cantonalDismissal federalBar :=
  ⟨witness, collision h, unsettled⟩

/-- For the representative of a union not organised for the canton the cantonal law has no bar, so the clash needs no consent at all. -/
theorem conflict_other_union (h : Determined [unreasonable] otherUnion) : GenuineConflict cantonalDismissal federalBar := by
  refine ⟨otherUnion, ⟨⟨⟨rfl, h unreasonable (List.Mem.head _), by decide, by decide, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, true, rfl, ?_⟩, unsettled⟩
  · simp [cantonalDismissal, specialLaw, cantonalBar, witness, otherUnion]
  · simp [federalBar, specialLaw, witness, otherUnion]
  · intro hc
    exact Bool.noConfusion (hc rfl)

/-- Control: once the federal ministry has consented too, nothing collides. -/
theorem no_collision_with_federal_consent (s : Case) (h : s.federalConsent = true) : ¬ Collide cantonalDismissal federalBar s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: for a union organised for the canton, without the cantonal consent the cantonal law allows nothing. -/
theorem no_collision_without_cantonal_consent (s : Case) (hu : s.unionRepresentative = true) (hc : s.unionForCanton = true)
    (h : s.cantonalConsent = false) : ¬ Collide cantonalDismissal federalBar s :=
  not_collide_of_defeated_left ⟨cantonalBar, List.Mem.tail _ (List.Mem.head _), hu, hc, h⟩

end BihLaw.Findings.Bih3292
