import BihLaw.Defeasible

/-!
# BIH-3899, blind cross-check (MH-2611)

Independent second formalization, from the claim and the corpus text only. Čl. 257 tač. m makes the supervisory board competent to approve
an issue of new shares of an existing class up to a third of the nominal value of the existing ones. Čl. 129 and 130 leave an increase of
capital to the general meeting, and to the board only where the statute or the meeting authorised it, for five years at most.
-/

namespace BihLaw.Findings.Bih3899CrossCheck

/-- Zakon o privrednim društvima, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o privrednim društvima"
    gazette := "Službene novine Federacije BiH 81/15, 75/21"
    article }

/-- A joint-stock company whose supervisory board considers an issue of new shares. Amounts in fening. The shares of earlier issues are
fully paid (čl. 139 st. 1), so an issue is possible at all; the general meeting has not itself decided this one. -/
structure Situation where
  /-- the statute or a decision of the general meeting authorises the board to increase the capital by issuing new shares -/
  authorised : Bool
  /-- years since that authority was given -/
  authorityAge : Nat
  /-- total nominal value of the existing shares, which is the share capital (čl. 105 st. 1) -/
  capital : Nat
  /-- nominal value of one share -/
  nominal : Nat
  /-- average market value of the existing shares of the class in the 30 consecutive days before the decision -/
  averagePrice : Nat

/-- An issue the board decides on by itself. -/
structure Issue where
  existingClass : Bool
  /-- total nominal value of the new shares -/
  amount : Nat
  price : Nat

/-- The board's conduct: it decides on an issue, or on none. -/
abbrev Conduct := Option Issue

/-- čl. 257 tač. m: the board 'nadležan je da … odobrava emisiju novih dionica postojeće klase u iznosu do trećine zbira nominalne
vrijednosti postojećih dionica i određuje iznos, vrijeme prodaje i cijenu ovih dionica koja ne može biti manja od prosječne tržišne
vrijednosti'. The class, the third and the price are limits of the issue allowed. The price also keeps čl. 128 st. 1. -/
def ownPower : Norm Situation Conduct where
  source := law "čl. 257 tač. m"
  scope _ := True
  deontic := .permission fun s c => ∃ i, c = some i ∧ i.existingClass = true ∧ 3 * i.amount ≤ s.capital ∧
    s.averagePrice ≤ i.price ∧ s.nominal ≤ i.price

/-- čl. 130 st. 1 a: 'Nadzorni odbor … može statutom ili odlukom skupštine biti ovlašten za donošenje odluke o povećanju osnovnog kapitala i
to: a) emisijom novih dionica'; st. 2: at most a third of the capital; st. 3: the authority 'važi najduže pet godina'. With čl. 129 st. 1
('vrši se na osnovu odluke koju … donosi skupština'), the board may do so only when authorised. -/
def onlyIfAuthorised : Norm Situation Conduct where
  source := law "čl. 129 st. 1, čl. 130 st. 1 tač. a, st. 2, 3"
  scope _ := True
  deontic := .duty fun s c => ∀ i, c = some i → s.authorised = true ∧ s.authorityAge ≤ 5 ∧ 3 * i.amount ≤ s.capital

/-- A company with a capital of 3.000.000 KM, shares of 10 KM nominal and 12 KM on the market. Neither its statute nor its general meeting
says anything about an issue by the board. -/
def witness : Situation :=
  { authorised := false, authorityAge := 0, capital := 300000000, nominal := 1000, averagePrice := 1200 }

/-- New shares of the existing class, 900.000 KM nominal, at 12 KM. -/
def issue : Issue := { existingClass := true, amount := 90000000, price := 1200 }

theorem collide : Collide ownPower onlyIfAuthorised witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, some issue, ?_, ?_⟩
  · exact ⟨issue, rfl, rfl, by decide, by decide, by decide⟩
  · intro h
    have h1 := (h issue rfl).1
    cases h1

theorem unsettled : ¬ Settled ownPower onlyIfAuthorised ∧ ¬ Settled onlyIfAuthorised ownPower :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The board of the witness company issues shares worth less than a third of the capital at the market price. Čl. 257 tač. m gives it that
power without a condition; čl. 129 and 130 give it none, because nobody authorised it. -/
theorem conflict : GenuineConflict ownPower onlyIfAuthorised := ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- čl. 130 read as the condition on which the board has the competence that the list of čl. 257 only names. -/
def notAuthorised : Exception Situation :=
  ⟨law "čl. 130 st. 1, 3", fun s => s.authorised = false ∨ 5 < s.authorityAge⟩

def powerIfAuthorised : Norm Situation Conduct := { ownPower with exceptions := [notAuthorised] }

/-- On that reading nothing collides, and čl. 130 keeps its use. No words of čl. 257 refer to čl. 130, and none exclude it. -/
theorem no_collision_if_condition (s : Situation) : ¬ Collide powerIfAuthorised onlyIfAuthorised s := by
  intro ⟨ha, _, c, ⟨i, hi, _, hthird, _⟩, hn⟩
  have hne : ¬ (s.authorised = false ∨ 5 < s.authorityAge) := ha.2 notAuthorised (List.Mem.head _)
  apply hn
  intro j hj
  have hij : i = j := Option.some.inj (hi.symm.trans hj)
  subst hij
  refine ⟨?_, Nat.le_of_not_lt fun h => hne (Or.inr h), hthird⟩
  cases h : s.authorised with
  | true => rfl
  | false => exact absurd (Or.inl h) hne

/-- With valid authority the two articles agree. -/
theorem no_collision_if_authorised (s : Situation) (h1 : s.authorised = true) (h5 : s.authorityAge ≤ 5) :
    ¬ Collide ownPower onlyIfAuthorised s := by
  intro ⟨_, _, c, ⟨i, hi, _, hthird, _⟩, hn⟩
  apply hn
  intro j hj
  have hij : i = j := Option.some.inj (hi.symm.trans hj)
  subst hij
  exact ⟨h1, h5, hthird⟩

/-! The other direction: the issue itself as the case, so that the limits of čl. 257 tač. m are its conditions. -/

/-- čl. 257 tač. m for an issue within its limits. -/
def powerForSmallIssue : Norm (Situation × Issue) Bool where
  source := law "čl. 257 tač. m"
  scope p := p.2.existingClass = true ∧ 3 * p.2.amount ≤ p.1.capital ∧ p.1.averagePrice ≤ p.2.price ∧ p.1.nominal ≤ p.2.price
  deontic := .permission fun _ c => c = true

/-- čl. 129 and 130 for every issue by the board. -/
def authorityForAnyIssue : Norm (Situation × Issue) Bool where
  source := law "čl. 129 st. 1, čl. 130 st. 1 tač. a, st. 2, 3"
  scope _ := True
  deontic := .duty fun p c => c = true → p.1.authorised = true ∧ p.1.authorityAge ≤ 5 ∧ 3 * p.2.amount ≤ p.1.capital

/-- Compared so, čl. 257 tač. m is the special rule and would prevail: the board could then always issue up to a third of an existing class,
and čl. 130 st. 1 a would matter only for a new class or a price under the market. -/
theorem settled_if_limits_are_conditions : Settled powerForSmallIssue authorityForAnyIssue := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  refine ⟨(witness, { issue with existingClass := false }), trivial, ?_⟩
  intro h
  have h1 := h.1
  cases h1

end BihLaw.Findings.Bih3899CrossCheck
