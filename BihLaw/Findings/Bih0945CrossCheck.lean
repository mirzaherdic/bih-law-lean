import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0945, cross-check (MH-1202)

Second formalization, written without reading `BihLaw.Findings.Bih0945` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-tuzlanski/zakon-o-uvjetima-i-postupku-legalizacije-bespravno-izgradjenih-gradjevina/` (whole act, and the
notes in its `meta.json` on which amending law wrote which date) and
`corpus/canton-tuzlanski/zakon-o-prostornom-uredjenju-i-gradjenju/` (čl. 12, 139, 156).

**The law.**

* Čl. 3 st. 1: "Legalizacija bespravno izgrađene građevine može se vršiti za građevinu koja je, do dana izrade ortofoto
  snimaka Federacije BiH iz 2022. godine, započeta, izgrađena, dograđena …, rekonstruisana ili sanirana bez odobrenja za
  građenje, kao i građevinu za koju postoji odobrenje za građenje, ali je investitor odstupio od uvjeta …"
* Čl. 5 st. 5: "Za bespravno izgrađenu građevinu za koju nije blagovremeno podnesen zahtjev …, ili je zahtjev odbačen
  odnosno odbijen, kao i u slučajevima gdje se bespravna građevina ne nalazi na satelitskom snimku područja Kantona,
  primjenjivat će se odredbe Zakona o prostornom uređenju i građenju."
* Čl. 8: legalisation 'može se izvršiti ukoliko građevina: a) ne ugrožava opći javni interes, b) uklapa se u
  prostorno-plansku dokumentaciju, c) ne utječe negativno na uvjete zaštite okoliša, terena (klizišta), stanovništva i
  materijalnih dobara, d) zadovoljava propisane građevinske norme i standarde (osim građevina izgrađenih do 01.06.1974.)'.
* Under the other law the inspector "ima pravo i dužnost rješenjem narediti investitoru da … izvrši uklanjanje građevine"
  built without a permit (ZPUG čl. 156 st. 1 al. 1).

**Readings.**

* The two images are different things: 'satelitski snimak područja Kantona' was the cut-off of čl. 3 st. 1 from 5/08
  ('najkasnije do 19. 07. 2007.'), and 10/11 wrote čl. 5 st. 5 to match it. 11/18 and 17/23 moved čl. 3 st. 1, čl. 6 st. 3
  and čl. 24 st. 2 to the orthophoto images of the Federation (2018, then 2022) and left čl. 5 st. 5 as it was. A building
  begun between the two is on the later images and not on the earlier one.
* 'Primjenjivat će se odredbe' of the other law means: instead of this one. The same sentence says it of requests that are
  late, rejected or refused, where legalisation is over.
* Could čl. 5 st. 5 be one of the 'drugi slučajevi utvrđeni zakonom' of čl. 3 st. 2, so an exception to čl. 3 st. 1? Not
  taken. In čl. 3 st. 2 these words follow 'osim ako se predmetni objekti mogu graditi prema posebnom propisu', in a
  paragraph on places. Read so, čl. 5 st. 5 would undo the later cut-off for every building begun after the satellite
  image, and čl. 24 st. 2, which keeps the inspection's proceedings interrupted for buildings up to the 2022 images, would
  protect buildings that cannot be legalised. `no_collision_if_exception` shows the reading would remove the collision.
* Čl. 8 a) and c) need the body's assessment: open terms. Čl. 9 (buildings outside a plan) only widens the permission
  and is left out.
-/

namespace BihLaw.Findings.Bih0945CrossCheck

open BihLaw

/-- An unlawfully built building in the canton and the request for its legalisation. -/
structure Situation where
  /-- begun, built, extended, reconstructed or repaired without a permit, or departing from it (čl. 2, čl. 3 st. 1) -/
  bespravnoIzgradjena : Bool
  /-- so before the day the 2022 orthophoto images of the Federation were made (čl. 3 st. 1) -/
  prijeOrtofoto2022 : Bool
  /-- the building is on the satellite image of the area of the Canton (čl. 5 st. 5) -/
  naSatelitskomSnimku : Bool
  /-- the request was made in the period of čl. 5 st. 1 (to 31. 12. 2026) -/
  zahtjevBlagovremen : Bool
  /-- the request was rejected or refused (čl. 5 st. 5) -/
  zahtjevOdbacenIliOdbijen : Bool
  /-- fits the planning documents (čl. 8 b) -/
  uklapaSeUPlan : Bool
  /-- meets the building norms and standards (čl. 8 d) -/
  zadovoljavaNorme : Bool
  /-- built before 1. 6. 1974 (čl. 8 d, exception) -/
  izgradjenaDo1974 : Bool
  /-- on a place where legalisation is excluded: čl. 3 st. 2 (with st. 3, 4), st. 5, st. 6 -/
  iskljucenoMjesto : Bool
  deriving Repr, DecidableEq

/-- Under which law the building is dealt with. -/
inductive Postupanje where
  /-- legalisation under this law (čl. 2: the subsequent consent and permit) -/
  | legalizacija
  /-- the spatial planning law: a building without a permit is removed (ZPUG čl. 156 st. 1) -/
  | poZakonuOProstornomUredjenju
  deriving Repr, DecidableEq

def srcTk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article }

/-- Čl. 8 a). -/
def javniInteres : OpenTerm Situation :=
  { term := "ne ugrožava opći javni interes", source := srcTk "čl. 8",
    decidedBy := "Ministry or the municipal/city body that decides on the request (čl. 4)",
    why := "the law does not say when a building endangers the general public interest" }

/-- Čl. 8 c). -/
def okolis : OpenTerm Situation :=
  { term := "ne utječe negativno na uvjete zaštite okoliša, terena (klizišta), stanovništva i materijalnih dobara",
    source := srcTk "čl. 8",
    decidedBy := "Ministry or the municipal/city body that decides on the request (čl. 4)",
    why := "whether an effect is negative is assessed in each case; the law sets no measure" }

/-- Čl. 3 st. 1 with čl. 5 st. 1 and čl. 8: a building unlawfully built before the 2022 orthophoto images, with a timely
request and the conditions of čl. 8, may be legalised. Exception: the excluded places (čl. 3 st. 2, 5, 6). -/
def cl3 : Norm Situation Postupanje :=
  { source := srcTk "čl. 3 st. 1",
    scope := fun s => s.bespravnoIzgradjena = true ∧ s.prijeOrtofoto2022 = true ∧ s.zahtjevBlagovremen = true ∧
      s.zahtjevOdbacenIliOdbijen = false ∧ s.uklapaSeUPlan = true ∧
      (s.zadovoljavaNorme = true ∨ s.izgradjenaDo1974 = true) ∧ javniInteres.Holds s ∧ okolis.Holds s,
    exceptions := [{ source := srcTk "čl. 3 st. 2, 5, 6", holds := fun s => s.iskljucenoMjesto = true }],
    deontic := .permission fun _ c => c = .legalizacija }

/-- Čl. 5 st. 5: no timely request, a request rejected or refused, 'kao i u slučajevima gdje se bespravna građevina ne
nalazi na satelitskom snimku područja Kantona': the spatial planning law applies. -/
def cl5 : Norm Situation Postupanje :=
  { source := srcTk "čl. 5 st. 5",
    scope := fun s => s.bespravnoIzgradjena = true ∧
      (s.zahtjevBlagovremen = false ∨ s.zahtjevOdbacenIliOdbijen = true ∨ s.naSatelitskomSnimku = false),
    deontic := .duty fun _ c => c = .poZakonuOProstornomUredjenju }

/-- A building that meets every condition of čl. 3 and 8 that needs no assessment; `snimak`: it is on the satellite image. -/
def gradjevina (snimak : Bool) : Situation := ⟨true, true, snimak, true, false, true, true, false, false⟩

/-- A building begun without a permit after the satellite image of the Canton was made and before the 2022 orthophoto
images; the request is timely. The body finds the conditions of čl. 8 a) and c) met, as it would (`h'`) for the same
building were it on the satellite image. Čl. 3 st. 1 allows legalisation; čl. 5 st. 5 sends the building to the spatial
planning law, under which it is removed. Neither paragraph is the narrower one: buildings on the satellite image fall
under čl. 3 only, those without a timely request under čl. 5 st. 5 only. `h'` serves only to show the first of these. -/
theorem conflict (h : Determined [javniInteres, okolis] (gradjevina false))
    (h' : Determined [javniInteres, okolis] (gradjevina true)) : GenuineConflict cl3 cl5 := by
  have scope3 : ∀ b, Determined [javniInteres, okolis] (gradjevina b) → cl3.scope (gradjevina b) := fun b hb =>
    ⟨rfl, rfl, rfl, rfl, rfl, Or.inl rfl, hb _ (by simp), hb _ (by simp)⟩
  refine ⟨gradjevina false, ⟨⟨scope3 false h, ?_⟩, ?_, ?_⟩, ?_⟩
  · intro e he
    rw [List.mem_singleton.mp he]
    exact Bool.false_ne_true
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr rfl)⟩
  · exact ⟨.legalizacija, rfl, fun h => by cases h⟩
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · refine not_moreSpecific_of (t := gradjevina true) (scope3 true h') ?_
      rintro ⟨_, h | h | h⟩ <;> cases h
    · refine not_moreSpecific_of (t := ⟨true, true, true, false, false, true, true, false, false⟩)
        ⟨rfl, Or.inl rfl⟩ ?_
      intro h
      cases h.2.2.1

/-! ## Consequences and controls -/

/-- Both govern only a building that is not on the satellite image: the leftover words of čl. 5 st. 5 are the cause. -/
theorem overlap_only_off_satellite {s : Situation} (h₁ : cl3.applies s) (h₂ : cl5.applies s) :
    s.naSatelitskomSnimku = false := by
  obtain ⟨⟨_, _, hz, ho, _⟩, _⟩ := h₁
  rcases h₂.1.2 with h | h | h
  · rw [hz] at h; cases h
  · rw [ho] at h; cases h
  · exact h

/-- The reading not taken: čl. 5 st. 5 as a further case excluded from legalisation. -/
def cl3ReadWithException : Norm Situation Postupanje :=
  { cl3 with exceptions := { source := srcTk "čl. 5 st. 5", holds := fun s => s.naSatelitskomSnimku = false } ::
      cl3.exceptions }

theorem no_collision_if_exception (s : Situation) : ¬ Collide cl3ReadWithException cl5 s := by
  intro hc
  have hs : s.naSatelitskomSnimku = false :=
    overlap_only_off_satellite ⟨hc.1.1, fun e he => hc.1.2 e (List.mem_cons_of_mem _ he)⟩ hc.2.1
  exact hc.1.2 _ (List.mem_cons_self _ _) hs

end BihLaw.Findings.Bih0945CrossCheck
