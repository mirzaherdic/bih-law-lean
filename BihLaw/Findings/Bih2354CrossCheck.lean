import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2354, cross-check (MH-2171)

Second formalization, written without reading `BihLaw.Findings.Bih2354` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2171 and the text in `corpus/` of the state Pravilnik o postupku prijema u
državljanstvo BiH lica koja se smatraju od naročite koristi (67/09, "the rulebook"), the Zakon o upravnom postupku of BiH
(29/02 … 53/16, "ZUP"), the Zakon o strancima (88/15, 34/21, 63/23) and the Zakon o državljanstvu BiH (22/16).

**The ZUP governs the procedure.** The request goes to the Ministry of Civil Affairs of BiH, which completes the file, and the
Council of Ministers decides (rulebook čl. 3): institutions of BiH, ZUP čl. 1 st. 1. That the decision is discretionary (rulebook
čl. 3 st. 4) changes nothing: the rules of procedure "važe i za slučajeve u kojima je institucija … ovlaštena da … rješava po
slobodnoj ocjeni" (ZUP čl. 4 st. 3).

**The stay is on an official record.** Zakon o strancima čl. 128 st. 1 tač. o: "službena evidencija vodi se o: … prijavama boravaka,
odjavama boravaka i promjeni adrese boravka", kept by the competent body (st. 4), here the Service for Foreigners' Affairs (čl. 101
st. 2 and 3, čl. 103 st. 5): "drugi organ" of ZUP čl. 127 st. 3.

**No special law.** ZUP čl. 2 lets only a "posebni zakon" regulate a question of procedure differently, and čl. 3 gives way to a
procedure "zakonom propisan". The law on citizenship, chapter V (čl. 31 to 37), does not say who brings proof of a stay; the rulebook
is a bylaw.

**Who brings the proof.** Čl. 127 st. 3 puts the task on the official. It is read with čl. 128 st. 2 ("Od stranke se neće tražiti da
pribavi i podnese dokaze koje brže i lakše može pribaviti organ koji vodi postupak") and čl. 289 st. 1 tač. 5, which punishes the
breach of either: what the official has to obtain is not to be asked of the party. If the ex officio duty left room to ask the party
as well, both could be met (`both_met_if_asking_is_free`).
-/

namespace BihLaw.Findings.Bih2354CrossCheck

open BihLaw

/-- A request for citizenship as a person of special benefit, before the Ministry of Civil Affairs of BiH. -/
structure Request where
  /-- filed on the initiative of the Presidency of BiH (rulebook čl. 5) -/
  presidencyInitiative : Bool
  /-- the applicant's stay in BiH is registered, and so entered in the official record of Zakon o strancima čl. 128 st. 1 tač. o -/
  stayOnRecord : Bool
  /-- a special law regulates otherwise who brings the proof (ZUP čl. 2 and 3) -/
  specialLaw : Bool
  deriving DecidableEq, Repr

/-- Who is made to bring the evidence of the registered stay into the file. -/
inductive Supplier where
  | party
  | body
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu"
    gazette := "Službeni glasnik BiH 67/09", article }

def zup (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- Rulebook čl. 5 st. 2: on the Presidency's initiative only "dokaze iz člana 4. stav (2) tač. a), b) i c)". -/
def presidencyRoute : Exception Request :=
  { source := rulebook "čl. 5 st. 2", holds := fun r => r.presidencyInitiative = true }

/-- Rulebook čl. 4 st. 1 and st. 2 tač. d: the request is filed by the person ("podnosi neposredno lice …"), and "Uz zahtjev se
prilaže: … d) dokaz o prijavljenom boravku u Bosni i Hercegovini". The rulebook names what the Ministry obtains itself in čl. 3 st. 2
(security, expulsion); the stay is not among it. -/
def applicantEncloses : Norm Request Supplier :=
  { source := rulebook "čl. 4 st. 2 tač. d"
    scope := fun _ => True
    exceptions := [presidencyRoute]
    deontic := .duty fun _ c => c = .party }

/-- ZUP čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim zakonom, urediti drugačije". -/
def specialProcedure : Exception Request :=
  { source := zup "čl. 2", holds := fun r => r.specialLaw = true }

/-- ZUP čl. 127 st. 3: "Službena osoba koja vodi postupak obavezna je pribaviti po službenoj dužnosti podatke o činjenicama o kojima
službenu evidenciju vodi organ nadležan za rješavanje. Na isti način postupit će službena osoba u pogledu činjenica o kojima službenu
evidenciju vodi drugi organ …". -/
def officialObtains : Norm Request Supplier :=
  { source := zup "čl. 127 st. 3"
    scope := fun r => r.stayOnRecord = true
    exceptions := [specialProcedure]
    deontic := .duty fun _ c => c = .body }

theorem conflict_at {r : Request} (hp : r.presidencyInitiative = false) (ho : r.stayOnRecord = true)
    (hs : r.specialLaw = false) : GenuineConflictAt applicantEncloses officialObtains r := by
  refine ⟨⟨⟨trivial, by simp [applicantEncloses, presidencyRoute, hp]⟩,
    ⟨ho, by simp [officialObtains, specialProcedure, hs]⟩, fun c hc => ?_⟩,
    unsettled_of_rank_ne (by simp [applicantEncloses, officialObtains, rulebook, zup]) id id⟩
  exact Supplier.noConfusion (hc.1.symm.trans hc.2)

/-- A coach with temporary residence in BiH, registered with the Service for Foreigners' Affairs, files the request themself. -/
def witness : Request :=
  { presidencyInitiative := false, stayOnRecord := true, specialLaw := false }

/-- **The conflict.** The rulebook makes the coach enclose proof of the registered stay; the ZUP makes the Ministry's official obtain
that fact ex officio from the record of the Service. -/
theorem conflict : GenuineConflict applicantEncloses officialObtains :=
  ⟨witness, conflict_at rfl rfl rfl⟩

/-- The law is the one to apply. -/
theorem law_is_superior : PrevailsBy .superior officialObtains applicantEncloses :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: a stay that is on no official record is not for the official to obtain. -/
theorem no_collision_off_record {r : Request} (h : r.stayOnRecord = false) :
    ¬ Collide applicantEncloses officialObtains r :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Control: on the Presidency's initiative the proof is not asked for. -/
theorem no_collision_presidency {r : Request} (h : r.presidencyInitiative = true) :
    ¬ Collide applicantEncloses officialObtains r :=
  not_collide_of_defeated_left ⟨presidencyRoute, List.mem_singleton.2 rfl, h⟩

/-- The reading not taken: if the official may obtain the data and the party still be asked for the proof, both duties can be met
(first component: the party encloses; second: the official obtains). -/
theorem both_met_if_asking_is_free : ∃ c : Bool × Bool, c.1 = true ∧ c.2 = true :=
  ⟨(true, true), rfl, rfl⟩

end BihLaw.Findings.Bih2354CrossCheck
