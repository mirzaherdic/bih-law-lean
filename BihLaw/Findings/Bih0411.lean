import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0411: the isolation room of the anaesthesia and resuscitation department of the USK Cantonal Hospital, optional (USK Pravilnik čl. 43 st. 3) and required (FBiH Pravilnik 5/20 čl. 150 tač. e)

* Unsko-sanski kanton, Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik Unsko-sanskog kantona 21/17,
  24/20), čl. 43: st. 1 "Odjel anestezije i reanimacije … može imati središnju i polivalentnu jedinicu intenzivnog
  liječenja (JIL)."; st. 2 "Bolnica mora imati anesteziološku ambulantu, … i šest postelja u JIL-u …"; st. 3 "Odjel
  anestezije i reanimacije može imati sobu za izolaciju." Its addressee is "kantonalna bolnica" (čl. 1), which must
  have that department (čl. 3 st. 3 tač. 10).
* Federation, Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti
  u zdravstvenim ustanovama (Službene novine Federacije BiH 5/20), čl. 150: "Opća bolnica se može oformiti i obavljati
  zdravstvenu djelatnost ako ispunjava opće uvjete za bolnicu iz čl. 136.-148. ovog pravilnika, te dodatne prostore i
  medicinsko- tehničku opremu kako slijedi: … e) … Odjel anesteziologije, reanimatologije i intenzivnog liječenja mora
  imati sobu za izolaciju." Čl. 43 of the cantonal rulebook copies point e sentence by sentence, with "mora" turned
  into "može" in the last.
* Federation, Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), čl. 100 st. 1: "Za područje
  jednog ili više kantona može se organizovati i kantonalna bolnica koja, pored uslova predviđenih za opštu i
  specijalnu bolnicu, ispunjava posteljne, dijagnostičke i druge uslove utvrđene kantonalnim zakonom."

**Why the federal condition reaches the Cantonal Hospital (the reading taken).** By the federal law (čl. 100 st. 1) a
cantonal hospital meets the conditions of a general and a special hospital and, besides them ("pored"), the conditions
cantonal law sets. The canton's own law says the same: the cantonal minister sets the conditions of the Cantonal
Hospital "iznad nivoa opće i specijalne bolnice" (Zakon o uvjetima za rad Kantonalne bolnice 12/17, čl. 5 st. 1), and
the federal general hospital conditions "primjenjuju se i na Kantonalnu bolnicu" (čl. 6, citing the rulebook 26/12
that 5/20 replaced; čl. 7 names the rulebook without gazette numbers). The federal rulebook's čl. 137 st. 2 ("Uvjeti
prostora, kadra i opreme za kantonalnu bolnicu uređuju se kantonalnim propisom na osnovu člana 100. Zakona o
zdravstvenoj zaštiti") is read within the law it names: the cantonal regulation sets what čl. 100 leaves to it, the
conditions beyond those of a general hospital; read as a wholesale referral, a rulebook would release the cantonal
hospital from conditions the law imposes. So the federal norm's scope is a general hospital or a cantonal hospital, and
neither norm yields. Had čl. 137 st. 2 been an express clause by which the federal norm yields to cantonal regulation,
the collision would be settled (`settled_if_yields`); that reading is stated, not taken.

**"može imati" (the reading taken).** In a rulebook of minimum conditions that copies the federal "mora imati" as
"može imati", st. 3 makes the room optional: the department may have it or do without it (facultative). Read as a bare
permission to have the room, st. 3 collides with nothing (`weak_no_collision`).

**Priority.** A cantonal and a federal minister's rulebook: two legal orders, so neither specialis nor posterior orders
them, and neither text yields to the other (`unsettled_of_order_ne`). No superior rule between federal and cantonal
bylaws is built in.
-/

namespace BihLaw.Findings.Bih0411

open BihLaw

