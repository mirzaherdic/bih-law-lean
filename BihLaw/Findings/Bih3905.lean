import BihLaw.Defeasible

/-!
# BIH-3905: founding act of a limited company: a written contract with certified signatures, or an electronic document (FBiH Zakon o privrednim društvima čl. 304) vs a deed drawn up by a notary (FBiH Zakon o registraciji čl. 26, 22): settled

Formalized in MH-2600. Outcome: **no genuine conflict**. The company law is the later act and the registration law is not the narrower rule.

**The company law** ("ZPD", 81/15 of 21. 10. 2015, in force the next day, čl. 374; 75/21 of 22. 9. 2021, in force the next day):
* čl. 304 st. 1 (81/15): 'Društvo sa ograničenom odgovornošću osniva se ugovorom u pisanoj formi koji zaključuju osnivači, čiji potpisi se ovjeravaju u skladu sa zakonom.' St. 2: with one founder the act is a decision; no form is named.
* čl. 304 st. 3 (75/21): 'Osnivački akt u formi elektronskog dokumenta sadrži potpise osnivača u skladu sa propisima kojim se u Federaciji uređuje elektronski potpis i elektronski dokument.'

**The registration law** ("ZR"), both texts from 63/14 (6. 8. 2014, in force on the eighth day, its čl. 22):
* čl. 26 st. 1 tač. 2: 'Uz prijavu za upis u registar osnivanja društva sa ograničenom odgovornošću prilažu se sljedeće isprave: … notarski obrađen akt o osnivanju'.
* čl. 22 st. 1 tač. 2: for every business subject, 'notarski obrađeni akt o osnivanju …'.
* 85/21 left both as they were. Its new čl. 49 st. 5 has the applicant hand in 'potrebne isprave utvrđene u članu 22. ovog zakona': a reference to the list, not a new rule on the form.

A deed 'notarski obrađen' is drawn up whole by the notary (Zakon o notarima čl. 70); certifying signatures is another act (čl. 71).

**Readings.**
* Čl. 304 as a mere duty of form: the notarial deed is written and signed before the notary, so it meets both laws (`no_collision_if_minimum_form`).
* Čl. 304 as saying which form is enough (the candidate's claim): the laws collide, and the later prevails. No condition makes the registration law special: st. 1 speaks of contracts (two or more founders) whether or not filed yet, st. 3 of
  electronic acts; čl. 26 of filed acts of any number of founders in any form. The conditions cross (`settled_st1`, `settled_st3`, `settled_st1_general`, `settled_st3_general`).
* The reading not taken: all of čl. 304 as one rule, against čl. 26 as the narrower rule for filed acts. Then *lex specialis* and *lex posterior* point opposite ways (`conflict_if_filing_is_special`). But no company comes into being without the entry
  (ZPD čl. 4 st. 1), so the filing is no separate class of cases: every founding act is made to be filed.
-/

namespace BihLaw.Findings.Bih3905

open BihLaw

/-- The founding act of a business subject. -/
structure Act where
  /-- the subject is a limited company ('društvo sa ograničenom odgovornošću') -/
  limitedCompany : Bool
  founders : Nat
  /-- made as an electronic document -/
  electronic : Bool
  /-- filed with an application for entry -/
  filed : Bool
  deriving Repr

inductive Form where
  | plain
  /-- written, the signatures certified -/
  | certifiedSignatures
  /-- electronic, signed under the rules on electronic signatures -/
  | electronicallySigned
  /-- drawn up whole by a notary -/
  | notarialDeed
  deriving DecidableEq, Repr

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima",
    gazette := "Službene novine Federacije BiH 81/15, 75/21", article }

