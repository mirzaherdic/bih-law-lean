import BihLaw.Defeasible

/-!
# BIH-2078, cross-check (MH-1831)

Second formalization, written without reading `BihLaw.Findings.Bih2078` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1831 and the text in `corpus/`.

**The canton's laws.** Zakon o prostornom uređenju (11/14) čl. 91 st. (3): the investor pays once all other conditions for the
permit are found to be met; st. (4): "Izuzetno, Ministarstvo ili nadležna općinska služba i investitor mogu ugovorom regulisati
plaćanje iznosa u ratama, pri čemu cjelokupna suma mora biti uplaćena prije izdavanje odobrenja za upotrebu i početka
korištenja objekta." Zakon o građenju (10/14) čl. 37 st. (9): "Investitor je dužan da u roku od 10 dana nakon primitka
rješenja dostavi dokaze da su plaćeni troškovi uređenja građevinskog zemljišta, naknada za pogodnost i naknada za korištenje
građevinskog zemljišta ili kopiju ugovora sa nadležnom općinskom službom o plaćanju iznosa na rate do završetka građenja
građevine, ukoliko postoji takva mogućnost." Čl. 37 st. (2): the permit is issued when the conditions of the law and of special
regulations are met. Building may start only with a permit, so instalments 'do završetka građenja' run on after it.

**'Posebnim propisima'** in čl. 37 st. (2) could be read to bring in the federal čl. 62 st. 4 as a further condition. Paragraph 9
is the rule on this very point and is satisfied by the contract; a general reference to other conditions does not take that
alternative back. `no_conflict_if_federal_condition_adopted` shows what the other reading gives.
After the comparison (MH-1831) this reading was found open, not excluded: paragraph 2 makes the conditions of special
regulations conditions of this very permit, and čl. 62 st. 4 is one. `conflict` rests on the first reading and the finding
stays a candidate.

**'Ukoliko postoji takva mogućnost'** is a condition (`instalmentsOffered`). Čl. 91 st. (4) opens the possibility and the
municipality may or may not agree. The federal law does not close it: it says nothing against paying in instalments, only
that there is no permit before the proof of payment.

**The federal law** (Zakon o građevinskom zemljištu FBiH, 67/05). Čl. 62 st. 4: "Licu kome je dodijeljeno gradsko građevinsko
zemljište ne može se izdati odobrenje za građenje, … dok ne podnese dokaz da je platilo naknadu za zemljište i naknadu za
uređenje zemljišta." A contract to pay later is no proof of having paid. Two provisions free a person of the fee, and are
exceptions below: čl. 72 st. 2 (the user develops the whole area; no development fee) and čl. 91 (land given in place of land
taken back in the revision, where the fee was paid before). Čl. 72 st. 3 lets the parties agree on the pace of the
development works, not of the payment.

**Who is still 'lice kome je dodijeljeno'.** The Zakon o stvarnim pravima FBiH (66/13, 100/13), applied since March 2014, ended
the rules that dispose of state-owned land differently (čl. 370 st. 1), so new allotments under čl. 44 to 48 ended with it.
It turned existing rights of use into ownership (čl. 339, 347 st. 4) and left procedures already begun to the old rules
(čl. 372). It has no rule on building permits or on the fees of čl. 62, so nothing in it collides with čl. 62 st. 4 (čl. 371
st. 3) or frees the person who was allotted the land from proving payment. The ban is therefore written for allotments
from a procedure begun before that law applied (`procedureBegan`).

**Which law gives way.** The canton's law says that the fee 'regulirana/regulisana je' propisima o građevinskom zemljištu. That sends the
reader to the federal law for the fee and does not say that the canton's own rule on instalments gives way; `yields` stays
empty (`settled_if_reference_yields` shows the other reading). The two laws belong to different legal orders, so neither
specialis nor posterior orders them.
-/

namespace BihLaw.Findings.Bih2078CrossCheck

open BihLaw

