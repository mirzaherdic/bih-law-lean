import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2740: handling waste without a permit: prison of three months to three years, for toxic waste one to five (waste law čl. 52) vs a fine or up to three years (criminal code čl. 305). Rejected: the criminal code is the later law

**ZUO**: Zakon o upravljanju otpadom (Službene novine Federacije BiH 33/03, 72/09, 92/17, 72/24). **KZ**: Krivični zakon Federacije Bosne i Hercegovine (36/03 with every
amending act to 58/25 applied in corpus/). Neither has an official consolidated text. Formalized in MH-2679.

The law: 'Ko prikuplja, tretira, pohranjuje, prevozi i odlaže otpad bez dozvole i time izazove opasnost po život i zdravlje ljudi, ili zagađenje zraka, vode ili zemlje, ili rizik za
biljni i životinjski svijet čini krivično djelo, i kaznit će se zatvorom od tri mjeseca do tri godine.' (ZUO čl. 52 st. 1); 'Ko odlaže eksploziv, zapaljivi, toksični ili zarazni otpad
bez odobrenja i tim izazove …' the same consequences, '… zatvorom od jedne do pet godina.' (st. 2). 'Ko protivno propisima odbacuje, odlaže, skuplja, skladišti, obrađuje i prevozi
otpad ili uopće njime postupa na način kojim se ugrožava kakvoća zraka, tla, vode, … na širem području i u mjeri koja može pogoršati uvjete života ljudi ili životinja ili ugroziti
opstanak šuma, bilja ili drugog raslinja, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (KZ čl. 305 st. 1); 'Kaznom iz stava 1. ovog člana kaznit će se ko … uopće s njim
postupa na način kojim se ugrožava kakvoća zraka, tla, vode, … i time izazove opasnost za život ili zdravlje ljudi ili životinja ili prouzrokuje i uništenje ili znatno oštećenje šuma,
bilja ili drugog raslinja na širem području.' (st. 2).

Modelling choices.
* Intentional acts only. For negligence both laws have the same band (ZUO čl. 52 st. 3, KZ čl. 305 st. 3).
* The conditions cross. ZUO asks for the missing permit, KZ st. 2 does not. KZ asks in both paragraphs that the quality of air, soil or water is endangered; ZUO is content with a danger
  to people (needles or flammable waste left where children play). KZ st. 1 asks for a wider area; ZUO is content with any pollution. The kind of waste in ZUO st. 2 changes nothing here.
  The consequences are alternatives and different facts, so they are also compared one by one (`people_limb_crosses`, `pollution_limb_crosses`): the result is the same.
* *Posterior*: ZUO was published on 19 July 2003 and entered into force 'osmog dana od dana objavljivanja' (čl. 60), on 27 July 2003; KZ 'stupa na snagu 1. augusta 2003. godine' (čl. 421).
  No amendment touched čl. 52 or čl. 305, so both keep these dates. The KZ is later also by publication (29 July 2003). A few days are enough for the rule.
* No clause orders the two. KZ čl. 2 st. 1 ('Krivično zakonodavstvo u Federaciji sačinjavaju krivičnopravne odredbe sadržane u ovom zakonu, drugim zakonima Federacije i zakonima kantona')
  says what criminal legislation is, not that the code gives way; this is an inference, and `conflict_if_code_yields` is the other reading. KZ čl. 419 repeals only the code of 1998.
  ZUO čl. 59 ends 'posebnih zakona koji uređuju pitanja upravljanja otpadom' as of its own entry into force and does not reach the later code.
* The milder law (KZ čl. 5 st. 2) is for a law changed after the offence. For an act after 1 August 2003 both laws were in force all along, so it decides nothing. KZ čl. 57 st. 2 counts a
  punishment for a misdemeanour and does not concern two criminal offences.
* Conduct: the punishment determined for the act; one band is the permission to choose within it, the other the duty to stay within it (KZ čl. 49 st. 1, which čl. 14 st. 1 extends to the
  offences of every law in the Federation), as in BIH-2256. The general minimum of 30 days (čl. 43 st. 1) is written as one month. No witness has mitigating circumstances (čl. 50, 51).
