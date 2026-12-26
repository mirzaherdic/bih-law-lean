import BihLaw.Patterns.Numeric

/-!
# BIH-1986, cross-check: fine for the responsible person of an extra-budgetary user that borrows without the prior consent

Second formalization (MH-1770), made from the articles without sight of the first. "ZB": Zakon o budžetima u Federaciji BiH (102/13, last amended by
6/26). "ZD": Zakon o dugu, zaduživanju i garancijama u Federaciji BiH (45/25, in force 26. 6. 2025).

* ZB čl. 103: 'Novčanom kaznom u iznosu od 5.000 KM do 20.000 KM bit će kažnjeno za prekršaj odgovorno lice budžetskog korisnika, odgovorno lice
  vanbudžetskog fonda, nosilac izvršne vlasti kantona, grada ili općine, nadležan za budžet ili drugo odgovorno lice ako: … 4. postupak zaduženja
  provedu suprotno čl. od 67. do 70. ovog zakona'.
* ZB čl. 67 st. 2: 'Vanbudžetski korisnici mogu se zadužiti pod uslovima propisanim Zakonom o dugu, zaduživanju i garancijama …'.
* ZD čl. 15 st. 1 b): 'bez prethodne pisane saglasnosti Federalnog ministarstva finansija ne mogu se zaduživati: … federalni vanbudžetski korisnici'
  (čl. 16 and 17: the users of a canton, city or municipality, with the consent of the canton's ministry or the council).
* ZD čl. 89 st. 1: '… vanbudžetski korisnik, javno preduzeće koje je u posljednje dvije godine zaredom ostvarilo negativan finansijski rezultat i
  pravno lice koje ima neotplaćen dug za koji je izdata garancija … ako zaključi ugovor o kreditu, zajmu i finansijskom lizingu bez prethodne pisane
  saglasnosti … iz člana 15., 16. i 17. Zakona'; st. 2: 'Za prekršaj iz stava (1) ovog člana novčanom kaznom u iznosu od 1.500 KM do 3.000 KM kaznit
  će se i odgovorno lice …'.
* ZB čl. 105: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon.'

**One misdemeanour** (`docs/method/conflicts.md`, "Two fine ranges for one act"). ZB čl. 67 st. 2 has no condition of its own for the consent: it takes
those of the ZD. The same person breaks the same rule (ZD čl. 15 st. 1) by the same act, so Zakon o prekršajima čl. 24 has nothing to join and both
ranges bound the one fine. If they were two misdemeanours nothing would collide (`no_collision_if_two`).

**Reach of čl. 103.** 'Drugo odgovorno lice' is read with tač. 4, which punishes a breach of čl. 67, st. 2 of which is addressed to extra-budgetary users.

**Priority.** The range of ZB čl. 103 is of 91/15 and its clause čl. 105 of 102/13, but čl. 67 st. 2, without which tač. 4 does not reach an
extra-budgetary user, was inserted by 6/26 (24. 1. 2026, in force the day after publication).
So on this subject the ZB is the later law, and has the only clause. The ZD's limb for extra-budgetary users is strictly narrower: only contracts of
credit, loan and leasing, and only the missing consent. Its limbs name different persons, so they are compared one by one. The rules point opposite
ways: `conflict`. If the ZB norm is dated by its range or its clause, the ZD is the later law and the clause still points to the ZB: genuine too
(`genuine_if_dated_by_range`). Only with the later date and all limbs of ZD čl. 89 taken as one condition would the ZB prevail
(`settled_if_limbs_whole`): the reading not taken.
-/

namespace BihLaw.Findings.Bih1986CrossCheck

open BihLaw.Patterns

/-- Whose responsible person is to be fined. -/
inductive Debtor where
  | budgetUser
  | extraBudgetaryFund
  /-- Canton, city or municipality (the holder of its executive power). -/
  | localBudget
  | extraBudgetaryUser
  /-- Public enterprise with a negative result in the last two years. -/
  | lossMakingEnterprise
  /-- Legal person with unpaid debt under a guarantee of the Federation, canton, city or municipality. -/
  | guaranteedDebtor
  deriving DecidableEq, Repr

/-- A responsible person found responsible for a borrowing. -/
structure Borrowing where
  debtor : Debtor
  /-- A contract of credit, loan or financial leasing was concluded (otherwise: securities were issued). -/
  contract : Bool
  /-- The prior written consent of the body of ZD čl. 15, 16 or 17 was given. -/
  priorConsent : Bool
  /-- The borrowing breaks ZB čl. 67 to 70 in another way (e.g. the yearly total of čl. 68 st. 2). -/
  otherBreach : Bool
  /-- The conditions for a fine below the minimum are met (Zakon o prekršajima čl. 19). -/
  mitigation : Bool
  deriving Repr

/-- The amount of the fine. -/
abbrev Fine := Qty .fening

def budgetAct : String := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
def debtAct : String := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"

/-- A fine in the range `lo`–`hi`; with the mitigation of Zakon o prekršajima čl. 19 the minimum gives way, the ceiling does not. -/
def InRange (lo hi : Fine) (s : Borrowing) (f : Fine) : Prop :=
  (s.mitigation = false → lo.val ≤ f.val) ∧ f.val ≤ hi.val

/-- ZB čl. 103 tač. 4 with čl. 67 st. 2 (quoted above). Conditions: a responsible person of a debtor whom čl. 67 to 70 address, and a borrowing contrary
to them, for want of the consent or otherwise. ZB čl. 105 puts it before contrary provisions of other laws. -/
def budgetLaw : Norm Borrowing Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := budgetAct,
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 103 tač. 4, čl. 67 st. 2" }
    enacted := 20260125
    scope := fun s => s.debtor ≠ .lossMakingEnterprise ∧ s.debtor ≠ .guaranteedDebtor ∧ (s.priorConsent = false ∨ s.otherBreach = true)
    overrides := fun src => src.act ≠ budgetAct
    deontic := .duty (InRange (km 5000) (km 20000)) }

