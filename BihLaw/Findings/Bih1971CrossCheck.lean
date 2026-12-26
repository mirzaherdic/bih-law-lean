import BihLaw.Defeasible

/-!
# BIH-1971, cross-check (MH-1754)

Second formalization, written without reading `BihLaw.Findings.Bih1971` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1754 and the
texts in `corpus/`.

**Canton**, čl. 48: "Organi mjesne zajednice su: savjet mjesne zajednice i predsjednik savjeta mjesne zajednice." The article states what the organs are and leaves no choice. The same law also says that
the community's statute sets its 'organi' (čl. 47 st. 2, in the words of federal čl. 28) and that the municipality's statute or a decision of its council sets the 'tijela upravljanja i način njihovog
izbora' (čl. 39 st. 1). Within the canton these are read together with čl. 48, the article that names the organs; they do not say that čl. 48 gives way. Whether further organs are allowed beside the two
is left open and not needed.

**Federation**, čl. 28: "Statutom mjesne zajednice, u skladu sa statutom jedinice lokalne samouprave i aktom o osnivanju, utvrđuju se poslovi koje obavlja mjesna zajednica, organi, kao i postupak izbora,
organizacija i rad organa, način odlučivanja i druga pitanja od značaja za rad mjesne zajednice." The statute sets the organs, bound by the municipality's statute and the founding act. The law names no
organ of a local community; čl. 25, 29 and 32 only take for granted that it has organs, so a statute without any is not allowed.

**The reading.** Čl. 28 is read as a power to choose the organs. A statute that repeats the cantonal list honours both articles (`no_collision_if_repeated`), so the pair is a permission against a duty.
If čl. 28 only required that the statute state the organs a law may fix, nothing would collide (`no_collision_if_only_stated`); but it names the two acts the statute must follow, and no law among them.

**Priority.** The norms belong to two legal orders and neither article gives way to the other. Federal čl. 58 st. 2 orders the cantons to align their laws, and st. 4 ends contrary provisions of
cantonal laws 'stupanjem na snagu ovog zakona' (7. 9. 2006). The cantonal law is later (in force 28. 5. 2011), so st. 4 did not end the article; it is no clause on later laws, and is not encoded.
Federal čl. 8 st. 2 keeps the municipality's own powers from being limited 'osim u slučajevima i u okvirima utvrđenim ustavom i zakonom'; it is no clause in favour of the canton either.
-/

namespace BihLaw.Findings.Bih1971CrossCheck

open BihLaw

/-- The cantonal law, as published (no amendment found). -/
def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

/-- The federal framework law, 49/06 with 51/09 (which adds only the spent čl. 60a). -/
def zpls (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- The statute of a local community in the canton. -/
structure Situation where
  /-- the municipality lies in the canton -/
  inCanton : Bool
  /-- the municipality's statute and the founding act leave the choice of organs to the community (federal čl. 28, 'u skladu sa') -/
  higherActsLeaveChoice : Bool
  deriving Repr, DecidableEq

/-- The organs the statute sets. -/
structure Organs where
  /-- the council of the community -/
  council : Bool
  /-- the president of that council -/
  presidentOfCouncil : Bool
  /-- another organ, such as an assembly of citizens that decides or an elected head of the community -/
  other : Bool
  deriving Repr, DecidableEq

/-- Canton čl. 48: the council (savjet) and its president are the organs of every local community; a statute must have both. -/
def cantonal : Norm Situation Organs :=
  { source := usk "čl. 48"
    enacted := 20110528
    scope := fun s => s.inCanton = true
    deontic := .duty fun _ c => c.council = true ∧ c.presidentOfCouncil = true }

/-- Federal čl. 28: the community's statute sets the organs; there must be some. -/
def federal : Norm Situation Organs :=
  { source := zpls "čl. 28"
    enacted := 20060907
    scope := fun s => s.higherActsLeaveChoice = true
    deontic := .permission fun _ c => c.council = true ∨ c.other = true }

/-- A community of the canton whose municipality's statute and founding act do not name its organs. -/
def witness : Situation := { inCanton := true, higherActsLeaveChoice := true }

/-- The statute gives the community an assembly of citizens that decides and an elected head, and no council with a president: allowed by the federal article, not by the cantonal one. -/
theorem conflict : GenuineConflict federal cantonal := by
  refine ⟨witness, ⟨⟨rfl, by simp [federal]⟩, ⟨rfl, by simp [cantonal]⟩, ?_⟩, unsettled_of_order_ne (by simp [cantonal, federal, usk, zpls]) (fun h => h) (fun h => h)⟩
  exact ⟨{ council := false, presidentOfCouncil := false, other := true }, Or.inr rfl, fun h => absurd h.1 (by decide)⟩

/-- A statute that sets the two organs of the cantonal list honours both articles. -/
theorem no_collision_if_repeated (c : Organs) (h : c.council = true ∧ c.presidentOfCouncil = true) :
    c.council = true ∨ c.other = true := Or.inl h.1

/-- The other reading of čl. 28: the statute states the organs, and in the canton those the cantonal law fixes. -/
def federalOnlyStated : Norm Situation Organs :=
  { federal with deontic := .permission fun s c =>
      (c.council = true ∨ c.other = true) ∧ (s.inCanton = true → c.council = true ∧ c.presidentOfCouncil = true) }

/-- On that reading nothing collides. -/
theorem no_collision_if_only_stated : ¬ GenuineConflict federalOnlyStated cantonal :=
  fun ⟨_, hc, _⟩ => hc.2.2.elim fun _ h => h.2 (h.1.2 hc.2.1.1)

end BihLaw.Findings.Bih1971CrossCheck
