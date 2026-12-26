import BihLaw.Defeasible

/-!
# BIH-3358 (rejected): payment by an interested third person when the debtor offers to perform at once

FBiH Zakon o obligacionim odnosima čl. 296 (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

* st. 2: "Poverilac je dužan primiti ispunjenje od svakog lica koje ima neki pravni interes da obaveza bude ispunjena, čak i
  kad se dužnik protivi tom ispunjenju."
* st. 4: "Poverilac može primiti ispunjenje od trećeg lica bez dužnikovog znanja, pa i u slučaju kad ga je dužnik obavestio
  da ne pristaje da treći ispuni njegovu obavezu."
* st. 5: "Ali, ako mu je dužnik ponudio da sam ispuni odmah svoju obavezu, poverilac ne može primiti ispunjenje od trećeg
  lica."

'Ali' joins st. 5 to a rule before it, as an exception. Whichever rule that is, nothing collides: if it is every rule of the
article, st. 5 takes its case out of st. 2 (`not_genuine`); if it is st. 4 alone, st. 5 does not reach the persons of st. 2
(`not_genuine_if_only_st4`). Only without the word would the two collide (`conflict_if_free_standing`).
-/

namespace BihLaw.Findings.Bih3358

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- A third person offers the creditor performance of the debt. -/
structure Offer where
  /-- The third person has 'neki pravni interes da obaveza bude ispunjena' (st. 2), as a surety has. -/
  legalInterest : Bool
  /-- The debtor opposes it (st. 2, 4). -/
  debtorOpposes : Bool
  /-- 'ako mu je dužnik ponudio da sam ispuni odmah svoju obavezu' (st. 5). -/
  debtorOffersAtOnce : Bool
  deriving Repr

/-- What the creditor does with the third person's offer. -/
inductive Response where
  | accept
  | refuse
  deriving Repr, DecidableEq

/-- St. 5: the creditor may not accept from a third person when the debtor offers to perform at once. -/
def mayNotAccept : Norm Offer Response :=
  { source := zoo "čl. 296 st. 5"
    scope := fun s => s.debtorOffersAtOnce = true
    deontic := .duty fun _ r => r = .refuse }

/-- St. 2, with st. 5 as its exception. The debtor's opposition changes nothing ('čak i kad se dužnik protivi'). -/
def mustAccept : Norm Offer Response :=
  { source := zoo "čl. 296 st. 2"
    scope := fun s => s.legalInterest = true
    exceptions := [{ source := zoo "čl. 296 st. 5", holds := mayNotAccept.scope }]
    deontic := .duty fun _ r => r = .accept }

/-- 'Ali' refers to all the rules before it: where st. 5 applies, st. 2 does not. -/
theorem not_genuine : ¬ GenuineConflict mustAccept mayNotAccept := by
  intro ⟨_, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- St. 2 still has its own case: the debtor only opposes, without offering to perform at once. -/
theorem mere_opposition : mustAccept.applies { legalInterest := true, debtorOpposes := true, debtorOffersAtOnce := false } := by
  refine ⟨rfl, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

/-! ## The other readings -/

/-- St. 2 without an exception. -/
def mustAcceptAlways : Norm Offer Response := { mustAccept with exceptions := [] }

/-- St. 5 if 'Ali' refers to st. 4 alone: only for a third person from whom the creditor merely may accept, which is one
without a legal interest (st. 2 obliges the creditor to accept from the others). -/
def mayNotAcceptSt4 : Norm Offer Response :=
  { mayNotAccept with scope := fun s => s.legalInterest = false ∧ s.debtorOffersAtOnce = true }

theorem not_genuine_if_only_st4 : ¬ GenuineConflict mustAcceptAlways mayNotAcceptSt4 := by
  intro ⟨_, h⟩
  exact Bool.noConfusion (h.1.1.1.symm.trans h.1.2.1.1.1)

/-- If st. 5 were a rule of its own, tied to no other paragraph, a surety's offer against the debtor's own would have to be
accepted and refused. -/
theorem conflict_if_free_standing : GenuineConflict mustAcceptAlways mayNotAccept :=
  ⟨{ legalInterest := true, debtorOpposes := true, debtorOffersAtOnce := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Response.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { legalInterest := true, debtorOpposes := true, debtorOffersAtOnce := false }) rfl
        (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { legalInterest := false, debtorOpposes := true, debtorOffersAtOnce := true }) rfl
        (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3358
