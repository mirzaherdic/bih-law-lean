import BihLaw.Defeasible

/-!
# BIH-2076, cross-check (MH-1831)

Second formalization, written without reading `BihLaw.Findings.Bih2076` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1831 and the text in `corpus/`.

**The canton's law** (Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde). Čl. 60 st. 3: "Iznos iz
prethodnog stava investitor uplaćuje nakon što je utvrđeno da ispunjava sve druge uvjete za odobrenje za građenje, …
Izuzetno, nadležni organ Kantona ili služba jedinice lokalne samouprave i investitor mogu ugovorom regulisati plaćanje iznosa
u ratama, pri čemu cjelokupna suma mora biti uplaćena prije izdavanja odobrenja za upotrebu i početka korištenja objekta, ali
ne duže od tri godine od dana izdavanja odobrenja za građenje." Čl. 115 st. 7: "Investitor je dužan da u roku od 10 dana po
prijemu rješenja dostavi dokaze da su plaćeni troškovi uređenja građevinskog zemljišta, naknada za pogodnost i naknada za
korištenje građevinskog zemljišta ili fotokopiju ugovora sa jedinicom lokalne samouprave o plaćanju iznosa na rate do
završetka gradnje građevine, ukoliko postoji takva mogućnost." Čl. 115 st. 2: the permit is issued when the law's conditions
are met. The longest term runs from the day of the permit, so the permit comes before the last instalment.
The last sentence of čl. 115 st. 7 (small garages, kiosks) concerns structures that need no permit (čl. 109 st. 1), so
`needsPermit` leaves them out.

**'Ukoliko postoji takva mogućnost'** is a condition (`instalmentsOffered`). Čl. 60 st. 3 opens the possibility and the
municipality may or may not agree. The federal law does not close it: it says nothing against paying in instalments, only
that there is no permit before the proof of payment. So the words do not take allotted land out of the rule.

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

**Which law gives way.** The canton's law says that the fee 'regulirana/regulisana je' Zakonom o građevinskom zemljištu. That sends the
reader to the federal law for the fee and does not say that the canton's own rule on instalments gives way; `yields` stays
empty (`settled_if_reference_yields` shows the other reading). The two laws belong to different legal orders, so neither
specialis nor posterior orders them.
-/

namespace BihLaw.Findings.Bih2076CrossCheck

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
  /-- years from the permit to the last instalment under the contract -/
  termYears : Nat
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
The first line of the scope is the time the rule is in force: 15/09 has applied since 6. 1. 2010, but the text
read is the consolidated one of 30. 5. 2013 (7/13), so the model starts there (corrected after the comparison: MH-1831). -/
def onContract : Norm Situation Decision :=
  { source := {
      jurisdiction := .canton "Bosansko-podrinjski"
      rank := .law
      act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde"
      gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26"
      article := "čl. 60 st. 3; čl. 115 st. 2, 7" }
    scope := fun s => 20130530 ≤ s.decisionDay ∧ s.needsPermit = true ∧ s.cantonalOrMunicipalBody = true ∧
      s.otherConditionsMet = true ∧ s.otherFeesSettled = true ∧
      s.instalmentContract = true ∧ s.wholeSumBeforeUse = true ∧
      s.instalmentsOffered = true ∧
      s.termYears ≤ 3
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

/-- In September 2012 the municipal council allotted a plot of town building land to a person for building. In June 2013 the
person asks for a permit, meets every other condition, has paid the fee for
the land, and has a contract to pay the development fee in instalments; part of it is still unpaid. -/
def witness : Situation :=
  { decisionDay := 20130610
    needsPermit := true
    cantonalOrMunicipalBody := true
    townBuildingLand := true
    allotted := true
    procedureBegan := 20120901
    otherConditionsMet := true
    instalmentContract := true
    wholeSumBeforeUse := true
    instalmentsOffered := true
    termYears := 2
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

end BihLaw.Findings.Bih2076CrossCheck