* One offence described twice (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same act, waste and harm. Were they two (čl. 54 st. 1), nothing would collide: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih2740

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- Prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

/-- An intentional handling of waste (collecting, treating, storing, carrying, depositing). -/
structure Case where
  /-- Waste the ZUO covers: not radioactive waste, gases released into the air or waste water (ZUO čl. 1 st. 3). -/
  covered : Bool
  /-- A permit is needed (ZUO čl. 12 st. 1, 3, 4) and there is none. -/
  noPermit : Bool
  /-- The act is depositing ('odlaže'). -/
  deposits : Bool
  /-- Explosive, flammable, toxic or infectious waste (ZUO čl. 52 st. 2). -/
  hazardous : Bool
  /-- Danger to the life and health of people. -/
  peopleEndangered : Bool
  /-- Air, water or soil is polluted. -/
  polluted : Bool
  /-- Risk to plants and animals (ZUO). -/
  natureRisk : Bool
  /-- The quality of air, soil or water is endangered, though not polluted (KZ). -/
  qualityEndangered : Bool
  /-- Contrary to regulations, over a wider area and to the extent named in KZ čl. 305 st. 1. -/
  unlawfulAndWide : Bool
  /-- Danger to the life or health of animals, or destruction or considerable damage of plants over a wider area (KZ čl. 305 st. 2). -/
  animalsOrPlantsHarmed : Bool
  deriving DecidableEq, Repr

/-- The consequences of ZUO čl. 52 st. 1 and 2, any one of them. -/
def Consequence52 (s : Case) : Prop := s.peopleEndangered = true ∨ s.polluted = true ∨ s.natureRisk = true

/-- The quality of air, soil or water is endangered; pollution endangers it. -/
def Quality (s : Case) : Prop := s.polluted = true ∨ s.qualityEndangered = true

def zuoSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravljanju otpadom",
    gazette := "Službene novine Federacije BiH 33/03, 72/09, 92/17, 72/24", article }

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- ZUO čl. 52 st. 1, quoted above. The court must stay within three months to three years. Depositing the waste named in st. 2 is left to st. 2. -/
def noPermit52 : Norm Case Punishment :=
  { source := zuoSource "čl. 52 st. 1"
    enacted := 20030727
    scope := fun s => s.covered = true ∧ s.noPermit = true ∧ Consequence52 s
    exceptions := [{ source := zuoSource "čl. 52 st. 2", holds := fun s => s.deposits = true ∧ s.hazardous = true }]
    deontic := .duty fun _ p => prisonFromTo 3 36 p }

/-- ZUO čl. 52 st. 2, quoted above. The court must stay within one to five years. -/
def hazardous52 : Norm Case Punishment :=
  { source := zuoSource "čl. 52 st. 2"
    enacted := 20030727
    scope := fun s => s.covered = true ∧ s.noPermit = true ∧ s.deposits = true ∧ s.hazardous = true ∧ Consequence52 s
    deontic := .duty fun _ p => prisonFromTo 12 60 p }

