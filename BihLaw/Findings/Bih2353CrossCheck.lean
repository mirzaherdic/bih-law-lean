import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2353, cross-check (MH-2171)

Second formalization, written without reading `BihLaw.Findings.Bih2353` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2171 and the text in `corpus/` of the state Pravilnik o postupku prijema u
državljanstvo BiH lica koja se smatraju od naročite koristi (67/09, "the rulebook") and the Zakon o državljanstvu BiH (official
consolidated text 22/16, "the law").

**What the law waives.** Čl. 15 lets the person acquire citizenship "bez ispunjavanja uslova iz člana 9. stav (1) tač. a), b) i f)".
Tač. b is "da ima odobren stalni boravak na teritoriji Bosne i Hercegovine najmanje tri godine prije podnošenja zahtjeva", the only
condition of čl. 9 about a stay. Nothing is put in its place, although the law does so elsewhere when it wants a lesser stay (čl. 12
st. 1: five years' uninterrupted stay; čl. 14: a year's temporary residence). Čl. 33 has an applicant who "živi u inostranstvu" file
through a diplomatic or consular mission. So a person without any stay in BiH is within čl. 15.

**What the rulebook asks.** "Dokaz o prijavljenom boravku" shows a stay that was registered; whoever never had one has no such proof.
It need not be permanent: a registered visit is enough (aliens law čl. 103 st. 5), so the rulebook asks less than čl. 9 st. 1 tač. b,
but still a stay.
-/

namespace BihLaw.Findings.Bih2353CrossCheck

open BihLaw

/-- A person who seeks citizenship as one of special benefit. -/
structure Applicant where
  /-- the person files a request under the rulebook, considering themself of special benefit (rulebook čl. 4 st. 1) -/
  files : Bool
  /-- the Presidency of BiH proposed the admission (rulebook čl. 5) -/
  presidencyInitiative : Bool
  /-- the conditions of čl. 9 st. 1 that čl. 15 leaves in force are met: tač. c, d, e, g, h, i, j, k and l -/
  otherConditionsMet : Bool
  /-- a ground of čl. 9 st. 2 (security, public order, interests of BiH) stands against it -/
  refusalGround : Bool
  /-- the person has a registered stay in BiH -/
  registeredStay : Bool
  deriving DecidableEq, Repr

/-- What happens with the request. -/
structure Conduct where
  /-- proof of a registered stay is enclosed -/
  stayProof : Bool
  /-- citizenship is acquired on the request -/
  acquires : Bool
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu"
    gazette := "Službeni glasnik BiH 67/09", article }

def law : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 15" }

/-- Law čl. 15: "Ako se u pojedinačnim slučajevima naturalizacija lica smatra od naročite koristi za Bosnu i Hercegovinu". -/
def specialBenefit : OpenTerm Applicant :=
  { term := "od naročite koristi za Bosnu i Hercegovinu"
    source := law
    decidedBy := "Vijeće ministara Bosne i Hercegovine (čl. 31 st. 3)"
    why := "whether a person's naturalisation is of special benefit is a judgment made in each single case" }

/-- Rulebook čl. 5 st. 2: a person proposed by the Presidency encloses "i dokaze iz člana 4. stav (2) tač. a), b) i c)", so not
tač. d. -/
def presidencyRoute : Exception Applicant :=
  { source := rulebook "čl. 5 st. 2", holds := fun a => a.presidencyInitiative = true }

/-- Rulebook čl. 4 st. 2 tač. d: "Uz zahtjev se prilaže: … d) dokaz o prijavljenom boravku u Bosni i Hercegovini". No citizenship is
acquired on a request without the proof, and the proof exists only where a stay was registered. -/
def stayProofRequired : Norm Applicant Conduct :=
  { source := rulebook "čl. 4 st. 2 tač. d"
    scope := fun a => a.files = true
    exceptions := [presidencyRoute]
    deontic := .duty fun a c => (c.acquires = true → c.stayProof = true) ∧ (c.stayProof = true → a.registeredStay = true) }

