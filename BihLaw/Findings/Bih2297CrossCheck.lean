import BihLaw.Defeasible

/-!
# BIH-2297, cross-check (MH-2694): who elects the mayor of a city formed of several municipalities in Unsko-sanski kanton

Written from the articles, before the first module was opened.

* Zakon o lokalnoj samoupravi Unsko-sanskog kantona (Službeni glasnik USK 8/11) čl. 24: 'Izvršni organ jedinice lokalne samouprave u općini je
  općinski načelnik, a u gradu – gradonačelnik (u daljnjem tekstu: načelnik).' Čl. 26: 'Na izbor načelnika, trajanje i prestanak mandata …
  primjenjuju se odredbe Zakona o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine'.
* That law (Službene novine Federacije BiH 19/08) čl. 4 st. 1: 'Načelnik se bira direktnim izborom od birača upisanih u Centralni birački spisak
  u toj općini.' By itself it speaks of municipal mayors (čl. 1); for a city mayor it applies through the canton's čl. 24 and 26.
* Ustav Federacije BiH čl. VI.A st. 1: 'Za područje dvije ili više općina koje su urbano i teritorijalno povezane svakodnevnim potrebama građana,
  formira se grad'; st. 5 tač. b: 'Gradsko vijeće: … bira gradonačelnika'.

**Overlap.** The canton's čl. 8 st. 2 knows a city 'na osnovu sporazuma o udruživanju dviju ili više općina', and čl. 3, 16 and 24 put
no kind of city outside its rules on the 'načelnik'. The Constitution's own exceptions, Sarajevo (VI.B) and Mostar (VI.C), are in
other cantons. A city of one municipality (čl. 8 st. 2, second case) is no city of čl. VI.A st. 1 (`no_collision_single`).

**The weak point**: čl. 26 could be read as taking over 19/08 only for municipalities, whose mayors that law names. The canton's own definition in
čl. 24 is against it, and so is čl. 21 st. 1 tač. j ('opoziva općinskog načelnika/gradonačelnika'), which has the recall of čl. 26 also
for the city mayor. The other reading is `no_collision_if_municipal_only`.
-/

namespace BihLaw.Findings.Bih2297CrossCheck

inductive Unit where
  | municipality
  /-- A city formed of this many municipalities. -/
  | city (municipalities : Nat)

structure Case where
  /-- The unit lies in Unsko-sanski kanton. -/
  inUsk : Bool
  unit : Unit

/-- Who elects the holder of the executive office. One election has one electing body: 'bira se direktnim izborom od birača' leaves the council no
choice to make, and 'bira' in čl. VI.A leaves none to the voters. -/
inductive Elector where
  | voters | council
  deriving DecidableEq

def Case.formedOfSeveral (s : Case) : Prop :=
  match s.unit with
  | .municipality => False
  | .city n => 2 ≤ n

/-- USK čl. 24 and 26 with FBiH 19/08 čl. 4 st. 1. Condition: a unit of local self-government of the canton, municipality or city. Content: its
'načelnik' is elected by the voters. -/
def byVoters : Norm Case Elector :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
        gazette := "Službeni glasnik Unsko-sanskog kantona 8/11"
        article := "čl. 24, 26 (with Službene novine Federacije BiH 19/08, čl. 4 st. 1)" }
    scope := fun s => s.inUsk = true
    deontic := .duty fun _ e => e = .voters }

/-- Ustav FBiH čl. VI.A st. 5 tač. b. Condition (st. 1): a city formed for the area of two or more municipalities. Content: the city council elects
its mayor. The cities with their own rules (VI.B, VI.C) lie outside Unsko-sanski kanton, so the case type keeps to `inUsk`. -/
def byCouncil : Norm Case Elector :=
  { source :=
      { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
        article := "čl. VI.A st. 5 tač. b (with st. 1)" }
    scope := fun s => s.inUsk = true ∧ s.formedOfSeveral
    deontic := .duty fun _ e => e = .council }

theorem unsettled : ¬ Settled byVoters byCouncil ∧ ¬ Settled byCouncil byVoters :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A city in Unsko-sanski kanton formed by a federal law on the agreement of two municipalities (canton's čl. 8 st. 2). -/
def witness : Case := ⟨true, .city 2⟩

/-- They collide in every city of the canton formed of two or more municipalities. -/
theorem genuineAt (s : Case) (hk : s.inUsk = true) (hs : s.formedOfSeveral) : GenuineConflictAt byVoters byCouncil s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hk, Norm.applies_of_no_exceptions rfl ⟨hk, hs⟩, ?_⟩, unsettled⟩
  intro e ⟨h1, h2⟩
  have h1 : e = .voters := h1
  have h2 : e = .council := h2
  rw [h1] at h2
  cases h2

/-- **BIH-2297.** In a city of two municipalities the canton's law has the voters elect the mayor, the Constitution of the Federation the council. -/
theorem conflict : GenuineConflict byVoters byCouncil :=
  ⟨witness, genuineAt witness rfl (Nat.le_refl 2)⟩

/-- Control: a city of a single municipality is outside čl. VI.A st. 1. -/
theorem no_collision_single (b : Bool) : ¬ Collide byVoters byCouncil ⟨b, .city 1⟩ :=
  fun hc => absurd (show 2 ≤ 1 from hc.2.1.1.2) (by decide)

/-- Control: a municipality is outside it too. -/
theorem no_collision_municipality (b : Bool) : ¬ Collide byVoters byCouncil ⟨b, .municipality⟩ :=
  fun hc => hc.2.1.1.2

/-- Reading not taken: čl. 26 takes over the law 19/08 for municipalities only. -/
def byVotersMunicipal : Norm Case Elector := { byVoters with scope := fun s => s.inUsk = true ∧ s.unit = .municipality }

theorem no_collision_if_municipal_only (s : Case) : ¬ Collide byVotersMunicipal byCouncil s := by
  intro hc
  have h1 : s.unit = .municipality := hc.1.1.2
  have h2 : s.formedOfSeveral := hc.2.1.1.2
  unfold Case.formedOfSeveral at h2
  rw [h1] at h2
  exact h2

end BihLaw.Findings.Bih2297CrossCheck
