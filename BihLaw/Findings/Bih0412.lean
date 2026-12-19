import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0412: the room for preparation, treatment and minor procedures and the room for specific diagnostics of the surgery department of the USK Cantonal Hospital, released (USK Pravilnik čl. 36) and required (FBiH Pravilnik 5/20 čl. 144 st. 1 tač. c, d)

* Unsko-sanski kanton, Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik Unsko-sanskog kantona 21/17,
  24/20):
  - čl. 22 st. 1: "Bolnički odjel mora raspolagati sa slijedećim prostorijama: • bolesničke sobe, • bolničku
    ambulantu, • prostoriju za pripremu i obradu i manje zahvate u skladu sa djelatnošću kojom se odjel bavi,
    • prostor za specifičnu dijagnostiku odjela, • prostorije za uposlenike, …"
  - čl. 36: "Odjel za hirurgiju treba raspolagati prostorom površine minimalno 665 m², sa prostorijama propisanim
    članom 22. ovog pravilnika izuzev prostorija iz tačke c) i d) člana 22. ovog pravilnika."
  Its addressee is "kantonalna bolnica" (čl. 1), which must have the surgery department (čl. 3 st. 3 tač. 3).
* Federation, Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti
  u zdravstvenim ustanovama (Službene novine Federacije BiH 5/20), čl. 144 st. 1: "Bolnički odjel mora imati: … c)
  prostoriju za pripremu i obradu i manje zahvate u skladu sa djelatnosti kojom se odjel bavi, d) prostoriju/e za
  specifičnu dijagnostiku odjela," one of the general hospital conditions of čl. 136–148, which apply to every hospital
  (čl. 136 st. 2 names "općim, specijalnim, kantonalnim i … univerzitetsko-kliničkim bolnicama") and which a general
  hospital must meet (čl. 150: "ako ispunjava opće uvjete za bolnicu iz čl. 136.-148."; tač. a: the surgical
  department "mora osigurati i" its operating rooms, with no exception for c and d).
* Federation, Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), čl. 100 st. 1: a cantonal
  hospital, "pored uslova predviđenih za opštu i specijalnu bolnicu", meets the conditions of cantonal law.

**Readings taken.** (1) Čl. 22 prints bullets, not letters; čl. 22 copies the list of federal čl. 144 st. 1 in its
order, so "tačke c) i d)" are the third and fourth bullets, the very rooms federal c) and d) name. (2) Čl. 36 says
which of the čl. 22 rooms the surgery department must have ("sa prostorijama propisanim članom 22. … izuzev"), so it
releases that department from the two rooms: the hospital may run it with or without them. (3) The federal general
hospital conditions reach the Cantonal Hospital: čl. 136 st. 2 counts it among hospitals, the federal law čl. 100
st. 1 makes it meet the general hospital conditions, and the canton's law says so too (Zakon o uvjetima za rad
Kantonalne bolnice 12/17 čl. 5 st. 1: the minister sets conditions "iznad nivoa opće i specijalne bolnice"; čl. 6).
The federal rulebook's čl. 137 st. 2 ("Uvjeti prostora, kadra i opreme za kantonalnu bolnicu uređuju se kantonalnim
propisom na osnovu člana 100. Zakona o zdravstvenoj zaštiti") is read within čl. 100 as BIH-0411 reads it; as an
express `yields` it would settle the collision (`settled_if_yields`), a reading stated, not taken.

**Priority.** A cantonal and a federal minister's rulebook: two legal orders, neither yielding
(`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0412

open BihLaw

/-- The kinds of hospital the federal rulebook distinguishes (čl. 136 st. 2). -/
inductive HospitalKind where
  | general
  | special
  | cantonal
  | universityClinical
  deriving DecidableEq

/-- A hospital department whose rooms are checked. -/
structure Department where
  hospital : HospitalKind
  /-- "Odjel za hirurgiju" (USK čl. 3 st. 3 tač. 3, čl. 36) -/
  surgery : Bool

/-- The hospital's choice for the two rooms. -/
structure Rooms where
  /-- "prostoriju za pripremu i obradu i manje zahvate u skladu sa djelatnošću kojom se odjel bavi" -/
  preparationRoom : Bool
  /-- "prostor(iju/e) za specifičnu dijagnostiku odjela" -/
  diagnosticsRoom : Bool

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20", article }

/-- USK Pravilnik čl. 36 with čl. 22 st. 1: "Odjel za hirurgiju treba raspolagati … sa prostorijama propisanim
članom 22. ovog pravilnika izuzev prostorija iz tačke c) i d) člana 22."

Conditions encoded: the cantonal hospital (čl. 1), its surgery department. Allows (release reading): the department
with or without the two rooms. -/
def released : Norm Department Rooms :=
  { source := uskSrc "čl. 36",
    scope := fun d => d.hospital = .cantonal ∧ d.surgery = true,
    deontic := .permission fun _ _ => True }

/-- FBiH Pravilnik 5/20 čl. 144 st. 1 tač. c, d: "Bolnički odjel mora imati: … c) prostoriju za pripremu i obradu i
manje zahvate …, d) prostoriju/e za specifičnu dijagnostiku odjela".

Conditions encoded: a department of a hospital (čl. 136 st. 2: every kind, the cantonal one included; for it also the
federal law čl. 100 st. 1). Compliant: both rooms are there. -/
def required : Norm Department Rooms :=
  { source := fedSrc "čl. 144 st. 1 tač. c, d",
    scope := fun _ => True,
    deontic := .duty fun _ r => r.preparationRoom = true ∧ r.diagnosticsRoom = true }

/-- The surgery department of the USK Cantonal Hospital. -/
def department : Department := { hospital := .cantonal, surgery := true }

theorem collide : Collide released required department :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨{ preparationRoom := false, diagnosticsRoom := false }, trivial, fun h => Bool.noConfusion h.1⟩⟩

theorem unsettled : ¬ Settled released required ∧ ¬ Settled required released :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the Cantonal Hospital's surgery department has its operating rooms and the other rooms of čl. 22
and 23, but no room for preparation, treatment and minor procedures and no room for specific diagnostics. The cantonal
rulebook releases it from both; the federal general hospital condition requires both of every hospital department.
No conduct uses the release and meets the condition. Two legal orders, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict released required :=
  ⟨department, collide, unsettled⟩

/-- The other reading of čl. 137 st. 2 of the federal rulebook, as an express clause by which its conditions yield to
cantonal regulation for a cantonal hospital. -/
def requiredYielding : Norm Department Rooms :=
  { required with yields := fun src => src.jurisdiction = .canton "Unsko-sanski" }

/-- Control: on that reading the cantonal rule prevails by `express` and the collision is settled. -/
theorem settled_if_yields : Settled released requiredYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  have hne : requiredYielding.source.jurisdiction ≠ released.source.jurisdiction := by decide
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact hne h
    · exact absurd h (by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨_, h, _⟩
    · exact h
    · exact hne h

/-- The reading of čl. 36 as saying only which rooms count towards the 665 m², with the čl. 22 duty untouched: the
department may have the two rooms (a permission to have them only). -/
def releasedWeak : Norm Department Rooms :=
  { released with deontic := .permission fun _ r => r.preparationRoom = true ∧ r.diagnosticsRoom = true }

/-- Control: on that reading there is no collision anywhere. -/
theorem weak_no_collision (d : Department) : ¬ Collide releasedWeak required d := by
  intro ⟨_, _, c, ha, hn⟩
  exact hn ha

end BihLaw.Findings.Bih0412