/-- KZ čl. 305 st. 1 and 2, quoted above. The court may impose a fine or up to three years. -/
def waste305 : Norm Case Punishment :=
  { source := kzSource "čl. 305 st. 1, 2"
    enacted := 20030801
    scope := fun s => Quality s ∧ (s.unlawfulAndWide = true ∨ s.peopleEndangered = true ∨ s.animalsOrPlantsHarmed = true)
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-! ## The bands collide -/

/-- Witness for st. 2: a haulier without a permit dumps toxic sludge by a well field; the drinking water is polluted and people's health endangered. -/
def sludge : Case :=
  { covered := true, noPermit := true, deposits := true, hazardous := true, peopleEndangered := true, polluted := true,
    natureRisk := true, qualityEndangered := true, unlawfulAndWide := false, animalsOrPlantsHarmed := false }

/-- Witness for st. 1: the same with waste that is not of the kinds in st. 2. -/
def ordinary : Case := { sludge with hazardous := false }

/-- A fine is allowed by čl. 305 and forbidden by čl. 52 st. 1. -/
theorem collide_st1 : Collide waste305 noPermit52 ordinary :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inr (Or.inl rfl)⟩,
    ⟨⟨rfl, rfl, Or.inl rfl⟩, by
      intro e he
      cases he with
      | head => exact fun h => Bool.noConfusion h.2
      | tail _ h => cases h⟩,
    .fine, trivial, fun h => h⟩

/-- And by čl. 52 st. 2. -/
theorem collide_st2 : Collide waste305 hazardous52 sludge :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, Or.inr (Or.inl rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, .fine, trivial, fun h => h⟩

/-! ## The later law prevails -/

/-- Infectious or flammable waste left without a permit where children play: people are in danger, air, soil and water are not. Only čl. 52. -/
def playground : Case := { sludge with polluted := false, natureRisk := false, qualityEndangered := false }

/-- The same pollution by someone who has a permit. Only čl. 305. -/
def withPermit : Case := { sludge with noPermit := false }

/-- A later norm of another act of the same order and rank prevails over an earlier one that is not strictly narrower, where no clause speaks. -/
theorem settled_of_later {a b : Norm Case Punishment}
    (hja : a.source.jurisdiction = .fbih) (hjb : b.source.jurisdiction = .fbih) (hrank : a.source.rank = b.source.rank)
    (hact : a.source.act ≠ b.source.act) (h0 : 0 < b.enacted) (hdate : b.enacted < a.enacted) (hspec : ¬ MoreSpecific b a)
    (hya : ¬ a.yields b.source) (hob : ¬ b.overrides a.source) (hout : ¬ b.outranks a.source) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hja.trans hjb.symm, hrank, hact, h0, hdate⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hspec hp.2.2
  | posterior => exact Nat.lt_asymm hdate hp.2.2.2.2
  | express => exact hp.elim hya fun h => hob h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Rank.above_ne h hrank.symm
    · exact Jurisdiction.noConfusion (hjb.symm.trans h)
    · exact hout h

/-- Čl. 52 st. 1 is not the narrower rule, so čl. 305 of the later code prevails over it. -/
theorem settled_st1 : Settled waste305 noPermit52 :=
  settled_of_later rfl rfl rfl (by decide) (by decide) (by decide)
    (not_moreSpecific_of (t := playground) ⟨rfl, rfl, Or.inl rfl⟩ fun h => h.1.elim (fun x => Bool.noConfusion x) (fun x => Bool.noConfusion x))
    (fun h => h) (fun h => h) (fun h => h)

/-- The same for čl. 52 st. 2: the kind of waste does not bring in a danger to air, soil or water. -/
theorem settled_st2 : Settled waste305 hazardous52 :=
  settled_of_later rfl rfl rfl (by decide) (by decide) (by decide)
    (not_moreSpecific_of (t := playground) ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩ fun h => h.1.elim (fun x => Bool.noConfusion x) (fun x => Bool.noConfusion x))
    (fun h => h) (fun h => h) (fun h => h)

/-- So čl. 305 is in no genuine conflict with either paragraph of čl. 52. -/
theorem no_conflict : ¬ GenuineConflict waste305 noPermit52 ∧ ¬ GenuineConflict waste305 hazardous52 :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_st1) h, fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_st2) h⟩

/-- Čl. 305 is not the narrower rule either: only the later date decides. -/
theorem code_not_narrower : ¬ MoreSpecific waste305 noPermit52 ∧ ¬ MoreSpecific waste305 hazardous52 :=
  ⟨not_moreSpecific_of (t := withPermit) ⟨Or.inl rfl, Or.inr (Or.inl rfl)⟩ fun h => Bool.noConfusion h.2.1,
    not_moreSpecific_of (t := withPermit) ⟨Or.inl rfl, Or.inr (Or.inl rfl)⟩ fun h => Bool.noConfusion h.2.1⟩

/-! ## One consequence at a time -/

/-- Čl. 52 st. 2 for the danger to people alone. -/
def peopleLimb52 : Norm Case Punishment :=
  { hazardous52 with
    scope := fun s => s.covered = true ∧ s.noPermit = true ∧ s.deposits = true ∧ s.hazardous = true ∧ s.peopleEndangered = true }

/-- Čl. 52 st. 2 for the pollution alone. -/
def pollutionLimb52 : Norm Case Punishment :=
  { hazardous52 with
    scope := fun s => s.covered = true ∧ s.noPermit = true ∧ s.deposits = true ∧ s.hazardous = true ∧ s.polluted = true }

