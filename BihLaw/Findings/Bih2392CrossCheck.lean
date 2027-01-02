import BihLaw.Defeasible

/-!
# BIH-2392, cross-check (MH-2195)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Zakon o električnoj energiji Federacije Bosne i
Hercegovine (Službene novine Federacije BiH 60/23), čl. 1, 77, 78, 174; Zakon o prostornom uređenju i građenju (Službene
novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26), čl. 1, 2, 139, 177, 182 to 185; Zakon o
uvjetima i postupku legalizacije bespravno izgrađenih građevina (Službene novine Tuzlanskog kantona 3/26 – prečišćeni
tekst), čl. 1 to 7, 27 to 29.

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
* *'Priključak'* takes in the temporary one: čl. 6 st. 2 of the legalisation law allows a 'privremeno priključenje'
  'iznimno' from the ban of st. 1, so the ban covers it.
* *The canton's exception* (čl. 6 st. 2, 3) is written as an `Exception` of both cantonal bans. The federal case b) asks only
  that the legalisation is under way; the canton also asks for a request in time, installations in order, a certified
  statement of the owner and a confirmation about the orthophoto images. Where all are met nothing collides
  (`no_collision_in_exception`).
* *Case a)*: an owner who made no request has no exception, and čl. 5 st. 5 sends that building back to the spatial planning
  law and its ban.

## Added after the comparison with the first module

* *'Izuzetno od stava (1)'* could mean that čl. 78 st. 2 only lifts the electricity law's own ban and gives no permission
  against another law (`docs/method/conflicts.md`, "A waiver of the act's own duty"). Not taken: it says what the operator
  'može izvršiti', on a certificate of the very authority that issues building permits, and st. 3 to 5 regulate that
  connection itself: by what procedure, until when ('do ispunjenja uslova za trajno priključenje ili do uklanjanja objekta')
  and that it may be ended on that authority's request. `no_collision_if_own_ban_only` is the other reading.
-/

namespace BihLaw.Findings.Bih2392CrossCheck

