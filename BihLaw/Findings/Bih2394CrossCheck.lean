import BihLaw.Defeasible

/-!
# BIH-2394, cross-check (MH-2195)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Zakon o prostornom uređenju i građenju
Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 7/13, 16/13, 6/15, 7/17, 8/22,
11/24, 7/26), čl. 1, 118a, 180, 188; Zakon o električnoj energiji Federacije Bosne i Hercegovine (Službene novine Federacije
BiH 60/23), čl. 1, 77, 78, 174.

## Readings

* *The canton's three cases* are joined by 'ili': an inhabited dwelling is enough by itself, with planning documents in the
  area and without legalisation. The federal article has two cases and not that one.
* *The federal list is closed*: st. 1 forbids, and st. 2 allows 'izuzetno … u sljedećim slučajevima'. It has no 'naročito' and
  leaves no further case to the cantons.
* *'Građevinska dozvola'* in čl. 118a is the 'odobrenje za građenje' of the federal article.
* *Two legal orders*: *lex specialis* and *lex posterior* do not reach across them, and neither text gives way to the other.
* *Case a)* of both laws is a matter of its own here: the witness stands in an area with planning documents of every kind.

## Added after the comparison with the first module

* *'Izuzetno od stava (1)'* could mean that čl. 118a st. 2 only lifts the canton's own ban and gives no permission against
  another law (`docs/method/conflicts.md`, "A waiver of the act's own duty"). Not taken: it says what the operator 'može
  izvršiti', and st. 2 to 6 regulate that connection itself: whose consent, by what procedure, how long and how it ends.
  `no_collision_if_own_ban_only` is the other reading.
-/

namespace BihLaw.Findings.Bih2394CrossCheck

def zakonEE (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def zakonPUG (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26", article }

/-- A building in Bosansko-podrinjski kanton whose owner asks for a connection to the electricity distribution network. -/
structure Objekat where
  /-- Built, or being built, without a building permit. -/
  bezOdobrenja : Bool
  /-- Finished ('izgrađen'), not still being built. -/
  izgradjen : Bool
  /-- It stands in an area for which no planning documents were adopted. -/
  bezPlanskihDokumenata : Bool
  /-- A legalisation procedure for it is under way. -/
  uPostupkuLegalizacije : Bool
  /-- The authority competent for building permits issued the certificate of čl. 78 st. 2. -/
  uvjerenje : Bool
  /-- It is a dwelling ('stambeni objekat'). -/
  stambeni : Bool
  /-- People have moved in ('useljen'). -/
  useljen : Bool
  /-- The authority competent for building permits gave its written consent (čl. 118a st. 2). -/
  pisanaSaglasnost : Bool
  deriving Repr, DecidableEq

/-- What the operator of the distribution network does with a request to connect the building. -/
inductive Postupanje where
  | odbija
  | privremenoPrikljucuje
  | trajnoPrikljucuje
  deriving Repr, DecidableEq

/-- Čl. 118a st. 2 tač. b: "Izuzetno od stava (1) ovog člana, Operator distributivnog sistema može izvršiti privremeno
priključenje bespravno izgrađenih objekata na distributivnu mrežu, uz pisanu saglasnost organa uprave nadležnog za izdavanje
građevinske dozvole, u slijedećim slučajevima: … b) ako je izgrađeni stambeni objekat useljen ili". Inserted by 16/13. -/
def useljeniDozvoljeno : Norm Objekat Postupanje :=
  { source := zakonPUG "čl. 118a st. 2 tač. b",
    scope := fun s => s.bezOdobrenja = true ∧ s.izgradjen = true ∧ s.stambeni = true ∧ s.useljen = true ∧
      s.pisanaSaglasnost = true,
    deontic := .permission fun _ c => c = .privremenoPrikljucuje }

/-- Zakon o električnoj energiji čl. 78 st. 2: the temporary connection is allowed 'uz uvjerenje …' "a) ako se izgrađeni
objekat nalazi na području gdje nisu doneseni planski dokumenti, b) ako je izgrađeni objekat u postupku legalizacije." -/
def dvaSlucaja : Exception Objekat :=
  { source := zakonEE "čl. 78 st. 2 tač. a, b",
    holds := fun s => s.izgradjen = true ∧ s.uvjerenje = true ∧
      (s.bezPlanskihDokumenata = true ∨ s.uPostupkuLegalizacije = true) }

/-- Čl. 78 st. 1: "Priključenje na distributivnu mrežu objekata izgrađenih bez odobrenja za građenje nije dozvoljeno." In
force since 17. 8. 2023. -/
def zabrana : Norm Objekat Postupanje :=
  { source := zakonEE "čl. 78 st. 1",
    enacted := 20230817,
    scope := fun s => s.bezOdobrenja = true ∧ s.izgradjen = true,
    exceptions := [dvaSlucaja],
    deontic := .duty fun _ c => c = .odbija }

/-- An inhabited dwelling without a permit, in an area with planning documents, with no legalisation under way; the authority
gave its written consent and a certificate of these facts. -/
def witness : Objekat :=
  { bezOdobrenja := true, izgradjen := true, bezPlanskihDokumenata := false, uPostupkuLegalizacije := false,
    uvjerenje := true, stambeni := true, useljen := true, pisanaSaglasnost := true }

/-- The cantonal law lets the operator connect `witness` temporarily because people live in it; the federal law forbids the
connection, since neither of its two cases is there. -/
theorem conflict : GenuineConflict useljeniDozvoljeno zabrana :=
  ⟨witness, ⟨⟨by simp [useljeniDozvoljeno, witness], by simp [useljeniDozvoljeno]⟩,
    ⟨by simp [zabrana, witness], by simp [zabrana, dvaSlucaja, witness]⟩, .privremenoPrikljucuje, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [useljeniDozvoljeno, zabrana, zakonEE, zakonPUG]) (fun h => h) (fun h => h)⟩

/-- Control: where one of the federal cases is there too, nothing collides. -/
theorem no_collision_in_federal_cases (s : Objekat) (h : dvaSlucaja.holds s) : ¬ Collide useljeniDozvoljeno zabrana s :=
  not_collide_of_defeated_right ⟨dvaSlucaja, by simp [zabrana], h⟩

/-- The reading not taken: st. 2 only lifts its own law's ban and asks for or allows nothing by itself. -/
def samoVlastitaZabrana : Norm Objekat Postupanje :=
  { useljeniDozvoljeno with deontic := .duty fun _ _ => True }

/-- Control: on that reading the operator keeps both laws by refusing, and nothing collides. -/
theorem no_collision_if_own_ban_only (s : Objekat) : ¬ Collide samoVlastitaZabrana zabrana s := by
  intro ⟨_, _, h⟩
  exact h .odbija ⟨trivial, rfl⟩

end BihLaw.Findings.Bih2394CrossCheck
