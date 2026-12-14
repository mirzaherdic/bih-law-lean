import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0015: posting when the residence is unknown, deemed after 8 days (čl. 78 st. 2–3) vs 15 days for a party who moved without notice (čl. 87 st. 2–3)

Zakon o upravnom postupku of BiH (state), official consolidated text (Službeni glasnik BiH 29/02,
12/04, 88/07, 93/09, 41/13, 53/16). Rejected candidate, proved here (MH-268).

A party or its legal representative moves during the procedure without telling the authority and
the deliverer cannot find out where. čl. 87 st. 2–3: further deliveries by posting on the notice
board, deemed made after 15 days. The same case is one where the person's residence is unknown,
the first case of čl. 78 st. 2 (public call on the notice board and website), deemed made after 8
days (st. 3). The two fix different periods (`collide`), but čl. 87 adds conditions to čl. 78 st. 2
(a party or legal representative, a move during the procedure, no notice) and takes nothing away:
it is strictly narrower, in the same act, and *lex specialis* settles the collision (`settled`).

Modelling choice: 'dostavljač ne može saznati kuda su se odselili' (čl. 87 st. 2) and 'prebivalište
ili mjesto boravka … nepoznato' (čl. 78 st. 2, first case) are one field, `residenceUnknown`: a
party who moved and whose new residence the deliverer cannot find has an unknown residence. That is
the reading the rejection makes. Were the deliverer's not finding out weaker than an unknown
residence, čl. 87 would also reach cases outside the first case of čl. 78 st. 2, the two would only
overlap, and *lex specialis* could not be proved this way.
-/

namespace BihLaw.Findings.Bih0015

/-- A writing in an administrative procedure that cannot be delivered at the address. -/
structure Delivery where
  /-- The addressee is a party or its legal representative (čl. 87 st. 1). -/
  partyOrLegalRep : Bool
  /-- The addressee changed residence or flat during the procedure (čl. 87 st. 1). -/
  movedDuringProcedure : Bool
  /-- The addressee told the authority conducting the procedure (čl. 87 st. 1). -/
  notified : Bool
  /-- The addressee's present residence is unknown; the deliverer cannot find out where they
  moved (čl. 78 st. 2 first case, čl. 87 st. 2). -/
  residenceUnknown : Bool
  /-- The deliverer finds that the addressee does not live at the address of the attempt (čl. 78
  st. 2 second case). -/
  notAtAttemptedAddress : Bool
  /-- The addressee does not live at the last known address and the deliverer cannot find their
  present residence or workplace (čl. 78 st. 2 third case). -/
  notAtLastKnownAndUntraceable : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- čl. 78 st. 2: "Ako je prebivalište ili mjesto boravka lica kojem se dostavljanje ima izvršiti
nepoznato ili ako dostavljač utvrdi da lice kojem se pismeno ima dostaviti ne stanuje na adresi na
kojoj se dostava pokušava obaviti ili ako je utvrđeno da lice kome se dostava ima obaviti ne stanuje
na adresi svog posljednjeg poznatog boravišta ili prebivališta, a njegovo sadašnje boravište ili
radno mjesto dostavljač ne može utvrditi, organ koji je izdao pismeno javno će pozvati stranku da
preuzme pismeno …"; st. 3: "Dostavljanje se smatra izvršenim po isteku osam dana od dana
objavljivanja pismena na oglasnoj ploči i službenoj internetskoj stranici institucije."

Conditions encoded: any of the three cases of st. 2, for any addressee. Compliant: delivery deemed
made after 8 days. -/
def unknownAddress : Norm Delivery Nat :=
  { source := source "čl. 78 st. 2, 3"
    scope := fun s => s.residenceUnknown = true ∨ s.notAtAttemptedAddress = true ∨
      s.notAtLastKnownAndUntraceable = true
    deontic := .duty fun _ days => days = 8 }

/-- čl. 87 st. 1: "Kad stranka ili njen zakonski zastupnik u toku postupka promijene svoje
prebivalište ili stan, dužni su o tome odmah obavijestiti organ koji vodi postupak." St. 2: "Ako oni
to ne učine, a dostavljač ne može saznati kuda su se odselili, organ će odrediti da se sva daljnja
dostavljanja pismena u postupku za tu stranku vrše stavljanjem pismena na oglasnu tablu organa koji
vodi postupak." St. 3: "Dostavljanje se smatra izvršenim poslije isteka 15 dana od dana stavljanja
pismena na oglasnu tablu organa koji vodi postupak."

Conditions encoded: a party or legal representative, moved during the procedure, did not notify,
and the deliverer cannot find out where they moved. Compliant: delivery deemed made after 15 days. -/
def movedWithoutNotice : Norm Delivery Nat :=
  { source := source "čl. 87 st. 2, 3"
    scope := fun s => s.partyOrLegalRep = true ∧ s.movedDuringProcedure = true ∧
      s.notified = false ∧ s.residenceUnknown = true
    deontic := .duty fun _ days => days = 15 }

/-- Witness: a party moved during the procedure without notice and cannot be traced; čl. 78 st. 3
deems delivery made after 8 days, čl. 87 st. 3 after 15. -/
theorem collide : Collide movedWithoutNotice unknownAddress ⟨true, true, false, true, false, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl (.inl rfl),
    fun c h => by
      have h₁ : c = 15 := h.1
      have h₂ : c = 8 := h.2
      omega⟩

/-- čl. 87 is strictly narrower than čl. 78 st. 2 (a witness whose residence is unknown but who is
not a party falls under čl. 78 only), same act, rank and legal order, no clause on priority:
*lex specialis* settles the collision. The rejection of BIH-0015, proved. -/
theorem settled : Settled movedWithoutNotice unknownAddress :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => .inl h.2.2.2,
      ⟨⟨false, false, false, true, false, false⟩, .inl rfl, fun h => absurd h.1 (by decide)⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt movedWithoutNotice unknownAddress s :=
  fun _ => not_genuine_of_settled (.inl settled)

end BihLaw.Findings.Bih0015
