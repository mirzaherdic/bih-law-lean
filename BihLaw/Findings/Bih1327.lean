import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1327: dismissal of a union representative in Kanton 10: with the prior consent of the cantonal ministry of labour (K10 čl. 103 st. 1) vs of the federal ministry of labour (FBiH čl. 103 st. 1)

Formalized in MH-1002. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"; the corpus's consolidation, not an official one).

* K10 čl. 103 st. 1: 'Sindikalnom povjereniku za vrijeme obnašanja njegove dužnosti i šest mjeseci nakon prestanka obnašanja te dužnosti,
  poslodavac, bez prethodne suglasnosti županijskog ministarstva mjerodavnog za rad, ne može: a. otkazati ugovor o radu, ili …'
* FBiH čl. 103 st. 1: '… poslodavac, bez prethodne saglasnosti federalnog ministarstva nadležnog za rad, ne može: a. otkazati ugovor o radu, ili …'
* St. 3 of both: a judgment may replace the consent the ministry refused.
* K10 čl. 97 st. 1: 'Poslodavac može otkazati ugovor o radu radniku, bez obveze poštivanja otkaznog roka, u slučaju da je radnik
  odgovoran za teži prijestup ili za težu povredu radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo utemeljeno očekivati
  od poslodavca da nastavi radni odnos.' St. 4: the collective agreement or the work rules list the kinds of breach. Čl. 100: within
  60 days of learning of the fact and a year of the breach. Čl. 101: the worker is enabled to state a case.

**What collides.** The two čl. 103 are both prohibitions, and an employer who obtains both consents honours both
(`no_collision_with_federal_consent`): they do not clash by themselves. The clash is between what the cantonal law *allows* and what the
federal law *forbids*. K10 čl. 97 st. 1 expressly allows the dismissal for a serious breach; the only bar the cantonal law sets for a union
representative is its čl. 103, which the consent of the cantonal ministry lifts. So the permission does not rest on an a contrario reading of
čl. 103. The federal čl. 103 forbids the same dismissal while its own ministry has not consented. The federal text means that ministry
alone: where it means either, it says 'federalno odnosno kantonalno ministarstvo' (čl. 37 st. 3, 129 st. 5, 130 st. 1, 133 st. 5).

**Priority (čl. 1 of both laws).** Both laws govern employment 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije
(drukčije) određeno'. Neither general labour law is a 'drugi zakon' for the other (decided for all MH-973 candidates in MH-1001,
BIH-1320, and followed here): the federal law names 'propis kantona' beside 'zakon' wherever it gives way to a canton (čl. 33, 40 st. 1,
53 st. 6, 63 st. 1, 81), and orders the cantons to align their regulations with it (čl. 181); the cantonal law copies the clause and
names the federal labour law where it means it (čl. 43 st. 5). So neither norm `yields`. The clause covers special laws, encoded as
an exception to both norms. If the same words made both laws yield, the conflict would stand (`conflict_if_both_yield`); it would be
settled only if one yielded and the other did not. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a union representative and a dismissal for conduct. Workers protected by čl. 60 are left out (BIH-0054,
  BIH-1329): an exception to the cantonal permission, written out in MH-1318 after the cross-check. Čl. 103 st. 1 b (other disadvantages) is not modelled.
* The cantonal čl. 103 is an exception to the cantonal čl. 97: it holds while neither the consent nor a judgment is there.
* The weight of the breach is an `OpenTerm`; the theorem takes its determination in the witness as a hypothesis.
-/

namespace BihLaw.Findings.Bih1327

/-- A union representative in Kanton 10 and the facts of a dismissal for conduct. -/
structure Case where
  /-- In office, or out of it for at most six months (čl. 103 st. 1 of both). -/
  unionRepresentative : Bool
  /-- 'odgovoran za teži prijestup ili za težu povredu radnih obveza', of a listed kind (K10 čl. 97 st. 1 and 4). -/
  responsibleForSeriousBreach : Bool
  /-- Days since the employer learned of the fact (K10 čl. 100). -/
  daysSinceLearned : Nat
  /-- Days since the breach (K10 čl. 100). -/
  daysSinceBreach : Nat
  /-- The worker was enabled to state a case (K10 čl. 101). -/
  heard : Bool
  /-- The cantonal ministry consented, or a judgment replaces its consent (K10 čl. 103 st. 1 and 3). -/
  cantonalConsent : Bool
  /-- The federal ministry consented, or a judgment replaces its consent (FBiH čl. 103 st. 1 and 3). -/
  federalConsent : Bool
  /-- Pregnancy, maternity leave or the use of the rights of čl. 63–65 (K10 čl. 60 st. 1). -/
  protectedStatus : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- K10 čl. 97 st. 1: "… a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos." -/