def zr (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 32/19 (presuda Ustavnog suda FBiH), 85/21", article }

/-- ZPD čl. 304 st. 1 (quoted above). Conditions: a limited company, a contract (two or more founders). A written act with certified signatures is enough; so is the stricter deed. -/
def contractForm : Norm Act Form :=
  { source := zpd "čl. 304 st. 1", enacted := 20151022
    scope := fun s => s.limitedCompany = true ∧ 2 ≤ s.founders
    deontic := .permission fun _ f => f = .certifiedSignatures ∨ f = .notarialDeed }

/-- ZPD čl. 304 st. 3 (quoted above). Conditions: a limited company, the act is an electronic document. Electronic signatures are enough. -/
def electronicForm : Norm Act Form :=
  { source := zpd "čl. 304 st. 3", enacted := 20210923
    scope := fun s => s.limitedCompany = true ∧ s.electronic = true
    deontic := .permission fun _ f => f = .electronicallySigned }

/-- ZR čl. 26 st. 1 tač. 2 (quoted above). Conditions: a limited company, the act filed for entry of its founding. Compliant: a notarial deed. -/
def notarialForLimited : Norm Act Form :=
  { source := zr "čl. 26 st. 1 tač. 2", enacted := 20140814
    scope := fun s => s.limitedCompany = true ∧ s.filed = true
    deontic := .duty fun _ f => f = .notarialDeed }

/-- ZR čl. 22 st. 1 tač. 2 (quoted above): the same for the filed founding act of any subject. -/
def notarialForAll : Norm Act Form :=
  { source := zr "čl. 22 st. 1 tač. 2", enacted := 20140814
    scope := fun s => s.filed = true
    deontic := .duty fun _ f => f = .notarialDeed }

/-- The candidate's witness: two founders file a written contract with certified signatures. -/
def witness : Act := ⟨true, 2, false, true⟩

/-- The collision is there when čl. 304 st. 1 says which form is enough; what decides it is priority. -/
theorem collides : Collide contractForm notarialForLimited witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 2⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .certifiedSignatures, Or.inl rfl, fun h => Form.noConfusion h⟩

/-- A norm of the company law, later than one of the registration law that is not narrower and has no clause for itself, is settled over it. -/
theorem settled_of_later {a b : Norm Act Form} {p q : String} (ha : a.source = zpd p) (hb : b.source = zr q)
    (h0 : 0 < b.enacted) (hlt : b.enacted < a.enacted) (hspec : ¬ MoreSpecific b a)
    (hya : ∀ src, ¬ a.yields src) (hob : ∀ src, ¬ b.overrides src) (hub : ∀ src, ¬ b.outranks src) : Settled a b := by
  have hne : a.source.act ≠ b.source.act := by rw [ha, hb]; simp [zpd, zr]
  refine ⟨⟨.posterior, rfl, by simp [SameOrder, ha, hb, zpd, zr], by simp [SameRank, ha, hb, zpd, zr], hne, h0, hlt⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact hspec h.2.2
  | posterior => exact Nat.lt_asymm hlt h.2.2.2.2
  | express => exact h.elim (hya _) (fun h => hob _ h.1)
  | superior =>
    rcases h.1 with h | h | h
    · have := h.2; rw [ha, hb] at this; exact Nat.lt_irrefl _ this
    · have := h.1; rw [hb] at this; exact Jurisdiction.noConfusion this
    · exact hub _ h

/-- **Čl. 304 st. 1 prevails over čl. 26**: later, and čl. 26 also covers the act of a single founder. -/
theorem settled_st1 : Settled contractForm notarialForLimited :=
  settled_of_later rfl rfl (by decide) (by decide)
    (not_moreSpecific_of (t := ⟨true, 1, false, true⟩) ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 304 st. 3 prevails over čl. 26: later, and čl. 26 also covers acts on paper. -/
theorem settled_st3 : Settled electronicForm notarialForLimited :=
  settled_of_later rfl rfl (by decide) (by decide)
    (not_moreSpecific_of (t := witness) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same against čl. 22, which covers every business subject. -/
theorem settled_st1_general : Settled contractForm notarialForAll :=
  settled_of_later rfl rfl (by decide) (by decide)
    (not_moreSpecific_of (t := ⟨false, 2, false, true⟩) rfl (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem settled_st3_general : Settled electronicForm notarialForAll :=
  settled_of_later rfl rfl (by decide) (by decide)
    (not_moreSpecific_of (t := witness) rfl (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-3905 is no genuine conflict**, for either form and either article of the registration law. -/
theorem not_genuine :
    ¬ GenuineConflict contractForm notarialForLimited ∧ ¬ GenuineConflict electronicForm notarialForLimited ∧
    ¬ GenuineConflict contractForm notarialForAll ∧ ¬ GenuineConflict electronicForm notarialForAll :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_st1) h, fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_st3) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_st1_general) h, fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_st3_general) h⟩

/-! ## The other readings -/

/-- Čl. 304 st. 1 as a duty: at least certified signatures. -/
def minimumForm : Norm Act Form :=
  { contractForm with deontic := .duty fun _ f => f = .certifiedSignatures ∨ f = .notarialDeed }

/-- Then a notarial deed meets both laws and nothing collides. -/
theorem no_collision_if_minimum_form (s : Act) : ¬ Collide minimumForm notarialForLimited s :=
  fun h => h.2.2 .notarialDeed ⟨Or.inr rfl, rfl⟩

/-- Čl. 304 taken as one rule for every founding act of a limited company. -/
def wholeArticle : Norm Act Form :=
  { source := zpd "čl. 304", enacted := 20151022
    scope := fun s => s.limitedCompany = true
    deontic := .permission fun s f => f = .notarialDeed ∨ f = if s.electronic then .electronicallySigned else .certifiedSignatures }

/-- Not taken: with filing as a class of cases of its own, čl. 26 is narrower and earlier, čl. 304 wider and later, and no rule decides. -/
theorem conflict_if_filing_is_special : GenuineConflict wholeArticle notarialForLimited :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .certifiedSignatures, Or.inr rfl, fun h => Form.noConfusion h⟩,
    (unsettled_specialis_posterior (a := notarialForLimited) (b := wholeArticle)
      ⟨rfl, rfl, fun _ h => h.1, ⟨true, 2, false, false⟩, rfl, fun h => Bool.noConfusion h.2⟩
      ⟨rfl, rfl, by simp [wholeArticle, notarialForLimited, zpd, zr], by decide, by decide⟩).symm⟩

end BihLaw.Findings.Bih3905
