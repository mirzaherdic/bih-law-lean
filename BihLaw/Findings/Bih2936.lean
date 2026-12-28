import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2936: voluntary hand-in of a category A weapon: no criminal proceedings (Kanton 10 Zakon o oružju i streljivu čl. 81 st. 4) vs the prosecutor must prosecute (FBiH Zakon o krivičnom postupku čl. 18, Krivični zakon čl. 122, 371)

Formalized in MH-2048, with the answer MH-1985 gave to the shared question (BIH-2776, BIH-2777).

**The cantonal law**: Zakon o oružju i streljivu Hercegbosanske županije, Narodne novine Hercegbosanske županije 7/26, in force 19. 5. 2026.
* čl. 81 st. 1: 'Osoba koja dođe u posjed oružja, bitnih dijelova i streljiva kategorije A, dužna je takvo oružje, bitne dijelove i streljivo dobrovoljno
  predati nadležnoj policijskoj postaji, uz prethodnu najavu.'
* čl. 81 st. 4: 'Ako osoba postupi sukladno stavku (1) ovog članka, a prije poduzimanja istražnih radnji, odnosno započinjanja istrage kaznenih djela te
  hitnih dokaznih radnji …, odnosno prije početka primjene policijskih ovlasti …, neće se pokretati kazneni postupak.' No time limit.
* čl. 6 tač. a item 2: 'Automatsko vatreno oružje' is category A; čl. 7 st. 1 bans acquiring and holding category A 'osim ako ovim zakonom nije drugačije
  propisano' (sports shooters: one kind of semi-automatic weapon, st. 2; museum work: čl. 18 st. 3).
* čl. 5 takes out members of the armed forces, the police and other public bodies who hold weapons under special rules.

**The federal laws.**
* Zakon o krivičnom postupku (ZKP) čl. 18 (text of 59/14): 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo,
  osim ako zakonom nije drugačije propisano.' Čl. 17: the proceedings start only at the prosecutor's request. Čl. 231 st. 3: no investigation after
  limitation, amnesty or pardon 'ili ako postoje druge okolnosti koje isključuju krivično gonjenje'.
* Krivični zakon (KZ) čl. 371 st. 1: 'Ko neovlašćeno … nabavi … vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno oružje,
  municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'. St. 2: one to ten years for a
  larger quantity. St. 3: 'Ko dobrovoljno preda sredstva iz stava 1. ovog člana nadležnom organu, može se blaže kazniti.'
* KZ čl. 122: 'Amnestijom se osobama koje su njome obuhvaćene daje oslobođenje od krivičnog gonjenja …' (st. 1); 'Amnestiju za krivična djela propisana ovim
  i drugim zakonom Federacije može dati Parlament Federacije, a za krivična djela propisana zakonom kantona skupština kantona.' (st. 2); 'Amnestija se daje
  zakonom.' (st. 3).

**Is a cantonal law a 'zakon' in ZKP čl. 18?** For an offence of the KZ, no (`Reading.parliamentOnly`): KZ čl. 122 leaves freeing persons from prosecution
for it to the Parliament of the Federation, and gives the assembly of a canton only the offences of its own laws. KZ čl. 371 st. 3 agrees: a milder sentence
for the same act presupposes proceedings. An inference: a standing rule for whoever hands a weapon in may be thought no 'amnestija', and then čl. 122 does
not speak of it. The other answer (`Reading.anyLaw`) settles the pair for the canton (`settled_if_any_law`), and nothing collides if the cantonal rule is one
of the circumstances of ZKP čl. 231 st. 3 (`no_conflict_if_excluding_circumstance`).

**The person.** 'Osoba koja dođe u posjed' covers everyone who came to have the weapon, also by buying it: the article sets no way of acquiring and no time
between getting and handing in, and a rule against prosecution would have no use for someone who committed no offence. Were it only for finders who bring the
weapon in at once, nothing would collide (`no_conflict_if_finders_only`). The law has no offence of its own (čl. 75 to 78 are misdemeanours), so its 'kazneni
postupak' is the one for KZ čl. 371.

