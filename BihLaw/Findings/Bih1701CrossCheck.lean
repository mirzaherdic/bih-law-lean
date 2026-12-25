import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1701, cross-check (MH-1507)

Second formalization, written without reading `BihLaw.Findings.Bih1701` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1507 and the texts in `corpus/fbih/zakon-o-licnom-imenu/` (whole act),
`corpus/fbih/zakon-o-maticnim-knjigama/` (čl. 1–13, 34, 36, 42, 47–50a, 63–68, 72–75, 82–85) and
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 14, 134, 158, 298).

**The law.**

* Zakon o ličnom imenu (ZLI) čl. 14 st. 2: "Uz zahtjev za promjenu ličnog imena prilaže se: 1) Izvod iz matične knjige rođenih
  i Uvjerenje o državljanstvu za podnosioca zahtjeva; 2) izvodi iz matičnih knjiga u kojima je upisana činjenica čija je
  promjena predmet postupka; …". Čl. 1: the law governs the name of a citizen "čije se lično ime upisuje u matičnu knjigu
  rođenih na području Federacije". Čl. 15 st. 1: the cantonal ministry of the interior decides.
* Zakon o matičnim knjigama (ZMK) čl. 6 st. 3: "Kada organi uprave i drugi organi ili pravna lica rješavaju po zahtjevu
  građana ili po službenoj dužnosti o određenim pravima i dužnostima građana, a za rješavanje tih zahtjeva potrebne su
  činjenice ili podaci iz matičnih knjiga, dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti od
  organa uprave općine i grada nadležnog za matične knjige …".

**Readings.**

* The enclosures of čl. 14 st. 2 are the applicant's to bring: they go with the applicant's request, and čl. 23 st. 2, which has
  the body obtain them, is a transitional exception. The body asks for them.
* 'Dužni su … pribaviti po službenoj dužnosti' puts the obtaining on the body **instead of** the party. Čl. 6 applies the ZUP,
  and ZUP čl. 158 st. 4 says it in so many words: "ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne
  isprave o činjenicama o kojima organi uprave … vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj
  dužnosti." On the reading not taken, by which the body obtains the proof and may ask the party for it as well, nothing
  collides (`no_collision_if_cumulative`).
* A change of name is a right (ZLI čl. 9 st. 1), the ministry an administrative body, and the birth-register data are needed for
  every such request, since čl. 14 st. 2 tač. 1 asks for them. By čl. 1 they are in a register kept in the Federation. So every
  request under the ZLI falls under ZMK čl. 6 st. 3 and not the reverse: the ZLI is the special law.
* The ZMK (37/12, in force 11. 5. 2012) is later than the ZLI (7/12, in force 2. 2. 2012), says nothing of it, and ends only the old
  law on registers (čl. 84). ZLI čl. 15 st. 5 applies the ZUP, not the ZMK, to what the ZLI leaves open; it is no clause on this pair.
* The other enclosures of čl. 14 st. 2 (tač. 3–6) are not register data and are not modelled.
-/

namespace BihLaw.Findings.Bih1701CrossCheck

open BihLaw

/-- The enclosures of čl. 14 st. 2 tač. 1 and 2, all from the registers (ZMK čl. 63 st. 2 and 6). -/
inductive Isprava where
  | izvodRodjenih
  | uvjerenjeODrzavljanstvu
  /-- extract from the register in which the fact whose change is sought is entered (tač. 2) -/
  | izvodOCinjenici
  deriving Repr, DecidableEq

/-- What the body decides. -/
inductive Predmet where
  | promjenaLicnogImena
  /-- any other matter; `oPravima`: it concerns rights or duties of citizens -/
  | drugi (oPravima : Bool)
  deriving Repr, DecidableEq

structure Situation where
  predmet : Predmet
  /-- which register data the matter needs, where it is not a change of name -/
  potrebnaInace : Isprava → Bool
  /-- the data are in a register kept by a municipality or city of the Federation -/
  uKnjigamaFederacije : Isprava → Bool
  /-- ZLI čl. 14 st. 3: adapting to our spelling a name from a foreign body's birth extract -/
  prilagodbaStranogUpisa : Bool
  /-- ZLI čl. 23: the procedure was begun under the earlier law -/
  zapocetPoRanijemZakonu : Bool

/-- The matter concerns a right or duty of a citizen; a change of name does (ZLI čl. 9 st. 1). -/
def oPravima : Predmet → Prop
  | .promjenaLicnogImena => True
  | .drugi b => b = true

/-- The data are needed for the decision; for a change of name ZLI čl. 14 st. 2 asks for all three. -/
def potrebna (s : Situation) (i : Isprava) : Prop :=
  match s.predmet with
  | .promjenaLicnogImena => True
  | .drugi _ => s.potrebnaInace i = true

/-- How the body handles each document. The two are independent, so that asking the party and obtaining it too is possible. -/
structure Postupanje where
  traziOdStranke : Isprava → Bool
  pribavljaSam : Isprava → Bool

def srcZli (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ličnom imenu",
    gazette := "Službene novine Federacije BiH 7/12", article }

def srcZmk : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 6 st. 3" }

