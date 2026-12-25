import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1575: proof for free legal aid in Zapadnohercegovački kanton: the applicant submits extracts from the registers, proof of residence and a tax certificate (Pravilnik 14/08, 1/25 čl. 7a st. 2, 3, čl. 5, 6 st. 1) vs a party may not be required to obtain public documents on facts in official records (FBiH Zakon o upravnom postupku čl. 158 st. 4, 14)

Formalized in MH-1086; the shape of BIH-1191. Cantonal rulebook ("P14"): Pravilnik o načinu i uvjetima pružanja pravne pomoći, Narodne
novine Županije Zapadnohercegovačke 14/08, 1/25. Cantonal law ("ZPP"): Zakon o Županijskom zavodu za pravnu pomoć, 5/08, 4/09, 20/13,
10/17, 26/24. Federal laws: Zakon o upravnom postupku ("ZUP", Službene novine Federacije BiH 2/98, 48/99, 61/22), Zakon o matičnim
knjigama ("MK", 37/12, 80/14).

* P14 čl. 7a st. (1): 'Zahtjev za ostvarivanje prava na besplatnu pravnu pomoć, korisnici iz članka 1. točke a), b), c), d) i e) ovog
  Pravilnika, podnose Zavodu uz potrebnu dokumentaciju.' st. (2): 'a) Dokaz o prebivalištu na području Županije Zapadnohercegovačke za
  podnositelja zahtjeva, … c) Dokaz o srodstvu, ukoliko se zahtjev odnosi na člana obitelji (Izvadak iz matične knjige rođenih, Izvadak
  iz matične knjige vjenčanih)'. st. (3): 'predaje se u originalu ili u ovjerenoj preslici'.
* P14 čl. 5: for a person of poor means 'zahtijevat će se da ta osoba dostavi Zavodu dokaze o imovnom stanju, osim u slučajevima kada
  osumnjičenom odnosno optuženom branitelja postavlja sudac …'. čl. 6 st. 1: 'Loše imovno stanje dokazuje se: … uvjerenjem porezne uprave'.
* ZUP čl. 158 st. 4: 'Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim
  činjenicama pribavljaju se po službenoj dužnosti.' (čl. 14 has the same duty to obtain.)

**Whether the ZUP binds the institute.** It is 'samostalna županijska upravna organizacija' (ZPP čl. 2) and decides on the application by a
ruling, with an appeal and an administrative dispute (ZPP čl. 8a; P14 čl. 7a st. 4); ZUP čl. 1 st. 1 covers the cantonal administrative
bodies when they decide on citizens' rights.

**The requirement.** The applicant files 'uz potrebnu dokumentaciju', in the original or a certified copy, and the institute recognises the
right only on a complete application (čl. 7a st. 4). For means the text itself says 'zahtijevat će se' (čl. 5). Nothing in P14 or ZPP has the
institute obtain a document. On the reading **not** taken, that the list only says what the file must hold, an institute that obtains the
document itself honours both (`apart_if_anyone_may_supply`); čl. 5 does not admit that reading.

**The official record.** The registers of births and marriages are 'osnovne službene evidencije' (MK čl. 2 st. 1) kept by the municipal
administration (čl. 7 st. 1), and extracts from them are public documents (čl. 3 st. 1); MK čl. 6 st. 3 itself has a body deciding on a
citizen's request obtain the proof ex officio. The Tax Administration issues certificates 'o činjenicama o kojima … vodi službene
evidencije' (the federal rulebook on those certificates, čl. 1). A fact with no record here is outside the federal norm
(`apart_without_record`).

**An applicant who holds the document** (an identity card for residence, an extract at home) obtains nothing: outside the federal norm
(`apart_if_held`).

**Priority.** Two legal orders. No clause of P14 yields to the ZUP; the ZUP gives way only to a special *federal* law (čl. 2), written as
`yields`.
-/

namespace BihLaw.Findings.Bih1575

inductive Proof where
  /-- čl. 7a st. (2) a). -/
  | residence
  /-- čl. 7a st. (2) c): extracts from the registers of births and marriages. -/
  | kinship
  /-- čl. 6 st. 1, second indent: the Tax Administration's certificate. -/
  | taxCertificate
  deriving Repr, DecidableEq

/-- Whose application it is. -/
inductive User where
  /-- čl. 1 a) to e): veterans, war invalids, decorated persons and their families (čl. 7a). -/
  | veteranCategory
  /-- A person of poor means (čl. 5, 6). -/
  | poorMeans
  deriving Repr, DecidableEq

/-- An application for free legal aid, looked at for one of the proofs. -/
structure Application where
  user : User
  proof : Proof
  /-- 'ukoliko se zahtjev odnosi na člana obitelji'. -/
  forFamilyMember : Bool
  /-- čl. 5: 'Ukoliko se na temelju prethodnog intervjua utvrdi da bi se moglo raditi o osobi kojoj Zavod pruža besplatnu pravnu pomoć'
  (added in MH-1436, after the cross-check). -/
  interviewPositive : Bool
  /-- čl. 5: a judge appoints the counsel of a suspect or an accused. -/
  courtAppointed : Bool
  /-- The proof is not enclosed. -/
  missing : Bool
  /-- An administrative body or an institution with public powers keeps an official record of the fact. -/
  officialRecord : Bool
  /-- The applicant already holds the document. -/
  held : Bool
  deriving Repr

