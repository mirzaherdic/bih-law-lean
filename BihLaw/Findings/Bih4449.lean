import BihLaw.Defeasible

/-!
# BIH-4449: no yearly life certificate, no health insurance for a person over 65 in Kanton 10

* N: Kanton 10, Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi (10/25, 2/26). Čl. 12 st. 3: 'Korisnici
  iz članka 3. ovog Naputka obvezni su na kraju kalendarske godine centru/službi dostaviti potvrdu o životu na Obrascu PŽ'. St. 4: it is valid if certified
  'u općini prebivališta, kod javnog bilježnika ili u ustanovi ako je u istoj smješten'. St. 5: 'Ukoliko korisnik prava ne postupi na način iz stavka (3) i (4)
  ovog članka istomu prestaje pravo na obvezno zdravstveno osiguranje.'
* ZZO: FBiH Zakon o zdravstvenom osiguranju (30/97, 7/02, 70/08, 48/11, 36/18, 61/22). Čl. 19 item 13b: insured are 'lica nakon navršenih 65 godina života koja
  imaju prebivalište na teritoriji Federacije, a koja nisu zdravstveno osigurana po drugom osnovu u Bosni i Hercegovini ili drugoj državi'. Čl. 86 st. 1
  item 7a: the canton's body for social protection owes the contribution for them. Čl. 54 st. 6: 'Prestankom okolnosti na osnovu kojih je stečeno svojstvo
  osiguranog lica, gubi se to svojstvo.'

**The duty under the ZZO.** While age, residence and the lack of another insurance last, the person is insured and the contribution is owed. The law names one
ground of loss, the end of those circumstances, and a missing certificate ends none of them.

**It does not matter what the centre's ruling is about** (BIH-4447). Read as the insurance itself, N ends what the law keeps; read as the canton's payment and
the registration, it ends what čl. 86 orders. Both are in the conduct.

**Readings no words decide.** N čl. 12 st. 5 may only hold the payment back until the certificate comes and then make it good (`apart_if_only_withheld`); against
it, 'prestaje pravo', and a new request gives the right only from its own day (čl. 9 st. 1). The ZZO may leave it to lower rules how the circumstances are
shown, so that it protects only who shows them (`apart_if_circumstances_must_be_shown`); against it, čl. 54 st. 6 looks at the circumstances and not at
their proof, and the body can look up a death itself (the registers of deaths are official records, ZUP čl. 14, 158 st. 4).

**Priority.** Two legal orders; neither text gives way.
-/

namespace BihLaw.Findings.Bih4449

open BihLaw

/-- A person who has the insurance under N čl. 3, at the turn of a year. -/
structure User where
  alive : Bool
  /-- Completed years of age. -/
  age : Nat
  residentInFederation : Bool
  insuredOtherwise : Bool
  /-- A valid life certificate was delivered at the end of the year (N čl. 12 st. 3, 4). -/
  certificateDelivered : Bool
  deriving Repr

/-- What is done for the following months. -/
structure Treatment where
  /-- The person stays insured and registered. -/
  staysInsured : Bool
  /-- The canton's body pays the contribution for these months, at once or later. -/
  contributionPaid : Bool
  /-- The payment waits until the certificate comes. -/
  waitsForCertificate : Bool
  deriving Repr

/-- N čl. 12 st. 5 with st. 3 and 4 (quoted above). Conditions: a user over 65 who did not deliver a valid certificate. Compliant: the right ends, so the
person is no longer insured and no contribution is paid. -/
def lossWithoutCertificate : Norm User Treatment :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw
        act := "Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi u Hercegbosanskoj županiji"
        gazette := "Narodne novine Hercegbosanske županije 10/25, 2/26", article := "čl. 12 st. 5" }
    enacted := 20251127
    scope := fun u => 65 < u.age ∧ u.certificateDelivered = false
    deontic := .duty fun _ t => t.staysInsured = false ∧ t.contributionPaid = false }

/-- ZZO čl. 19 item 13b with čl. 54 st. 6 and 86 st. 1 item 7a (quoted above). Conditions: alive, 65 completed, resident in the Federation, not insured on
another ground. Compliant: the person stays insured and the contribution is paid. -/
def insuredWhileCircumstancesLast : Norm User Treatment :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 19 tač. 13b, čl. 54 st. 6, čl. 86 st. 1 tač. 7a" }
    scope := fun u => u.alive = true ∧ 65 ≤ u.age ∧ u.residentInFederation = true ∧ u.insuredOtherwise = false
    deontic := .duty fun _ t => t.staysInsured = true ∧ t.contributionPaid = true }

/-- The two collide wherever both govern. -/
theorem collide {u : User} (ha : lossWithoutCertificate.scope u) (hb : insuredWhileCircumstancesLast.scope u) :
    Collide lossWithoutCertificate insuredWhileCircumstancesLast u :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.1.symm.trans h2.1)⟩

theorem unsettled : ¬ Settled lossWithoutCertificate insuredWhileCircumstancesLast ∧
    ¬ Settled insuredWhileCircumstancesLast lossWithoutCertificate :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- A person of 80 in Livno is ill at home at the end of the year and sends no certificate. They are alive, still live there and have no other insurance. -/
def witness : User :=
  { alive := true, age := 80, residentInFederation := true, insuredOtherwise := false, certificateDelivered := false }

/-- N ends the insurance; the ZZO keeps it, since none of its circumstances has ended. -/
theorem conflict : GenuineConflict lossWithoutCertificate insuredWhileCircumstancesLast :=
  ⟨witness, collide ⟨by decide, rfl⟩ ⟨rfl, by decide, rfl, rfl⟩, unsettled⟩

/-- The conflict stands also if the centre's ruling is only about the canton's payment (BIH-4447): N ends the payment, ZZO čl. 86 orders it. -/
theorem conflict_on_payment_alone :
    GenuineConflict { lossWithoutCertificate with deontic := .duty fun _ t => t.contributionPaid = false } insuredWhileCircumstancesLast :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- N čl. 12 st. 5 if it only held the payment back until the certificate comes. -/
def withheldOnly : Norm User Treatment :=
  { lossWithoutCertificate with deontic := .duty fun _ t => t.waitsForCertificate = true }

/-- Then a contribution paid later honours both. -/
theorem apart_if_only_withheld (u : User) : ¬ Collide withheldOnly insuredWhileCircumstancesLast u :=
  fun ⟨_, _, h⟩ => h { staysInsured := true, contributionPaid := true, waitsForCertificate := true } ⟨rfl, rfl, rfl⟩

/-- The ZZO if it protected only who shows the circumstances in the way lower rules lay down. -/
def insuredIfShown : Norm User Treatment :=
  { insuredWhileCircumstancesLast with scope := fun u => insuredWhileCircumstancesLast.scope u ∧ u.certificateDelivered = true }

/-- Then no situation falls under both. -/
theorem apart_if_circumstances_must_be_shown (u : User) : ¬ Collide lossWithoutCertificate insuredIfShown u :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.symm.trans hb.1.2)

/-- Control: after a death the ZZO keeps nothing. -/
theorem apart_after_death (u : User) (h : u.alive = false) : ¬ Collide lossWithoutCertificate insuredWhileCircumstancesLast u :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

end BihLaw.Findings.Bih4449