def unreasonable : OpenTerm Case :=
  { term := "a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos",
    source := k10Src "čl. 97 st. 1",
    decidedBy := "the employer, under review by the court in a dismissal dispute",
    why := "a judgement of the weight of the breach in the circumstances; the act gives no criteria" }

/-- K10 čl. 103 st. 1 (quoted above) as an exception to čl. 97: a union representative, without the cantonal ministry's consent. -/
def cantonalBar : Exception Case :=
  { source := k10Src "čl. 103 st. 1",
    holds := fun s => s.unionRepresentative = true ∧ s.cantonalConsent = false }

/-- K10 čl. 97 st. 1 with čl. 100 and 101 (quoted above). Conduct: whether the employer dismisses the worker.

Conditions encoded: a serious breach, the open term, the periods of čl. 100 (a year as 365 days), the worker heard. Exceptions: čl. 1,
čl. 103 st. 1 and čl. 60 st. 1. Allowed: the dismissal. -/
def cantonalDismissal : Norm Case Bool :=
  { source := k10Src "čl. 97 st. 1"
    enacted := 20220921
    scope := fun s => s.responsibleForSeriousBreach = true ∧ unreasonable.Holds s ∧ s.daysSinceLearned ≤ 60 ∧
      s.daysSinceBreach ≤ 365 ∧ s.heard = true
    exceptions := [specialLaw (k10Src "čl. 1"), cantonalBar,
      { source := k10Src "čl. 60 st. 1", holds := fun s => s.protectedStatus = true }]
    deontic := .permission fun _ dismisses => dismisses = true }

/-- FBiH čl. 103 st. 1 (quoted above).

Conditions encoded: a union representative in office or within six months after. Exception: čl. 1. Compliant: no dismissal without the
federal ministry's consent or the judgment of st. 3. -/
def federalBar : Norm Case Bool :=
  { source := fbihSrc "čl. 103 st. 1"
    scope := fun s => s.unionRepresentative = true
    exceptions := [specialLaw (fbihSrc "čl. 1")]
    deontic := .duty fun s dismisses => dismisses = true → s.federalConsent = true }

/-- A union representative who stole from the employer; heard; the cantonal ministry consented, the federal one was not asked. -/
def witness : Case :=
  { unionRepresentative := true, responsibleForSeriousBreach := true, daysSinceLearned := 40, daysSinceBreach := 45, heard := true,
    cantonalConsent := true, federalConsent := false, protectedStatus := false, specialLaw := false }

theorem collision (h : Determined [unreasonable] witness) : Collide cantonalDismissal federalBar witness := by
  refine ⟨⟨⟨rfl, h unreasonable (List.Mem.head _), by decide, by decide, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, true, rfl, ?_⟩
  · simp [cantonalDismissal, specialLaw, cantonalBar, witness]
  · simp [federalBar, specialLaw, witness]
  · intro hc
    exact Bool.noConfusion (hc rfl)

/-- A union representative in Livno stole the employer's property, a serious breach after which the employment cannot be expected to go
on. The employer heard the worker, asked the cantonal ministry and has its consent; the federal ministry has not consented. The
cantonal law allows the dismissal, the federal law forbids it. -/
theorem conflict (h : Determined [unreasonable] witness) : GenuineConflict cantonalDismissal federalBar :=
  ⟨witness, collision h, unsettled_of_order_ne (by simp [cantonalDismissal, federalBar, k10Src, fbihSrc]) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 1 made each law yield to the other, the conflict would stand. -/
theorem conflict_if_both_yield (h : Determined [unreasonable] witness) :
    GenuineConflict { cantonalDismissal with yields := fun src => src.jurisdiction = .fbih }
      { federalBar with yields := fun src => src.jurisdiction = .canton "10" } :=
  ⟨witness, collision h, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- Control: once the federal ministry has consented too, nothing collides. -/
theorem no_collision_with_federal_consent (s : Case) (h : s.federalConsent = true) : ¬ Collide cantonalDismissal federalBar s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: without the cantonal consent the cantonal law allows nothing, and nothing collides. -/
theorem no_collision_without_cantonal_consent (s : Case) (hu : s.unionRepresentative = true) (h : s.cantonalConsent = false) :
    ¬ Collide cantonalDismissal federalBar s :=
  not_collide_of_defeated_left ⟨cantonalBar, List.Mem.tail _ (List.Mem.head _), hu, h⟩

end BihLaw.Findings.Bih1327
