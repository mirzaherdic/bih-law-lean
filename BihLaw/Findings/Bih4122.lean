import BihLaw.Findings.Bih4121

/-!
# BIH-4122: fines for the archive and for a public institution or company that creates records from 100 KM (USK Zakon o arhivskoj djelatnosti čl. 48 st. 2) vs no fine for a legal person below 500 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-3660. The federal floor, its reading (ZP čl. 22 st. 4 with čl. 19 and 113 st. 2) and the general theorems are in
`BihLaw.Findings.Bih4121`.

**The cantonal law**: Zakon o arhivskoj djelatnosti, Službeni glasnik Unsko-sanskog kantona 6/99 (in force on the day of publication, 10. 8. 1999),
10/03, which did not touch čl. 48.
* čl. 48 st. 2: 'Novčanom kaznom od 100,00 KM do 3.000,00 KM kaznit će se za prekršaj:' (1) 'stvaralac javne arhivske i registraturne građe koji o
  osnivanju, promjeni djelatnosti i ustrojstva ne izvijesti Arhiv u smislu člana 5. stav. 2. ovog zakona', (2), (3), (4), (6) 'Arhiv' for breaches of
  čl. 14, 15, 20, 21, 23 and 38, (5) 'direktor Arhiva'.
* čl. 48 st. 3 fines the 'Odgovorna osoba stvaraoca i imaoca' apart, from 500 to 2.000 KM: st. 2 is for the creator and the archive themselves.
* čl. 5 st. 1: the creators are 'organa državne vlasti, organa lokalne samouprave i uprave, javnih ustanova i javnih preduzeća, trgovačkih društava i
  drugih osoba koje obavljaju javnu službu i imaju javna ovlašćenja'. St. 2: they 'dužni su o svom osnivanju te o promjeni statusa i organizacije
  obavijestiti Arhiv'.

**Which of them are legal persons.** A company is one (FBiH Zakon o privrednim društvima čl. 2 st. 1: 'Društvo je pravno lice'); so is an institution
(Uredba sa zakonskom snagom o ustanovama, 6/92, čl. 1 st. 2: 'Ustanova ima svojstvo pravnog lica'). Čl. 3 st. 6 of the cantonal law calls archives 'ustanove', and
čl. 39 has the Assembly found the canton's one, so the archive is a legal person too. It works: its site (arhivusk.ba, read 2. 1. 2027) calls it 'JU Arhiv
Unsko-sanskog kantona', organised 'sa statusom javne ustanove' by the Assembly's decision of 8. 9. 1998. The bodies of government among the creators are not in question
here (`Bih4121.no_collision_body`; whether they can be fined is BIH-4124), nor is the director, a natural person (item 5).
-/

namespace BihLaw.Findings.Bih4122

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih4121

def cantonalSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o arhivskoj djelatnosti",
    gazette := "Službeni glasnik Unsko-sanskog kantona 6/99, 10/03", article := "čl. 48 st. 2" }

/-- The items of čl. 48 st. 2 with the offender each names. -/
def Offends (c : Case) : Prop :=
  (c.role = .holder ∧ c.offence = 1) ∨
    (c.role = .archive ∧ (c.offence = 2 ∨ c.offence = 3 ∨ c.offence = 4 ∨ c.offence = 6)) ∨
    (c.role = .director ∧ c.offence = 5)

/-- Čl. 48 st. 2 (quoted above). Conditions: a creator of public records, the archive or its director that committed the item naming it. Allowed: 100 to
3.000 KM. -/
def cl48 : Norm Case Fine := fineRange cantonalSource 19990810 Offends 100 3000

/-- A public company that did not tell the archive of its reorganisation. -/
def publicCompany : Case := { person := .legal, role := .holder, offence := 1, mitigated := false, archiveWorks := true }

/-- The canton's archive, an institution, that keeps no records of čl. 38. -/
def archive : Case := { person := .legal, role := .archive, offence := 6, mitigated := false, archiveWorks := true }

/-- The witness in words: a public company does not tell the archive of its reorganisation (čl. 5 st. 2) and is fined 100 KM. USK čl. 48 st. 2 allows that
amount; under ZP čl. 22 st. 4 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl48 floor :=
  ⟨publicCompany, genuine_of_minimum "Unsko-sanski" rfl publicCompany rfl (.inl ⟨rfl, rfl⟩) (by decide) (by decide)⟩

/-- The same for the archive, which is an institution and so a legal person. -/
theorem conflict_archive : GenuineConflict cl48 floor :=
  ⟨archive, genuine_of_minimum "Unsko-sanski" rfl archive rfl (.inr (.inl ⟨rfl, .inr (.inr (.inr rfl))⟩)) (by decide) (by decide)⟩

/-- If čl. 22 st. 4 bound the legislator only, čl. 19 would still bind the court where there are mitigating circumstances. -/
theorem conflict_with_mitigation_floor : GenuineConflict cl48 mitigationFloor :=
  ⟨{ publicCompany with mitigated := true },
    genuine_of_minimum_mitigated "Unsko-sanski" rfl { publicCompany with mitigated := true } rfl rfl (.inl ⟨rfl, rfl⟩) (by decide) (by decide)⟩

/-- Control: the director of the archive, a natural person, is outside the floor for legal persons. -/
theorem no_collision_director (m : Bool) : ¬ Collide cl48 floor { person := .natural, role := .director, offence := 5, mitigated := m, archiveWorks := true } :=
  no_collision_natural _ _ rfl

/-- A fine of 500 KM honours both laws. -/
theorem shared_amount : km 100 ≤ km 500 ∧ km 500 ≤ km 3000 := ⟨km_le (by decide), km_le (by decide)⟩

end BihLaw.Findings.Bih4122
