import BihLaw.Defeasible

/-!
# BIH-2042 (rejected): who keeps the working originals of the geodetic plans (FBiH Zakon o premjeru i katastru nekretnina čl. 36 st. 3, čl. 37 st. 2)

* Čl. 36 st. 2: 'Geodetski planovi i osnovna karta na kojima se vrši provođenje nastalih promjena na zemljištu i objektima su radni originali i
  obavezno se koriste kao arhivski originali pri svakoj narednoj izradi njihovih kopija.'
* Čl. 36 st. 3: 'Arhivski originali iz stava 1. i radni originali iz stava 2. ovog člana, nakon umnožavanja, čuvaju se u Republičkoj upravi za
  geodetske i imovinsko-pravne poslove.'
* Čl. 37 st. 2: 'Radni originali, elaborat i ostali podaci premjera, čuvaju se u opštinskoj upravi za geodetske poslove i katastar nekretnina.'

Formalized in MH-1472.

**'Nakon umnožavanja' is a condition**: čl. 36 st. 3 takes a working original once it has been reproduced. Reasons:
* st. 2, just before, has the working original serve as an archive original when copies are made of it; st. 3 says where it goes after that;
* the municipal administration enters the changes on the working original (čl. 36 st. 2, čl. 164 st. 1, čl. 165 st. 1), receives the one of the base map (čl. 95 st. 2)
  and sees to the reproduction of worn or damaged ones (čl. 167). Once a worn sheet is reproduced, the new sheet is the one on which changes are
  entered, so the new sheet is the working original kept in the municipality, and the old one can go to the archive;
* the law of 1978 that this one replaces where a real property cadastre is established (Zakon o premjeru i katastru zemljišta, 14/78) has the same arrangement in clearer words: čl. 9 st. 2
  keeps the working originals in the municipality, čl. 23 st. 2 sends them to the Republic when used up: 'Po završenom umnožavanju, iskorišteni radni originali
  čuvaju se u Republičkoj geodetskoj upravi.' The law of 1984 dropped 'iskorišteni' and kept 'nakon umnožavanja';
* without the condition čl. 37 st. 2 would never apply to a working original, and čl. 36 st. 3 would not need the words.

So čl. 36 st. 3 is strictly narrower than čl. 37 st. 2 in the same act and prevails (`settled`, `not_genuine`). Čl. 36 st. 3 also names the archive
originals; that is a separate object, on which čl. 37 st. 2 does not speak by name, so the limb on working originals is compared alone.

If the words were no condition, the two paragraphs would send every working original to two places (`conflict_if_no_condition`).
-/

namespace BihLaw.Findings.Bih2042

open BihLaw

inductive Item where
  /-- a plan sheet or the base map on which changes are entered (čl. 36 st. 2) -/
  | workingOriginal
  /-- the survey file and other survey data (čl. 37 st. 2) -/
  | otherSurveyData
  deriving DecidableEq, Repr

structure Holding where
  item : Item
  /-- it has been reproduced ('nakon umnožavanja') -/
  reproduced : Bool
  deriving Repr

/-- The administration that keeps the one original. -/
inductive Keeper where
  | republic
  | municipality
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o premjeru i katastru nekretnina",
    gazette := "Službeni list SRBiH 22/84, 12/87, 26/90, 36/90; Službeni list RBiH 4/93, 13/94 (not applied); Službene novine Federacije BiH 61/22",
    article }

/-- Čl. 36 st. 3, the limb on working originals (quoted above). Conditions: a working original; it has been reproduced. -/
def reproducedToRepublic : Norm Holding Keeper :=
  { source := src "čl. 36 st. 3"
    scope := fun h => h.item = .workingOriginal ∧ h.reproduced = true
    deontic := .duty fun _ k => k = .republic }

/-- Čl. 37 st. 2 (quoted above): working originals, the survey file and the other survey data. -/
def inMunicipality : Norm Holding Keeper :=
  { source := src "čl. 37 st. 2"
    scope := fun h => h.item = .workingOriginal ∨ h.item = .otherSurveyData
    deontic := .duty fun _ k => k = .municipality }

/-- A reproduced sheet falls under both paragraphs, which name two keepers. -/
theorem collide : Collide reproducedToRepublic inMunicipality ⟨.workingOriginal, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    fun _ h => Keeper.noConfusion (h.1.symm.trans h.2)⟩

/-- The narrower paragraph of the same act prevails. The sheet still in use shows that it is strictly narrower. -/
theorem settled : Settled reproducedToRepublic inMunicipality :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.1, ⟨.workingOriginal, false⟩, Or.inl rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2042 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict reproducedToRepublic inMunicipality :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The sheet in use, not (yet) reproduced, stays in the municipality: čl. 36 st. 3 does not reach it. -/
theorem sheet_in_use_apart : ¬ reproducedToRepublic.applies ⟨.workingOriginal, false⟩ :=
  fun h => Bool.noConfusion h.1.2

/-- The other reading of čl. 36 st. 3: every working original. -/
def allToRepublic : Norm Holding Keeper :=
  { reproducedToRepublic with scope := fun h => h.item = .workingOriginal }

/-- Čl. 37 st. 2, the limb on working originals. -/
def workingInMunicipality : Norm Holding Keeper :=
  { inMunicipality with scope := fun h => h.item = .workingOriginal }

/-- What the rejection rests on: were 'nakon umnožavanja' no condition, the two limbs would collide with equal conditions. -/
theorem conflict_if_no_condition : GenuineConflict allToRepublic workingInMunicipality :=
  ⟨⟨.workingOriginal, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Keeper.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2042