/-- ZD čl. 89 st. 2 with st. 1 (quoted above), the limb for extra-budgetary users. Conditions: an extra-budgetary user, a contract of credit, loan or
leasing, no prior written consent. The ZD has no clause on contrary laws (čl. 91 orders alignment; čl. 14 st. 3 is about health care laws). -/
def debtLaw : Norm Borrowing Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := debtAct,
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 89 st. 2, čl. 89 st. 1, čl. 15 st. 1" }
    enacted := 20250626
    scope := fun s => s.debtor = .extraBudgetaryUser ∧ s.contract = true ∧ s.priorConsent = false
    deontic := .duty (InRange (km 1500) (km 3000)) }

/-- In February 2026 the director of a federal extra-budgetary user signs a bank loan without the consent of the Federal Ministry of Finance; there are
no mitigating circumstances. -/
def witness : Borrowing :=
  { debtor := .extraBudgetaryUser, contract := true, priorConsent := false, otherBreach := false, mitigation := false }

/-- No fine is both at least 5.000 KM and at most 3.000 KM. -/
theorem collision : Collide debtLaw budgetLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, Or.inl rfl⟩, ?_⟩
  intro f ⟨h1, h2⟩
  have a : f.val ≤ 300000 := h1.2
  have b : 500000 ≤ f.val := h2.1 rfl
  omega

/-- The ZD's limb is strictly narrower: the ZB also reaches a bond issued without consent. -/
theorem special : PrevailsBy .specialis debtLaw budgetLaw := by
  refine ⟨rfl, rfl, ?_, { witness with contract := false }, ⟨by decide, by decide, Or.inl rfl⟩, fun h => Bool.noConfusion h.2.1⟩
  intro t h
  exact ⟨by rw [h.1]; decide, by rw [h.1]; decide, Or.inl h.2.2⟩

/-- ZB čl. 105 points to the ZB. -/
theorem clause : PrevailsBy .express budgetLaw debtLaw :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- Witness: the director above. ZD čl. 89 st. 2 caps the fine at 3.000 KM, ZB čl. 103 starts at 5.000 KM. The ZD is the special rule; the ZB has the
priority clause and, since 6/26, the later rule: no rule decides. -/
theorem conflict : GenuineConflict debtLaw budgetLaw :=
  ⟨witness, collision, fun h => h.2 .express clause, fun h => h.2 .specialis special⟩

/-! ## Controls -/

/-- The ZB norm dated by its range (91/15, in force 28. 11. 2015); its clause is older still. -/
def budgetLawByRange : Norm Borrowing Fine := { budgetLaw with enacted := 20151128 }

/-- ZD čl. 89 st. 2 with all its limbs as one condition. -/
def debtLawWhole : Norm Borrowing Fine :=
  { debtLaw with
    scope := fun s => (s.debtor = .extraBudgetaryUser ∨ s.debtor = .lossMakingEnterprise ∨ s.debtor = .guaranteedDebtor) ∧
      s.contract = true ∧ s.priorConsent = false }

/-- Dated by the range, the ZD is the later law, the clause still points to the ZB: genuine, whichever way the limbs are taken. -/
theorem genuine_if_dated_by_range :
    GenuineConflict debtLaw budgetLawByRange ∧ GenuineConflict debtLawWhole budgetLawByRange := by
  have post : ∀ sc, PrevailsBy .posterior { debtLaw with scope := sc } budgetLawByRange :=
    fun _ => ⟨rfl, rfl, (show debtAct ≠ budgetAct by decide), (show 0 < 20151128 by decide), (show 20151128 < 20250626 by decide)⟩
  refine ⟨⟨witness, collision, fun h => h.2 .express clause, fun h => h.2 .posterior (post _)⟩,
    ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, collision.2⟩,
      fun h => h.2 .express clause, fun h => h.2 .posterior (post _)⟩⟩

/-- The reading not taken: with the later date and the limbs as one condition the ZB would prevail. -/
theorem settled_if_limbs_whole : Settled budgetLaw debtLawWhole := by
  refine ⟨⟨.express, rfl, clause⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact (hp.2.2.1 { witness with debtor := .guaranteedDebtor } ⟨Or.inr (Or.inr rfl), rfl, rfl⟩).2.1 rfl
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20260125 : Nat) < 20250626 by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- If the act were two misdemeanours, each range would bound a fine of its own (Zakon o prekršajima čl. 24) and both could be met. -/
theorem no_collision_if_two :
    ∃ f g : Fine, InRange (km 1500) (km 3000) witness f ∧ InRange (km 5000) (km 20000) witness g :=
  ⟨km 2000, km 6000, ⟨fun _ => by decide, by decide⟩, ⟨fun _ => by decide, by decide⟩⟩

/-- With mitigating circumstances (čl. 19) one fine can meet both. -/
theorem joint_fine_if_mitigated :
    ∃ f : Fine, InRange (km 1500) (km 3000) { witness with mitigation := true } f ∧
      InRange (km 5000) (km 20000) { witness with mitigation := true } f :=
  ⟨km 2000, ⟨fun h => Bool.noConfusion h, by decide⟩, ⟨fun h => Bool.noConfusion h, by decide⟩⟩

end BihLaw.Findings.Bih1986CrossCheck
