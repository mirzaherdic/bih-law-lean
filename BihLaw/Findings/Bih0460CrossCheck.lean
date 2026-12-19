import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0460, cross-check (MH-617)

Second formalization, written without reading `BihLaw.Findings.Bih0460` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26), which
governs health care "na području Županije Posavske" (čl. 1); paragraphs cited by position. "ministar" is defined
in čl. 23 st. 4 (7/26): "ministra zdravstva i socijalne politike Županije (u daljnjem tekstu: ministar)".

* čl. 44 st. 2: "Upravno vijeće dužno je razriješiti ravnatelja i prije isteka mandata za koji je imenovan:
  - ako ravnatelj to osobno zahtijeva; …" (five grounds).
* čl. 44 st. 3, as amended by 7/26 čl. 17: "Ako Upravno vijeće ne razriješi ravnatelja, iz razloga propisanih u
  stavku 2. ovoga članka, u roku od 30 dana od dana saznanja za neki od ovih razloga odluku o razrješenju
  ravnatelja donosi Vlada Županije Posavske, odnosno Gradsko vijeće ili, Općinsko vijeće, na prijedlog ministra."

*Reading.* 'odnosno' distributes the three bodies over the founders, as in čl. 34 (the founder of the Županija's
institutions is its legislature, of the city's the Gradsko vijeće, of a municipality's the Općinsko vijeće) and
čl. 40 st. 3 (the board members of an institution "u nadležnosti Županije, Grada, odnosno Općine" are appointed by
"Vlada Županije, Gradsko vijeće, odnosno Općinsko vijeće"): for an institution of the Županija the decision is the
Government's. The paragraph names no body for an institution of another founder (the Federation, a private
person), so the norm is restricted to the three public founders. The minister only proposes. The duty modelled:
the dismissal is decided by the founder's body. Leaving out the requirement of the minister's proposal makes the
cantonal duty easier to meet, so it cannot create the conflict.

**Federal law.** Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), which governs health
care "na teritoriji Federacije Bosne i Hercegovine" (čl. 1), čl. 69:

* st. 2: "Upravni odbor je dužan razriješiti direktora i prije isteka mandata za koji je imenovan ako:
  • direktor to lično zahtijeva; …" (eight grounds).
* st. 3: "Ako upravni odbor ne razriješi direktora iz razloga propisanih u stavu 2. ovoga člana u roku od 30 dana
  od dana saznanja za neki od razloga, rješenje o razrješenju direktora donosi nadležni ministar zdravstva."
* st. 4: "Protiv rješenja iz stava 3. ovog člana nije dopuštena žalba, ali se može pokrenuti upravni spor."

*Reading.* Every health institution in the Federation (čl. 53 st. 1). Which minister is "nadležni" (the
cantonal one for a cantonal institution, by analogy with čl. 57 st. 3 and čl. 66 st. 4, or the federal one) the
article does not say; the duty modelled allows either, which only makes the federal duty easier to meet. In
both readings the decision is a minister's rješenje, not a decision of a government or an assembly.

**Grounds.** The two lists differ (FBiH adds the programme, an unjustified loss and an inspection finding; other
grounds are worded differently, e.g. FBiH "neopravdano ne izvršava odluke"). They are not identified here; only
the first ground, the director's own request, is common word for word ("ako ravnatelj to osobno zahtijeva" /
"direktor to lično zahtijeva"), and the witness uses it.

**Witness.** The director of a health institution founded by Županija Posavska (on its territory, so also on
federal territory) asks to be dismissed; the board (Upravno vijeće / upravni odbor: the managing body, čl. 40
st. 1 ZP, čl. 66 st. 2 FBiH) does not dismiss within 30 days of learning of it. Under the cantonal law the
Government of the Županija must decide the dismissal; under the federal law a minister of health must.

**Priority.** Two legal orders (canton and Federation) of the same rank: specialis, posterior and an `overrides`
clause do not reach across them, and neither text yields (čl. 44 has no 'sukladno zakonu' or similar clause):
genuine.
-/

namespace BihLaw.Findings.Bih0460CrossCheck

open BihLaw

/-- Who founded the health institution (ZP čl. 33-34). -/
inductive Founder where
  | zupanija
  | grad
  | opcina
  | federation
  | privatePerson
  deriving Repr, DecidableEq

/-- The ground for early dismissal. Only the ground both lists word alike is singled out; the others of each list
are kept apart. -/
inductive Ground where
  /-- ZP čl. 44 st. 2 al. 1 "ako ravnatelj to osobno zahtijeva"; FBiH čl. 69 st. 2 al. 1 "direktor to lično
  zahtijeva" -/
  | ownRequest
  /-- one of the other four grounds of ZP čl. 44 st. 2 -/
  | otherCantonal
  /-- one of the other seven grounds of FBiH čl. 69 st. 2 -/
  | otherFederal
  /-- no ground of either list -/
  | none
  deriving Repr, DecidableEq

