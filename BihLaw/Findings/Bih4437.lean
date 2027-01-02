import BihLaw.Findings.Bih4435

/-!
# BIH-4437: the father's claim to the aid in Kanton 10 when the mother cannot care for the child

Acts, abbreviations and the reading that the monthly aid of OD is the federal one: `BihLaw/Findings/Bih4435.lean`.

* FF čl. 17 st. 2: 'Izuzetno od stava (1) ovoga člana, u slučaju da majka nije živa ili da je spriječena neposredno brinuti o djetetu ili da je napustila
  dijete, ovo pravo može ostvariti i otac djeteta pod uslovima propisanim ovim zakonom.' The conditions are those of čl. 9 st. 1 and čl. 18 ('Korisnik prava
  … iz člana 17.'), so the father is himself unemployed; čl. 20 st. 1: the right 'će se priznati'.
* OD čl. 3 st. 3: 'Otac djeteta može ostvariti pravo na pomoći iz ove Odluke ako ispunjava uvjete iz stavka (1) točke a) i b[)] ovoga članka bez obzira na
  uposlenost oca, samo u slijedećim slučajevima: a) smrti majke djeteta, ili b) ako majka napusti dijete.'

**'Spriječena'.** The model has one case that is plain on any reading, a mother who lies unconscious in hospital. Whether lesser reasons prevent her is for the
body; they are left out (`Mother.otherReason`) and nothing is claimed about them.

**OD čl. 6 st. 4 f** has a father enclose 'izvod iz matične knjige umrlih za majku, odnosno dokaz da[j]e majka napustila dijete ili se iz opravdanih razloga ne
može brinuti o djetetu'. So the list of documents knows the third case. It may show that the case was meant to be covered; then nothing collides
(`no_collision_if_documents_extend`). That reading is not taken: čl. 3 st. 3 lists the cases with 'samo', and a list of enclosures gives no right. No clause
decides it.
-/

namespace BihLaw.Findings.Bih4437

open BihLaw Bih4435

/-- Why the mother does not care for the child. -/
inductive Mother where
  | cares
  | dead
  | leftChild
  /-- In hospital, unconscious since the birth: 'spriječena neposredno brinuti o djetetu'. -/
  | unconscious
  /-- Another reason, which the body would have to weigh. -/
  | otherReason
  deriving DecidableEq

/-- A father who claims the monthly aid for his child in its first year. -/
structure FatherClaim where
  mother : Mother
  /-- He is a citizen of BiH. -/
  citizen : Bool
  /-- His residence is in the canton, and so in the Federation. -/
  resident : Bool
  /-- Full months of his unbroken residence in the canton before the claim. -/
  months : Nat
  /-- He is not employed and FF čl. 18 is met for him (registered, in schooling, or not recorded as employed). -/
  unemployed : Bool
  /-- A ground of FF čl. 21, OD čl. 8. -/
  rightEnded : Bool

/-- FF čl. 17 st. 2 with čl. 9 st. 1, 18 and 20 st. 1 (quoted above), without the cases of `otherReason`. -/
def fathersRight : Norm FatherClaim Ruling :=
  { source := federal "čl. 17 st. 2"
    enacted := 20220709
    scope := fun s => (s.mother = .dead ∨ s.mother = .unconscious ∨ s.mother = .leftChild) ∧ s.citizen = true ∧ s.resident = true ∧
      s.unemployed = true ∧ s.rightEnded = false
    deontic := .duty fun _ r => r.federalAid = true }

/-- OD čl. 3 st. 3 (quoted above): the aid to a father only in the cases `listed`, and if he meets items a and b of st. 1. -/
def fathersCasesWith (listed : Mother → Prop) (governed : Ruling → Prop) : Norm FatherClaim Ruling :=
  { source := cantonal "čl. 3 st. 3"
    enacted := 20230802
    scope := fun _ => True
    deontic := .duty fun s r => governed r → listed s.mother ∧ s.citizen = true ∧ 36 ≤ s.months }

/-- The two cases of OD čl. 3 st. 3. -/
def listedCases (m : Mother) : Prop := m = .dead ∨ m = .leftChild

def fathersCases : Norm FatherClaim Ruling := fathersCasesWith listedCases fun r => r.federalAid = true

/-- An unemployed father, a citizen who has lived in Livno for ten years; the mother has been unconscious in hospital since the birth. -/
def witness : FatherClaim :=
  { mother := .unconscious, citizen := true, resident := true, months := 120, unemployed := true, rightEnded := false }

/-- The federal law has the father's right recognised, as the mother is prevented from caring for the child. The decision has it refused: she neither died
nor left the child. He meets every other condition of both. -/
theorem conflict : GenuineConflict fathersRight fathersCases :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inl rfl), rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h1, h2⟩ => by have := (h2 h1).1; simp [listedCases, witness] at this⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If OD čl. 6 st. 4 f added the case of a mother who cannot care for the child, a father with three years of residence would have the aid in both acts. -/
theorem no_collision_if_documents_extend (s : FatherClaim) (hm : 36 ≤ s.months) :
    ¬ Collide fathersRight
      (fathersCasesWith (fun m => listedCases m ∨ m = .unconscious) fun r => r.federalAid = true) s := by
  intro ⟨ha, _, h⟩
  refine h { federalAid := true, additional := false } ⟨rfl, fun _ => ⟨?_, ha.1.2.1, hm⟩⟩
  rcases ha.1.1 with h | h | h
  · exact Or.inl (Or.inl h)
  · exact Or.inr h
  · exact Or.inl (Or.inr h)

/-- If OD čl. 3 governed only a further right of the canton, nothing would collide (as in BIH-4435). -/
theorem no_collision_if_additional (s : FatherClaim) :
    ¬ Collide fathersRight (fathersCasesWith listedCases fun r => r.additional = true) s :=
  fun ⟨_, _, h⟩ => h { federalAid := true, additional := false } ⟨rfl, fun h => absurd h Bool.false_ne_true⟩

/-- In the two cases of the decision nothing collides for a father with three years of residence. -/
theorem no_collision_in_listed_cases (s : FatherClaim) (hl : listedCases s.mother) (hm : 36 ≤ s.months) :
    ¬ Collide fathersRight fathersCases s :=
  fun ⟨ha, _, h⟩ => h { federalAid := true, additional := false } ⟨rfl, fun _ => ⟨hl, ha.1.2.1, hm⟩⟩

end BihLaw.Findings.Bih4437