/-- ZLI čl. 14 st. 2 with čl. 1: a request for a change of name of a person entered in a birth register in the Federation; the
applicant encloses every document. Exceptions: čl. 14 st. 3 ('Izuzetno …', its own list of enclosures) and čl. 23 st. 2 (in
procedures begun earlier what was not enclosed "pribavit će po službenoj dužnosti organ koji vodi postupak"). -/
def zli14 : Norm Situation Postupanje :=
  { source := srcZli "čl. 14 st. 2",
    enacted := 20120202,
    scope := fun s => s.predmet = .promjenaLicnogImena ∧ s.uKnjigamaFederacije .izvodRodjenih = true,
    exceptions :=
      [{ source := srcZli "čl. 14 st. 3", holds := fun s => s.prilagodbaStranogUpisa = true },
       { source := srcZli "čl. 23 st. 2", holds := fun s => s.zapocetPoRanijemZakonu = true }],
    deontic := .duty fun _ c => ∀ i, c.traziOdStranke i = true }

/-- ZMK čl. 6 st. 3: a body decides on rights or duties of citizens and needs data from the registers; it obtains the proof of
them itself, and does not leave that to the party. -/
def zmk6 : Norm Situation Postupanje :=
  { source := srcZmk,
    enacted := 20120511,
    scope := fun s => oPravima s.predmet ∧ ∃ i, potrebna s i ∧ s.uKnjigamaFederacije i = true,
    deontic := .duty fun s c => ∀ i, potrebna s i → s.uKnjigamaFederacije i = true →
      c.pribavljaSam i = true ∧ c.traziOdStranke i = false }

/-- Every request under čl. 14 st. 2 is a case of čl. 6 st. 3. -/
theorem zli_sub_zmk (s : Situation) (h : zli14.scope s) : zmk6.scope s := by
  obtain ⟨hp, hk⟩ := h
  refine ⟨?_, .izvodRodjenih, ?_, hk⟩
  · rw [hp]; exact trivial
  · unfold potrebna; rw [hp]; exact trivial

/-- Wherever both govern, no handling honours both: the birth extract is enough. -/
theorem collide_of_applies {s : Situation} (h₁ : zli14.applies s) (h₂ : zmk6.applies s) : Collide zli14 zmk6 s := by
  refine ⟨h₁, h₂, ?_⟩
  intro c hc
  have hn : potrebna s .izvodRodjenih := by unfold potrebna; rw [h₁.1.1]; exact trivial
  have e₁ : c.traziOdStranke .izvodRodjenih = true := hc.1 _
  have e₂ : c.traziOdStranke .izvodRodjenih = false := (hc.2 _ hn h₁.1.2).2
  rw [e₁] at e₂
  cases e₂

/-- A request for a change of name today; all data in registers of the Federation. -/
def slucaj : Situation := ⟨.promjenaLicnogImena, fun _ => false, fun _ => true, false, false⟩

/-- Another matter on a citizen's right that needs the birth data: under čl. 6 st. 3 only. -/
def drugaStvar : Situation := ⟨.drugi true, fun _ => true, fun _ => true, false, false⟩

theorem zli_applies : zli14.applies slucaj := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  rcases List.mem_cons.mp he with h | h
  · rw [h]; exact Bool.false_ne_true
  · rw [List.mem_singleton.mp h]; exact Bool.false_ne_true

theorem zmk_applies : zmk6.applies slucaj :=
  Norm.applies_of_no_exceptions rfl (zli_sub_zmk _ zli_applies.1)

/-- *Lex specialis* points to the ZLI. -/
theorem specialis : PrevailsBy .specialis zli14 zmk6 :=
  ⟨rfl, rfl, zli_sub_zmk, drugaStvar, ⟨rfl, .izvodRodjenih, rfl, rfl⟩, fun h => by cases h.1⟩

/-- *Lex posterior* points to the ZMK. -/
theorem posterior : PrevailsBy .posterior zmk6 zli14 :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- A citizen entered in a birth register in the Federation asks the cantonal ministry of the interior to change their name. The law
on personal names has them enclose the birth extract, the certificate of citizenship and the extract on the fact to be changed;
the law on registers has the ministry obtain the proof of those same data from the registry ex officio. Both laws are federal;
the first is the special one and the second the later one, so no rule decides. -/
theorem conflict : GenuineConflict zli14 zmk6 :=
  ⟨slucaj, collide_of_applies zli_applies zmk_applies, unsettled_specialis_posterior specialis posterior⟩

/-! ## Controls -/

/-- The reading not taken: the body obtains the proof, and nothing keeps it from asking the party too. -/
def zmk6Kumulativno : Norm Situation Postupanje :=
  { zmk6 with deontic := .duty fun s c => ∀ i, potrebna s i → s.uKnjigamaFederacije i = true → c.pribavljaSam i = true }

theorem no_collision_if_cumulative (s : Situation) : ¬ Collide zli14 zmk6Kumulativno s :=
  fun h => h.2.2 ⟨fun _ => true, fun _ => true⟩ ⟨fun _ => rfl, fun _ _ _ => rfl⟩

/-- In a procedure begun under the earlier law the body obtains the documents under both laws. -/
theorem no_collision_prijelazni {s : Situation} (h : s.zapocetPoRanijemZakonu = true) : ¬ Collide zli14 zmk6 s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), h⟩

end BihLaw.Findings.Bih1701CrossCheck
