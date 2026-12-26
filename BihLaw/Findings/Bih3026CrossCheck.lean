import BihLaw.Defeasible

/-!
# BIH-3026, second formalization (MH-2383): international agreements of Srednjobosanski kanton without the FBiH Parliament's consent

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Ustav Srednjobosanskog kantona (SBK) čl. 1, 17, 18, 38, 54; Ustav Federacije BiH čl. III.4, IV.A.20 st. 1 f, V.2, V.4,
VII.1–VII.4; Ustav BiH čl. III st. 2 d.

**Reading.**
* SBK čl. 54 st. 1 tač. d names three bodies and three laws ('odnosno', 'svojim zakonom'): each may waive its own consent for
  a kind of agreement. The exception covers the Assembly's approval as well as the two prior consents.
* Ustav FBiH čl. V.2 (3) asks for the prior consent of both parliaments and lets only the law of the Parliamentary Assembly of
  BiH waive, and only 'njena saglasnost'. Čl. IV.A.20 st. 1 f and VII.4 (1) have the same single waiver.
* SBK čl. 18 tač. n repeats the Federation's rule, but čl. 18 holds 'ako ovim ustavom nije drugačije određeno', and čl. 54 does
  provide otherwise. It does not limit the permission.

**The reading not taken.** A law of the FBiH Parliament that waives its consent for a kind of agreement could be taken as a
prior consent given in general; then nothing collides (`no_collision_if_waiver_is_consent`). The texts set the two apart: a
waiver says that consent 'nije potrebna', and čl. V.2 (3) knows it for the other parliament only. No such law is in the corpus.
-/

namespace BihLaw.Findings.Bih3026CrossCheck

/-- An agreement the canton means to conclude, and what the three bodies have done. -/
structure Agreement where
  /-- the canton is Srednjobosanski kanton -/
  sbk : Bool
  /-- with states or international organisations -/
  international : Bool
  assemblyApproved : Bool
  /-- a law of the canton's Assembly says its consent is not needed for this kind -/
  assemblyWaived : Bool
  fbihConsent : Bool
  /-- a law of the FBiH Parliament says its consent is not needed for this kind -/
  fbihWaived : Bool
  bihConsent : Bool
  /-- a law of the Parliamentary Assembly of BiH says its consent is not needed for this kind -/
  bihWaived : Bool

inductive Conduct where
  | conclude
  | refrain
  deriving DecidableEq

/-! ## Sources and priority data -/

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution
    act := "Ustav Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
    article := article }

def federationSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Ustav FBiH čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." This says which norm to apply; it does not
reconcile the two (*lex superior*). -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Srednjobosanski" ∧ src.act = "Ustav Srednjobosanskog kantona"

/-! ## The norms -/

/-- SBK čl. 54 st. 1: the premier is competent "d) za potpisivanje sporazuma s državama i međunarodnim organizacijama koji stupaju na
snagu u Kantonu samo ako ih odobri Skupština Kantona, uz prethodnu saglasnost Parlamenta Federacije Bosne i Hercegovine i
Parlamentarne skupštine Bosne i Hercegovine, osim ako su Skupština Kantona, Parlament Federacije Bosne i Hercegovine, odnosno
Parlamentarna skupština Bosne i Hercegovine svojim zakonom predvidjeli da za tu vrstu međunarodnih sporazuma nije potrebna takva
saglasnost". Each of the three has consented or has waived by its own law: the canton may conclude. -/
def canton : Norm Agreement Conduct :=
  { source := cantonSource "čl. 54 st. 1 tač. d"
    scope := fun s => s.sbk = true ∧ s.international = true ∧
      (s.assemblyApproved = true ∨ s.assemblyWaived = true) ∧
      (s.fbihConsent = true ∨ s.fbihWaived = true) ∧
      (s.bihConsent = true ∨ s.bihWaived = true)
    deontic := .permission fun _ c => c = .conclude }

/-- Ustav FBiH čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." Čl. V.2 (3): "Svaki kanton može zaključivati međunarodne
sporazume uz prethodnu saglasnost Parlamenta Federacije i Parlamentarne skupštine Bosne i Hercegovine, osim sporazuma one vrste za
koje po zakonu Parlamentarne skupštine Bosne i Hercegovine njena saglasnost nije potrebna." Any canton, any international
agreement: concluding without the consent is unlawful. The waiver is part of what is asked, so it stands in the conduct. -/
def federation : Norm Agreement Conduct :=
  { source := federationSource "čl. V.2 st. 3"
    scope := fun s => s.international = true
    outranks := overCantonConstitution
    deontic := .duty fun s c => c = .conclude →
      s.fbihConsent = true ∧ (s.bihConsent = true ∨ s.bihWaived = true) }

/-! ## The conflict -/

/-- Witness: the canton's Assembly approved the agreement and the Parliamentary Assembly of BiH consented; the FBiH Parliament
did not consent, but its law says its consent is not needed for this kind. The canton's Constitution lets the agreement be
concluded; the Federation's forbids it. -/
theorem conflict : GenuineConflict canton federation := by
  refine ⟨{ sbk := true, international := true, assemblyApproved := true, assemblyWaived := false,
            fbihConsent := false, fbihWaived := true, bihConsent := true, bihWaived := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, Or.inr rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl rfl, .conclude, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro h
  exact absurd (h rfl).1 (by decide)

/-- The norm to apply is the Federation's (čl. V.4). -/
theorem federation_superior : PrevailsBy .superior federation canton :=
  ⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩

/-- They collide only where the FBiH Parliament waived its consent by law and gave none. -/
theorem collision_only_if_waived (s : Agreement) (h : Collide canton federation s) :
    s.fbihWaived = true ∧ s.fbihConsent = false := by
  obtain ⟨⟨⟨_, _, _, hf, hb⟩, _⟩, _, c, _, hn⟩ := h
  cases hc : s.fbihConsent with
  | true => exact absurd (fun _ => ⟨hc, hb⟩) hn
  | false =>
    refine ⟨?_, rfl⟩
    cases hf with
    | inl h => rw [hc] at h; cases h
    | inr h => exact h

/-! ## Control: the reading not taken -/

/-- The Federation's norm if a waiver by law of the FBiH Parliament counted as its prior consent. -/
def federationWaiverIsConsent : Norm Agreement Conduct :=
  { federation with deontic := .duty fun s c => c = .conclude →
      (s.fbihConsent = true ∨ s.fbihWaived = true) ∧ (s.bihConsent = true ∨ s.bihWaived = true) }

theorem no_collision_if_waiver_is_consent (s : Agreement) : ¬ Collide canton federationWaiverIsConsent s := by
  intro h
  obtain ⟨⟨⟨_, _, _, hf, hb⟩, _⟩, _, c, _, hn⟩ := h
  exact hn fun _ => ⟨hf, hb⟩

end BihLaw.Findings.Bih3026CrossCheck