/-- Law čl. 15: "lice može steći državljanstvo BiH bez ispunjavanja uslova iz člana 9. stav (1) tač. a), b) i f)". The other
conditions of st. 1 stay, and so do the grounds of st. 2. Only what the claim needs is read into it: the lack of a stay is no obstacle.
Whether a person who has a registered stay may be asked to prove it, čl. 15 does not say, so for them no more is allowed than acquiring
citizenship with the proof. -/
def acquisitionWithoutResidence : Norm Applicant Conduct :=
  { source := law
    scope := fun a => a.files = true ∧ specialBenefit.Holds a ∧ a.otherConditionsMet = true ∧ a.refusalGround = false
    deontic := .permission fun a c => c.acquires = true ∧ c.stayProof = a.registeredStay }

/-- Every person of special benefit without a registered stay, on their own request, is such a case. -/
theorem conflict_at {a : Applicant} (hf : a.files = true) (hp : a.presidencyInitiative = false)
    (hb : specialBenefit.Holds a) (ho : a.otherConditionsMet = true) (hr : a.refusalGround = false)
    (hs : a.registeredStay = false) :
    GenuineConflictAt acquisitionWithoutResidence stayProofRequired a := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hf, hb, ho, hr⟩,
    ⟨hf, by simp [stayProofRequired, presidencyRoute, hp]⟩,
    { stayProof := false, acquires := true }, ⟨rfl, hs.symm⟩, fun h => Bool.noConfusion (h.1 rfl)⟩,
    unsettled_of_rank_ne (by simp [acquisitionWithoutResidence, stayProofRequired, law, rulebook]) id id⟩

/-- A scientist who lives abroad and never stayed in BiH files the request; every condition čl. 15 leaves in force is met. -/
def witness : Applicant :=
  { files := true, presidencyInitiative := false, otherConditionsMet := true, refusalGround := false, registeredStay := false }

/-- **The conflict**, if the Council of Ministers holds the scientist's naturalisation to be of special benefit: the law lets them
acquire citizenship without a stay in BiH; the rulebook asks for the proof of a registered stay, which they cannot have. -/
theorem conflict (h : Determined [specialBenefit] witness) :
    GenuineConflict acquisitionWithoutResidence stayProofRequired :=
  ⟨witness, conflict_at rfl rfl (h _ (List.mem_singleton.2 rfl)) rfl rfl rfl⟩

/-- The law is the one to apply. -/
theorem law_is_superior : PrevailsBy .superior acquisitionWithoutResidence stayProofRequired :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Without a registered stay the rulebook closes the way altogether. -/
theorem barred_without_stay {a : Applicant} {c : Conduct} (hs : a.registeredStay = false)
    (hc : (c.acquires = true → c.stayProof = true) ∧ (c.stayProof = true → a.registeredStay = true)) :
    c.acquires = false := by
  cases h : c.acquires with
  | false => rfl
  | true => exact Bool.noConfusion (hs.symm.trans (hc.2 (hc.1 h)))

/-- Control: on the Presidency's initiative the proof is not asked for, and nothing collides. -/
theorem no_collision_presidency {a : Applicant} (h : a.presidencyInitiative = true) :
    ¬ Collide acquisitionWithoutResidence stayProofRequired a :=
  not_collide_of_defeated_right ⟨presidencyRoute, List.mem_singleton.2 rfl, h⟩

/-- Control: for a person with a registered stay nothing collides; they enclose the proof and acquire citizenship. -/
theorem no_collision_with_stay {a : Applicant} (h : a.registeredStay = true) :
    ¬ Collide acquisitionWithoutResidence stayProofRequired a := by
  intro hc
  obtain ⟨_, _, c, ⟨_, h2⟩, hn⟩ := hc
  exact hn ⟨fun _ => h2.trans h, fun _ => h⟩

end BihLaw.Findings.Bih2353CrossCheck
