import BihLaw.Defeasible

/-!
# BIH-2291 (rejected): removal of the President at the request of one house (FBiH law on proceedings before the Constitutional Court čl. 45 to 47) vs of a two-thirds majority of each house (Ustav Federacije čl. IV.B.3 st. 1)

Formalized in MH-1736. "ZPUS": Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine (6/95, 37/03).

* ZPUS čl. 45 st. 1: 'Захтјев дома Парламента Федерације за смјењивање Предсједника … треба да садржи чињенични опис и доказе о кршењу заклетве
  или постојању разлога недостојности вршења те функције.' Čl. 46: a party is 'дом Парламента Федерације који је поднио захтјев'.
* ZPUS čl. 47: 'Уставни суд ће пресудом одлучити о смјењивању Предсједника, односно Потпредсједника Федерације или одбити неоснован захтјев за
  смјењивање.'
* ZPUS čl. 26 st. 1: 'Уставни суд на сједници без расправе одлучује о одбацивању захтјева … кад подносилац захтјева није овлашћен за покретање
  поступка … или кад не постоје друге процесне претпоставке за одлучивање о суштини ствари.' Čl. 9: a party is the 'овлашћени подносилац' of a
  request for removal.
* Ustav čl. IV.B.3 st. 1: the President '… može biti smijenjen odlukom Ustavnog suda koji postupa prema zahtjevu dvotrećinske većine glasova svakog
  doma Parlamenta Federacije.'

**Why nothing collides.** ZPUS lays down the procedure for functions the Constitution gives the Court (čl. 1). It asks for an authorised applicant
(čl. 9, 26) but nowhere says who that is for a removal; čl. 45 says what a house's request contains, čl. 46 who the parties are. No provision says that
the request of one house is enough. The only rule on that is čl. IV.B.3 st. 1. A request without two thirds of each house is therefore rejected under
čl. 26 st. 1, and the Court never reaches the merits under čl. 47 (`not_genuine`). Where both majorities exist, each house's request is 'zahtjev doma' and
both texts allow the removal (`both_allow_with_two_majorities`).

This rests on reading the chapters of one law together, not on a priority clause. The reading not taken, čl. 45 to 47 as naming one house as the
authorised applicant, would collide (`genuine_if_one_house_suffices`).
-/

namespace BihLaw.Findings.Bih2291

/-- A request to the Constitutional Court to remove the President, lodged by a house of Parliament. -/
structure Request where
  /-- Two thirds of the House of Representatives voted for it. -/
  representatives : Bool
  /-- Two thirds of the House of Peoples voted for it. -/
  peoples : Bool
  /-- The oath was broken or there is another ground of unworthiness. -/
  founded : Bool
  deriving Repr

/-- The majorities of Ustav čl. IV.B.3 st. 1. -/
def Request.authorised (r : Request) : Prop := r.representatives = true ∧ r.peoples = true

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 6/95, 37/03", article := article }

/-- ZPUS čl. 45 to 47 alone. Conditions: a house that voted the request lodged it, and it is founded. Allowed: the removal (conduct `true`). -/
def literalLaw : Norm Request Bool :=
  { source := lawSource "čl. 47"
    scope := fun r => (r.representatives = true ∨ r.peoples = true) ∧ r.founded = true
    deontic := .permission fun _ removed => removed = true }

/-- ZPUS čl. 47 with čl. 26 st. 1: a request of an applicant who is not authorised is rejected without a decision on the merits. -/
def lawNorm : Norm Request Bool :=
  { literalLaw with exceptions := [{ source := lawSource "čl. 26 st. 1", holds := fun r => ¬ r.authorised }] }

/-- Ustav čl. IV.B.3 st. 1 (quoted above), for every request. Compliant: a removal only on both majorities and a ground. -/
def constitutionNorm : Norm Request Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
        article := "čl. IV.B.3 st. 1" }
    scope := fun _ => True
    deontic := .duty fun r removed => removed = true → r.authorised ∧ r.founded = true }

/-- Whatever čl. 47 with čl. 26 allows, the Constitution allows too. -/
theorem not_genuine : ¬ GenuineConflict lawNorm constitutionNorm := by
  intro ⟨r, ⟨ha, _, _, _, hn⟩, _⟩
  exact hn fun _ => ⟨Classical.byContradiction fun h => ha.2 _ (List.Mem.head _) h, ha.1.2⟩

/-- Čl. 47 keeps its use: with both majorities and a ground it governs and the removal honours both texts. -/
theorem both_allow_with_two_majorities :
    lawNorm.applies ⟨true, true, true⟩ ∧ ((true : Bool) = true → Request.authorised ⟨true, true, true⟩ ∧ (true : Bool) = true) := by
  refine ⟨⟨⟨Or.inl rfl, rfl⟩, ?_⟩, fun _ => ⟨⟨rfl, rfl⟩, rfl⟩⟩
  intro e he
  cases he with
  | head => exact fun h => h ⟨rfl, rfl⟩
  | tail _ h => cases h

/-- Control, the reading not taken: if one house were an authorised applicant, a founded request voted by the House of Representatives alone would
allow a removal the Constitution forbids. -/
theorem genuine_if_one_house_suffices : GenuineConflict literalLaw constitutionNorm :=
  ⟨⟨true, false, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl,
      fun h => Bool.noConfusion (h rfl).1.2⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

end BihLaw.Findings.Bih2291
