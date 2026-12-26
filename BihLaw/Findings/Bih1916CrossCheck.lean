import BihLaw.Defeasible

/-!
# BIH-1916, cross-check (MH-1741)

Second formalization, written without reading `BihLaw.Findings.Bih1916` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1741 and the text in `corpus/`.

**The canton's fee law** (Zakon o upravnim pristojbama ŽZH). Čl. 15 st. 1: "Podnesci i drugi spisi za koje nije plaćena
pristojba, ili nije plaćena u dostatnom iznosu, ne primaju se neposredno od stranke, dok stranka ne podnese podnesak za koji
je plaćena dostatna pristojba." St. 2: one that comes by post is received and the party is reminded. Čl. 1: cantonal
administrative bodies, administrative organizations and persons given public powers by a cantonal law; čl. 8: local units
have their own fees. Čl. 9 and 10: who and what is exempt.

**The canton's rulebook** (Pravilnik o uredskom poslovanju). Čl. 29 st. 1: "Uposlenik koji prima podnesak izravno od stranke
ne smije odbiti prijam ako je podnesak upućen obvezniku vođenja uredskog poslovanja, osim ako podnesak podliježe plaćanju
upravne pristojbe, a nije uplaćena propisana pristojba." St. 2 with čl. 36 st. 2: the fee rules are then followed and the
clerk points out the defect and explains. So the rulebook takes the ban on refusing away; the duty not to receive is the law's.

**The federal law** (Zakon o upravnom postupku). Čl. 65 st. 1: "Organ koji je nadležan za prijem podneska, odnosno usmenog
priopćenja, dužan je primiti podnesak koji mu se predaje, …". Čl. 67 st. 1: a formal defect or incompleteness is no
ground alone to dismiss it; the body sets a time limit for repair. Čl. 1 st. 1 binds the cantons' bodies, st. 3 persons with
public powers, when they decide in administrative matters; čl. 64 st. 1: working days, working hours.

**Priority clauses.** Čl. 1 st. 2 lets cantons make 'dopunska pravila upravnog postupka, koja moraju biti sukladna ovom
zakonu', and čl. 2 lets only a special *federal* law depart from it: neither gives way to a canton's law. Čl. 5 st. 2 of the fee law
applies chapter IV of the federal law to the *moment* a submission is received, 'ako ovim Zakonom … nije drugačije
propisano'. That is about the moment only, and čl. 15 st. 1 does provide otherwise: it is no clause by which čl. 15 yields.
-/

namespace BihLaw.Findings.Bih1916CrossCheck

open BihLaw

/-- A written submission brought to a body in Zapadnohercegovački kanton. -/
structure Situation where
  /-- a cantonal administrative body or organization, or a person given public powers by a cantonal law (fee law čl. 1) -/
  cantonalBody : Bool
  /-- made in an administrative matter (federal law čl. 1) -/
  administrativeMatter : Bool
  /-- the submission is addressed to this body (rulebook čl. 29 st. 1) -/
  addressedToBody : Bool
  /-- the body is competent to receive it (federal law čl. 65 st. 1) -/
  competentToReceive : Bool
  /-- handed over by the party directly, not by post -/
  handedInDirectly : Bool
  /-- on a working day in working hours -/
  workingHours : Bool
  /-- the party or the act is exempt from the fee (fee law čl. 9, 10) -/
  exempt : Bool
  /-- the fee of the tariff, in fening -/
  feeDue : Nat
  /-- the fee paid, in fening -/
  feePaid : Nat
  deriving DecidableEq, Repr

inductive Conduct where
  | receive
  /-- the clerk does not take it, points out the missing fee and explains how to repair it -/
  | refuseWithExplanation
  /-- the clerk does not take it, without more -/
  | refuseOnly
  deriving DecidableEq, Repr

/-- The fee is due and not paid, or not paid in full. -/
def Unpaid (s : Situation) : Prop := s.exempt = false ∧ s.feePaid < s.feeDue

/-- Fee law čl. 15 st. 1 with čl. 1, 9 and 10: not received directly from the party until the fee is paid. -/
def feeLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 8/14, 25/19, 29/21, 23/25"
      article := "čl. 15 st. 1" }
  applies s := s.cantonalBody = true ∧ s.handedInDirectly = true ∧ Unpaid s
  compliant _ c := c ≠ .receive

/-- Rulebook čl. 29 st. 1 'osim ako', with st. 2 and čl. 36 st. 2: the clerk may refuse such a submission, explaining. -/
def rulebook : Permission Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
      act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
      article := "čl. 29 st. 1" }
  applies s := s.cantonalBody = true ∧ s.addressedToBody = true ∧ s.handedInDirectly = true ∧
    s.workingHours = true ∧ Unpaid s
  allows _ c := c = .refuseWithExplanation

/-- Federal law čl. 65 st. 1 with čl. 1 and 64 st. 1: the body competent to receive a submission must receive it. -/
def procedureLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
      article := "čl. 65 st. 1" }
  applies s := s.cantonalBody = true ∧ s.administrativeMatter = true ∧ s.competentToReceive = true ∧
    s.handedInDirectly = true ∧ s.workingHours = true
  compliant _ c := c = .receive

def witness : Situation :=
  { cantonalBody := true, administrativeMatter := true, addressedToBody := true, competentToReceive := true
    handedInDirectly := true, workingHours := true, exempt := false, feeDue := 300, feePaid := 0 }

/-- A party, not exempt, hands a ministry of the canton in working hours a request the ministry is competent for. The fee of
3 KM (Tarifni broj 1) is not paid. The canton's law forbids the ministry to receive it, the federal law obliges it to. Two
legal orders and no clause by which either yields: no reconciling rule applies. -/
theorem conflict : GenuineConflict feeLaw.toNorm procedureLaw.toNorm := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, feeLaw, witness, Unpaid])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, procedureLaw, witness])
  · intro c h; exact h.1 h.2

/-- The same with the rulebook: it allows the refusal the federal law forbids. -/
theorem conflict_rulebook : GenuineConflict rulebook.toNorm procedureLaw.toNorm := by
  refine ⟨witness, ⟨?_, ?_, .refuseWithExplanation, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Permission.toNorm, rulebook, witness, Unpaid])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, procedureLaw, witness])
  · intro h; cases h

/-- Control: by post (čl. 15 st. 2) nothing collides. -/
theorem no_collision_by_post (s : Situation) (h : s.handedInDirectly = false) :
    ¬ Collide feeLaw.toNorm procedureLaw.toNorm s := by
  intro hc
  have h' : s.handedInDirectly = true := hc.1.1.2.1
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih1916CrossCheck