/-- An application for a building permit, at the moment of the decision. Days are `YYYYMMDD`. -/
structure Situation where
  /-- the day of the decision on the permit -/
  decisionDay : Nat
  /-- the structure needs a building permit -/
  needsPermit : Bool
  /-- a body of the canton or of the municipality decides, not the federal ministry (federal planning law čl. 40) -/
  cantonalOrMunicipalBody : Bool
  /-- the land is town building land (Zakon o građevinskom zemljištu čl. 2, 12) -/
  townBuildingLand : Bool
  /-- the land was allotted to the applicant for building (čl. 44, 45, 62 st. 1) -/
  allotted : Bool
  /-- the day the allotment procedure began -/
  procedureBegan : Nat
  /-- all conditions of the permit other than the fees are met, the right to build among them -/
  otherConditionsMet : Bool
  /-- the applicant and the municipality have a contract on paying the development fee in instalments -/
  instalmentContract : Bool
  /-- under it, the whole sum is paid before the use permit and before the building is used -/
  wholeSumBeforeUse : Bool
  /-- 'ukoliko postoji takva mogućnost': the municipality accepts payment in instalments -/
  instalmentsOffered : Bool
  /-- the other fees the canton's law names are paid with proof, or covered by the contract -/
  otherFeesSettled : Bool
  /-- proof that the fee for the allotted land has been paid -/
  landFeeProof : Bool
  /-- proof that the development fee has been paid -/
  developmentFeeProof : Bool
  /-- the user develops the whole area himself and owes no development fee (čl. 72 st. 2) -/
  developsWholeArea : Bool
  /-- land given in the revision, free of the fee (čl. 91) -/
  freedInRevision : Bool

/-- What the body does with the application. -/
inductive Decision where
  | issue
  | withhold
  deriving DecidableEq, Repr

/-- The first day the Zakon o stvarnim pravima was certainly applied: published in 66/13 on 28. 8. 2013, in force on the eighth
day, applied six months later. -/
def realRightsLawApplied : Nat := 20140306

/-- The canton's rule: on the contract, with every other condition met, the permit may be issued though the fee is unpaid.
The first line of the scope is the time the rule is in force: both laws entered into force on the eighth day after their publication; 11/14 is dated September 2014 without a day,
so both were in force by 9. 10. 2014. -/
def onContract : Norm Situation Decision :=
  { source := {
      jurisdiction := .canton "Srednjobosanski"
      rank := .law
      act := "Zakon o prostornom uređenju; Zakon o građenju"
      gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25; 10/14, 1/25"
      article := "Zakon o prostornom uređenju čl. 91 st. 4; Zakon o građenju čl. 37 st. 2, 9" }
    scope := fun s => 20141009 ≤ s.decisionDay ∧ s.needsPermit = true ∧ s.cantonalOrMunicipalBody = true ∧
      s.otherConditionsMet = true ∧ s.otherFeesSettled = true ∧
      s.instalmentContract = true ∧ s.wholeSumBeforeUse = true ∧
      s.instalmentsOffered = true
    deontic := .permission fun _ d => d = .issue }

/-- Čl. 72 st. 2: "u kojem slučaju korisnik zemljišta nije dužan da plati naknadu za uređenje zemljišta". The fee for the land
must still be proved. -/
def ownDevelopment : Exception Situation :=
  { source := {
      jurisdiction := .fbih
      rank := .law
      act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
      article := "čl. 72 st. 2" }
    holds := fun s => s.developsWholeArea = true ∧ s.landFeeProof = true }

/-- Čl. 91: the allotment "bit će oslobođena … obaveze plaćanja naknade". -/
def revisionAllotment : Exception Situation :=
  { source := {
      jurisdiction := .fbih
      rank := .law
      act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
      article := "čl. 91" }
    holds := fun s => s.freedInRevision = true }