structure Situation where
  /-- the health institution is on the territory of Županija Posavska (so also of the Federation) -/
  institutionInPosavina : Bool
  founder : Founder
  ground : Ground
  /-- the board did not dismiss the director within 30 days of learning of the ground -/
  boardFailedWithin30Days : Bool
  deriving Repr, DecidableEq

/-- The body that decides the director's dismissal. -/
inductive Body where
  | vladaZupanije
  | gradskoVijece
  | opcinskoVijece
  | cantonalMinister
  | federalMinister
  | board
  deriving Repr, DecidableEq

abbrev Conduct := Body

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- The founder's body named by ZP čl. 44 st. 3, if any. -/
def foundersBody : Founder → Option Body
  | .zupanija => some .vladaZupanije
  | .grad => some .gradskoVijece
  | .opcina => some .opcinskoVijece
  | _ => none

/-- The grounds of ZP čl. 44 st. 2. -/
def cantonalGround : Ground → Bool
  | .ownRequest | .otherCantonal => true
  | _ => false

/-- The grounds of FBiH čl. 69 st. 2. -/
def federalGround : Ground → Bool
  | .ownRequest | .otherFederal => true
  | _ => false

/-- ZP čl. 44 st. 3 (7/26): "Ako Upravno vijeće ne razriješi ravnatelja, iz razloga propisanih u stavku 2. ovoga
članka, u roku od 30 dana od dana saznanja za neki od ovih razloga odluku o razrješenju ravnatelja donosi Vlada
Županije Posavske, odnosno Gradsko vijeće ili, Općinsko vijeće, na prijedlog ministra." Conditions: an institution
in the Županija founded by the Županija, the city or a municipality; a ground of st. 2; the board's failure within
30 days. Duty: the founder's body decides. -/
def cantonalDuty : Norm Situation Conduct :=
  { source := zp "čl. 44 st. 3",
    scope := fun s => s.institutionInPosavina = true ∧ (foundersBody s.founder).isSome = true ∧
      cantonalGround s.ground = true ∧ s.boardFailedWithin30Days = true,
    deontic := .duty fun s c => foundersBody s.founder = some c }

/-- FBiH čl. 69 st. 3: "Ako upravni odbor ne razriješi direktora iz razloga propisanih u stavu 2. ovoga člana u
roku od 30 dana od dana saznanja za neki od razloga, rješenje o razrješenju direktora donosi nadležni ministar
zdravstva." Conditions: a health institution in the Federation (the witness's institution is in Posavina); a
ground of st. 2; the board's failure within 30 days. Duty: a minister of health decides (the cantonal or the
federal one, whichever is "nadležni"). -/
def federalDuty : Norm Situation Conduct :=
  { source := fbih "čl. 69 st. 3",
    scope := fun s => s.institutionInPosavina = true ∧ federalGround s.ground = true ∧
      s.boardFailedWithin30Days = true,
    deontic := .duty fun _ c => c = .cantonalMinister ∨ c = .federalMinister }

/-- An institution of the Županija whose director asked to be dismissed; the board did not act within 30 days. -/
def witness : Situation :=
  { institutionInPosavina := true, founder := .zupanija, ground := .ownRequest, boardFailedWithin30Days := true }

theorem cantonal_applies : cantonalDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem federal_applies : federalDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- The Government of the Županija is not a minister: no deciding body meets both duties. -/
theorem clash : Deontic.Clash cantonalDuty.deontic federalDuty.deontic witness := by
  intro c ⟨hc, hf⟩
  have hc' : Body.vladaZupanije = c := Option.some.inj hc
  subst hc'
  rcases hf with h | h <;> cases h

/-- Two legal orders, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled cantonalDuty federalDuty ∧ ¬ Settled federalDuty cantonalDuty :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The director of a health institution of Županija Posavska asks to be dismissed and the board does not act
within 30 days: the cantonal law has the Government of the Županija decide the dismissal (čl. 44 st. 3), the
federal law the competent minister of health by rješenje (čl. 69 st. 3). Canton and Federation, neither
yielding: genuine. -/
theorem conflict : GenuineConflict cantonalDuty federalDuty :=
  ⟨witness, ⟨cantonal_applies, federal_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- A city's institution collides too: the Gradsko vijeće is not a minister. -/
theorem collide_city : Collide cantonalDuty federalDuty { witness with founder := .grad } := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨hc, hf⟩
  have hc' : Body.gradskoVijece = c := Option.some.inj hc
  subst hc'
  rcases hf with h | h <;> cases h

/-- While the board still has time (or acts), neither paragraph governs: no collision. -/
theorem no_collision_board_in_time :
    ¬ Collide cantonalDuty federalDuty { witness with boardFailedWithin30Days := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact absurd h.2.2.2 (by decide)

/-- An institution the Federation founded: the cantonal paragraph names no body for it, so it does not govern. -/
theorem no_collision_federal_founder :
    ¬ Collide cantonalDuty federalDuty { witness with founder := .federation } := by
  intro ⟨⟨h, _⟩, _⟩
  exact absurd h.2.1 (by decide)

end BihLaw.Findings.Bih0460CrossCheck