def zakonEE (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def zakonPUG (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26", article }

def zakonLeg (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article }

/-- A building in Tuzlanski kanton whose owner asks for a connection to the electricity distribution network. -/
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
  /-- The owner asked for legalisation in the time of čl. 5 st. 1 of the legalisation law. -/
  zahtjevURoku : Bool
  /-- Its installations are technically in order. -/
  instalacijeIspravne : Bool
  /-- The owner signed the certified statement agreeing to be disconnected (čl. 6 st. 2). -/
  ovjerenaIzjava : Bool
  /-- The Ministry or municipality confirmed that it is on the orthophoto images of 2022, or stood in time (čl. 6 st. 3). -/
  potvrdaOSnimku : Bool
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

/-- Legalisation law čl. 6 st. 2: "Iznimno, vlasniku izgrađene građevine, koji je u roku iz članka 5. stavak (1) ovog zakona,
podnio zahtjev za legalizaciju, dozvolit će se privremeno priključenje na električnu mrežu, … ukoliko su instalacije
bespravno izgrađenih građevina u tehnički ispravnom stanju, a vlasnik bespravno izgrađene građevine potpiše izjavu, ovjerenu
kod nadležnog organa, kojom potvrđuje suglasnost sa isključenjem priključka, …"; st. 3: "… privremeno priključenje se može
izvršiti uz potvrdu Ministarstva, odnosno nadležnog općinskog/gradskog organa da se građevina nalazi na ortofoto snimcima
Federacije BiH iz 2022. godine, …" -/
def iznimka : Exception Objekat :=
  { source := zakonLeg "čl. 6 st. 2, 3",
    holds := fun s => s.izgradjen = true ∧ s.zahtjevURoku = true ∧ s.instalacijeIspravne = true ∧
      s.ovjerenaIzjava = true ∧ s.potvrdaOSnimku = true }

/-- Spatial planning law čl. 139 st. 2: "Za građevinu koja se gradi ili je izgrađena bez odobrenja za građenje ne smije se
dati priključak na električnu mrežu, javni vodovod, kanalizaciju i drugu komunalnu infrastrukturu." Čl. 177 st. 1 fines a
legal person that allows it. The exception of the legalisation law is granted to it too. 6/11 is in force since 8. 5. 2011. -/
def zabrana : Norm Objekat Postupanje :=
  { source := zakonPUG "čl. 139 st. 2",
    enacted := 20110508,
    scope := fun s => s.bezOdobrenja = true,
    exceptions := [iznimka],
    deontic := .duty fun _ c => c = .odbija }

/-- Legalisation law čl. 6 st. 1: "Za bespravno izgrađenu građevinu ne smije se dati priključak na električnu mrežu, …"; by
čl. 2 such a building is one begun or finished 'bez pravomoćnog odobrenja za građenje' (or departing from its permit, which
is no case of the federal article and is left out of the situations). -/
def zabranaLeg : Norm Objekat Postupanje :=
  { zabrana with source := zakonLeg "čl. 6 st. 1", enacted := 0 }

/-- A finished building whose legalisation is under way on a request made in time, with the certificate; the owner has not
signed the certified statement. -/
def witness : Objekat :=
  { bezOdobrenja := true, izgradjen := true, bezPlanskihDokumenata := false, uPostupkuLegalizacije := true,
    uvjerenje := true, zahtjevURoku := true, instalacijeIspravne := true, ovjerenaIzjava := false,
    potvrdaOSnimku := true }

/-- The federal law lets the operator connect `witness` temporarily (case b); the canton's ban stands, since the condition of
its exception on the statement is not met. -/
theorem conflict : GenuineConflict privremenoDozvoljeno zabrana :=
  ⟨witness, ⟨⟨by simp [privremenoDozvoljeno, witness], by simp [privremenoDozvoljeno]⟩,
    ⟨by simp [zabrana, witness], by simp [zabrana, iznimka, witness]⟩, .privremenoPrikljucuje, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [privremenoDozvoljeno, zabrana, zakonEE, zakonPUG]) (fun h => h) (fun h => h)⟩

/-- The same against the ban of the legalisation law itself. -/
theorem conflict_legalizacija : GenuineConflict privremenoDozvoljeno zabranaLeg :=
  ⟨witness, ⟨⟨by simp [privremenoDozvoljeno, witness], by simp [privremenoDozvoljeno]⟩,
    ⟨by simp [zabranaLeg, zabrana, witness], by simp [zabranaLeg, zabrana, iznimka, witness]⟩,
    .privremenoPrikljucuje, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [privremenoDozvoljeno, zabranaLeg, zakonEE, zakonLeg]) (fun h => h) (fun h => h)⟩

/-- A building in an area without planning documents whose owner made no request for legalisation. -/
def witnessBezPlana : Objekat :=
  { witness with bezPlanskihDokumenata := true, uPostupkuLegalizacije := false, zahtjevURoku := false }

/-- The collision in case a). -/
theorem conflict_bez_plana : GenuineConflict privremenoDozvoljeno zabrana :=
  ⟨witnessBezPlana, ⟨⟨by simp [privremenoDozvoljeno, witnessBezPlana, witness], by simp [privremenoDozvoljeno]⟩,
    ⟨by simp [zabrana, witnessBezPlana, witness], by simp [zabrana, iznimka, witnessBezPlana, witness]⟩,
    .privremenoPrikljucuje, rfl, by simp⟩,
    unsettled_of_order_ne (by simp [privremenoDozvoljeno, zabrana, zakonEE, zakonPUG]) (fun h => h) (fun h => h)⟩

/-- Control: where the canton's exception applies nothing collides. -/
theorem no_collision_in_exception (s : Objekat) (h : iznimka.holds s) : ¬ Collide privremenoDozvoljeno zabrana s :=
  not_collide_of_defeated_right ⟨iznimka, by simp [zabrana], h⟩

/-- The reading not taken: st. 2 only lifts its own law's ban and asks for or allows nothing by itself. -/
def samoVlastitaZabrana : Norm Objekat Postupanje :=
  { privremenoDozvoljeno with deontic := .duty fun _ _ => True }

/-- Control: on that reading the operator keeps both laws by refusing, and nothing collides. -/
theorem no_collision_if_own_ban_only (s : Objekat) : ¬ Collide samoVlastitaZabrana zabrana s := by
  intro ⟨_, _, h⟩
  exact h .odbija ⟨trivial, rfl⟩

end BihLaw.Findings.Bih2392CrossCheck
