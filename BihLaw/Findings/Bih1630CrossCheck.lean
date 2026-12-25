import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1630, cross-check (MH-1491)

Second formalization, written without reading `BihLaw.Findings.Bih1630` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1491 and the text in `corpus/` of the Zakon o prostornom uređenju i građenju of Zeničko-dobojski kanton (17/23, 12/26, "ZPUG")
and the FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22, "ZUP").

**The ZUP binds the body.** Čl. 1 st. 1: "Po ovom zakonu dužni su postupati organi uprave Federacije … i organi uprave
kantona, kao i gradske i općinske službe za upravu". A canton may adopt only "dopunska pravila upravnog postupka, koja
moraju biti sukladna ovom zakonu" (čl. 1 st. 2); a question of procedure may be regulated otherwise "samo izuzetno, posebnim
federalnim zakonom" (čl. 2; čl. 3 also speaks of a federal law only).

**The document is a public document on facts of an official record.** ZUP čl. 169 st. 4: official records are those
"ustanovljene zakonom ili drugim propisom"; st. 3: documents on their facts "imaju značaj javne isprave". The cadastre is
set up by law: Zakon o premjeru i katastru zemljišta čl. 9 ("Katastarski operat i planovi … imaju snagu javne isprave")
and čl. 11 (the body issues "kopiju plana, prepis podataka iz katastarskog operata"), and, where the real property cadastre
is established, Zakon o premjeru i katastru nekretnina čl. 9 and čl. 96 ("Izvodi, uvjerenja, kopije i drugi podaci iz
katastra nekretnina imaju značaj javne isprave").

**No clause orders the two.** ZPUG čl. 147 st. 1: "U postupku izdavanja odobrenja za uklanjanje građevine primjenjuje se
zakon kojim se reguliše upravni postupak" makes the ZUP apply too, but does not say that st. 3 and 4 of the same article give
way to it. The law says so where it means it: čl. 75 st. 2, 118 st. 3, 134 st. 3 and 142 st. 3 let the applicant of other
permits give data instead of a document "o kojoj evidenciju vodi nadležan organ za vođenje postupka", "Izuzetno"; čl. 146 has
no such exception. `settled_if_canton_yields` shows what the other reading of st. 1 would give.
-/

namespace BihLaw.Findings.Bih1630CrossCheck

open BihLaw

/-- Where the procedure on the request stands. -/
inductive Stage where
  /-- the request has come in and the body examines whether it is complete -/
  | examined
  /-- the applicant was told to complete it, and the time limit passed without that and without
  a notice that the conditions cannot be met (čl. 147 st. 4) -/
  | notCompletedInTime
  deriving DecidableEq, Repr

/-- A request before an administrative body. -/
structure Request where
  /-- the owner's request for a permit to remove a building, not a removal ordered by an inspector (ZPUG čl. 146 st. 1, 2) -/
  removalRequest : Bool
  /-- the body decides in an administrative matter on a right, duty or legal interest (ZUP čl. 1 st. 1) -/
  administrativeMatter : Bool
  /-- the copy of the cadastral plan with the data on the users of the parcels is with the request -/
  extractEnclosed : Bool
  /-- a body of administration or an institution with public powers keeps an official record of the facts the document
  shows (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  officialRecordKept : Bool
  /-- a special federal law regulates this question of procedure otherwise (ZUP čl. 2, 3) -/
  specialFederalLaw : Bool
  stage : Stage
  deriving DecidableEq, Repr

/-- What the body does about the missing document. -/
structure Conduct where
  /-- it calls on the applicant to complete the request with the document -/
  callsForExtract : Bool
  /-- it dismisses the request because the document was not supplied -/
  turnsDownForLack : Bool
  /-- it obtains the data from the record itself -/
  obtainsExOfficio : Bool
  deriving DecidableEq, Repr

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o prostornom uređenju i građenju"
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The request falls under the cantonal rules and lacks the document they prescribe: ZPUG čl. 146
st. 3: "Uz zahtjev za uklanjanje građevine vlasnik prilaže …: a) kopiju katastarskog plana sa podacima o korisnicima predmetne
i susjednih parcela". -/
def LacksExtract (r : Request) : Prop :=
  r.removalRequest = true ∧ r.extractEnclosed = false

/-- ZPUG čl. 147 st. 3: "Kada nadležni organ utvrdi da nisu dostavljeni propisani dokumenti uz zahtjev …, dužan je o tome
pismeno obavijestiti podnosioca zahtjeva, najkasnije u roku od deset dana od dana podnošenja zahtjeva, te ga pozvati da
zahtjev dopuni." -/
def callToComplete : Norm Request Conduct :=
  { source := canton "čl. 147 st. 3"
    scope := fun r => LacksExtract r ∧ r.stage = .examined
    deontic := .duty fun _ c => c.callsForExtract = true }

/-- ZPUG čl. 147 st. 4: "Ukoliko podnosilac zahtjeva u ostavljenom roku ne postupi po zahtjevu iz stava (3) ovog člana ili ne
obavijesti [organ] o nemogućnosti ispunjavanja potrebnih uslova u ostavljenom roku, [organ] će zaključkom odbaciti zahtjev."
An owner who gives that notice is outside `Stage.notCompletedInTime`. -/
def turnDown : Norm Request Conduct :=
  { source := canton "čl. 147 st. 4"
    scope := fun r => LacksExtract r ∧ r.stage = .notCompletedInTime
    deontic := .duty fun _ c => c.turnsDownForLack = true }

/-- ZUP čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom,
urediti drukčije nego što su uređena ovim zakonom". A cantonal law is not such a law. -/
def federalSpecialProcedure : Exception Request :=
  { source := zup "čl. 2", holds := fun r => r.specialFederalLaw = true }

/-- ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja
i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." Čl. 14 and čl. 134 st. 3 repeat the second
sentence. The document is required of the party when the body calls for it, and also when the request fails for want of it. -/
def noPublicDocuments : Norm Request Conduct :=
  { source := zup "čl. 158 st. 4"
    scope := fun r => r.administrativeMatter = true ∧ r.officialRecordKept = true
    exceptions := [federalSpecialProcedure]
    deontic := .duty fun r c => c.callsForExtract = false ∧ c.turnsDownForLack = false ∧
      (r.extractEnclosed = false → c.obtainsExOfficio = true) }

theorem zupApplies {r : Request} (ha : r.administrativeMatter = true) (ho : r.officialRecordKept = true)
    (hf : r.specialFederalLaw = false) : noPublicDocuments.applies r :=
  ⟨⟨ha, ho⟩, by simp [noPublicDocuments, federalSpecialProcedure, hf]⟩

/-- Wherever the document is missing and its facts are in an official record, the call for it breaks čl. 158 st. 4. -/
theorem conflict_at {r : Request} (hl : LacksExtract r) (hs : r.stage = .examined) (ha : r.administrativeMatter = true)
    (ho : r.officialRecordKept = true) (hf : r.specialFederalLaw = false) :
    GenuineConflictAt callToComplete noPublicDocuments r := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hl, hs⟩, zupApplies ha ho hf, fun c ⟨h, h', _⟩ => ?_⟩,
    unsettled_of_order_ne (by simp [callToComplete, noPublicDocuments, canton, zup]) id id⟩
  exact Bool.noConfusion (h.symm.trans h')

/-- The same after the time limit: the body may not let the request fail for want of the document. -/
theorem conflict_turnDown_at {r : Request} (hl : LacksExtract r) (hs : r.stage = .notCompletedInTime)
    (ha : r.administrativeMatter = true) (ho : r.officialRecordKept = true) (hf : r.specialFederalLaw = false) :
    GenuineConflictAt turnDown noPublicDocuments r := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hl, hs⟩, zupApplies ha ho hf, fun c ⟨h, _, h', _⟩ => ?_⟩,
    unsettled_of_order_ne (by simp [turnDown, noPublicDocuments, canton, zup]) id id⟩
  exact Bool.noConfusion (h.symm.trans h')

/-- An owner asks the municipal service for a permit to remove their building and encloses all that čl. 146 st. 3 lists but
the copy of the cadastral plan. -/
def witness : Request :=
  { removalRequest := true, administrativeMatter := true, extractEnclosed := false, officialRecordKept := true
    specialFederalLaw := false, stage := .examined }

/-- **The conflict.** ZPUG čl. 147 st. 3 makes the service call on the owner to supply the copy; ZUP čl. 158 st. 4 forbids asking for
it and makes the service obtain the data from the cadastre. -/
theorem conflict : GenuineConflict callToComplete noPublicDocuments :=
  ⟨witness, conflict_at ⟨rfl, rfl⟩ rfl rfl rfl rfl⟩

/-- The second half of the claim: once the time limit has passed, the canton makes the body turn the request down. -/
theorem conflict_turnDown : GenuineConflict turnDown noPublicDocuments :=
  ⟨{ witness with stage := .notCompletedInTime }, conflict_turnDown_at ⟨rfl, rfl⟩ rfl rfl rfl rfl⟩

/-- Control: with the document enclosed the canton asks for nothing more, and nothing collides. -/
theorem no_collision_when_enclosed {r : Request} (h : r.extractEnclosed = true) :
    ¬ Collide callToComplete noPublicDocuments r ∧ ¬ Collide turnDown noPublicDocuments r := by
  constructor <;> exact fun hc => Bool.noConfusion (h.symm.trans hc.1.1.1.2)

/-- Control: were the matter regulated otherwise by a special federal law, čl. 158 st. 4 would give way (čl. 2). -/
theorem no_collision_under_federal_law {r : Request} (h : r.specialFederalLaw = true) :
    ¬ Collide callToComplete noPublicDocuments r ∧ ¬ Collide turnDown noPublicDocuments r :=
  have hd : noPublicDocuments.Defeated r := ⟨federalSpecialProcedure, by simp [noPublicDocuments], h⟩
  ⟨not_collide_of_defeated_right hd, not_collide_of_defeated_right hd⟩

/-- The other reading of ZPUG čl. 147 st. 1: st. 3 gives way to the ZUP. -/
def callIfYielding : Norm Request Conduct :=
  { callToComplete with yields := fun src => src.act = "Zakon o upravnom postupku" }

/-- Control: on that reading the ZUP prevails by an express clause and the pair is settled. St. 1 does not say it. -/
theorem settled_if_canton_yields : Settled noPublicDocuments callIfYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, callIfYielding, callToComplete, noPublicDocuments, canton, zup])
  | posterior => exact absurd h.1 (by simp [SameOrder, callIfYielding, callToComplete, noPublicDocuments, canton, zup])
  | superior => exact h.2 rfl
  | express => exact h.elim id fun h => h.1

end BihLaw.Findings.Bih1630CrossCheck
