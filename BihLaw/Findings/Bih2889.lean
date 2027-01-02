import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2889: a natural person who breaks the rules on carrying weapons: 100–2.000 KM (ŽZH Zakon o oružju i streljivu čl. 82 st. 1 tač. i, st. 2) vs 50–1.000 KM (čl. 84 st. 1 tač. c)

Formalized in MH-2039.

**The law**: Zakon o oružju i streljivu, Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21. Čl. 38, 39, 82 and 84 stand as in 5/17; no amendment touched them.
* čl. 82 st. 1: '… kaznit će se za prekršaj pravna osoba ako: … i) postupi protivno odredbama članka 38. stavak (1) i članak 39.,'; st. 2: 'Za prekršaje iz stavka (1) ovog članka kaznit će se odgovorna osoba
  u pravnoj osobi i obrtnik iz članka 73. stavak (1) ovoga Zakona i fizička osoba novčanom kaznom u iznosu od 100,00 do 2.000, 00 KM.'
* čl. 84 st. 1: 'Novčanom kaznom od 50,00 KM do 1.000,00 KM kaznit će se za prekršaj fizička osoba ako: … c) postupi protivno odredbama članka 39. stavak (1), (2), (3), (4), (5), (7) i (8),'
* čl. 39: quoted at `Breach39`. Čl. 38 st. 1: 'S oružjem i streljivom mora se postupati s osobitom pozornošću.'
* FBiH Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 2 st. 1, 12 st. 3, 19, 22 st. 4, 24 st. 1.