/-- A small patch of soil is polluted; no people, animals or plants come to harm and no wider area. Only čl. 52. -/
def smallPatch : Case := { sludge with peopleEndangered := false, natureRisk := false }

/-- The danger to people alone still crosses with čl. 305, and the later code prevails. -/
theorem people_limb_crosses : Settled waste305 peopleLimb52 :=
  settled_of_later rfl rfl rfl (by decide) (by decide) (by decide)
    (not_moreSpecific_of (t := playground) ⟨rfl, rfl, rfl, rfl, rfl⟩ fun h => h.1.elim (fun x => Bool.noConfusion x) (fun x => Bool.noConfusion x))
    (fun h => h) (fun h => h) (fun h => h)

/-- So does the pollution alone. -/
theorem pollution_limb_crosses : Settled waste305 pollutionLimb52 :=
  settled_of_later rfl rfl rfl (by decide) (by decide) (by decide)
    (not_moreSpecific_of (t := smallPatch) ⟨rfl, rfl, rfl, rfl, rfl⟩ fun h =>
      h.2.elim (fun x => Bool.noConfusion x) fun h => h.elim (fun x => Bool.noConfusion x) (fun x => Bool.noConfusion x))
    (fun h => h) (fun h => h) (fun h => h)

/-! ## Readings not taken -/

/-- If waste could endanger people only through air, soil or water, that condition would be part of čl. 52 for the danger to people. -/
def peopleThroughMedium52 : Norm Case Punishment :=
  { hazardous52 with
    scope := fun s => s.covered = true ∧ s.noPermit = true ∧ s.deposits = true ∧ s.hazardous = true ∧ s.peopleEndangered = true ∧ Quality s }

/-- Then that part of čl. 52 would be the narrower and earlier rule, čl. 305 the later and wider one, and the conflict genuine. -/
theorem conflict_if_only_through_medium : GenuineConflict waste305 peopleThroughMedium52 := by
  have hu := unsettled_specialis_posterior (a := peopleThroughMedium52) (b := waste305)
    ⟨rfl, rfl, fun _ h => ⟨h.2.2.2.2.2, Or.inr (Or.inl h.2.2.2.2.1)⟩, withPermit, ⟨Or.inl rfl, Or.inr (Or.inl rfl)⟩, fun h => Bool.noConfusion h.2.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  exact ⟨sludge, ⟨collide_st2.1, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩, .fine, trivial, fun h => h⟩, hu.2, hu.1⟩

/-- Čl. 305 if KZ čl. 2 st. 1 were a clause by which the code gives way to the criminal provisions of the waste law. -/
def yielding305 : Norm Case Punishment :=
  { waste305 with yields := fun src => src.act = "Zakon o upravljanju otpadom" }

/-- Then the clause and the later date would point opposite ways, and the conflict would be genuine. -/
theorem conflict_if_code_yields : GenuineConflict yielding305 hazardous52 :=
  ⟨sludge, collide_st2, fun h => h.2 .express (Or.inl rfl),
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-! Were they two offences (čl. 54 st. 1: '… sud će najprije utvrditi kazne za svako od tih krivičnih djela …'). -/

/-- A sentence determined for one of two offences: `code` tells whether it is the one for čl. 305. -/
structure Fixing where
  code : Bool
  punishment : Punishment

/-- Čl. 305, bounding only the sentence for its own offence. -/
def codeIfTwo : Norm Case Fixing :=
  { source := waste305.source, enacted := waste305.enacted, scope := waste305.scope
    deontic := .permission fun _ f => f.code = true ∧ fineOrPrisonTo 36 f.punishment }

/-- Čl. 52 with the band `lo` to `hi`, bounding only the sentence for its own offence. -/
def wasteLawIfTwo (n : Norm Case Punishment) (lo hi : Nat) : Norm Case Fixing :=
  { source := n.source, enacted := n.enacted, scope := n.scope
    deontic := .duty fun _ f => f.code = false → prisonFromTo lo hi f.punishment }

/-- Then nothing collides, for either paragraph. -/
theorem no_collision_if_two (n : Norm Case Punishment) (lo hi : Nat) (s : Case) : ¬ Collide codeIfTwo (wasteLawIfTwo n lo hi) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2740
