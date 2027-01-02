import BihLaw.Defeasible

/-!
# BIH-2274, cross-check (MH-2879)

Second formalization, written from the claim and the articles in `corpus/` before the first module was opened
(`docs/method/cross-check.md`). Acts: Zakon o lokalnoj samoupravi (Narodne novine Hercegbosanske županije 4/98, 13/00,
10/05), čl. 4, 11, 12, 21; Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i
Hercegovine (Službene novine Federacije BiH 19/08), čl. 1, 4, 7, 10, 13.

## Readings

* *The same case*: 'privremeno nije u mogućnosti da obavlja svoju dužnost' and 'za vrijeme privremene … spriječenosti'.
  'Odsutnost' alone is wider in the federal law: a mayor who is away may still be able to act.
* *One stand-in*: 'vršit će funkciju općinskog načelnika' and 'zamjenjuje' each name who holds the office for that time;
  the municipality has one mayor (Ustav Federacije BiH čl. VI.3 st. 1). The conduct is the person who takes it over.
* *Whom the mayor authorises*: an official or employee of the municipal administration. Where the mayor authorised no
  one, čl. 7 st. 1 names nobody, and where the person authorised is also the chair of the council, one person meets both
  rules (`no_collision_if_same_person`). The chair heads the council, not the administration (cantonal čl. 11, 12), so
  the usual case is two persons.
* *Which mayors*: 'općinski načelnik' in the cantonal čl. 21 st. 5 has no limit to a mayor the council elected (st. 2).
  `no_collision_if_only_council_elected` is the control for the reading that it has.
* *Two legal orders*: neither law gives way to the other, and the framework law 49/06 (čl. 58 st. 4) says nothing on
  the matter.
-/

namespace BihLaw.Findings.Bih2274CrossCheck

def kantonalni (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article }

def federalni (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/08", article }

/-- A person in the municipality; the number only tells persons apart. -/
structure Osoba where
  broj : Nat
  /-- 'Dužnosnik ili djelatnik općinskih organa uprave'. -/
  izOrganaUprave : Bool
  deriving DecidableEq

/-- A municipality of the canton whose mayor is in office. -/
structure Slucaj where
  opcinaKantona : Bool
  /-- The council elected the mayor (else the voters did, 19/08 čl. 4 st. 1). -/
  izabraloVijece : Bool
  /-- The mayor is absent for a time. -/
  privremenoOdsutan : Bool
  /-- The mayor is for a time unable to perform the duty. -/
  privremenoSprijecen : Bool
  predsjedavajuciVijeca : Osoba
  /-- Whom the mayor authorised to stand in, if anyone. -/
  ovlasteni : Option Osoba

/-- "U slučaju da općinski načelnik privremeno nije u mogućnosti da obavlja svoju dužnost predsjedavajući općinskog
vijeća vršit će funkciju općinskog načelnika." The conduct is who takes over the office. -/
def predsjedavajuci : Norm Slucaj Osoba :=
  { source := kantonalni "čl. 21 st. 5",
    scope := fun s => s.opcinaKantona = true ∧ s.privremenoSprijecen = true,
    deontic := .duty fun s c => c = s.predsjedavajuciVijeca }

/-- "Načelnika za vrijeme privremene odsutnosti ili spriječenosti zamjenjuje dužnosnik ili djelatnik općinskih organa
uprave, kojeg on ovlasti." -/
def ovlasteniSluzbenik : Norm Slucaj Osoba :=
  { source := federalni "čl. 7 st. 1", enacted := 20080417,
    scope := fun s => s.opcinaKantona = true ∧ (s.privremenoOdsutan = true ∨ s.privremenoSprijecen = true) ∧
      ∃ o, s.ovlasteni = some o ∧ o.izOrganaUprave = true,
    deontic := .duty fun s c => s.ovlasteni = some c ∧ c.izOrganaUprave = true }

/-- A mayor elected by the voters is in hospital for a month and has authorised an official of the municipal
administration, who is not the chair of the council. -/
def witness : Slucaj :=
  { opcinaKantona := true, izabraloVijece := false, privremenoOdsutan := true, privremenoSprijecen := true,
    predsjedavajuciVijeca := ⟨1, false⟩, ovlasteni := some ⟨2, true⟩ }

/-- In `witness` the cantonal law gives the office to the chair of the council, the federal law to the official the mayor
authorised. -/
theorem conflict : GenuineConflict predsjedavajuci ovlasteniSluzbenik := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, by simp [predsjedavajuci]⟩,
    ⟨⟨rfl, Or.inl rfl, ⟨2, true⟩, rfl, rfl⟩, by simp [ovlasteniSluzbenik]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [predsjedavajuci, ovlasteniSluzbenik, kantonalni, federalni])
      (fun h => h) (fun h => h)⟩
  rintro c ⟨h₁, h₂, _⟩
  have h₁' : c = (⟨1, false⟩ : Osoba) := h₁
  subst h₁'
  simp [witness] at h₂

/-- Control: where the person authorised is the chair of the council, that person's standing in meets both. -/
theorem no_collision_if_same_person (s : Slucaj) (h : s.ovlasteni = some s.predsjedavajuciVijeca) :
    ¬ Collide predsjedavajuci ovlasteniSluzbenik s := by
  intro ⟨_, ⟨⟨_, _, o, ho, hu⟩, _⟩, hc⟩
  have : o = s.predsjedavajuciVijeca := Option.some.inj (ho.symm.trans h)
  subst this
  exact hc _ ⟨rfl, h, hu⟩

/-- Control: where the mayor authorised no one, the federal rule names nobody. -/
theorem no_collision_if_no_one_authorised (s : Slucaj) (h : s.ovlasteni = none) :
    ¬ Collide predsjedavajuci ovlasteniSluzbenik s := by
  intro ⟨_, ⟨⟨_, _, o, ho, _⟩, _⟩, _⟩
  rw [h] at ho
  cases ho

/-- The cantonal provision read as reaching only a mayor the council elected. -/
def predsjedavajuciZaIzabranogUVijecu : Norm Slucaj Osoba :=
  { predsjedavajuci with scope := fun s => predsjedavajuci.scope s ∧ s.izabraloVijece = true }

/-- Control: on that reading nothing collides for a mayor the voters elected. -/
theorem no_collision_if_only_council_elected (s : Slucaj) (h : s.izabraloVijece = false) :
    ¬ Collide predsjedavajuciZaIzabranogUVijecu ovlasteniSluzbenik s := by
  intro ⟨⟨⟨_, hv⟩, _⟩, _⟩
  rw [h] at hv
  cases hv

end BihLaw.Findings.Bih2274CrossCheck