**The offence.** The witness bought the rifle, so both limbs of KZ čl. 371 st. 1 are met; that a museum may be allowed category A does not matter.

**Left out.** ZKP čl. 228 st. 1 (officials report offences): a report starts no proceedings. Whether a canton may regulate criminal procedure at all
(competence).

**Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2936

/-- A person who comes to the police of the canton with a weapon. -/
structure HandIn where
  /-- Category A: a firearm such as an automatic rifle. -/
  categoryA : Bool
  /-- Acquired without authority; false for a finder. -/
  acquiredUnauthorised : Bool
  /-- Kept without authority; false for a finder who brings it in at once. -/
  heldUnauthorised : Bool
  /-- A member of a body of čl. 5 who has the weapon under special rules. -/
  serviceMember : Bool
  /-- Handed in voluntarily. -/
  handedIn : Bool
  /-- 'uz prethodnu najavu'. -/
  announced : Bool
  /-- Before the investigative acts, the investigation and the police powers čl. 81 st. 4 lists. -/
  beforePolice : Bool
  /-- Limitation, amnesty (by a law of the Federation) or pardon (ZKP čl. 231 st. 3). -/
  otherBar : Bool
  deriving Repr, DecidableEq

/-- What the prosecutor does. -/
inductive Conduct where
  | prosecute
  | refrain
  deriving Repr, DecidableEq

/-- Which laws ZKP čl. 18 yields to, for an offence of the KZ (see the header). -/
inductive Reading where
  /-- KZ čl. 122 st. 2: not a cantonal law. -/
  | parliamentOnly
  /-- Any law, a cantonal one too. -/
  | anyLaw
  deriving Repr, DecidableEq

def procedureSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

def cantonalSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 7/26", article := "čl. 81 st. 4" }

/-- Whether there is evidence of an offence is weighed in each case. -/
def evidence : OpenTerm HandIn :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- KZ čl. 371 st. 1: a firearm acquired without authority, or held without authority where citizens may not acquire it at all. -/
def CodeOffence (s : HandIn) : Prop := s.acquiredUnauthorised = true ∨ (s.heldUnauthorised = true ∧ s.categoryA = true)

/-- Kanton 10 čl. 81 st. 4 with st. 1 (quoted above). -/
def Covered (s : HandIn) : Prop :=
  s.categoryA = true ∧ s.serviceMember = false ∧ s.handedIn = true ∧ s.announced = true ∧ s.beforePolice = true

/-- ZKP čl. 231 st. 3: limitation, amnesty, pardon. -/
def statutoryBar : Exception HandIn :=
  { source := procedureSource "čl. 231 st. 3", holds := fun s => s.otherBar = true }

/-- ZKP čl. 18 (quoted above). Conditions: an offence, and evidence of it. It yields to laws; to a cantonal one only on `Reading.anyLaw`. -/
def mustProsecute (r : Reading) : Norm HandIn Conduct :=
  { source := procedureSource "čl. 18"
    scope := fun s => CodeOffence s ∧ evidence.Holds s
    exceptions := [statutoryBar]
    yields := fun src => src.rank = .law ∧ (r = .anyLaw ∨ ∀ n, src.jurisdiction ≠ .canton n)
    deontic := .duty fun _ c => c = .prosecute }

/-- The cantonal article (quoted above): 'neće se pokretati kazneni postupak'. -/
def noProceedings : Norm HandIn Conduct :=
  { source := cantonalSource
    scope := Covered
    deontic := .duty fun _ c => c = .refrain }