/-- What the institute does about the missing proof. -/
structure Handling where
  requiresOfApplicant : Bool
  /-- Obtains it, or the data it shows, itself. -/
  obtainsItself : Bool
  deriving Repr

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := "Pravilnik o načinu i uvjetima pružanja pravne pomoći",
    gazette := "Narodne novine Županije Zapadnohercegovačke 14/08, 1/25", article }

/-- P14 čl. 7a st. (1) to (4) (quoted above). Conditions: a user of čl. 1 a) to e); proof of residence, or of kinship where the application
concerns a family member; the proof is missing. Compliant: the institute requires it of the applicant. -/
def enclosure : Norm Application Handling :=
  { source := rulebookSource "čl. 7a st. 2"
    enacted := 20250123
    scope := fun q => q.user = .veteranCategory ∧ (q.proof = .residence ∨ (q.proof = .kinship ∧ q.forFamilyMember = true)) ∧
      q.missing = true
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- čl. 5: 'osim u slučajevima kada osumnjičenom odnosno optuženom branitelja postavlja sudac …'. -/
def appointedByCourt : Exception Application :=
  { source := rulebookSource "čl. 5", holds := fun q => q.courtAppointed = true }

/-- P14 čl. 5 with čl. 6 st. 1 (quoted above). Conditions: a person of poor means, whom the interview shows as
possibly entitled; the tax certificate is missing. Exception: counsel appointed
by a judge. Compliant: the institute requires it of the person. -/
def proofOfMeans : Norm Application Handling :=
  { source := rulebookSource "čl. 6 st. 1"
    enacted := 20081004
    scope := fun q => q.user = .poorMeans ∧ q.interviewPositive = true ∧ q.proof = .taxCertificate ∧ q.missing = true
    exceptions := [appointedByCourt]
    deontic := .duty fun _ h => h.requiresOfApplicant = true }

/-- ZUP čl. 158 st. 4 (quoted above). Conditions: the fact is in an official record, the document showing it is not before the institute,
and the party would have to obtain it. Gives way to a special federal law (čl. 2). Compliant: the institute does not require it of the
applicant and obtains the data itself. -/
def exOfficio : Norm Application Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 158 st. 4" }
    scope := fun q => q.officialRecord = true ∧ q.missing = true ∧ q.held = false
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => h.requiresOfApplicant = false ∧ h.obtainsItself = true }

/-- The widow of a veteran from Posušje applies as a member of the family. The marriage is entered in the municipality's register; the
application holds no extract from it, and the widow has none. -/
def witness : Application :=
  { user := .veteranCategory, proof := .kinship, forFamilyMember := true, interviewPositive := false, courtAppointed := false, missing := true,
    officialRecord := true, held := false }

/-- For the witness čl. 7a has the institute take the extract from the applicant; ZUP čl. 158 st. 4 forbids it to require the extract and has
it obtain the data. Two legal orders, and neither norm gives way to the other. -/
theorem conflict : GenuineConflict enclosure exOfficio :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- A person of poor means who asks for help in a dispute on maintenance and has no certificate of the Tax Administration. -/
def witnessMeans : Application :=
  { user := .poorMeans, proof := .taxCertificate, forFamilyMember := false, interviewPositive := true, courtAppointed := false, missing := true,
    officialRecord := true, held := false }

/-- The same collision for the proof of means, where the rulebook itself says 'zahtijevat će se'. -/
theorem conflict_means : GenuineConflict proofOfMeans exOfficio := by
  refine ⟨witnessMeans, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2.1.symm.trans h1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩
  intro e he
  simp only [proofOfMeans, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [appointedByCourt, witnessMeans]

/-- Čl. 7a under the reading **not** taken: met however the document comes into the file. -/
def enclosureByAnyone : Norm Application Handling :=
  { enclosure with deontic := .duty fun _ h => h.requiresOfApplicant = true ∨ h.obtainsItself = true }

/-- Under that reading an institute that obtains the document itself honours both. -/
theorem apart_if_anyone_may_supply (q : Application) : ¬ Collide enclosureByAnyone exOfficio q :=
  fun ⟨_, _, h⟩ => h { requiresOfApplicant := false, obtainsItself := true } ⟨Or.inr rfl, rfl, rfl⟩

/-- Control: a fact no administrative body here has on record. -/
theorem apart_without_record (q : Application) (h : q.officialRecord = false) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

/-- Control: an applicant who already holds the document. -/
theorem apart_if_held (q : Application) (h : q.held = true) : ¬ Collide enclosure exOfficio q :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans h)

end BihLaw.Findings.Bih1575