/-- Čl. 62 st. 4: no permit to a person allotted town building land until both fees are proved paid. The law is dated
16. 5. 2003 by its čl. 97; 67/05 was published on 30. 11. 2005, and decisions from 2006 on are certainly under it. -/
def noPermitBeforePayment : Norm Situation Decision :=
  { source := {
      jurisdiction := .fbih
      rank := .law
      act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
      article := "čl. 62 st. 4" }
    scope := fun s => 20060101 ≤ s.decisionDay ∧ s.needsPermit = true ∧ s.townBuildingLand = true ∧
      s.allotted = true ∧ s.procedureBegan < realRightsLawApplied
    exceptions := [ownDevelopment, revisionAllotment]
    deontic := .duty fun s d => d = .issue → s.landFeeProof = true ∧ s.developmentFeeProof = true }

/-- In December 2013 the municipal council allotted a plot of town building land to a person for building. In November 2014,
within a year of the allotment, the person asks for a permit, meets every other condition, has paid the fee for
the land, and has a contract to pay the development fee in instalments; part of it is still unpaid. -/
def witness : Situation :=
  { decisionDay := 20141110
    needsPermit := true
    cantonalOrMunicipalBody := true
    townBuildingLand := true
    allotted := true
    procedureBegan := 20131202
    otherConditionsMet := true
    instalmentContract := true
    wholeSumBeforeUse := true
    instalmentsOffered := true
    otherFeesSettled := true
    landFeeProof := true
    developmentFeeProof := false
    developsWholeArea := false
    freedInRevision := false }

theorem collide : Collide onContract noPermitBeforePayment witness := by
  refine ⟨⟨by simp [onContract, witness], ?_⟩, ⟨by simp [noPermitBeforePayment, witness, realRightsLawApplied], ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp only [noPermitBeforePayment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [ownDevelopment, revisionAllotment, witness]
  · exact ⟨.issue, rfl, fun h => by simpa [witness] using (h rfl).2⟩

/-- The canton's law lets the body issue the permit on the instalment contract; the federal law forbids it, because the person
was allotted the land and cannot prove that the development fee has been paid. Both laws govern the case, and they
belong to different legal orders with no clause that makes one give way. -/
theorem conflict : GenuineConflict onContract noPermitBeforePayment :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [onContract, noPermitBeforePayment]) (fun h => h) (fun h => h)⟩

/-- Control: once both fees are proved paid, nothing collides. -/
theorem no_collision_once_paid (s : Situation) (hl : s.landFeeProof = true) (hd : s.developmentFeeProof = true) :
    ¬ Collide onContract noPermitBeforePayment s := by
  intro ⟨_, _, d, _, hn⟩
  exact hn fun _ => ⟨hl, hd⟩

/-- Control: land whose allotment procedure began only after the Zakon o stvarnim pravima applied is outside the ban as
written here. -/
theorem no_collision_after_real_rights_law (s : Situation) (h : realRightsLawApplied ≤ s.procedureBegan) :
    ¬ Collide onContract noPermitBeforePayment s := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2.2.2.2 (Nat.not_lt.mpr h)

/-- Control: if the reference to the building-land law were read as a clause giving way to it, the pair would be settled. -/
theorem settled_if_reference_yields :
    Settled noPermitBeforePayment { onContract with yields := fun src => src.jurisdiction = .fbih } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, onContract, noPermitBeforePayment])
  | posterior => exact absurd hp.1 (by simp [SameOrder, onContract, noPermitBeforePayment])
  | superior =>
    exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: if čl. 37 st. 2 ('posebnim propisima') made the federal proof of payment a condition of the canton's permit too,
nothing would collide. -/
theorem no_conflict_if_federal_condition_adopted :
    ¬ GenuineConflict
      { onContract with
        scope := fun s => onContract.scope s ∧ s.landFeeProof = true ∧ s.developmentFeeProof = true }
      noPermitBeforePayment := by
  intro ⟨s, ⟨ha, _, d, _, hn⟩, _⟩
  exact hn fun _ => ha.1.2

end BihLaw.Findings.Bih2078CrossCheck
