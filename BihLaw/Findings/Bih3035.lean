import BihLaw.Defeasible

/-!
# BIH-3035: who adopts the rulebook on the content and keeping of the misdemeanour record: the Minister of Justice (state Zakon o prekršajima čl. 37 st. 6) or the Council of Ministers (state Zakon o Agenciji za identifikacione dokumente čl. 23 st. 1 tač. b with čl. 20 st. 1 tač. g)

Formalized in MH-2688.

Zakon o prekršajima, ZP (Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20), in force 12 June 2007.
* Čl. 37 st. 1: 'Sud koji donosi rješenje o prekršaju i ovlašteni organ koji izda prekršajni nalog će bez odgađanja u elektronskoj formi unijeti u
  prekršajnu evidenciju podatke o sankcijama …'
* Čl. 37 st. 6: 'Pravilnik o sadržaju i načinu vođenja prekršajne evidencije donosi ministar pravde Bosne i Hercegovine.' Text of 41/07, there st. 5; an
  amendment only moved it, so it keeps the date of 41/07.
* Čl. 37 st. 7: 'Ovlašteni organi … mogu voditi vlastitu prekršajnu evidenciju, a sami propisuju sadržaj i način vođenja te evidencije …'

Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka BiH, ZA (Službeni glasnik BiH 56/08), in force 22 July 2008.
* Čl. 20 st. 1: 'Agencija vodi i tehnički održava evidenciju o: … g) registru novčanih kazni i prekršajnoj evidenciji; …' (also čl. 8 st. 3 tač. h).
* Čl. 21: 'Na prijedlog direktora Agencije, za sve evidencije utvrđene članom 20. ovog zakona posebnom odlukom Vijeća ministara bit će definirano … b) sadržaj evidencije …'
* Čl. 23 st. 1: 'Na prijedlog direktora Agencije, Vijeće ministara donijet će, u roku od šest mjeseci od dana stupanja na snagu ovog zakona, sljedeće akte: …
  b) Pravilnik o sadržaju i načinu vođenja evidencija; …'

**One record** (`Reading.common`, taken). ZP čl. 37 st. 1 to 4 speak of one electronic record into which every court and authority enters its data; the records a
body keeps for itself are apart (st. 7). ZA čl. 20 lists 'prekršajna evidencija' by that name among the records the Agency keeps. So st. 6 is about the record in the
Agency's base. No sentence says so; the two other readings are proved below:
* `.sourceSide`: st. 6 is only about the record on the side of the courts and authorities. Nothing collides (`no_collision_if_source_side`).
* `.wherever`: st. 6 is about every misdemeanour record, in the Agency's base and outside it. The conditions cross and the later law prevails (`settled_if_wherever`).

**One rulebook.** Both provisions name the author of the act on the same subject, in the same words, 'sadržaj i način vođenja'. They are read as rules on who adopts it, as
in BIH-0266 and BIH-1725. If the Council's duty were met by an act that stands beside the Minister's and leaves the content to it, both could be honoured
(`no_collision_if_two_layers`). ZA čl. 21 tač. b has the Council itself define the content, so this is not taken.

**Not only the first adoption.** The six months of čl. 23 are a time limit; čl. 21 gives the Council the content of all the records without one.

**Priority.** Two state laws. ZP is earlier and speaks of one of the records ZA covers; ZA is later and general. Neither has a clause on the other: ZA čl. 25 repeals only the
law on central records and the decision on the CIPS directorate, and čl. 1 st. 2 sends to other laws only what ZA leaves open.
-/

namespace BihLaw.Findings.Bih3035

open BihLaw

/-- The records of ZA čl. 20 st. 1. -/
inductive Kind where
  | personalNumber
  | residence
  | identityCards
  | passports
  | drivingLicences
  | vehicles
  | fines
  | misdemeanours
  | otherEntrusted
  deriving DecidableEq, Repr

/-- A record whose content and keeping are to be regulated. -/
structure Record where
  kind : Kind
  /-- it is the record in the Agency's base (ZA čl. 20 st. 1), not one a court or authority keeps on its own side -/
  inAgencyBase : Bool
  deriving DecidableEq, Repr

inductive Body where
  | ministerOfJustice
  | councilOfMinisters
  deriving DecidableEq, Repr

