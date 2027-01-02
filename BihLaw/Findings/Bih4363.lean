import BihLaw.Defeasible

/-!
# BIH-4363: who pays the monthly benefits of civilian victims of war, Srednjobosanski kanton

Formalized in MH-3774.

* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* SZ čl. 135: 'Sve isplate prema ovome zakonu obavlja centar po službenoj dužnosti.' Čl. 162 st. 1: 'isplate korisnicima i davaocima usluga obavljaju se preko
  centra'. Čl. 169 st. 1: the Ministry asks the Ministry of Finance 'za doznačivanje sredstava na račun centra'.
* FZ čl. 46 st. 1: 'Isplate novčanih naknada po ovom zakonu za civilne žrtve rata vrši nadležni kantonalni organ uprave.' St. 2: the federal part 'doznačiće se
  nadležnom kantonalnom organu uprave'.

**Two bodies.** The centre is an institution (SZ čl. 4) founded by a municipal council (čl. 163 st. 1), no administrative body of the canton. FZ keeps the two
apart: the centre is its 'nadležni općinski organ' (čl. 12 st. 6), and the 'nadležni kantonalni organ uprave' decides on appeals against it (čl. 38).

**'Obavlja', 'vrši isplate'** are read as making the payment to the beneficiary: both laws use 'doznačiti' for sending the money (SZ čl. 169, FZ čl. 46
st. 2) and another word for paying. An inference. SZ itself says 'preko centra' in čl. 162; if FZ only asked that the cantonal body provide the money, or let
it pay by the hand of the centre, the centre could pay it out and both would be honoured (`no_collision_if_funding_enough`). That the municipal body
records the payments made (FZ čl. 47 st. 1) fits either.

**One right, not two (the reading taken).** SZ speaks of the benefits FZ gives. For it: SZ čl. 1 'bliže' regulates 'osnovna prava civilnih žrtava rata', so
rights that exist; the benefits have the same names and grounds (SZ čl. 107, FZ čl. 11 st. 1); the same centre decides (SZ čl. 130, FZ čl. 12 st. 6, 38); FZ
čl. 4 has the cantons secure and widen 'prava utvrđenih ovim zakonom', and čl. 56 has them align their rules. Against it: FZ čl. 11 st. 2 has its benefits
exercised 'po ovom zakonu', and SZ čl. 122 st. 1 gives no right to whoever meets the conditions 'prema nekim drugim propisima'. No clause decides; on the
other reading nothing collides (`no_collision_if_separate`).

**Priority.** Two legal orders and no clause by which one norm yields. FZ čl. 56 says which law was to follow, not that SZ gives way.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced the provision. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4363

inductive Body where
  /-- the centre for social work -/
  | centre
  /-- the cantonal administrative body, here the Ministry -/
  | cantonalBody
  deriving DecidableEq, Repr

/-- A month's cash benefit of a civilian victim of war or a member of the family. -/
structure Due where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- recognised by a decision that can be carried out, and due -/
  recognised : Bool
  /-- one of FZ čl. 11 st. 1 a to e, not a benefit the canton gives of its own -/
  federalBenefit : Bool

/-- One payment: who provides the money, and who pays it to the beneficiary. -/
structure Payment where
  sentBy : Body
  paidBy : Body

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- SZ čl. 135 with 162 st. 1 (quoted above). Condition: a benefit recognised and due. Compliant: the centre pays. -/
def centrePays : Norm Due Payment :=
  { source := cantonal "čl. 135"
    scope := fun d => d.recognised = true
    deontic := .duty fun _ p => p.paidBy = .centre }

/-- FZ čl. 46 st. 1 with čl. 11 st. 2 and 58 (quoted above). Conditions: such a benefit under FZ, for a month since the law is applied. Compliant: the cantonal
body pays. -/
def cantonalBodyPays : Norm Due Payment :=
  { source := federal "čl. 46 st. 1"
    enacted := 20230817
    scope := fun d => d.recognised = true ∧ d.federalBenefit = true ∧ 202401 ≤ d.month
    deontic := .duty fun _ p => p.paidBy = .cantonalBody }

/-- The personal benefit for March 2024 of a victim in Vitez. -/
def witness : Due := ⟨202403, true, true⟩

/-- The same month's benefit is to be paid by the centre under SZ and by the cantonal body under FZ; it is paid once, by one of them. -/
theorem conflict : GenuineConflict centrePays cantonalBodyPays :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 202401 ≤ 202403)⟩,
      fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: FZ asks only that the cantonal body provide the money. -/
def cantonalBodyFunds : Norm Due Payment :=
  { cantonalBodyPays with deontic := .duty fun _ p => p.sentBy = .cantonalBody }

/-- Control: then money the Ministry sends and the centre pays out honours both. -/
theorem no_collision_if_funding_enough (d : Due) : ¬ Collide centrePays cantonalBodyFunds d :=
  fun ⟨_, _, h⟩ => h ⟨.cantonalBody, .centre⟩ ⟨rfl, rfl⟩

/-- The other reading not taken: SZ speaks only of benefits of the canton's own. -/
def centrePaysSeparate : Norm Due Payment :=
  { centrePays with scope := fun d => centrePays.scope d ∧ d.federalBenefit = false }

/-- Control: then no payment falls under both. -/
theorem no_collision_if_separate (d : Due) : ¬ Collide centrePaysSeparate cantonalBodyPays d :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.1.symm.trans ha.1.2)

end BihLaw.Findings.Bih4363
