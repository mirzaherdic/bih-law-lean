import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3655: goods sold with a label that names another firm as their maker, to deceive buyers: up to one year (Brčko Krivični zakon čl. 258) vs up to three years and a fine (čl. 259 st. 1)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2653.

The law: 'Ko se u cilju obmane kupca ili korisnika usluga posluži tuđom firmom, žigom, zaštitnim znakom ili posebnom oznakom robe ili unese pojedina obilježja tuđe oznake u
svoju firmu, žig, zaštitni znak ili posebnu oznaku robe, kaznit će se kaznom zatvora do jedne godine.' (čl. 258). 'Ko s ciljem obmane kupaca stavi u promet proizvode s
oznakom u koju su uneseni podaci koji ne odgovaraju sadržaju, vrsti, porijeklu ili kvalitetu proizvoda, ili stavi u promet proizvode koji po svojoj težini ili kvalitetu ne
odgovaraju onome što se redovno pretpostavlja kod takvih proizvoda, ili stavi u promet proizvode bez oznake o sadržaju, vrsti, porijeklu ili kvalitetu proizvoda kad je
takva oznaka propisana, kaznit će se kaznom zatvora do tri godine i novčanom kaznom.' (čl. 259 st. 1).

Modelling choices.
* Does 'porijeklo' cover the maker, or only the place? The act does not define it. The finding does not rest on it: the label of the witness names another's firm with its
  seat, so it is false as to both. `mislabelled` takes the narrow reading (place only); on the wide one a false maker is enough: `conflict_if_maker_is_origin`.
* Is čl. 258 special for goods? No: 'posluži' takes in another's name on a shop or in an advertisement, where no labelled product is put on the market. Čl. 259 takes in
  false data without another's sign.
* Čl. 259 lays down prison and a fine together (čl. 41 st. 3, 4: the fine as the accessory punishment). Čl. 258 names no fine, but čl. 41 st. 5 lets the court add one
  where the offence was done for greed. So the clash is not rested on the fine: it is the term of prison above the ceiling of čl. 258.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling. Prison lasts from 30 days, written as one month, to
  20 years (čl. 43 st. 1); terms counted in days are not modelled.
