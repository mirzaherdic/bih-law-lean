import BihLaw.Findings.Bih0903

/-!
# BIH-2046: the craftsman's decision on entry in the court register (Županija Posavska)

Županija Posavska, Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24),
čl. 139 st. 1, first indent. The registers, the decisions each person can obtain, the readings of 'sudski registar' and the federal
provisions they come from are in `BihLaw/Findings/Bih0903.lean`. Formalized in MH-1168.

The act differs from the five of BIH-0903 to BIH-0907 in three points.

**Small objects and sites.** čl. 139 st. 2: 'Za objekte manjeg značaja i mala gradilišta izvođač ne mora imati sve dokumente navedene
u prethodnom stavku. Ministarstvo će svojom uredbom definirati minimalan obim potrebne dokumentacije na gradilištu.' The act
defines neither term, and does not say which documents fall away. The module takes the reading that favours the act: on such an
object or site the decision is not owed. Whether an object or site is one is an open term (`smallSite`). The dwellings of up to
300 m2 a craftsman may build (čl. 99 st. 2) may well be such objects: the act relieves them elsewhere (no audit of the design,
čl. 98 st. 8; a decision on completion instead of a use permit, čl. 140 st. 2). So the witness is not a dwelling.

**Craft works on any building.** čl. 99 st. 4 lets craftsmen registered for certain craft works take part in building 'samostalno
ili kao podugovarači pravne osobe registrirane za djelatnost građenja', with no limit on the size or kind of the building.

**The definition of the contractor.** čl. 2 st. 1 tač. 47: 'Izvođač je pravna osoba koja kao gospodarsku djelatnost obavlja usluge
pri pripremi gradilišta, izvođenju građevinskih i drugih radova, …'. čl. 99 st. 1 gives the word a wider meaning ('pravna i fizička
osoba registrirana za obavljanje te djelatnosti (u daljnjem tekstu: izvođač)'), čl. 99 st. 4 calls the craftsmen 'takvi izvođači',
and čl. 188 st. 4 fines the 'fizička osoba – obrtnik kao izvođač radova' for the offences of st. 1, whose fourth indent is 'na
gradilištu nema dokumentaciju propisanu člankom 139'. The act so applies čl. 139 to craftsmen (`Addressee.article99`). On the
definition alone the duty would bind legal persons only, and could be met (`meetable_definition`).
-/

namespace BihLaw.Findings.Bih2046

open BihLaw
open BihLaw.Findings.Bih0903 (Situation Decision Reading Status Registered Keeps craftsman_cannot_keep registered_can_keep)

/-- A person building on a site, with what this act adds to the shared situation. -/
structure Site extends Situation where
  /-- 'ovlaštenje Ministarstva' for the works done (čl. 99 st. 1 and 4) -/
  authorised : Bool
  /-- the works done are craft works of the person's basic occupation ('određene vrste zanatskih radova u okviru djelatnosti građenja,
  u smislu osnovnog zanimanja', čl. 99 st. 4), alone or as a subcontractor, on a building of any size -/
  craftWorks : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article := article }

/-- čl. 139 st. 2. -/
def smallSite : OpenTerm Site :=
  { term := "objekte manjeg značaja i mala gradilišta"
    source := src "čl. 139 st. 2"
    decidedBy := "the urban planning and building inspector, under court review; the Ministry's decree on the minimum documentation"
    why := "the act defines neither term and sets no area, value or kind of building for them" }

/-- What a craftsman may build. čl. 99 st. 2: 'Fizičke osobe - obrtnici, registrirani za obavljanje djelatnosti građenja mogu se baviti
građenjem individualnih stambenih objekata korisne površine do 300 m² i stambeno poslovnih objekata korisne površine do 300 m² i svih
objekata za koje nije potrebno ishoditi odobrenje za građenje.' čl. 99 st. 4: craftsmen 'registrirane samo za obavljanje određenih
vrsta zanatskih radova … mogu sudjelovati u građenju i samostalno ili kao podugovarači pravne osobe registrirane za djelatnost
građenja samo ako imaju ovlaštenje za dotične vrste zanatskih radova'. -/
def CraftsmanMay (s : Site) : Prop :=
  (s.works = .residential ∧ s.usefulArea ≤ 300) ∨ s.works = .listedWithoutPermit ∨ s.craftWorks = true

inductive Addressee where
  /-- the contractor of čl. 99, whom čl. 188 st. 4 fines: legal persons and craftsmen -/
  | article99
  /-- the contractor of čl. 2 st. 1 tač. 47: 'pravna osoba' -/
  | definition47
  deriving DecidableEq

/-- The contractor: registered for building and authorised by the Ministry (čl. 99 st. 1), a natural person being a craftsman within
čl. 99 st. 2 or 4; on the definition of čl. 2 a legal person only. -/
def Contractor (a : Addressee) (s : Site) : Prop :=
  Registered s.contractor.status ∧ s.forBuilding = true ∧ s.authorised = true ∧
  (s.contractor.status.Natural → a = .article99 ∧ s.contractor.status = .craftsman ∧ CraftsmanMay s)

