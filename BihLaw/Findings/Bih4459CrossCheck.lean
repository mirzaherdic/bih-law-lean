import BihLaw.Defeasible

/-!
# BIH-4459, cross-check (MH-3967)

Second formalization, written from the claim and the articles in `corpus/` only.

Who pays a civilian victim of war in West Herzegovina Canton. Canton čl. 156 st. 1: the centre for social work, all payments, of its own motion.
Federal čl. 46 st. 1: the competent cantonal administrative body, to which the Federation sends its share (st. 2).

The two are different bodies. The centre is an institution founded for the area of a municipality and paid for by its founder (canton čl. 89), and the
federal law itself counts it as the 'nadležni općinski organ' (čl. 12 st. 6), which decides in first instance and keeps the records, beside the
'nadležni kantonalni organ uprave', which pays, decides on appeals and does the revision (čl. 38, 39, 46, 47).
-/

namespace BihLaw.Findings.Bih4459CrossCheck

/-- Who carries out the payment to the beneficiary. -/
inductive Payer where
  | centre
  | cantonalBody
  | other
  deriving DecidableEq

structure Situation where
  /-- A monthly money benefit of a civilian victim of war or a family member, of the kinds both laws know (canton čl. 135 t. 1 to 3, federal čl.
  11 st. 1 tač. a, c, e), is granted and due. -/
  benefitDue : Bool
  /-- Canton čl. 148: there is a centre for the municipality (otherwise a municipal service decides, and čl. 156 names no payer). -/
  centreFounded : Bool
  /-- Canton čl. 156 st. 2. -/
  residesAbroad : Bool
  residentInCanton : Bool
  citizen : Bool
  /-- `YYYYMMDD`; the federal law is applied from 1. 1. 2024 (čl. 58). -/
  date : Nat

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački"
    rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
    article := article }

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23"
    article := article }

/-- Čl. 156 st. 1: 'Sve isplate po ovom zakonu obavlja centar za socijalni rad po službenoj dužnosti.' 'Sve' leaves no payment to another body, but
for st. 2: 'Iznimno, novčana primanja korisnicima sa prebivalištem u inozemstvu isplate obavlja Ministarstvo.' -/
def centrePays : Norm Situation Payer where
  source := cantonLaw "čl. 156 st. 1"
  scope := fun s => s.benefitDue = true ∧ s.centreFounded = true ∧ s.citizen = true
  exceptions := [⟨cantonLaw "čl. 156 st. 2", fun s => s.residesAbroad = true⟩]
  deontic := .duty fun _ p => p = .centre

/-- Čl. 46 st. 1: 'Isplate novčanih naknada po ovom zakonu za civilne žrtve rata vrši nadležni kantonalni organ uprave.' The rights of čl. 11 st. 1
tač. a to e 'ostvaruju se po ovom zakonu' (st. 2), for citizens residing in the Federation (čl. 12 st. 1), since 1. 1. 2024. The law names no
exception and no power to pass the payment on. -/
def cantonalBodyPays : Norm Situation Payer where
  source := federalLaw "čl. 46 st. 1 i 2, čl. 11 st. 2"
  scope := fun s => s.benefitDue = true ∧ s.citizen = true ∧ s.residentInCanton = true ∧ 20240101 ≤ s.date
  deontic := .duty fun _ p => p = .cantonalBody

/-- June 2026: a civilian with 80 % damage to the organism lives in Ljubuški, where there is a centre, and is due the disability allowance for May. -/
def witness : Situation where
  benefitDue := true
  centreFounded := true
  residesAbroad := false
  residentInCanton := true
  citizen := true
  date := 20260615

/-- **The conflict.** The payment for May is made once: by the centre, says the canton; by the canton's administrative body, says the
Federation. Two legal orders, and neither article gives way by its words. -/
theorem conflict : GenuineConflict centrePays cantonalBodyPays := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, ?_⟩, ?_⟩
  · simp [centrePays, witness]
  · intro p ⟨h1, h2⟩
    simp only at h1 h2
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_of_order_ne (by simp [centrePays, cantonalBodyPays, cantonLaw, federalLaw]) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- For a beneficiary abroad the canton's own exception names the Ministry, so čl. 156 st. 1 does not meet the federal rule. -/
theorem no_collision_abroad (s : Situation) (h : s.residesAbroad = true) : ¬ Collide centrePays cantonalBodyPays s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self .., h⟩

/-- A payment in two steps: who releases the money and who hands it over. -/
structure TwoSteps where
  releases : Payer
  handsOver : Payer

/-- The reading not taken: 'vrši isplate' means only that the cantonal body releases the money, and 'obavlja isplate' only that the centre hands it
over. The words are the same ('isplate') and st. 1 of the canton says 'sve'. -/
def centreHandsOver : Norm Situation TwoSteps :=
  { source := centrePays.source, scope := centrePays.scope, exceptions := centrePays.exceptions
    deontic := .duty fun _ c => c.handsOver = .centre }

def cantonalBodyReleases : Norm Situation TwoSteps :=
  { source := cantonalBodyPays.source, scope := cantonalBodyPays.scope
    deontic := .duty fun _ c => c.releases = .cantonalBody }

theorem no_collision_if_two_steps (s : Situation) : ¬ Collide centreHandsOver cantonalBodyReleases s :=
  fun hc => hc.2.2 ⟨.cantonalBody, .centre⟩ ⟨rfl, rfl⟩

/-- The reading not taken: 'po ovom zakonu' makes two separate benefits, each paid by its own body. -/
def centrePaysOwn : Norm Situation (Payer × Payer) :=
  { source := centrePays.source, scope := centrePays.scope, exceptions := centrePays.exceptions
    deontic := .duty fun _ c => c.1 = .centre }

def cantonalBodyPaysOwn : Norm Situation (Payer × Payer) :=
  { source := cantonalBodyPays.source, scope := cantonalBodyPays.scope
    deontic := .duty fun _ c => c.2 = .cantonalBody }

theorem no_collision_if_two_benefits (s : Situation) : ¬ Collide centrePaysOwn cantonalBodyPaysOwn s :=
  fun hc => hc.2.2 (.centre, .cantonalBody) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4459CrossCheck