* One offence described twice, or two (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act")? The same trader uses the same label on the same
  goods with the aim both articles name, to deceive the buyers. Only čl. 258 adds something, the owner of the sign ('tuđom'); čl. 259 names no harm in this act that
  čl. 258 leaves out. So it is read as one. Whoever takes čl. 258 to protect the owner and čl. 259 the buyers has two offences and no collision:
  `no_collision_if_two`. This is the main doubt.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence; the conditions cross, so specialis does not
  order them either.
-/

namespace BihLaw.Findings.Bih3655

/-- Conduct: the punishment determined for the act, prison in months and whether a fine is added. -/
structure Punishment where
  prison : Nat
  fine : Bool
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora do tri godine i novčanom kaznom' (čl. 259 st. 1). -/
def upToThreeYearsAndFine (p : Punishment) : Prop := 1 ≤ p.prison ∧ p.prison ≤ 36 ∧ p.fine = true

/-- 'Kaznom zatvora do jedne godine' (čl. 258); an added fine (čl. 41 st. 5) is not held against the court. -/
def upToOneYear (p : Punishment) : Prop := 1 ≤ p.prison ∧ p.prison ≤ 12

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- One act of a trader. -/
structure Case where
  /-- The trader uses another's firm name, mark, trade mark or special sign for goods, or takes features of it into their own (čl. 258). -/
  anothersSign : Bool
  /-- The aim is to deceive buyers (čl. 258, 259). -/
  aimBuyers : Bool
  /-- The aim is to deceive users of services (čl. 258). -/
  aimServiceUsers : Bool
  /-- Products are put on the market (čl. 259). -/
  marketsProducts : Bool
  /-- The label's data are false as to the place the product comes from. -/
  falsePlace : Bool
  /-- The label's data are false as to who made the product. -/
  falseMaker : Bool
  /-- The label's data are false as to content, kind or quality. -/
  falseContentKindQuality : Bool
  /-- The weight or quality is not what is usually assumed of such products (čl. 259, second form). -/
  belowUsual : Bool
  /-- A prescribed label is missing (čl. 259, third form). -/
  missingLabel : Bool
  deriving Repr

/-- The act of čl. 259 st. 1, with 'porijeklo' read as `origin`. -/
def Deceives (origin : Case → Prop) (s : Case) : Prop :=
  s.aimBuyers = true ∧ s.marketsProducts = true ∧
    ((origin s ∨ s.falseContentKindQuality = true) ∨ s.belowUsual = true ∨ s.missingLabel = true)

/-- Čl. 259 st. 1, quoted above; 'porijeklo' is the place only. The court may impose any punishment of the band. -/
def mislabelled : Norm Case Punishment :=
  { source := kzSource "čl. 259 st. 1"
    scope := Deceives fun s => s.falsePlace = true
    deontic := .permission fun _ p => upToThreeYearsAndFine p }

/-- Čl. 258, quoted above. The court must stay within the band. -/
def anothersBrand : Norm Case Punishment :=
  { source := kzSource "čl. 258"
    scope := fun s => s.anothersSign = true ∧ (s.aimBuyers = true ∨ s.aimServiceUsers = true)
    deontic := .duty fun _ p => upToOneYear p }

/-- Witness: shoes made elsewhere, sold with a label that names a known maker, with its seat in another town, as their producer. -/
def witness : Case :=
  { anothersSign := true, aimBuyers := true, aimServiceUsers := false, marketsProducts := true, falsePlace := true, falseMaker := true,
    falseContentKindQuality := false, belowUsual := false, missingLabel := false }

/-- The trader's own brand with a false country of production: čl. 259 only. -/
def ownBrand : Case := { witness with anothersSign := false, falseMaker := false }

/-- Another's firm name over the shop, to draw in buyers; the goods bear true labels: čl. 258 only. -/
def shopSign : Case := { witness with falsePlace := false, falseMaker := false }

theorem collide : Collide mislabelled anothersBrand witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    ⟨24, true⟩, ⟨by decide, by decide, rfl⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: to deceive buyers a trader sells shoes with a label that names a known firm and its seat as their maker; another made them, elsewhere.
The trader uses another's firm name (čl. 258) and puts on the market products whose label has false data on their origin, as to place and maker (čl. 259 st. 1). Two
years of prison and a fine are within the band of čl. 259; the term is above that of čl. 258, which ends at one year. One act, no clause on priority, and each
article has cases the other lacks. -/
theorem conflict : GenuineConflict mislabelled anothersBrand :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ownBrand) ⟨rfl, rfl, Or.inl (Or.inl rfl)⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := shopSign) ⟨rfl, Or.inl rfl⟩ (by
        intro h
        rcases h.2.2 with (h | h) | h | h <;> exact Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 259 st. 1 with 'porijeklo' read as the place or the maker. -/
def mislabelledWide : Norm Case Punishment :=
  { mislabelled with scope := Deceives fun s => s.falsePlace = true ∨ s.falseMaker = true }

/-- Another's mark on goods, nothing said of the place. -/
def markOnly : Case := { witness with falsePlace := false }

/-- On the wide reading another's mark on the goods is enough. -/
theorem conflict_if_maker_is_origin : GenuineConflict mislabelledWide anothersBrand :=
  ⟨markOnly,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl (Or.inl (Or.inr rfl))⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      ⟨24, true⟩, ⟨by decide, by decide, rfl⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ownBrand) ⟨rfl, rfl, Or.inl (Or.inl (Or.inl rfl))⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := shopSign) ⟨rfl, Or.inl rfl⟩ (by
        intro h
        rcases h.2.2 with ((h | h) | h) | h | h <;> exact Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the narrow reading another's mark alone falls under čl. 258 only. -/
theorem mark_only_outside_259 : ¬ mislabelled.applies markOnly := by
  intro h
  rcases h.1.2.2 with (h | h) | h | h <;> exact Bool.noConfusion h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 259 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 259 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := mislabelled.source
    scope := mislabelled.scope
    exceptions := mislabelled.exceptions
    deontic := .permission fun _ f => f.first = true ∧ upToThreeYearsAndFine f.punishment }

/-- The band of čl. 258, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := anothersBrand.source
    scope := anothersBrand.scope
    exceptions := anothersBrand.exceptions
    deontic := .duty fun _ f => f.first = false → upToOneYear f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3655
