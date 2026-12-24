import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1631 (rejected): a request for a location permit without the copy of the cadastral plan: the body tells the applicant to complete it "kada je to potrebno za provođenje postupka", in a procedure it must conduct under the ZUP (Zapadnohercegovački kanton, Zakon o prostornom uređenju čl. 51 st. 2 tač. a, čl. 52, čl. 54 st. 4), and may not require the copy of the applicant but obtains the data itself (FBiH Zakon o upravnom postupku čl. 158 st. 4, čl. 14)

Zapadnohercegovački kanton: Zakon o prostornom uređenju (ZPU; Narodne novine Županije Zapadnohercegovačke 7/24, 23/25; 7/24 in
force 30. 3. 2024; not an official consolidated text). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije
BiH 2/98, 48/99, 61/22, in the unofficial consolidation in `corpus/`). Formalized in MH-1194.

* ZPU čl. 51 st. 2 tač. a: "Uz zahtjev za izdavanje lokacijske dozvole prilaže se: a) kopija katastarskog plana, ili drugi akt
  nadležnog tijela koji sadrži podatke o predmetnoj parceli ili obuhvatu zahvata u prostoru, kao i podatke o susjednim
  parcelama, izuzev za građevine prometa"
* ZPU čl. 52 st. 1: "Nadležno tijelo uprave iz članka 50. ovog Zakona dužno je u roku od 15 dana od dana podnošenja zahtjeva
  obavijestiti podnositelja zahtjeva o potrebi dopune zahtjeva, odnosno pribavljanju drugih priloga i akata, kada je to potrebno
  za provođenje postupka izdavanja lokacijske dozvole."
* ZPU čl. 52 st. 2: "Ukoliko podnositelj zahtjeva ne upotpuni zahtjev u ostavljenom roku a najkasnije u roku 30 dana, smatrat će
  se da je odustao od zahtjeva."
* ZPU čl. 54 st. 4: "Tijela uprave koja vode postupak izdavanja lokacijske dozvole dužna su u tijeku postupka izdavanja iste
  postupati u skladu sa odredbama Zakona o upravnom postupku."
* ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i
  druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
  evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti."

**Why it is no conflict.** Two clauses of the ZPU, which none of the twins (BIH-0852, 0901, 0932, 1625 to 1630) has together:

* Čl. 54 st. 4 is a duty of the very bodies that čl. 52 addresses, for the whole of this procedure, to act in accordance with the
  provisions of the ZUP, with no reservation for the ZPU's own rules. The other acts say that the ZUP "primjenjuje se", some only
  where they do not say otherwise. It is read as an express clause by which the call of čl. 52 gives way where the ZUP forbids it
  (`yields`). Čl. 52 keeps its effect for every enclosure the ZUP lets the body ask for.
* Čl. 52 st. 1 orders the call only "kada je to potrebno za provođenje postupka". The need is for the body to judge (`needed`, an
  open term); in a procedure conducted under the ZUP the body obtains the recorded data itself and does not need the applicant for
  them. Where it judges so, čl. 52 st. 1 orders nothing (`no_collision_if_not_needed`), so the cantonal act never obliges the body
  to break the ZUP. St. 2 follows on the call and falls with it.

So the pair is settled for the ZUP by the cantonal act's own clause (`settled`), and no conflict is genuine (`not_genuine`). That
čl. 51 lists the copy among the enclosures is not by itself a call or a sanction.

**The reading not taken** (`conflict_if_beside`): were čl. 54 st. 4 to apply the ZUP only beside čl. 52, and were the body to hold the
copy needed, the two would collide as in the twins.
-/

namespace BihLaw.Findings.Bih1631

open BihLaw

/-- A request for a location permit before the city or municipal service or the Ministry (čl. 50, 51). -/
structure Request where
  /-- neither the copy of the cadastral plan nor another act of a competent body with the parcel data is enclosed -/
  documentMissing : Bool
  /-- the request is for a transport structure, which tač. a excepts -/
  transportStructure : Bool
  /-- administrative bodies keep an official record of the facts the document shows (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  officialRecord : Bool
  deriving Repr

/-- What the body does about the missing document. -/
structure Handling where
  /-- tells the applicant to complete the request with it -/
  callsForCopy : Bool
  /-- obtains the data itself -/
  obtainsItself : Bool
  deriving Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The need for the completion, ZPU čl. 52 st. 1. -/
def needed : OpenTerm Request :=
  { term := "kada je to potrebno za provođenje postupka izdavanja lokacijske dozvole",
    source := cantonSrc "čl. 52 st. 1",
    decidedBy := "the body that conducts the procedure (čl. 50), under review on appeal and by the courts",
    why := "the law does not say when a completion is needed" }

/-- ZPU čl. 52 st. 1 with čl. 51 st. 2 tač. a (quoted above). Conditions encoded: the document is missing, the structure is not one of
transport, and the completion is needed for the procedure. Gives way to the ZUP by čl. 54 st. 4 ("dužna su … postupati u skladu sa
odredbama Zakona o upravnom postupku"). Compliant: the body tells the applicant to complete the request with the document. -/
def callUp : Norm Request Handling :=
  { source := cantonSrc "čl. 52 st. 1",
    enacted := 20240330,
    scope := fun q => q.documentMissing = true ∧ q.transportStructure = false ∧ needed.Holds q,
    yields := fun src => src.jurisdiction = .fbih ∧ src.act = "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForCopy = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions encoded: the facts are in an official record of an administrative body, and the
document showing them is not before the body. Gives way to a special federal law (čl. 2). Compliant: the body does not call for the
document, and obtains the data itself. -/
def exOfficio : Norm Request Handling :=
  { source := zupSrc "čl. 158 st. 4",
    scope := fun q => q.officialRecord = true ∧ q.documentMissing = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ h => h.callsForCopy = false ∧ h.obtainsItself = true }

/-- The ZUP prevails by the cantonal act's own clause (čl. 54 st. 4), and no rule points the other way: no defect. -/
theorem settled : Settled exOfficio callUp := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    cases hp with
    | inl h => exact Jurisdiction.noConfusion h.1
    | inr h => exact h.1

/-- So in no situation is there a genuine conflict. -/
theorem not_genuine (q : Request) : ¬ GenuineConflictAt callUp exOfficio q :=
  not_genuine_of_settled (Or.inr settled)

/-- Apart from čl. 54 st. 4: where the body does not need the applicant's completion, because it obtains the data itself, čl. 52
st. 1 orders no call and nothing collides. -/
theorem no_collision_if_not_needed (q : Request) (h : ¬ needed.Holds q) : ¬ Collide callUp exOfficio q :=
  fun hc => h hc.1.1.2.2

/-- The call under the reading not taken: čl. 54 st. 4 applies the ZUP beside čl. 52 and does not make it give way. -/
def callUpBeside : Norm Request Handling :=
  { callUp with yields := fun _ => False }

/-- An investor in Široki Brijeg asks for a location permit for a house without the copy or another act with the parcel data. -/
def house : Request := { documentMissing := true, transportStructure := false, officialRecord := true }

/-- Under that reading, and if the body holds the copy needed, the two collide as in the twins. -/
theorem conflict_if_beside (h : Determined [needed] house) : GenuineConflict callUpBeside exOfficio := by
  refine ⟨house, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩
  intro x ⟨h1, h2⟩
  exact Bool.noConfusion (h2.1.symm.trans h1)

end BihLaw.Findings.Bih1631
