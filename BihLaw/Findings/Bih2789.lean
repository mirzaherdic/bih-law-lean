import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2789 (rejected): a weapon inherited by a minor, Zeničko-dobojski kanton: kept at the police station until the heir is 21 (čl. 19 st. 4) vs at most five years in the depot (čl. 39 st. 9)

Formalized in MH-1988. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst,
1/14, 13/18 (neither article was changed by 1/14 or 13/18).

**The text.**
* čl. 19 st. 1: on the owner's death the household hands the weapon over to the police station 'na čuvanje'. St. 2: the heir who meets čl. 8 gets a licence. St. 3:
  'Ako se oružni list … ne izda licu iz stava (2) ovog člana ili vlasnik oružja nema nasljednika, nadležna policijska stanica postupit će u skladu sa
  odredbama člana 37. i 39. ovog zakona.'
* čl. 19 st. 4: 'Izuzetno od stava (2) ovog člana oružje i municija maloljetnog nasljednika čuvat će se kod nadležne policijske stanice dok ne navrši 21
  godinu života.' St. 5: at 21 the heir proceeds under st. 2.
* čl. 39 st. 9: 'Predato i oduzeto oružje u svim slučajevima predviđenim ovim zakonom, može se čuvati u depozitu nadležne policijske stanice maksimalno pet
  godina od dana predaje ili oduzimanja …, s kojim će se nakon proteka navedenog roka postupiti u skladu sa odredbom stava (6) ovog člana' (sold for the
  budget, or destroyed).

**Why it is settled.** Both articles say how long the station keeps a weapon: čl. 39 st. 9 for every weapon handed in or seized, čl. 19 st. 4 for one kind of them.
The second is the narrower rule of the same act and prevails. Čl. 19 itself supports this: st. 3 names the inherited weapons that go the way of čl. 39 (no
licence issued, no heir), and the minor's weapon is not among them; st. 5 supposes that it is still there when the heir is 21.

**'U svim slučajevima predviđenim ovim zakonom'** is read as the field of the rule, not as a clause that it applies whatever another article says: čl. 39 st. 1
uses the same words to say who carries out every seizure. An inference. If they were such a clause, nothing would settle the pair
(`genuine_if_words_override`).
-/

namespace BihLaw.Findings.Bih2789

/-- How the weapon came to the police station. -/
inductive Origin where
  /-- handed over after the owner's death (čl. 19 st. 1); the heir's age on that day, if there is an heir -/
  | inherited (heirAge : Option Nat)
  /-- handed in otherwise (čl. 12 st. 7, 32, 36, 57) -/
  | handedIn
  /-- seized (čl. 37, 38) -/
  | seized
  deriving DecidableEq, Repr

/-- čl. 19 st. 4: 'maloljetnog nasljednika', an heir under 18 when the weapon is handed over. -/
def MinorHeir (o : Origin) : Prop := ∃ a, o = .inherited (some a) ∧ a < 18

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", article }

/-- čl. 19 st. 4 (quoted above). The conduct of the station is the number of years it keeps the weapon. Compliant: until the heir is 21. -/
def untilTwentyOne : Norm Origin Nat :=
  { source := src "čl. 19 st. 4"
    scope := MinorHeir
    deontic := .duty fun o years => ∀ a, o = .inherited (some a) → 21 ≤ a + years }

/-- čl. 39 st. 9 (quoted above): every weapon handed in or seized, so every case of this type. Compliant: at most five years. -/
def atMostFive : Norm Origin Nat :=
  { source := src "čl. 39 st. 9"
    scope := fun _ => True
    deontic := .duty fun _ years => years ≤ 5 }

/-- The owner dies when the heir is 12. -/
def child : Origin := .inherited (some 12)

theorem child_minor : MinorHeir child := ⟨12, rfl, by decide⟩

theorem seized_not_minor : ¬ MinorHeir .seized := by
  intro ⟨_, h, _⟩
  cases h

/-- Read literally side by side the two rules collide for the heir of 12: nine years against five. -/
theorem collide : Collide untilTwentyOne atMostFive child := by
  refine ⟨Norm.applies_of_no_exceptions rfl child_minor, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro years ⟨h, h5⟩
  have h21 : 21 ≤ 12 + years := h 12 rfl
  have h5' : years ≤ 5 := h5
  omega

theorem narrower : MoreSpecific untilTwentyOne atMostFive := ⟨fun _ _ => trivial, .seized, trivial, seized_not_minor⟩

/-- The rule on the minor's weapon is the special one of the same act and prevails. -/
theorem settled : Settled untilTwentyOne atMostFive :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict untilTwentyOne atMostFive :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- For an heir of 16 or 17 both can be kept even side by side. -/
theorem no_collision_from_sixteen (a : Nat) (h : 16 ≤ a) : ¬ Collide untilTwentyOne atMostFive (.inherited (some a)) := by
  intro ⟨_, _, hc⟩
  refine hc 5 ⟨?_, Nat.le_refl 5⟩
  intro b hb
  cases hb
  omega

/-- čl. 39 st. 9 if 'u svim slučajevima predviđenim ovim zakonom' set it above the special cases of the act. -/
def atMostFiveOverriding : Norm Origin Nat := { atMostFive with overrides := fun s => s = untilTwentyOne.source }

/-- The main objection: then the clause and *specialis* point opposite ways and the conflict would be genuine. -/
theorem genuine_if_words_override : GenuineConflict untilTwentyOne atMostFiveOverriding :=
  ⟨child, collide, fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .specialis ⟨rfl, rfl, narrower⟩⟩

/-- One day at the depot, if the five years were a condition of čl. 39 st. 9 and not the length it limits. -/
structure Day where
  origin : Origin
  heirAgeNow : Nat
  yearsKept : Nat

/-- čl. 19 st. 4 day by day: a minor's inherited weapon, the heir not yet 21; the station keeps it (`true`). -/
def keepToday : Norm Day Bool :=
  { source := src "čl. 19 st. 4"
    scope := fun d => MinorHeir d.origin ∧ d.heirAgeNow < 21
    deontic := .duty fun _ c => c = true }

/-- čl. 39 st. 9 day by day: after five years the station keeps it no longer. -/
def disposeToday : Norm Day Bool :=
  { source := src "čl. 39 st. 9"
    scope := fun d => 5 < d.yearsKept
    deontic := .duty fun _ c => c = false }

/-- The second objection: cut up so, the conditions cross and *specialis* is silent. Not taken: čl. 39 st. 9 states one length of keeping ('maksimalno pet godina od dana
predaje') for all such weapons, as čl. 19 st. 4 states another for some of them. -/
theorem genuine_if_read_day_by_day : GenuineConflict keepToday disposeToday := by
  refine ⟨⟨child, 18, 6⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨child_minor, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · show (18 : Nat) < 21
    decide
  · show (5 : Nat) < 6
    decide
  · intro c ⟨h1, h2⟩
    have h1' : c = true := h1
    have h2' : c = false := h2
    rw [h1'] at h2'
    exact Bool.noConfusion h2'
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨child, 12, 0⟩) ⟨child_minor, by show (12 : Nat) < 21; decide⟩ (by show ¬ (5 : Nat) < 0; decide))
      (not_moreSpecific_of (t := ⟨.seized, 0, 6⟩) (by show (5 : Nat) < 6; decide) (fun h => seized_not_minor h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2789