/-- Every case of both articles collides, whatever law ZKP čl. 18 yields to, unless a bar of the federal law stands in the way. -/
theorem collide_of (r : Reading) (s : HandIn) (ho : CodeOffence s) (he : evidence.Holds s) (hb : ¬ statutoryBar.holds s) (hc : Covered s) :
    Collide (mustProsecute r) noProceedings s := by
  refine ⟨⟨⟨ho, he⟩, ?_⟩, Norm.applies_of_no_exceptions rfl hc, ?_⟩
  · intro e hm
    simp only [mustProsecute, List.mem_cons, List.not_mem_nil, or_false] at hm
    subst hm
    exact hb
  · intro c h
    have h1 : c = Conduct.prosecute := h.1
    have h2 : c = Conduct.refrain := h.2
    rw [h1] at h2
    exact Conduct.noConfusion h2

theorem unsettled : ¬ Settled (mustProsecute .parliamentOnly) noProceedings ∧ ¬ Settled noProceedings (mustProsecute .parliamentOnly) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h)
    (fun h => h.2.elim (fun h => Reading.noConfusion h) (fun h => h "10" rfl)) (fun h => h)

/-- A woman bought an automatic rifle and kept it for some months. In the autumn of 2026 she announces it and hands it in before any investigation. -/
def witness : HandIn :=
  { categoryA := true, acquiredUnauthorised := true, heldUnauthorised := true, serviceMember := false, handedIn := true, announced := true,
    beforePolice := true, otherBar := false }

/-- Buying and keeping the rifle of `witness` is an offence of KZ čl. 371 st. 1; there is evidence of it, and ZKP čl. 18 orders the prosecution. It was
announced and handed in before the police had acted: Kanton 10 čl. 81 st. 4 bars the proceedings. No conduct honours both. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict (mustProsecute .parliamentOnly) noProceedings :=
  ⟨witness, collide_of _ _ (Or.inl rfl) (h _ (List.mem_singleton.2 rfl)) (fun h => Bool.noConfusion (show false = true from h))
    ⟨rfl, rfl, rfl, rfl, rfl⟩, unsettled⟩

/-! ## Controls -/

/-- If ZKP čl. 18 yielded to cantonal laws too, the pair would be settled for the canton. -/
theorem settled_if_any_law : Settled noProceedings (mustProsecute .anyLaw) := by
  have order : Jurisdiction.fbih ≠ .canton "10" := fun h => Jurisdiction.noConfusion h
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩, ?_⟩
  intro β hβ
  cases β with
  | specialis => exact order hβ.1
  | posterior => exact order hβ.1
  | superior =>
    rcases hβ.1 with h | h | h
    · exact order h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hβ with h | h
    · exact h
    · exact order h.2.1

/-- ZKP čl. 18 if the cantonal rule were one of the 'druge okolnosti koje isključuju krivično gonjenje' of čl. 231 st. 3. -/
def withCircumstance (r : Reading) : Norm HandIn Conduct :=
  { mustProsecute r with exceptions := { source := procedureSource "čl. 231 st. 3", holds := Covered } :: (mustProsecute r).exceptions }

theorem no_conflict_if_excluding_circumstance (r : Reading) : ¬ GenuineConflict (withCircumstance r) noProceedings :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1

/-- Čl. 81 st. 4 if st. 1 meant only a finder who brings the weapon in at once. -/
def findersOnly : Norm HandIn Conduct :=
  { noProceedings with scope := fun s => Covered s ∧ s.acquiredUnauthorised = false ∧ s.heldUnauthorised = false }

/-- Such a finder committed no offence of the KZ, so nothing collides. -/
theorem no_conflict_if_finders_only (r : Reading) : ¬ GenuineConflict (mustProsecute r) findersOnly := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.acquiredUnauthorised = false := hb.1.2.1
  have h2 : s.heldUnauthorised = false := hb.1.2.2
  rcases ha.1.1 with h | h
  · rw [h1] at h; cases h
  · rw [h2] at h; cases h.1

/-- Where the police acted first, the cantonal law bars nothing. -/
theorem no_collision_after_police (r : Reading) (s : HandIn) (h : s.beforePolice = false) : ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  have hb : s.beforePolice = true := hc.2.1.1.2.2.2.2
  rw [h] at hb
  cases hb

end BihLaw.Findings.Bih2936