**How the words are read.**
* Čl. 82 cites čl. 39 whole, čl. 84 all its paragraphs but st. 6. St. 6 only takes cases out of the ban of st. 5 and forbids nothing by itself, so the two cite the same breaches.
* Čl. 82 tač. i joins two articles, the care in handling (čl. 38 st. 1) and carrying (čl. 39), and st. 2 joins three persons. These are different facts and are compared one by one (docs/method/conflicts--fines-and-penalties.md, 'Two
  fine ranges for one act'). For a natural person who breaks čl. 39 the two rules have the same conditions (`conflict`).
* One misdemeanour, described twice: one act of one person against one rule (ZP čl. 2 st. 1). An inference; `no_collision_if_two` shows the other reading.
* A range allows the court every amount in it and forbids every other. Read as two duties only, 100 to 1.000 KM honours both (`shared_range`).
* Mitigation (ZP čl. 19) lowers a minimum, never a ceiling: the witness fine is above the lower ceiling.

**The open doubt.** If čl. 82 st. 1 tač. i with st. 2 is compared whole, čl. 84 st. 1 tač. c is the narrower rule and its lighter fine prevails (`settled_if_compared_whole`). The heading of čl. 84, on misdemeanours of natural
persons, speaks for that; that čl. 82 st. 2 names 'fizička osoba' itself, for every item of st. 1, speaks against. No clause decides.

**Left out**: a category B weapon carried with no document at all, which čl. 80 st. 1 tač. a fines on its own; the witness has a licence to carry.
-/

namespace BihLaw.Findings.Bih2889

inductive Person where
  /-- 'fizička osoba' -/
  | natural
  /-- 'odgovorna osoba u pravnoj osobi' -/
  | responsible
  /-- 'obrtnik iz članka 73. stavak (1)' -/
  | craftsman
  deriving Repr, DecidableEq

inductive Category where
  | a | b | c | d
  deriving Repr, DecidableEq

inductive Kind where
  | firearm
  | cold
  | air
  /-- 'električni paralizator' -/
  | stunGun
  | other
  deriving Repr, DecidableEq

/-- One occasion on which someone carries or transports a weapon. -/
structure Occasion where
  person : Person
  /-- A member of the armed forces, police or another body of čl. 2 who carries under the rules of that service: the law does not apply. -/
  serviceCarrier : Bool
  category : Category
  kind : Kind
  /-- Transports ('prenosi') the weapon under čl. 39 st. 7, rather than carries it ('nosi'). -/
  transports : Bool
  /-- Has a licence for holding and carrying. -/
  carryLicence : Bool
  /-- Has a licence for holding only. -/
  holdLicence : Bool
  /-- Brings the weapon into premises where a posted ban forbids it. -/
  againstPostedBan : Bool
  publicPlace : Bool
  /-- Lets others see the weapon, or carries it in a way that disturbs them. -/
  visibleOrDisturbing : Bool
  /-- Under the influence of alcohol, drugs or other intoxicants, or unable to understand or control what they do. -/
  intoxicated : Bool
  /-- At a gathering, in a school, a health or public institution, a restaurant or another place where many people gather. -/
  gathering : Bool
  /-- A case of čl. 39 st. 6: a sports weapon for a competition or an official event, another weapon for a given activity. -/
  exempt6 : Bool
  /-- Transport for repair, conversion, deactivation or use on a range. -/
  transportPurpose : Bool
  /-- Taken apart as far as possible, the ammunition apart, in cases. -/
  packed : Bool
  /-- In a hunting ground or on a range. -/
  huntingOrRange : Bool
  /-- In a case or holster ('u futroli') and not loaded. -/
  casedUnloaded : Bool
  /-- Handled without the special care of čl. 38 st. 1. -/
  careless : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o oružju i streljivu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/17, 16/18, 9/19, 2/21", article }

/-- Acting contrary to čl. 39:
* st. 1 'Oružje kategorije B se ne smije nositi bez oružnog lista za držanje i nošenje.'
* st. 2 'Fizička osoba je obvezna pridržavati se pravila javno istaknutih zabrana o unošenju oružja i streljiva u određene prostore ili prostorije.'
* st. 3 'Fizička osoba oružje kategorije B, C i D na javnom mjestu, gdje je njegovo nošenje dozvoljeno, ne smije ga učiniti vidljivim drugim osobama, odnosno nositi ga na način koji ih uznemiruje.'
* st. 4 'Fizička osoba iz stavka (3) ovog članka ne smije nositi oružje kada je pod utjecajem alkohola, opojnih droga ili drugih omamljujućih sredstava, odnosno kada je u takvom stanju da nije u mogućnosti
  shvatiti značenje svog postupanja, odnosno vladati svojom voljom.'
* st. 5 'Zabranjeno je nošenje vatrenog, hladnog i zračnog oružja i električnog paralizatora na javnim, vjerskim i sportskim okupljanjima, u školama, …', with the cases st. 6 takes out.
* st. 7 'Vlasnik ili korisnik oružja kojem je izdan oružni list za držanje oružja smije prenositi oružje samo radi popravljanja, prepravljanja, onesposobljavanja ili korištenja na strelištu, na način da je oružje
  rasklopljeno, ukoliko je to tehnički moguće, i da je streljivo fizički odvojeno …'
* st. 8 'Van lovišta, odnosno strelišta vatreno i zračno oružje mora se držati, odnosno nositi u futroli i ne smije biti napunjeno.' -/
def Breach39 (s : Occasion) : Prop :=
  (s.transports = false ∧ s.category = .b ∧ s.carryLicence = false) ∨
  s.againstPostedBan = true ∨
  (s.category ≠ .a ∧ s.publicPlace = true ∧ s.visibleOrDisturbing = true) ∨
  (s.category ≠ .a ∧ s.transports = false ∧ s.intoxicated = true) ∨
  (s.transports = false ∧ s.kind ≠ .other ∧ s.gathering = true ∧ s.exempt6 = false) ∨
  (s.transports = true ∧ s.holdLicence = true ∧ (s.transportPurpose = false ∨ s.packed = false)) ∨
  ((s.kind = .firearm ∨ s.kind = .air) ∧ s.huntingOrRange = false ∧ s.casedUnloaded = false)

/-- čl. 82 st. 1 tač. i with st. 2 (quoted above), for a natural person and čl. 39. Conditions: the law applies (čl. 2); a natural person; an act contrary to čl. 39. Allowed: 100 to 2.000 KM. -/
def heavier : Norm Occasion FineKM :=
  { source := src "čl. 82 st. 1 tač. i, st. 2"
    enacted := 20170418
    scope := fun s => s.serviceCarrier = false ∧ s.person = .natural ∧ Breach39 s
    deontic := .permission fun _ c => 100 ≤ c ∧ c ≤ 2000 }

/-- čl. 84 st. 1 tač. c (quoted above). Conditions: the law applies (čl. 2); a natural person; an act contrary to čl. 39 st. 1 to 5, 7 or 8. Compliant: at most 1.000 KM and at least 50 KM. -/
def lighter : Norm Occasion FineKM :=
  { source := src "čl. 84 st. 1 tač. c"
    enacted := 20170418
    scope := fun s => s.serviceCarrier = false ∧ s.person = .natural ∧ Breach39 s
    deontic := .duty fun _ c => 50 ≤ c ∧ c ≤ 1000 }

/-- An owner with a licence to carry walks down a street drunk, with an unloaded pistol in a holster that nobody can see. -/
def drunkOwner : Occasion :=
  { person := .natural, serviceCarrier := false, category := .b, kind := .firearm, transports := false, carryLicence := true, holdLicence := false, againstPostedBan := false,
    publicPlace := true, visibleOrDisturbing := false, intoxicated := true, gathering := false, exempt6 := false, transportPurpose := false, packed := false, huntingOrRange := false,
    casedUnloaded := true, careless := false }

/-- The same owner, sober, who handles the pistol without care: čl. 82 only. -/
def carelessOwner : Occasion := { drunkOwner with intoxicated := false, careless := true }

theorem in_scope : drunkOwner.serviceCarrier = false ∧ drunkOwner.person = .natural ∧ Breach39 drunkOwner := by simp [Breach39, drunkOwner]

/-- The witness in words: the owner above breaks čl. 39 st. 4 and no other paragraph. Čl. 82 st. 2 fines a natural person for the breach of čl. 39 and allows 1.500 KM; čl. 84 fines a natural person for the
breach of the same paragraph and forbids every fine above 1.000 KM. For this person and this breach the conditions are the same, in one act, without a clause between them. -/
theorem conflict : GenuineConflict heavier lighter :=
  ⟨drunkOwner,
    ⟨Norm.applies_of_no_exceptions rfl in_scope, Norm.applies_of_no_exceptions rfl in_scope,
      1500, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- čl. 82 st. 1 tač. i with st. 2 taken whole: all three persons, and čl. 38 st. 1 beside čl. 39. -/
def heavierWhole : Norm Occasion FineKM :=
  { heavier with scope := fun s => s.serviceCarrier = false ∧ (Breach39 s ∨ s.careless = true) }

theorem settled_if_compared_whole : Settled lighter heavierWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2.2⟩,
      carelessOwner, by simp [heavierWhole, carelessOwner, drunkOwner], by simp [lighter, Breach39, carelessOwner, drunkOwner]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Read as duties only, the two ranges share the amounts from 100 to 1.000 KM. -/
theorem shared_range (c : Nat) : ((100 ≤ c ∧ c ≤ 2000) ∧ (50 ≤ c ∧ c ≤ 1000)) ↔ (100 ≤ c ∧ c ≤ 1000) := by omega

/-- The fines fixed for each of two misdemeanours (ZP čl. 24 st. 1). -/
structure Fixings where
  underArt82 : FineKM
  underArt84 : FineKM
  deriving Repr, DecidableEq

def heavierIfTwo : Norm Occasion Fixings :=
  { source := heavier.source, scope := heavier.scope, deontic := .duty fun _ f => 100 ≤ f.underArt82 ∧ f.underArt82 ≤ 2000 }

def lighterIfTwo : Norm Occasion Fixings :=
  { source := lighter.source, scope := lighter.scope, deontic := .duty fun _ f => 50 ≤ f.underArt84 ∧ f.underArt84 ≤ 1000 }

theorem no_collision_if_two (s : Occasion) : ¬ Collide heavierIfTwo lighterIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨1500, 500⟩ ⟨⟨by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih2889