/-- The kinds of hospital the federal rulebook distinguishes (čl. 136 st. 2: "općim, specijalnim, kantonalnim i …
univerzitetsko-kliničkim bolnicama"). -/
inductive HospitalKind where
  | general
  | special
  | cantonal
  | universityClinical
  deriving DecidableEq

/-- A hospital department whose rooms are checked. -/
structure Department where
  hospital : HospitalKind
  /-- "Odjel anestezije i reanimacije" (USK čl. 3 st. 3 tač. 10, čl. 43) = "Odjel anesteziologije, reanimatologije
  i intenzivnog liječenja" (5/20 čl. 150 tač. e) -/
  anaesthesia : Bool

/-- The hospital's choice for the department's rooms. -/
structure Rooms where
  /-- "soba za izolaciju" -/
  isolationRoom : Bool

def uskSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

def fedSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20", article }

/-- USK Pravilnik čl. 43 st. 3: "Odjel anestezije i reanimacije može imati sobu za izolaciju."

Conditions encoded: the cantonal hospital (čl. 1), its anaesthesia and resuscitation department. Allows
(facultative reading): having the isolation room or doing without it. -/
def optional : Norm Department Rooms :=
  { source := uskSrc "čl. 43 st. 3",
    scope := fun d => d.hospital = .cantonal ∧ d.anaesthesia = true,
    deontic := .permission fun _ _ => True }

/-- FBiH Pravilnik 5/20 čl. 150 tač. e: "Odjel anesteziologije, reanimatologije i intenzivnog liječenja mora imati
sobu za izolaciju", a condition of a general hospital ("Opća bolnica se može oformiti … ako ispunjava …"), which a
cantonal hospital meets too ("pored uslova predviđenih za opštu i specijalnu bolnicu", Zakon o zdravstvenoj zaštiti
čl. 100 st. 1).

Conditions encoded: a general or a cantonal hospital, its anaesthesia department. Compliant: the room is there. -/
def required : Norm Department Rooms :=
  { source := fedSrc "čl. 150 tač. e",
    scope := fun d => (d.hospital = .general ∨ d.hospital = .cantonal) ∧ d.anaesthesia = true,
    deontic := .duty fun _ r => r.isolationRoom = true }

/-- The anaesthesia and resuscitation department of the USK Cantonal Hospital. -/
def department : Department := { hospital := .cantonal, anaesthesia := true }

theorem collide : Collide optional required department :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩,
    ⟨{ isolationRoom := false }, trivial, fun h => Bool.noConfusion h⟩⟩

theorem unsettled : ¬ Settled optional required ∧ ¬ Settled required optional :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the Cantonal Hospital's anaesthesia and resuscitation department has no isolation room. The cantonal
rulebook governs it and lets it do without the room; the federal rulebook's general hospital condition governs it
through čl. 100 st. 1 of the federal law and requires the room. No conduct uses the cantonal permission and meets the
federal condition. Two legal orders, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict optional required :=
  ⟨department, collide, unsettled⟩

/-- The other reading of čl. 137 st. 2 of the federal rulebook, as an express clause by which its conditions yield to
cantonal regulation for a cantonal hospital. -/
def requiredYielding : Norm Department Rooms :=
  { required with yields := fun src => src.jurisdiction = .canton "Unsko-sanski" }

/-- Control: on that reading the cantonal rule prevails by `express` and the collision is settled. -/
theorem settled_if_yields : Settled optional requiredYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  have hne : requiredYielding.source.jurisdiction ≠ optional.source.jurisdiction := by decide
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

/-- The weak reading of st. 3: the department may have the room (a permission to have it only). -/
def optionalWeak : Norm Department Rooms :=
  { optional with deontic := .permission fun _ r => r.isolationRoom = true }

/-- Control: on the weak reading there is no collision anywhere. -/
theorem weak_no_collision (d : Department) : ¬ Collide optionalWeak required d := by
  intro ⟨_, _, c, ha, hn⟩
  exact hn ha

end BihLaw.Findings.Bih0411
