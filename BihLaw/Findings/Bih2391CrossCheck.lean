import BihLaw.Defeasible

/-!
# BIH-2391, cross-check (MH-2195)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Zakon o električnoj energiji Federacije Bosne i
Hercegovine (Službene novine Federacije BiH 60/23), čl. 1, 77, 78, 174; Zakon o prostornom uređenju i građenju Županije Posavske
(Narodne novine Županije Posavske 6/16, 10/19, 9/24), čl. 1, 2, 120, 121, 191, 199, 202 to 205.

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
* *'Priključak'* without any addition takes in the temporary one: what is banned is giving the connection, and the penalty
  article names every 'priključenje'. `no_collision_if_only_permanent` is the other reading.
* *Legalisation in the canton*: čl. 199 st. 1 has the owners of buildings built illegally start a later procedure for the
  permit, so there are buildings 'u postupku legalizacije'. It says nothing about connections. Čl. 65 st. 5 speaks of areas
  'za koja nije donesen planski dokument', so case a) exists in the county's own words too.

## Added after the comparison with the first module

* *'Izuzetno od stava (1)'* could mean that čl. 78 st. 2 only lifts the electricity law's own ban and gives no permission
  against another law (`docs/method/conflicts.md`, "A waiver of the act's own duty"). Not taken: it says what the operator
  'može izvršiti', on a certificate of the very authority that issues building permits, and st. 3 to 5 regulate that
  connection itself: by what procedure, until when ('do ispunjenja uslova za trajno priključenje ili do uklanjanja objekta')
  and that it may be ended on that authority's request. `no_collision_if_own_ban_only` is the other reading.
-/

namespace BihLaw.Findings.Bih2391CrossCheck

def zakonEE (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def zakonPUG (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- A building in Županija Posavska whose owner asks for a connection to the electricity distribution network. -/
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

/-- Čl. 120 st. 2: "Za građevinu koja se gradi ili je izgrađena bez odobrenja za građenje ne smije se dati priključak na
električnu mežu, javni vodovod, kanalizaciju ili drugu komunalnu infrastrukturu." Čl. 191 st. 1 fines a legal person that
'dozvoli priključenje bespravno izgrađene građevine, na električnu mrežu'. No exception
in the act. In force since 26. 7. 2016 (6/16, čl. 205). -/
def zabrana : Norm Objekat Postupanje :=
  { source := zakonPUG "čl. 120 st. 2",
    enacted := 20160726,
    scope := fun s => s.bezOdobrenja = true,
    deontic := .duty fun _ c => c = .odbija }

theorem unsettled : ¬ Settled privremenoDozvoljeno zabrana ∧ ¬ Settled zabrana privremenoDozvoljeno :=
  unsettled_of_order_ne (by simp [privremenoDozvoljeno, zabrana, zakonEE, zakonPUG]) (fun h => h) (fun h => h)

/-- A finished building without a permit, in an area with planning documents, whose legalisation is under way; the
certificate was issued. -/
def witness : Objekat :=
  { bezOdobrenja := true, izgradjen := true, bezPlanskihDokumenata := false, uPostupkuLegalizacije := true,
    uvjerenje := true }

/-- The federal law lets the operator connect `witness` temporarily (case b); the cantonal law forbids any connection of a
building without a permit, and legalisation under way is no permit yet. -/
theorem conflict : GenuineConflict privremenoDozvoljeno zabrana :=
  ⟨witness, ⟨⟨by simp [privremenoDozvoljeno, witness], by simp [privremenoDozvoljeno]⟩,
    ⟨by simp [zabrana, witness], by simp [zabrana]⟩, .privremenoPrikljucuje, rfl, by simp⟩, unsettled⟩

/-- The same building with no legalisation, in an area without planning documents. -/
def witnessBezPlana : Objekat :=
  { witness with bezPlanskihDokumenata := true, uPostupkuLegalizacije := false }

/-- The collision in case a). -/
theorem conflict_bez_plana : GenuineConflict privremenoDozvoljeno zabrana :=
  ⟨witnessBezPlana, ⟨⟨by simp [privremenoDozvoljeno, witnessBezPlana, witness], by simp [privremenoDozvoljeno]⟩,
    ⟨by simp [zabrana, witnessBezPlana, witness], by simp [zabrana]⟩, .privremenoPrikljucuje, rfl, by simp⟩, unsettled⟩

/-- The reading not taken: 'priključak' is the permanent connection only. -/
def zabranaTrajnog : Norm Objekat Postupanje :=
  { zabrana with deontic := .duty fun _ c => c ≠ .trajnoPrikljucuje }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_only_permanent (s : Objekat) : ¬ Collide privremenoDozvoljeno zabranaTrajnog s := by
  intro ⟨_, _, c, hc, hn⟩
  have hc' : c = .privremenoPrikljucuje := hc
  subst hc'
  exact hn (by simp)

/-- The reading not taken: st. 2 only lifts its own law's ban and asks for or allows nothing by itself. -/
def samoVlastitaZabrana : Norm Objekat Postupanje :=
  { privremenoDozvoljeno with deontic := .duty fun _ _ => True }

/-- Control: on that reading the operator keeps both laws by refusing, and nothing collides. -/
theorem no_collision_if_own_ban_only (s : Objekat) : ¬ Collide samoVlastitaZabrana zabrana s := by
  intro ⟨_, _, h⟩
  exact h .odbija ⟨trivial, rfl⟩

end BihLaw.Findings.Bih2391CrossCheck
