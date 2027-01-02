import BihLaw.Defeasible

/-!
# BIH-2393, cross-check (MH-2195)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Zakon o električnoj energiji Federacije Bosne i
Hercegovine (Službene novine Federacije BiH 60/23), čl. 1, 77, 78, 174; Zakon o prostornom uređenju i građenju (Službeni
glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26), čl. 1, 4, 107, 125 to 127, 164, 176, 186, 194 to 196.

## Readings

* *Two legal orders*: the electricity law is a law of the Federation, the ban a law of the canton. *Lex specialis* and *lex
  posterior* do not reach across them, and neither text gives way to the other. Čl. 78 has no 'ako kantonalnim zakonom nije
  drugačije određeno'.
* *'Može'*: the operator may also refuse, so refusing breaks neither law. The conflict is between a permission and a ban.
* *'Planski dokumenti'* (čl. 78 st. 2 tač. a) is not defined in the electricity law. If a spatial plan of the whole canton
  were enough, hardly any area would be without one. `conflict` therefore rests on case b), legalisation; `conflict_bez_plana`
  adds case a).
* *The federal spatial planning law* (čl. 100 st. 2) punishes the approval of a connection of a building built without a
  permit. It is a law of the Federation older than 60/23; it does not touch the relation of 60/23 to the canton's law.
* *'Ne mogu se priključiti'* takes in the temporary connection: st. 3 allows that one 'izuzetno'. 'Ne mogu' is a ban, not a
  statement of fact: čl. 164 st. 2 and čl. 176 punish whoever allows the connection.
* *The canton's exception* (čl. 125 st. 3) has two conditions together: the legalisation is under way **and** the finished
  building is a dwelling or a holiday house. The federal law asks for no kind of building, and its cases are joined by 'ili'.
  The written consent of st. 4 is how the exception is carried out.
* *Čl. 127*: buildings finished by 23. 5. 1974 are not 'bespravno izgrađene'; they are left out of the ban as a second
  exception.
* *Case a) in the canton*: čl. 186 speaks of areas 'za koja nisu doneseni planski dokumenti'.

## Added after the comparison with the first module

* *'Izuzetno od stava (1)'* could mean that čl. 78 st. 2 only lifts the electricity law's own ban and gives no permission
  against another law (`docs/method/conflicts.md`, "A waiver of the act's own duty"). Not taken: it says what the operator
  'može izvršiti', on a certificate of the very authority that issues building permits, and st. 3 to 5 regulate that
  connection itself: by what procedure, until when ('do ispunjenja uslova za trajno priključenje ili do uklanjanja objekta')
  and that it may be ended on that authority's request. `no_collision_if_own_ban_only` is the other reading.
-/

namespace BihLaw.Findings.Bih2393CrossCheck

def zakonEE (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def zakonPUG (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- A building in Unsko-sanski kanton whose owner asks for a connection to the electricity distribution network. -/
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
  /-- It is a dwelling or a holiday house ('stambeni i vikend objekti'). -/
  stambeniIliVikend : Bool
  /-- It was built by 23. 5. 1974. -/
  izgradjenDo1974 : Bool
  deriving Repr, DecidableEq

/-- What the operator of the distribution network does with a request to connect the building. -/
inductive Postupanje where
  | odbija
  | privremenoPrikljucuje
  | trajnoPrikljucuje
  deriving Repr, DecidableEq

/-- Zakon o električnoj energiji čl. 78 st. 2: "Izuzetno od stava (1) ovog člana, operator distributivnog sistema može
izvršiti privremeno priključenje na distributivnu mrežu objekata izgrađenih bez odobrenja za građenje uz uvjerenje izdato
od strane organa uprave nadležnog za izdavanje odobrenja za građenje … u sljedećim slučajevima: a) ako se izgrađeni objekat
nalazi na području gdje nisu doneseni planski dokumenti, b) ako je izgrađeni objekat u postupku legalizacije." Encoded: a
finished building, no permit, the certificate, and case a) or b). 60/23 was published on 9. 8. 2023 and is in force on the
eighth day after that (čl. 174). -/
def privremenoDozvoljeno : Norm Objekat Postupanje :=
  { source := zakonEE "čl. 78 st. 2 tač. a, b",
    enacted := 20230817,
    scope := fun s => s.bezOdobrenja = true ∧ s.izgradjen = true ∧ s.uvjerenje = true ∧
      (s.bezPlanskihDokumenata = true ∨ s.uPostupkuLegalizacije = true),
    deontic := .permission fun _ c => c = .privremenoPrikljucuje }