/-- The adoption of the rulebook on the content and keeping of the record. -/
structure Adoption where
  adoptedBy : Body
  /-- the director of the Agency proposed the Council's act -/
  directorProposed : Bool
  /-- the Council adopts an act of its own beside the rulebook and leaves the content to it -/
  councilActBeside : Bool
  deriving DecidableEq, Repr

/-- What 'prekršajna evidencija' in ZP čl. 37 st. 6 is. -/
inductive Reading where
  /-- the common record, kept in the Agency's base -/
  | common
  /-- only the record on the side of the courts and authorities -/
  | sourceSide
  /-- every misdemeanour record, in the base and outside it -/
  | wherever
  deriving DecidableEq, Repr

def Reading.covers : Reading → Bool → Prop
  | .common, b => b = true
  | .sourceSide, b => b = false
  | .wherever, _ => True

/-- ZP čl. 37 st. 6 (quoted above). Condition encoded: the record is the misdemeanour record, on the reading `r`. Compliant: the Minister of Justice adopts the rulebook. -/
def byMinister (r : Reading) : Norm Record Adoption :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
        gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 37 st. 6" }
    enacted := 20070612
    scope := fun s => s.kind = .misdemeanours ∧ r.covers s.inAgencyBase
    deontic := .duty fun _ a => a.adoptedBy = .ministerOfJustice }

/-- ZA čl. 23 st. 1 tač. b with čl. 20 st. 1 and 21 tač. b (quoted above). Condition encoded: a record the Agency keeps, of any kind of čl. 20 st. 1. Compliant: the Council of
Ministers adopts the rulebook, on the proposal of the director. -/
def byCouncil : Norm Record Adoption :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 56/08", article := "čl. 23 st. 1 tač. b, čl. 20 st. 1 tač. g" }
    enacted := 20080722
    scope := fun s => s.inAgencyBase = true
    deontic := .duty fun _ a => a.adoptedBy = .councilOfMinisters ∧ a.directorProposed = true }

/-- The misdemeanour record in the Agency's base. -/
def witness : Record := ⟨.misdemeanours, true⟩

theorem collide : Collide (byMinister .common) byCouncil witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2, _⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: the rulebook on the content and keeping of the misdemeanour record is to be adopted anew. Adopted by the Minister of Justice it leaves the law on the Agency
unmet, adopted by the Council of Ministers the law on misdemeanours. The earlier law is the special one, the later the general one: no rule decides. -/
theorem conflict : GenuineConflict (byMinister .common) byCouncil :=
  ⟨witness, collide,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, ⟨.passports, true⟩, rfl, fun h => Kind.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-! ## The readings not taken -/

/-- If st. 6 is only about the record on the side of the courts and authorities, nothing collides. -/
theorem no_collision_if_source_side (s : Record) : ¬ Collide (byMinister .sourceSide) byCouncil s :=
  fun ⟨h1, h2, _⟩ => Bool.noConfusion (h1.1.2.symm.trans h2.1)

/-- If st. 6 is about every misdemeanour record, also outside the Agency's base, it is not the narrower rule, and the later law prevails. -/
theorem settled_if_wherever : Settled byCouncil (byMinister .wherever) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 ⟨.misdemeanours, false⟩ ⟨rfl, trivial⟩)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id And.left
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by unfold Rank.Above; decide)
    · cases h
    · exact h

/-- The Council's duty if an act beside the Minister's rulebook were enough. -/
def byCouncilLayered : Norm Record Adoption :=
  { byCouncil with
    deontic := .duty fun _ a => (a.adoptedBy = .councilOfMinisters ∨ a.councilActBeside = true) ∧ a.directorProposed = true }

/-- Then both can be honoured. -/
theorem no_collision_if_two_layers (r : Reading) (s : Record) : ¬ Collide (byMinister r) byCouncilLayered s :=
  fun ⟨_, _, h⟩ => h ⟨.ministerOfJustice, true, true⟩ ⟨rfl, Or.inr rfl, rfl⟩

/-- Control: on the other records of the Agency the law on misdemeanours says nothing. -/
theorem no_collision_other_records (r : Reading) (s : Record) (hk : s.kind ≠ .misdemeanours) :
    ¬ Collide (byMinister r) byCouncil s :=
  fun ⟨h, _, _⟩ => hk h.1.1

end BihLaw.Findings.Bih3035