/-- čl. 139 st. 1: 'Izvođač na gradilištu, mora imati: – rješenje o upisu u sudski registar te ovlaštenje Ministarstva za obavljanje
djelatnosti građenja građevina ili pojedinih dijelova građevine, …'.

Conditions encoded: the contractor (`Contractor`). Exception: čl. 139 st. 2 (`smallSite`). The authorisation the same indent asks for
is a condition of being a contractor here, so it is at hand. The investor who builds for own needs (čl. 96 st. 6) is no registered
contractor and is left out. -/
def siteDocument (a : Addressee) (r : Reading) : Norm Site (List Decision) :=
  { source := src "čl. 139 st. 1"
    scope := Contractor a
    exceptions := [{ source := src "čl. 139 st. 2", holds := smallSite.Holds }]
    deontic := .duty fun s kept => Keeps r s.toSituation kept }

/-- Wherever čl. 139 st. 1 governs a craftsman and the site is not a small one, nothing the craftsman can keep on site meets it. -/
theorem impossible_at {s : Site} (hc : s.contractor.status = .craftsman) (hs : Contractor .article99 s)
    (h : ¬ smallSite.Holds s) : ImpossibleDuty (siteDocument .article99 .literal) := by
  refine (impossibleDuty_iff (n := siteDocument .article99 .literal) rfl).2 ⟨s, ⟨hs, ?_⟩, craftsman_cannot_keep hc⟩
  intro e he
  cases List.mem_singleton.1 he
  exact h

/-- A plasterer, a craftsman authorised for that craft, plastering a hospital of 8.000 m2 in Orašje as the subcontractor of a building
company. -/
def hospitalPlasterer : Site :=
  { contractor := ⟨1, .craftsman⟩, forBuilding := true, works := .craftSubcontract, grossArea := 8000, usefulArea := 8000,
    ownNeeds := false, qualified := false, authorised := true, craftWorks := true }

/-- The duty governs the plasterer on the hospital's site (čl. 99 st. 1 and 4, čl. 188 st. 4), if a hospital of 8.000 m2 is not
determined to be an object of minor importance or a small site (čl. 139 st. 2). Nothing the plasterer can keep there meets it: the
court makes no decision on the entry of a craftsman. -/
theorem defect (h : ¬ smallSite.Holds hospitalPlasterer) : ImpossibleDuty (siteDocument .article99 .literal) :=
  impossible_at rfl ⟨.inr .craftsman, rfl, rfl, fun _ => ⟨rfl, rfl, .inr (.inr rfl)⟩⟩ h

/-- A craftsman building a dwelling house of the given useful area for a client (čl. 99 st. 2). -/
def craftsmanHouse (area : Nat) : Site :=
  { contractor := ⟨1, .craftsman⟩, forBuilding := true, works := .residential, grossArea := area, usefulArea := area,
    ownNeeds := false, qualified := false, authorised := true, craftWorks := false }

/-- The same for a house, if it is determined not to be an object of minor importance or a small site: the less certain case. -/
theorem defect_house {area : Nat} (ha : area ≤ 300) (h : ¬ smallSite.Holds (craftsmanHouse area)) :
    ImpossibleDuty (siteDocument .article99 .literal) :=
  impossible_at rfl ⟨.inr .craftsman, rfl, rfl, fun _ => ⟨rfl, rfl, .inl ⟨rfl, ha⟩⟩⟩ h

/-- Control: on either looser reading of 'sudski registar' every contractor the duty governs can meet it. -/
theorem meetable (a : Addressee) {r : Reading} (hr : r ≠ .literal) : ¬ ImpossibleDuty (siteDocument a r) :=
  not_impossibleDuty_of_meetable (n := siteDocument a r) rfl fun _ h => registered_can_keep hr h.1.1

/-- Control: if 'izvođač' in čl. 139 meant only the legal person of čl. 2 st. 1 tač. 47, every contractor could meet the duty. -/
theorem meetable_definition (r : Reading) : ¬ ImpossibleDuty (siteDocument .definition47 r) :=
  not_impossibleDuty_of_meetable (n := siteDocument .definition47 r) rfl fun s h => by
    have hl : s.contractor.status = .legalPerson :=
      Classical.byContradiction fun hn => Addressee.noConfusion (h.1.2.2.2 hn).1
    exact Bih0903.courtSubject_can_keep r (hl ▸ .legalPerson)

/-- Control: if every site a craftsman may work on were determined to be a small one, the duty would reach no craftsman. -/
theorem no_craftsman_if_small (h : ∀ s : Site, s.contractor.status = .craftsman → smallSite.Holds s) {s : Site}
    (hs : (siteDocument .article99 .literal).applies s) : s.contractor.status ≠ .craftsman :=
  fun hc => hs.2 _ (List.Mem.head _) (h s hc)

end BihLaw.Findings.Bih2046
