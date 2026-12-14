import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0041: a party who moved during the procedure without notice is served by posting, deemed after 8 days (čl. 84 st. 2–3) vs a temporary representative where the residence cannot be established (čl. 73 st. 2)

Zakon o opštem upravnom postupku of Republika Srpska (Službeni glasnik Republike Srpske 13/02,
87/07 ispravka, 50/10, 66/18; čl. 73 and 84 as in 2002; the amendments applied by hand in `corpus/`,
as its `meta.json` says; RS numbers no paragraphs, so 'st. N' is the N-th paragraph). Formalized in
MH-272; back to `candidate`.

A party moves during the procedure without telling the authority, and the deliverer does not find
out where. čl. 84 st. 2–3: all further deliveries by posting on the authority's notice board,
deemed made after eight days. If the party's residence also cannot be established, čl. 73 st. 2:
the authority appoints a temporary representative and delivers to them. Posting to the party and
delivery to a representative are different ways of delivering, so the two collide (`collide`).

The rejection (MH-66) called čl. 84 the special rule, its cases 'a strict subset' of those of čl.
73 st. 2. As written they only overlap:

* čl. 84 asks whether the **deliverer** finds out where the party went ('dostavljač ne sazna kuda
  su se odselili'); čl. 73 st. 2 whether the residence **can be established** ('ne može utvrditi'),
  by the authority, from any source. A party the deliverer could not trace but whose new residence
  the authority can establish (from the register of residence, say) is a čl. 84 case and not a čl.
  73 case. The state law's counterpart (BIH-0015) reads 'dostavljač ne može saznati' against
  'nepoznato', closer than the RS wording.
* čl. 73 st. 2 reaches any addressee (witnesses, experts, parties who never moved); čl. 84 only a
  party or legal representative who moved during the procedure without notice.

So neither scope contains the other, *lex specialis* does not apply, no other rule orders two
provisions of one act, and the collision is genuine (`conflict`, reading A, the theorem the
finding names). If 'dostavljač ne sazna' is read as 'the residence cannot be found out' (the
reading the rejection, and BIH-0015, make), čl. 84 is strictly narrower and *lex specialis* settles
it for čl. 84 (`settled_B`). Which reading is right the text leaves open, so the finding is a
candidate again, both readings in its explanation.

Modelling choices. The situation type is a delivery to a natural person (an address that is a
residence, 'prebivalište, odnosno boravište'): čl. 84 st. 1 also covers a legal person's seat
('sedište'), which čl. 73 st. 2 does not speak of; restricting both alike keeps that difference out
of the comparison. čl. 73 st. 2 appoints the representative 'u smislu člana 43. ovog zakona'; read
as naming the institution of čl. 43 (who the representative is, how long they act, st. 4), not as
importing its condition 'ako to traži hitnost predmeta, a postupak se mora sprovesti' (čl. 43 st.
1). With that condition, čl. 73 st. 2 would need an open term ('hitnost predmeta') and the
collision would hold only where the authority finds the matter urgent.
-/

namespace BihLaw.Findings.Bih0041

/-- How the writing is delivered. -/
inductive Mode where
  /-- 'isticanjem pismena na oglasnu tablu organa' (čl. 84 st. 2). -/
  | posting
  /-- To a temporary representative appointed for the addressee (čl. 73 st. 2). -/
  | temporaryRepresentative
  /-- Any other way. -/
  | other
  deriving Repr, DecidableEq

/-- A writing in the procedure to be delivered to a natural person, reading A: the deliverer's
inquiry and the authority's are kept apart. -/
structure Delivery where
  /-- The addressee is the party or its legal representative (čl. 84 st. 1). -/
  partyOrLegalRep : Bool
  /-- The addressee changed residence during the procedure (čl. 84 st. 1). -/
  movedDuringProcedure : Bool
  /-- The addressee informed the authority of the move (čl. 84 st. 1). -/
  notified : Bool
  /-- The deliverer found out where the addressee moved ('dostavljač … sazna kuda su se
  odselili', čl. 84 st. 2). -/
  delivererFoundOut : Bool
  /-- The addressee's residence can be established ('prebivalište, odnosno boravište … ne može
  utvrditi', čl. 73 st. 2, negated). -/
  residenceEstablishable : Bool
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- čl. 84 st. 1: "Kad stranka ili njen zakonski zastupnik u toku postupka promeni svoje
prebivalište, odnosno boravište ili sedište, dužni su da o tome odmah obaveste organ." St. 2: "Ako
oni to ne učine, a dostavljač ne sazna kuda su se odselili, organ će odrediti da se sva naredna
dostavljanja u postupku za tu stranku vrše isticanjem pismena na oglasnu tablu organa." St. 3:
"Dostavljanje se smatra izvršenim po isteku osam dana od dana isticanja pismena na oglasnu tablu
organa."

Conditions encoded: a party or legal representative, moved during the procedure, did not inform
the authority, and the deliverer did not find out where they moved. Compliant: delivery by
posting. -/
def movedWithoutNotice : Norm Delivery Mode :=
  { source := source "čl. 84 st. 2, 3"
    scope := fun s => s.partyOrLegalRep = true ∧ s.movedDuringProcedure = true ∧
      s.notified = false ∧ s.delivererFoundOut = false
    deontic := .duty fun _ m => m = .posting }

/-- čl. 73 st. 2: "Ako se prebivalište, odnosno boravište lica kome se pismeno dostavlja, ne može
utvrditi, organ koji je izdao pismeno postaviće tom licu privremenog zastupnika u smislu člana 43.
ovog zakona i njemu će dostaviti pismeno."

Conditions encoded: the addressee's residence cannot be established (any addressee). Compliant:
delivery to a temporary representative. -/
def residenceUnknown : Norm Delivery Mode :=
  { source := source "čl. 73 st. 2"
    scope := fun s => s.residenceEstablishable = false
    deontic := .duty fun _ m => m = .temporaryRepresentative }

/-- Witness: a party moved during the procedure without notice, the deliverer did not find out
where, and the residence cannot be established. čl. 84 st. 2 requires posting, čl. 73 st. 2
delivery to a temporary representative. -/
theorem collide : Collide movedWithoutNotice residenceUnknown ⟨true, true, false, false, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun m h => by
      have h₁ : m = .posting := h.1
      have h₂ : m = .temporaryRepresentative := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- Two norms of one act with no clause on priority are settled only by *lex specialis*; where
the first's scope is not inside the second's, the first is not settled over the second. -/
theorem not_settled_of_not_contained {x y : Norm Delivery Mode}
    (hact : x.source.act = y.source.act)
    (hnot : ∃ t, x.scope t ∧ ¬ y.scope t)
    (hyy : ∀ src, ¬ y.yields src) (hox : ∀ src, ¬ x.overrides src) : ¬ Settled x y := by
  intro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis =>
    obtain ⟨t, hx, hy⟩ := hnot
    exact hy (hp.2.2.1 t hx)
  | posterior => exact hp.2.2.1 hact
  | superior => cases hr
  | express =>
    cases hp with
    | inl h => exact hyy _ h
    | inr h => exact hox _ h.1

/-- Reading A: neither scope contains the other. A party the deliverer could not trace but whose
residence the authority can establish falls under čl. 84 only; a witness whose residence cannot be
established falls under čl. 73 st. 2 only. So no rule settles the collision. -/
theorem unsettled : ¬ Settled movedWithoutNotice residenceUnknown ∧ ¬ Settled residenceUnknown movedWithoutNotice :=
  ⟨not_settled_of_not_contained rfl
      ⟨⟨true, true, false, false, true⟩, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h⟩
      (fun _ h => h) (fun _ h => h),
    not_settled_of_not_contained rfl
      ⟨⟨false, false, false, false, false⟩, rfl, fun h => Bool.noConfusion h.1⟩
      (fun _ h => h) (fun _ h => h)⟩

/-- Reading A: the collision is genuine. -/
theorem conflict : GenuineConflict movedWithoutNotice residenceUnknown :=
  ⟨⟨true, true, false, false, false⟩, collide, unsettled⟩

/-! ## Reading B: the deliverer's not finding out is the residence that cannot be established -/

/-- A writing to be delivered to a natural person, reading B: one field for both inquiries. -/
structure DeliveryB where
  partyOrLegalRep : Bool
  movedDuringProcedure : Bool
  notified : Bool
  /-- Neither the deliverer nor the authority can find out the addressee's residence. -/
  residenceUntraceable : Bool
  deriving Repr

/-- čl. 84 st. 2–3, reading B. -/
def movedWithoutNoticeB : Norm DeliveryB Mode :=
  { source := source "čl. 84 st. 2, 3"
    scope := fun s => s.partyOrLegalRep = true ∧ s.movedDuringProcedure = true ∧
      s.notified = false ∧ s.residenceUntraceable = true
    deontic := .duty fun _ m => m = .posting }

/-- čl. 73 st. 2, reading B. -/
def residenceUnknownB : Norm DeliveryB Mode :=
  { source := source "čl. 73 st. 2"
    scope := fun s => s.residenceUntraceable = true
    deontic := .duty fun _ m => m = .temporaryRepresentative }

/-- Reading B: čl. 84 is strictly narrower (a witness whose residence cannot be found falls under
čl. 73 st. 2 only), same act, no clause on priority: *lex specialis* settles the collision for
čl. 84, as the rejection said. -/
theorem settled_B : Settled movedWithoutNoticeB residenceUnknownB :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2.2, ⟨⟨false, false, false, true⟩, rfl, fun h => Bool.noConfusion h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0041
