import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0947, cross-check (MH-1202)

Second formalization, written without reading `BihLaw.Findings.Bih0947` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-tuzlanski/zakon-o-uvjetima-i-postupku-legalizacije-bespravno-izgradjenih-gradjevina/` (whole act),
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1, 2, 14, 134, 135, 158, 169) and
`corpus/fbih/zakon-o-premjeru-i-katastru-zemljista/` (čl. 3, 9–11, 55–57).

**The law.**

* TK law on legalisation čl. 7 st. 1: "Uz zahtjev za legalizaciju prilaže se: - kopija katastarskog plana, - posjedovni
  list."; čl. 5 st. 2: the documents of čl. 7 "mogu se naknadno priložiti, najkasnije u roku od 6 mjeseci od dana
  podnošenja zahtjeva."
* ZUP (FBiH) čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju
  uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode
  službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti."; čl. 14: "Organ je dužan po
  službenoj dužnosti pribavljati podatke o činjenicama o kojima se vodi službena evidencija."

**Readings.**

* Both bind the body of čl. 4 of the TK law: ZUP čl. 1 st. 1, and čl. 13 st. 3 of the TK law itself. A canton may add only
  rules 'sukladna ovom zakonu' (čl. 1 st. 2); only a special federal law may depart from the ZUP (čl. 2).
* The enclosures are the applicant's to bring: they go with the applicant's request, and čl. 5 st. 2 gives the time in
  which they may still be added. The body asks for them. Čl. 13 st. 3 does not turn 'prilaže se' into a duty of the body.
* Both documents are extracts of the land cadastre, which the municipal administrative body keeps (Zakon o premjeru i
  katastru zemljišta čl. 9, 10 st. 1, 55 st. 1) and from which it issues 'kopiju plana, prepis podataka iz katastarskog
  operata' (čl. 11 st. 1). In the model this is a condition of the ZUP norm for each document (`izSluzbeneEvidencije`), met
  in the witness.
* čl. 158 st. 4 forbids asking the party 'da pribavljaju', to obtain. A party that already has the documents need not obtain
  them; only the party that has none is taken as covered (`strankaVecIma = false`), the narrower reading.
* Čl. 7 st. 5 sets other enclosures for buildings built up to 1. 6. 1974: an exception to čl. 7 st. 1.
-/

namespace BihLaw.Findings.Bih0947CrossCheck

open BihLaw

/-- The two enclosures of čl. 7 st. 1. -/
inductive Isprava where
  | kopijaKatastarskogPlana
  | posjedovniList
  deriving Repr, DecidableEq

/-- A request before a body, and what is known of the two documents. -/
structure Situation where
  /-- a request for legalisation under the TK law (čl. 5 st. 1, čl. 7 st. 1) -/
  zahtjevZaLegalizaciju : Bool
  /-- the building was built up to 1. 6. 1974 (čl. 7 st. 5) -/
  izgradjenaDo1974 : Bool
  /-- the body decides in an administrative matter under the ZUP (ZUP čl. 1 st. 1, 3; TK čl. 4, čl. 13 st. 3) -/
  rjesavaPoZup : Bool
  /-- the document is a certificate or other public document on facts of which an administrative body, or an institution
  with public powers, keeps official records (ZUP čl. 158 st. 4) -/
  izSluzbeneEvidencije : Isprava → Bool
  /-- the party already has the document -/
  strankaVecIma : Isprava → Bool
  /-- a special federal law regulates the question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool

/-- Which documents the body requires the party to bring; the data of the others it obtains itself. -/
abbrev Trazi := Isprava → Bool

def srcTk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- TK čl. 7 st. 1 with čl. 5 st. 2: with a request for legalisation the applicant encloses both documents, within six
months at the latest. Exception: buildings built up to 1. 6. 1974 (čl. 7 st. 5). -/
def tk7 : Norm Situation Trazi :=
  { source := srcTk "čl. 7 st. 1",
    scope := fun s => s.zahtjevZaLegalizaciju = true,
    exceptions := [{ source := srcTk "čl. 7 st. 5", holds := fun s => s.izgradjenaDo1974 = true }],
    deontic := .duty fun _ c => ∀ i, c i = true }

/-- ZUP čl. 158 st. 4 with čl. 14: in administrative procedure the party may not be required to obtain any public document
on officially recorded facts. Exception: a special federal law (čl. 2). -/
def zup158 : Norm Situation Trazi :=
  { source := srcZup "čl. 158 st. 4",
    scope := fun s => s.rjesavaPoZup = true ∧ ∃ i, s.izSluzbeneEvidencije i = true ∧ s.strankaVecIma i = false,
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }],
    deontic := .duty fun s c => ∀ i, s.izSluzbeneEvidencije i = true → s.strankaVecIma i = false → c i = false }

/-- Wherever both govern, no handling honours both; one such document is enough. -/
theorem collide_of_applies {s : Situation} (h₁ : tk7.applies s) (h₂ : zup158.applies s) : Collide tk7 zup158 s := by
  refine ⟨h₁, h₂, ?_⟩
  intro c hc
  obtain ⟨i, hi, hn⟩ := h₂.1.2
  have e₁ : c i = true := hc.1 i
  have e₂ : c i = false := hc.2 i hi hn
  rw [e₁] at e₂
  cases e₂

/-- A request for a building of after 1974; both documents come from the cadastre and the applicant has neither. -/
def slucaj : Situation := ⟨true, false, true, fun _ => true, fun _ => false, false⟩

theorem tk7_slucaj : tk7.applies slucaj := by
  refine ⟨rfl, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

theorem zup158_slucaj : zup158.applies slucaj := by
  refine ⟨⟨rfl, .posjedovniList, rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

/-- The owner of a building built without a permit after 1974 asks the municipal body for legalisation and has neither the
copy of the cadastral plan nor the possession sheet, both issued from the cadastre the municipal administration keeps. The
cantonal law requires the applicant to enclose them, within six months at the latest; the ZUP forbids requiring the party
to obtain them and has the body obtain the data itself. The laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict tk7 zup158 :=
  ⟨slucaj, collide_of_applies tk7_slucaj zup158_slucaj,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If neither document were an extract of official records, nothing would collide. -/
theorem no_collision_bez_evidencije {s : Situation} (h : ∀ i, s.izSluzbeneEvidencije i = false) :
    ¬ Collide tk7 zup158 s := by
  intro hc
  obtain ⟨i, hi, _⟩ := hc.2.1.1.2
  rw [h i] at hi
  cases hi

/-- On the reading of 'pribavljaju' taken here, a party that already has both documents may be asked for them. -/
theorem no_collision_vec_ima {s : Situation} (h : ∀ i, s.strankaVecIma i = true) : ¬ Collide tk7 zup158 s := by
  intro hc
  obtain ⟨i, _, hn⟩ := hc.2.1.1.2
  rw [h i] at hn
  cases hn

/-- Buildings built up to 1. 6. 1974 fall under čl. 7 st. 5, not st. 1. -/
theorem no_collision_do1974 {s : Situation} (h : s.izgradjenaDo1974 = true) : ¬ Collide tk7 zup158 s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0947CrossCheck
