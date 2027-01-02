import BihLaw.Defeasible

/-!
# BIH-2416, cross-check (MH-2267)

Second formalization, written without reading `BihLaw.Findings.Bih2416` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2267 and the texts in `corpus/`.

**The texts.**
* USK police agreement 13/24 čl. 37 st. 1: an officer "koji u toku vršenja službene dužnosti izgubi život, sahranjuje se … na
  trošak Ministarstva, odnosno, Uprave, koji snose sljedeće troškove: … d) druge uobičajene troškove u iznosu koji određuje
  direktor Uprave policije".
* USK law on police officers (27/24) čl. 93 st. 1: an officer "koji izgubi život na dužnosti sahranjuje se … na trošak Ministarstva";
  st. 2: "Ministarstvo snosi sljedeće posmrtne troškove: … d) druge uobičajene troškove u iznosu koji određuje ministar".

**Readings.** One item of one funeral's costs, named in the same words, has one amount, and each act names one official who sets it. The
Uprava policije is a part of the Ministry (law čl. 2 st. 1).

**Priority.** The agreement stands below the law (FBiH Zakon o radu čl. 141 st. 1). Čl. 97 st. 1 of the law applies collective
agreements "ukoliko nije drugačije određeno ovim Zakonom": it names the law, as the rank does, and leaves the lower rule unlawful
where it collides. Čl. 97 st. 2 ("neko pravo iz radnog odnosa … za policijskog službenika najpovoljnije pravo") orders the more
favourable *right of the officer*; which official sets an amount is no such right, and neither official is the more favourable
one. It sets no `yields`. 45/10 čl. 34 (the cantonal government sets allowances) does not name either official.
-/

namespace BihLaw.Findings.Bih2416CrossCheck

open BihLaw

inductive Official where
  | director
  | minister
  deriving DecidableEq, Repr

/-- The funeral of an officer whose 'druge uobičajene troškove' are to be borne. -/
structure Situation where
  /-- a police officer of the Uprava policije of Unsko-sanski kanton -/
  officer : Bool
  /-- the officer lost their life on duty -/
  diedOnDuty : Bool
  /-- the agreement is applied: from 2. 4. 2024 for three years (čl. 73), at most three months longer (čl. 70) -/
  agreementApplied : Bool
  deriving DecidableEq, Repr

/-- The decision on the amount of the other usual costs. -/
structure Decision where
  setBy : Official
  /-- KM -/
  amount : Nat
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24"
    article := article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
    article := article }

/-- Agreement čl. 37 st. 1 tač. d. -/
def agreement : Norm Situation Decision where
  source := kuSource "čl. 37 st. 1 tač. d"
  scope s := s.officer = true ∧ s.diedOnDuty = true ∧ s.agreementApplied = true
  deontic := .duty fun _ d => d.setBy = .director

/-- Law čl. 93 st. 2 tač. d. -/
def law : Norm Situation Decision where
  source := lawSource "čl. 93 st. 2 tač. d"
  scope s := s.officer = true ∧ s.diedOnDuty = true
  deontic := .duty fun _ d => d.setBy = .minister

/-- Every funeral of an officer killed on duty while the agreement is applied. -/
theorem conflict_at (s : Situation) (ho : s.officer = true) (hd : s.diedOnDuty = true) (ha : s.agreementApplied = true) :
    GenuineConflictAt agreement law s := by
  refine ⟨⟨⟨⟨ho, hd, ha⟩, fun _ he => by cases he⟩, ⟨⟨ho, hd⟩, fun _ he => by cases he⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro d h
  have h₁ : d.setBy = .director := h.1
  have h₂ : d.setBy = .minister := h.2
  exact absurd (h₁.symm.trans h₂) (by decide)

/-- An officer is killed on duty in 2026: one amount, which the agreement has the director set and the law the minister. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨⟨true, true, true⟩, conflict_at _ rfl rfl rfl⟩

/-- If both officials decided, with different amounts, no payment is the amount of both. -/
theorem no_payment_honours_both (byDirector byMinister : Nat) (h : byDirector ≠ byMinister) :
    ∀ paid : Nat, ¬ (paid = byDirector ∧ paid = byMinister) :=
  fun _ hp => h (hp.1.symm.trans hp.2)

/-- Control: čl. 97 st. 1 read as taking every matter the law regulates out of the agreement leaves no conflict. -/
def agreementExcluded : Norm Situation Decision :=
  { agreement with exceptions := [⟨lawSource "čl. 97 st. 1", fun s => law.scope s⟩] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih2416CrossCheck
