import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2256: pollution by waste, with a death: a fine or up to three years (čl. 305) vs one to twelve years (čl. 303 st. 5). Rejected: čl. 305 is special

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1623.

The law: 'Ko protivno propisima odbacuje, odlaže, skuplja, skladišti, obrađuje i prevozi otpad ili uopće njime postupa na način kojim se ugrožava kakvoća zraka, tla, vode, …
na širem području i u mjeri koja može pogoršati uvjete života ljudi ili životinja ili ugroziti opstanak šuma, bilja ili drugog raslinja, kaznit će se novčanom kaznom ili kaznom
zatvora do tri godine.' (čl. 305 st. 1); 'Kaznom iz stava 1. ovog člana kaznit će se ko odbacuje, odlaže, skuplja, obrađuje i prevozi otpad ili uopće s njim postupa na način kojim
se ugrožava kakvoća zraka, tla, vode, … i time izazove opasnost za život ili zdravlje ljudi ili životinja …' (st. 2). 'Ko kršenjem propisa onečisti zrak, tlo, … ili na drugi način
ugrozi čistoću, kakvoću zraka, tla, vode, … na širem području i u mjeri koja može pogoršati uvjete života …' three months to five years (čl. 303 st. 1); the same penalty for who
'onečisti zrak, tlo, … ili na drugi način ugrozi čistoću i kakvoću zraka, tla, vode, … i time izazove opasnost za život ili zdravlje ljudi ili životinja …' (st. 2). 'Ako je krivičnim
djelom iz st. 1. i 2. ovog člana neka osoba teško tjelesno ozlijeđena ili je prouzrokovana imovinska šteta velikih razmjera …' one to ten years (st. 4); 'Ako je krivičnim djelom
iz st. 1. i 2. ovog člana prouzrokovana smrt jedne ili više osoba, učinitelj će se kazniti kaznom zatvora od jedne do dvanaest godina.' (st. 5).

Modelling choices.
* Paragraph by paragraph čl. 305 st. 1 and 2 are čl. 303 st. 1 and 2 with one element more, the waste. Waste is one means of polluting or endangering air, soil and water.
* St. 4 and 5 of čl. 303 are no offences of their own: they grade 'krivično djelo iz st. 1. i 2. ovog člana' by its result. So čl. 303 is one rule whose band depends on the result,
  and čl. 305, strictly narrower, displaces it whatever the result. This is the reading of BIH-2261 (čl. 392 against čl. 383 st. 1 to 3), with the same words. BIH-2236 differs:
  čl. 179 st. 2 names the fact ('protupravno lišenje slobode'), not the offence of its st. 1.
* The death does not go unpunished: čl. 305 leaves it out, so it is killing by negligence (čl. 168: 'Ko prouzroči smrt drugog iz nehata, kaznit će se kaznom zatvora od šest mjeseci
  do pet godina') beside čl. 305, each with its own sentence (čl. 54 st. 1). That this is milder than st. 5 for other pollution is a matter for the legislator.
* Not taken: st. 5 compared alone, as if it did not build on st. 1 and 2. Then the conditions would cross: `conflict_if_st5_alone`.
* Mitigation (čl. 50, 51) is left out: the result does not depend on it.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će
  učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission
  to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 216 st. 2, 227, 270 and
  315 do).
-/

namespace BihLaw.Findings.Bih2256

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- What came of the act (čl. 303 st. 4, 5). -/
inductive Outcome where
  | none
  /-- Grave injury, or property damage of large extent. -/
  | grave
  | death
  deriving DecidableEq, Repr

/-- An intentional act that harms the environment. -/
structure Case where
  /-- The act is the discarding, depositing or other handling of waste (čl. 305). -/
  waste : Bool
  /-- Air, soil or water is polluted, or its purity and quality are endangered (both articles). -/
  mediumEndangered : Bool
  /-- Against regulations, over a wider area and to the extent named in st. 1 of both articles. -/
  unlawfulAndWide : Bool
  /-- Danger to the life or health of people or animals, or destruction or considerable damage of plants over a wider area (st. 2 of both articles). -/
  dangerCaused : Bool
  outcome : Outcome
  deriving DecidableEq, Repr

/-- The offence of čl. 303 st. 1 or of st. 2. -/
def Pollution (s : Case) : Prop := s.mediumEndangered = true ∧ (s.unlawfulAndWide = true ∨ s.dangerCaused = true)

/-- Čl. 305 st. 1 and 2, quoted above: the same by handling waste. The court may impose a fine or up to three years. -/
def waste305 : Norm Case Punishment :=
  { source := kzSource "čl. 305 st. 1, 2"
    scope := fun s => s.waste = true ∧ Pollution s
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- The band of čl. 303 by the result: st. 1 and 2, st. 4, st. 5. -/
def band303 : Outcome → Punishment → Prop
  | .none => prisonFromTo 3 60
  | .grave => prisonFromTo 12 120
  | .death => prisonFromTo 12 144

/-- Čl. 303 st. 1, 2, 4 and 5, quoted above. The court must stay within the band for the result. -/
def pollution303 : Norm Case Punishment :=
  { source := kzSource "čl. 303 st. 1, 2, 4, 5"
    scope := Pollution
    deontic := .duty fun s p => band303 s.outcome p }

/-- Witness: someone dumps poisonous waste into a stream people drink from, and one of them dies. -/
def witness : Case := { waste := true, mediumEndangered := true, unlawfulAndWide := false, dangerCaused := true, outcome := .death }

/-- The stream is poisoned by a chemical that is no waste: čl. 303 only. -/
def noWaste : Case := { witness with waste := false }

/-- The same dumping, and nobody dies. -/
def noDeath : Case := { witness with outcome := .none }

/-- The bands do collide for the witness: a fine is allowed by čl. 305 and forbidden by čl. 303 st. 5. -/
theorem collide : Collide waste305 pollution303 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, .fine, trivial, fun h => h⟩

/-- Every case of čl. 305 is a case of čl. 303, and pollution by other means falls under čl. 303 alone: čl. 305 is the special rule and prevails. -/
theorem settled : Settled waste305 pollution303 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, noWaste, ⟨rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict waste305 pollution303 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## The reading not taken -/

/-- Čl. 303 st. 5 as a rule of its own, apart from the offence it grades. -/
def death303Alone : Norm Case Punishment :=
  { source := kzSource "čl. 303 st. 5"
    scope := fun s => Pollution s ∧ s.outcome = .death
    deontic := .duty fun _ p => prisonFromTo 12 144 p }

/-- Then the conditions would cross (waste and no death; a death and no waste) and nothing would order the bands. -/
theorem conflict_if_st5_alone : GenuineConflict waste305 death303Alone :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inr rfl⟩, rfl⟩, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noDeath) ⟨rfl, rfl, Or.inr rfl⟩ (fun h => Outcome.noConfusion h.2))
      (not_moreSpecific_of (t := noWaste) ⟨⟨rfl, Or.inr rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `waste305`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `waste305`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := waste305.source
    scope := waste305.scope
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- `pollution303`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := pollution303.source
    scope := pollution303.scope
    deontic := .duty fun s f => f.first = false → band303 s.outcome f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2256
