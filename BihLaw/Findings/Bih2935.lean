import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2935: voluntary hand-in of prohibited weapons left from the war: no criminal proceedings (HNK Zakon o oružju i municiji čl. 72 st. 6) vs the prosecutor must prosecute (FBiH Zakon o krivičnom postupku čl. 18, Krivični zakon čl. 122, 371)

Formalized in MH-2048, with the answer MH-1985 gave to the shared question (BIH-2776, BIH-2777).

**The cantonal law**: Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu, Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20.
* čl. 72 st. 1: 'Fizičko i pravno lice, koje posjeduje minsko-eksplozivna sredstva, oružje i municiju koji su zaostali iz ratnog razdoblja, a koji su Zakonom
  zabranjeni, može takva minsko-eksplozivna sredstva, oružje i municiju dobrovoljno prijaviti radi predaje nadležnom organu.'
* čl. 72 st. 5: the voluntary hand-in is 'fizička predaja … prilikom koje je jasno izražena namjera lica koja ih predaju nadležnom organu, o trajnom
  ustupanju bez naknade'.
* čl. 72 st. 6: 'Ako protiv lica iz stava (1) ovog člana prije dobrovoljne predaje nije pokrenut krivični postupak, odnosno prekršajni postupak zbog
  nedopuštenog držanja minsko-eksplozivnih sredstava i oružja, postupak se neće pokrenuti.' No time limit.
* čl. 7 st. 1 tač. a: prohibited are weapons and ammunition of category A (čl. 6 st. 2 tač. b: 'automatsko vatreno oružje') and other weapons by the way they
  are carried or used; st. 2 bans holding category A.
* čl. 2 st. 3 takes out members of agencies and bodies who acquire and carry weapons under their own rules.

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

**Holding only.** St. 6 names proceedings 'zbog nedopuštenog držanja'. The case is therefore the offence of holding; whoever also bought, sold or altered
the weapon without authority can be prosecuted for that (not modelled). The canton's own offence (čl. 65 st. 1 tač. a) is about category B only, so for an
automatic rifle the 'krivični postupak' of st. 6 can only be the one for KZ čl. 371.

**Left out.** ZKP čl. 228 st. 1 (officials report offences): a report starts no proceedings. Whether a canton may regulate criminal procedure at all
(competence).

**Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2935

/-- A person who holds a weapon in the canton. The offence in question is the holding. -/
structure HandIn where
  /-- Category A: a firearm, ammunition or explosive citizens may not acquire at all, such as an automatic rifle. -/
  prohibited : Bool
  /-- 'zaostali iz ratnog razdoblja'. -/
  leftFromWar : Bool
  heldUnauthorised : Bool
  /-- A member of a body of čl. 2 st. 3 who has the weapon under the rules of the service. -/
  serviceMember : Bool
  /-- Reported and physically handed over, given up for good without compensation (čl. 72 st. 1, 5). -/
  handedIn : Bool
  /-- Criminal or misdemeanour proceedings for the holding were started before the hand-in. -/
  startedBefore : Bool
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
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20", article := "čl. 72 st. 6" }

/-- Whether there is evidence of an offence is weighed in each case. -/
def evidence : OpenTerm HandIn :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := procedureSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- KZ čl. 371 st. 1, second limb: held without authority, and of a kind citizens may not acquire at all. -/
def CodeOffence (s : HandIn) : Prop := s.heldUnauthorised = true ∧ s.prohibited = true

/-- HNK čl. 72 st. 6 with st. 1 and 5 (quoted above). -/
def Covered (s : HandIn) : Prop :=
  s.prohibited = true ∧ s.leftFromWar = true ∧ s.serviceMember = false ∧ s.handedIn = true ∧ s.startedBefore = false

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

/-- The cantonal article (quoted above): 'postupak se neće pokrenuti'. -/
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
    (fun h => h.2.elim (fun h => Reading.noConfusion h) (fun h => h "Hercegovačko-neretvanski" rfl)) (fun h => h)

/-- A man who has kept an automatic rifle since the war, without authority, hands it in to the police for good. No proceedings were open. -/
def witness : HandIn :=
  { prohibited := true, leftFromWar := true, heldUnauthorised := true, serviceMember := false, handedIn := true, startedBefore := false, otherBar := false }

/-- Citizens may not acquire the rifle of `witness`, so holding it was an offence of KZ čl. 371 st. 1; there is evidence of it, and ZKP čl. 18 orders the
prosecution. It was left from the war and handed in before any proceedings: HNK čl. 72 st. 6 bars them. No conduct honours both. -/
theorem conflict (h : Determined [evidence] witness) : GenuineConflict (mustProsecute .parliamentOnly) noProceedings :=
  ⟨witness, collide_of _ _ ⟨rfl, rfl⟩ (h _ (List.mem_singleton.2 rfl)) (fun h => Bool.noConfusion (show false = true from h))
    ⟨rfl, rfl, rfl, rfl, rfl⟩, unsettled⟩

/-! ## Controls -/

/-- If ZKP čl. 18 yielded to cantonal laws too, the pair would be settled for the canton. -/
theorem settled_if_any_law : Settled noProceedings (mustProsecute .anyLaw) := by
  have order : Jurisdiction.fbih ≠ .canton "Hercegovačko-neretvanski" := fun h => Jurisdiction.noConfusion h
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

/-- A weapon that did not remain from the war is outside čl. 72. -/
theorem no_collision_other_weapon (r : Reading) (s : HandIn) (h : s.leftFromWar = false) : ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  have hb : s.leftFromWar = true := hc.2.1.1.2.1
  rw [h] at hb
  cases hb

/-- Where proceedings were open before the hand-in, the cantonal law bars nothing. -/
theorem no_collision_if_started (r : Reading) (s : HandIn) (h : s.startedBefore = true) : ¬ Collide (mustProsecute r) noProceedings s := by
  intro hc
  have hb : s.startedBefore = false := hc.2.1.1.2.2.2.2
  rw [h] at hb
  cases hb

end BihLaw.Findings.Bih2935