/-- Čl. 125 st. 3: "Izuzetno, objekti (stambeni i vikend objekti) izgrađeni bez odobrenja za građenje mogu se privremeno
priključiti na komunalne instalacije i drugu infrastrukturu (… elektrovod, …), ukoliko su ispunjeni sljedeći uslovi: a) da
je u toku postupak njegove legalizacije, b) da je stambeni ili vikend objekt izgrađen." -/
def iznimka : Exception Objekat :=
  { source := zakonPUG "čl. 125 st. 3",
    holds := fun s => s.stambeniIliVikend = true ∧ s.uPostupkuLegalizacije = true ∧ s.izgradjen = true }

/-- Čl. 127: "Građevine izgrađene do 23.05.1974. godine bez odobrenja za građenje ne smatraju se bespravno izgrađenim
građevinama." -/
def stare : Exception Objekat :=
  { source := zakonPUG "čl. 127", holds := fun s => s.izgradjenDo1974 = true }

/-- Čl. 125 st. 2: "Građevine izgrađene bez odobrenja za građenje ne mogu se priključiti na uređaje i instalacije komunalne i
druge infrastrukture (vodovod, kanalizacija, elektrovod, …)." Čl. 164 st. 2 punishes the responsible person who approves the
connection to the 'elektromrežu'. The article was last written by 13/24, in force since 4. 5. 2024. -/
def zabrana : Norm Objekat Postupanje :=
  { source := zakonPUG "čl. 125 st. 2",
    enacted := 20240504,
    scope := fun s => s.bezOdobrenja = true ∧ s.izgradjen = true,
    exceptions := [iznimka, stare],
    deontic := .duty fun _ c => c = .odbija }

theorem unsettled : ¬ Settled privremenoDozvoljeno zabrana ∧ ¬ Settled zabrana privremenoDozvoljeno :=
  unsettled_of_order_ne (by simp [privremenoDozvoljeno, zabrana, zakonEE, zakonPUG]) (fun h => h) (fun h => h)

/-- A finished business building of a later date than 1974, without a permit, whose legalisation is under way; the
certificate was issued. -/
def witness : Objekat :=
  { bezOdobrenja := true, izgradjen := true, bezPlanskihDokumenata := false, uPostupkuLegalizacije := true,
    uvjerenje := true, stambeniIliVikend := false, izgradjenDo1974 := false }

/-- The federal law lets the operator connect `witness` temporarily (case b); the canton opens its exception only to
dwellings and holiday houses, so its ban stands. -/
theorem conflict : GenuineConflict privremenoDozvoljeno zabrana :=
  ⟨witness, ⟨⟨by simp [privremenoDozvoljeno, witness], by simp [privremenoDozvoljeno]⟩,
    ⟨by simp [zabrana, witness], by simp [zabrana, iznimka, stare, witness]⟩, .privremenoPrikljucuje, rfl, by simp⟩,
    unsettled⟩

/-- A dwelling in an area without planning documents, with no legalisation under way. -/
def witnessBezPlana : Objekat :=
  { witness with bezPlanskihDokumenata := true, uPostupkuLegalizacije := false, stambeniIliVikend := true }

/-- The collision in case a), also for a dwelling. -/
theorem conflict_bez_plana : GenuineConflict privremenoDozvoljeno zabrana :=
  ⟨witnessBezPlana, ⟨⟨by simp [privremenoDozvoljeno, witnessBezPlana, witness], by simp [privremenoDozvoljeno]⟩,
    ⟨by simp [zabrana, witnessBezPlana, witness], by simp [zabrana, iznimka, stare, witnessBezPlana, witness]⟩,
    .privremenoPrikljucuje, rfl, by simp⟩, unsettled⟩

/-- Control: for a finished dwelling or holiday house being legalised nothing collides. -/
theorem no_collision_in_exception (s : Objekat) (h : iznimka.holds s) : ¬ Collide privremenoDozvoljeno zabrana s :=
  not_collide_of_defeated_right ⟨iznimka, by simp [zabrana], h⟩

/-- The reading not taken: st. 2 only lifts its own law's ban and asks for or allows nothing by itself. -/
def samoVlastitaZabrana : Norm Objekat Postupanje :=
  { privremenoDozvoljeno with deontic := .duty fun _ _ => True }

/-- Control: on that reading the operator keeps both laws by refusing, and nothing collides. -/
theorem no_collision_if_own_ban_only (s : Objekat) : ¬ Collide samoVlastitaZabrana zabrana s := by
  intro ⟨_, _, h⟩
  exact h .odbija ⟨trivial, rfl⟩

end BihLaw.Findings.Bih2393CrossCheck
