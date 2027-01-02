import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2711: beds in a bedroom for children with behavioural problems in organised housing in the community: at most two (rulebook 96/23 čl. 48 st. 5 tač. a) vs up to three (čl. 48 st. 6 tač. d)

Formalized in MH-3078. Pravilnik o minimalnim standardima … (Službene novine Federacije BiH 96/23), čl. 48:
* st. 5: 'Spavaonice … moraju biti opremljene: a) s najviše dva ležaja za korisnike iz kategorije djece s problemima u ponašanju, uključujući i
  spavaonice u smještajnoj cjelini u kojoj se usluga socijalnog zbrinjavanja pruža u obliku organizovanog stanovanja u zajednici; b) s najviše četiri …
  c) s najviše pet …'
* st. 6: 'Izuzetno od odredbi stava (2) ovoga člana: a) spavaonice u kojima borave djeca s problemima u ponašanju mogu biti opremljene s najviše tri
  ležaja ukoliko su iste veće od 15 m2; … d) spavaonice u smještajnoj cjelini u kojoj se usluga … pruža u obliku organizovanog stanovanja u zajednici
  mogu biti opremljene s najviše tri ležaja.'
* st. 4 tač. a: at least 5 m2 for each resident with support of degree I or II. Three children in 15 m2 meet it (`space_met`), so the witness is a
  bedroom of exactly 15 m2: not 'larger than 15 m2', and large enough for three.

**Modelling choices.**
* Situation: one bedroom; conduct: the number of beds. St. 6 item a is an exception of st. 5 item a, whatever paragraph its opening words name: st. 2 is
  about residents of different sexes, so the reference is a slip.
* St. 6 item d is not written as an exception of st. 5 item a. As one it would leave the words 'uključujući i spavaonice u … organizovanog stanovanja'
  without any case. On the reading that it is one, nothing collides (`no_conflict_if_exception`).
* The conditions cross: st. 5 item a covers these children everywhere, st. 6 item d everybody in organised housing. If only the words of st. 5 item a on
  organised housing are compared, that rule is the narrower one and prevails (`settled_if_housing_words_alone`).
* 'mogu … s najviše tri' is read as a permission. For other residents three beds are fewer than st. 5 items b and c allow; if item d is only a ceiling,
  two beds meet both (`no_conflict_if_ceiling`).

No words of the article decide between these readings.
-/

namespace BihLaw.Findings.Bih2711

open BihLaw

/-- A bedroom of a federal institution of social protection. -/
structure Bedroom where
  /-- The residents are children with behavioural problems. -/
  behavioural : Bool
  /-- It is in a unit for organised housing in the community. -/
  organisedHousing : Bool
  /-- Floor area in m2. -/
  area : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/23", article }

/-- St. 6 item a: these children's bedrooms larger than 15 m2. -/
def largeRoom : Exception Bedroom :=
  { source := src "čl. 48 st. 6 tač. a", holds := fun b => b.behavioural = true ∧ 15 < b.area }

/-- St. 5 item a (quoted above). Conditions encoded: a bedroom for children with behavioural problems, in organised housing or not; exception: st. 6 item a.
Compliant: at most two beds. -/
def atMostTwo : Norm Bedroom Nat :=
  { source := src "čl. 48 st. 5 tač. a"
    enacted := 20231214
    scope := fun b => b.behavioural = true
    exceptions := [largeRoom]
    deontic := .duty fun _ beds => beds ≤ 2 }

/-- St. 6 item d (quoted above). Conditions encoded: a bedroom in organised housing. Allowed: up to three beds. -/
def upToThree : Norm Bedroom Nat :=
  { source := src "čl. 48 st. 6 tač. d"
    enacted := 20231214
    scope := fun b => b.organisedHousing = true
    deontic := .permission fun _ beds => beds ≤ 3 }

/-- A bedroom of 15 m2 for children with behavioural problems in a flat in the community. -/
def witness : Bedroom := { behavioural := true, organisedHousing := true, area := 15 }

/-- Three children with support of degree I or II in it have the 5 m2 each of st. 4 item a. -/
theorem space_met : 5 * 3 ≤ witness.area := by decide

theorem two_applies : atMostTwo.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  have : e = largeRoom := by simpa [atMostTwo] using he
  subst this
  exact fun h => absurd h.2 (by decide)

/-- The witness in words: a bedroom of 15 m2 for children with behavioural problems, in a flat in the community, gets three beds. St. 6 item d allows
three in organised housing; st. 5 item a allows these children two, in organised housing too, and st. 6 item a lifts that only above 15 m2. Each rule
covers bedrooms the other does not, in one act: nothing orders them. -/
theorem conflict : GenuineConflict upToThree atMostTwo :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, two_applies, 3, Nat.le_refl 3, by show ¬ (3 ≤ 2); decide⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with behavioural := false }) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { witness with organisedHousing := false }) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Above 15 m2 both items allow three beds. -/
theorem no_collision_large (b : Bedroom) (h : 15 < b.area) : ¬ Collide upToThree atMostTwo b :=
  fun hc => not_collide_of_defeated_right ⟨largeRoom, List.mem_cons_self .., hc.2.1.1, h⟩ hc

/-- The reading not taken: st. 6 item d is an exception of st. 5 as a whole. -/
def atMostTwoWithHousingException : Norm Bedroom Nat :=
  { atMostTwo with exceptions := [largeRoom, { source := src "čl. 48 st. 6 tač. d", holds := upToThree.scope }] }

theorem no_conflict_if_exception : ¬ GenuineConflict upToThree atMostTwoWithHousingException :=
  fun ⟨_, hc, _⟩ => not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), hc.1.1⟩ hc

/-- On that reading the two-bed limit never governs a bedroom in organised housing, which st. 5 item a names. -/
theorem exception_empties_housing_words (b : Bedroom) (h : b.organisedHousing = true) : ¬ atMostTwoWithHousingException.applies b :=
  Norm.not_applies_of_defeated ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

/-- St. 5 item a cut down to its words on organised housing. -/
def housingWords : Norm Bedroom Nat :=
  { atMostTwo with scope := fun b => b.behavioural = true ∧ b.organisedHousing = true }

/-- Compared by those words alone, the two-bed limit is the narrower rule and prevails. -/
theorem settled_if_housing_words_alone : Settled housingWords upToThree :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with behavioural := false }, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 6 item d as a ceiling only. -/
def ceilingThree : Norm Bedroom Nat := { upToThree with deontic := .duty fun _ beds => beds ≤ 3 }

theorem no_conflict_if_ceiling : ¬ GenuineConflict ceilingThree atMostTwo :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h 2 ⟨by show 2 ≤ 3; decide, Nat.le_refl 2⟩

end BihLaw.Findings.Bih2711
