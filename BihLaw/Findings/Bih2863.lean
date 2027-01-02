import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2863: a foreign fish species put into an artificial lake with the federal minister's approval: allowed (FBiH Zakon o slatkovodnom ribarstvu čl. 34 st. 3) vs forbidden (state Zakon o zaštiti i dobrobiti životinja čl. 20 tač. c)

Formalized in MH-2015. "ZSR": Zakon o slatkovodnom ribarstvu (Službene novine Federacije BiH 64/04, 27/10, 10/25). "ZZP": Zakon o zaštiti prirode
(Službene novine Federacije BiH 66/13, 10/25). "ZDŽ": Zakon o zaštiti i dobrobiti životinja (Službeni glasnik BiH 25/09, 9/18).

* ZSR čl. 34 st. 3: 'Unošenje novih vrsta ribe u ribolovnu vodu, nakon pribavljenog mišljenja naučno-stručne institucije iz člana 48. ovog zakona odobrava
  federalni ministar.' Without the approval it is a misdemeanour (čl. 53 st. 1, seventh item). Fishing waters are also 'vještačkih jezera' (čl. 2).
* ZDŽ čl. 20: 'Zabranjuju se radnje kojima se divlje životinje u prirodi, kao populacija ili jedinke, izvrgavaju mučenju ili se trajnije onemogućavaju u
  obavljanju fizioloških funkcija (hranjenja, napajanja, razmnožavanja) raznim zahvatima poput: … c) unošenja stranih životinjskih vrsta u stanište'. Fine: čl. 42 st. 1 tač. j.

**The readings `conflict` rests on.**
1. An approval makes the act allowed: 'odobrava', and only the act without it is punished. An inference.
2. 'Nova' takes in a foreign species. ZSR speaks of a species new to the water, without asking where it comes from, and čl. 48 has the same institutions study
   'alohtonih vrsta riba'. If 'nova' meant native species only, nothing would collide (`no_collision_if_new_means_native`).
3. **The ban is taken in its narrowest sense**: not every foreign species, but one that lastingly hinders the wild animals of the water in feeding or breeding. The
   doubt whether the words 'poput' make each listed act forbidden by itself therefore does not matter: the theorem holds either way (`conflict_if_listed_acts_banned_outright`).
4. The minister may approve such a species. ZSR asks for the opinion, not for a favourable one and not for proof that no harm follows. If an approval were only valid
   for a harmless species, and the ban reached only harmful ones, nothing would collide (`no_collision_if_approval_excludes_harm`). Čl. 1 st. 2 ('na održiv način koji
   doprinosi očuvanju biološke raznolikosti') speaks for that reading; it names an aim of use and no condition of the approval.

**Natural waters are left out.** ZZP čl. 77 st. 2, later than ZSR, forbids 'introdukcija alohtonih vrsta riba u prirodne i doprirodne vode' without exception, and prevails
over ZSR there (MH-1653, by *lex posterior*): the FBiH order itself no longer allows it. Written as an exception of the permission. For an artificial lake st. 1 and 3 apply: the
introduction is allowed with the permit of the Federal Ministry of the environment, which the witness has. An inference (an artificial lake that is no near-natural water);
in natural waters nothing is left to collide (`no_collision_in_natural_waters`).

**Priority.** Two legal orders: neither date nor speciality settles the pair, and neither article yields. ZDŽ čl. 22 leaves the species that may be fished and 'druge aktivnosti vezane za
zaštitu i dobrobit' to special regulations of a ministry; ZSR is a law and bringing in a species is neither, so it is not read as an exception of čl. 20.
-/

namespace BihLaw.Findings.Bih2863

/-- A user of a fishing water in the Federation wants to put a fish species into it. -/
structure Case where
  /-- A fishing water (ZSR čl. 2, 3). -/
  fishingWater : Bool
  /-- A natural or near-natural water ('prirodne i doprirodne vode', ZZP čl. 77 st. 2), as opposed to an artificial lake. -/
  naturalWater : Bool
  /-- The species does not yet live there ('nova vrsta', ZSR čl. 34 st. 3). -/
  newToWater : Bool
  /-- 'Strana' (ZDŽ čl. 20 tač. c; ZZP čl. 8). -/
  foreign : Bool
  /-- The opinion of an institution of ZSR čl. 48 was obtained. -/
  opinion : Bool
  /-- The federal minister of agriculture approved it (ZSR čl. 34 st. 3). -/
  approved : Bool
  /-- The permit of the Federal Ministry of the environment (ZZP čl. 77 st. 3, 4). -/
  naturePermit : Bool
  /-- The newcomer lastingly hinders the wild animals already there in feeding or breeding (ZDŽ čl. 20). -/
  hindersWildAnimals : Bool
  deriving Repr, DecidableEq

/-- Whether the species is put into the water. -/
abbrev Introduced := Bool

def zsr : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu",
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article := "čl. 34 st. 3" }

def zzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti prirode", gazette := "Službene novine Federacije BiH 66/13, 10/25", article }

def zdz : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja", gazette := "Službeni glasnik BiH 25/09, 9/18",
    article := "čl. 20 tač. c" }

/-- ZZP čl. 77: foreign fish never into natural or near-natural waters (st. 2); elsewhere in nature only with the permit (st. 1, 3, 4). -/
def natureLaw : List (Exception Case) :=
  [{ source := zzp "čl. 77 st. 2", holds := fun s => s.foreign = true ∧ s.naturalWater = true },
   { source := zzp "čl. 77 st. 1, 3, 4", holds := fun s => s.foreign = true ∧ s.naturePermit = false }]

/-- ZSR čl. 34 st. 3 (quoted above). Conditions encoded: a fishing water, a new species, the opinion, the approval. Exceptions: `natureLaw`. -/
def approvedIntroduction : Norm Case Introduced :=
  { source := zsr
    enacted := 20041128
    scope := fun s => s.fishingWater = true ∧ s.newToWater = true ∧ s.opinion = true ∧ s.approved = true
    exceptions := natureLaw
    deontic := .permission fun _ c => c = true }

/-- ZDŽ čl. 20 tač. c (quoted above), in its narrowest sense: a foreign species that lastingly hinders the animals there. -/
def foreignSpeciesBan : Norm Case Introduced :=
  { source := zdz
    enacted := 20090408
    scope := fun s => s.foreign = true ∧ s.hindersWildAnimals = true
    deontic := .duty fun _ c => c = false }

/-- A predatory fish from another continent for an artificial lake where wild trout live. The opinion is obtained, the minister has approved it, the environment ministry
has given its permit. The newcomer takes the trout's food and eats their fry. -/
def witness : Case :=
  { fishingWater := true, naturalWater := false, newToWater := true, foreign := true, opinion := true, approved := true, naturePermit := true,
    hindersWildAnimals := true }

theorem permission_applies : approvedIntroduction.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  simp [approvedIntroduction, natureLaw, witness]

/-- The FBiH law allows the user to release the approved species; the state law forbids bringing a foreign species that hinders the wild animals of the water. -/
theorem conflict : GenuineConflict approvedIntroduction foreignSpeciesBan :=
  ⟨witness, ⟨permission_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The ban if each listed act is forbidden by itself. -/
def outrightBan : Norm Case Introduced := { foreignSpeciesBan with scope := fun s => s.foreign = true }

/-- On the wider reading the conflict holds too, also for a species that does no harm. -/
theorem conflict_if_listed_acts_banned_outright : GenuineConflict approvedIntroduction outrightBan :=
  ⟨{ witness with hindersWildAnimals := false },
    ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [approvedIntroduction, natureLaw, witness]⟩, Norm.applies_of_no_exceptions rfl rfl, true, rfl,
      fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: in natural and near-natural waters the FBiH nature law takes the permission away. -/
theorem no_collision_in_natural_waters (s : Case) (h : s.naturalWater = true) : ¬ Collide approvedIntroduction outrightBan s :=
  fun hc => hc.1.2 _ (List.mem_cons_self _ _) ⟨hc.2.1.1, h⟩

/-- Control, the reading not taken: 'nova vrsta' is a native species only. -/
def nativeOnly : Norm Case Introduced :=
  { approvedIntroduction with scope := fun s => approvedIntroduction.scope s ∧ s.foreign = false }

theorem no_collision_if_new_means_native (s : Case) : ¬ Collide nativeOnly outrightBan s :=
  fun hc => Bool.noConfusion (hc.1.1.2.symm.trans hc.2.1.1)

/-- Control, the reading not taken: an approval is valid only for a species that does no harm. With the narrow ban nothing collides. -/
def harmlessOnly : Norm Case Introduced :=
  { approvedIntroduction with scope := fun s => approvedIntroduction.scope s ∧ s.hindersWildAnimals = false }

theorem no_collision_if_approval_excludes_harm (s : Case) : ¬ Collide harmlessOnly foreignSpeciesBan s :=
  fun hc => Bool.noConfusion (hc.1.1.2.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih2863
