import BihLaw.Defeasible

/-!
# BIH-3393 (rejected): a bank ends a credit for insolvency while preliminary bankruptcy proceedings run (FBiH Zakon o obligacionim odnosima čl. 1067 st. 2 vs Zakon o stečaju čl. 64 st. 1)

Formalized in MH-2382 from the corpus text of the Zakon o obligacionim odnosima (ekavian, from a Serbian Government body, not a gazette page) and
Službene novine Federacije BiH 53/21, 19/25.

Modelling choices.
* **Is a credit a 'trajni obligacioni odnos'?** The bankruptcy law does not define the term. The result does not depend on it: if a credit is one, the
  two rules collide (`collide`) and the later law prevails (`settled`); if not, čl. 64 does not reach it (`no_collision_if_not_lasting`). `not_genuine`
  covers every credit.
* **The conditions cross.** Insolvency gives the bank its notice without any proceedings, 'čak i kad nije utvrđena sudskom odlukom'; čl. 64 covers every
  lasting relation, a lease as well, during the preliminary proceedings only. So neither is narrower, and the later law of the same legal
  order prevails for that phase. Afterwards čl. 1067 applies again.
* **The reading not taken**: with the phase read as a limit on the act and not as a condition of the rule, čl. 1067 is the special and earlier rule and
  the conflict is genuine (`genuine_if_phase_limits_the_act`). The article opens with the phase ('Tokom trajanja prethodnog postupka'), so it is a condition.
-/

namespace BihLaw.Findings.Bih3393

open BihLaw

/-- A contract between a debtor and its partner. -/
structure Case where
  /-- 'Ugovor o kreditu' given by a bank (čl. 1065). -/
  bankCredit : Bool
  /-- A 'trajni obligacioni odnos' (Zakon o stečaju čl. 64 st. 1); left open for a credit. -/
  lasting : Bool
  /-- 'u slučaju insolventnosti korisnika'. -/
  insolvent : Bool
  /-- 'ako bi u tim slučajevima davalac kredita došao u bitno nepovoljniji položaj'. -/
  muchWorsePosition : Bool
  /-- The preliminary bankruptcy proceedings over the debtor run (čl. 61). -/
  preliminary : Bool
  deriving Repr

/-- What the debtor's partner does. -/
inductive Act where
  | giveNotice
  | keep
  deriving DecidableEq, Repr

/-- Čl. 1067 st. 2: 'Ugovor o kreditu banka može otkazati pre isteka ugovorenog roka i u slučaju insolventnosti korisnika čak i kad nije utvrđena sudskom
odlukom, … ako bi u tim slučajevima davalac kredita došao u bitno nepovoljniji položaj.' The end or death of the borrower, the other cases, are left
out: they are not the claim. In force 1. 10. 1978 (čl. 1109). -/
def mayEndCredit : Norm Case Act :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
                gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
                article := "čl. 1067 st. 2" }
    enacted := 19781001
    scope := fun s => s.bankCredit = true ∧ s.insolvent = true ∧ s.muchWorsePosition = true
    deontic := .permission fun _ a => a = .giveNotice }

/-- Čl. 64 st. 1: 'Tokom trajanja prethodnog postupka ugovorna strana stečajnog dužnika ne može otkazati trajni obligacioni odnos.' In force
15. 7. 2021 (53/21 of 7. 7. 2021, čl. 299); 19/25 did not touch it. -/
def noNotice : Norm Case Act :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o stečaju", gazette := "Službene novine Federacije BiH 53/21, 19/25", article := "čl. 64 st. 1" }
    enacted := 20210715
    scope := fun s => s.preliminary = true ∧ s.lasting = true
    deontic := .duty fun _ a => a ≠ .giveNotice }

/-- A credit counted as a lasting relation, an insolvent borrower, preliminary proceedings running. -/
def borrower : Case := { bankCredit := true, lasting := true, insolvent := true, muchWorsePosition := true, preliminary := true }

/-- The collision exists if a credit is a lasting relation. -/
theorem collide : Collide mayEndCredit noNotice borrower :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .giveNotice, rfl, fun h => h rfl⟩

/-- If it is not, čl. 64 does not reach it. -/
theorem no_collision_if_not_lasting (s : Case) (h : s.lasting = false) : ¬ Collide mayEndCredit noNotice s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- The conditions cross: an insolvent borrower without proceedings; a lease during them. -/
theorem conditions_cross : ¬ MoreSpecific mayEndCredit noNotice ∧ ¬ MoreSpecific noNotice mayEndCredit :=
  ⟨not_moreSpecific_of (t := { borrower with preliminary := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := { borrower with bankCredit := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1)⟩

/-- *Lex posterior*: while the preliminary proceedings run, the bank may not give notice. -/
theorem settled : Settled noNotice mayEndCredit := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact conditions_cross.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- The rejection, for every credit, lasting relation or not. -/
theorem not_genuine : ¬ GenuineConflict mayEndCredit noNotice :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The reading not taken -/

/-- Čl. 64 st. 1 as a rule for all lasting relations that forbids notice in one phase. -/
def noNoticeWide : Norm Case Act :=
  { noNotice with
    scope := fun s => s.lasting = true
    deontic := .duty fun s a => s.preliminary = true → a ≠ .giveNotice }

/-- Čl. 1067 st. 2 for credits that are lasting relations. -/
def mayEndLasting : Norm Case Act :=
  { mayEndCredit with scope := fun s => mayEndCredit.scope s ∧ s.lasting = true }

/-- Control: then the special rule is the earlier, the general one the later. -/
theorem genuine_if_phase_limits_the_act : GenuineConflict mayEndLasting noNoticeWide :=
  ⟨borrower,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .giveNotice, rfl, fun h => h rfl rfl⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, { borrower with bankCredit := false }, rfl, fun h => Bool.noConfusion h.1.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3393
