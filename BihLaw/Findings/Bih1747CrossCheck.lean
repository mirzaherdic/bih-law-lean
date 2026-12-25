import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1747, cross-check (MH-1541)

Second formalization, written without reading `BihLaw.Findings.Bih1747` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the decree's text in
`corpus/fbih/uredba-o-uredjenju-gradilista-obaveznoj-dokumentaciji-na-gradilistu-i-sudionicima-u-gradjenju/`
(čl. 1, 5, 55, 56, 58, 67, 68, 70, 74, 75).

**The texts.**

* Čl. 58 st. 1: "Ministarstvo vodi registar projektanata i fizičkih lica kojima je izdato, produženo, izmijenjeno ili
  dopunjeno i oduzeto ovlaštenje." St. 2, legal persons: "a) naziv i sjedište pravnog lica, b) datum izdavanja ovlaštenja,
  c) vrstu stručnih poslova …". St. 3, natural persons: "a) datum donošenja rješenja o izdavanju ovlaštenja, b) vrstu
  stručnih poslova …".
* Čl. 70 st. 1 to 3: the same for "registar izvođača i fizičkih lica za poslove građenja kojima je izdato, produženo,
  izmijenjeno i oduzeto ovlaštenje".
* Čl. 74 st. 8: "Ministarstvo je dužno oduzeta ovlaštenja brisati iz registra ovlaštenja."

**Readings.**

* *One register.* The decree sets up no other register of authorisations than those of čl. 58 and 70. Čl. 1 calls the
  subject "registar ovlaštenja izdanih pravnim i fizičkim osobama", and čl. 5 st. 1 tač. f and čl. 75 speak of the same
  registers. "Registar ovlaštenja" in čl. 74 st. 8 is therefore either of them.
* *What is entered.* The persons of st. 1 are entered with the data of st. 2 or 3. For a natural person these are only the
  date and the kind of work of the authorisation: once the authorisation is deleted nothing of the entry is left.
* *The list in st. 1* names different events (issue, extension, change, withdrawal). A person whose authorisation was
  withdrawn is in the register because of "i oduzeto". The case of withdrawal is compared with čl. 74 st. 8
  (`docs/method/conflicts.md`: alternatives that are different facts are compared one by one). Taken as one class the list
  would make čl. 74 st. 8 the special rule (`settled_if_one_class`), but that empties "i oduzeto": the case the special
  rule would take out is one the general rule names itself.
* *Čl. 5 st. 1 tač. f* (registers are lists of persons "koje imaju rješenje o izdatim ovlaštenjima") fits čl. 74 st. 8. It
  defines the word and gives no priority; čl. 58 st. 1 and 70 st. 1 go beyond it in words.
* *Time.* Entering the withdrawal and then deleting it does not meet čl. 58 st. 1, which says whom the register that is
  kept covers, not what passes through it.
-/

namespace BihLaw.Findings.Bih1747CrossCheck

open BihLaw

/-- The register: designers (čl. 58) or contractors (čl. 70). -/
inductive Registar where
  | projektanata
  | izvodjaca

inductive Lice where
  | pravno
  | fizicko
  deriving DecidableEq

/-- An authorisation the Ministry issued under the decree, with its holder and the register it belongs to. -/
structure Situation where
  registar : Registar
  lice : Lice
  /-- withdrawn by a decision of the Ministry (čl. 74 st. 2, 4, 5) -/
  oduzeto : Bool

/-- What the register shows of this authorisation and its holder. -/
structure Upis where
  /-- name and seat (čl. 58 st. 2 tač. a, 70 st. 2 tač. a) -/
  nazivISjediste : Bool
  /-- date of the authorisation (st. 2 tač. b, st. 3 tač. a) -/
  datum : Bool
  /-- kind of professional work (st. 2 tač. c, st. 3 tač. b) -/
  vrstaPoslova : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju"
    gazette := "Službene novine Federacije BiH 25a/22, 42/22, 93/22, 33/24, 59/25"
    article }

/-- The entry prescribed by čl. 58 st. 2 and 3, čl. 70 st. 2 and 3. -/
def Upisano (s : Situation) (c : Upis) : Prop :=
  (s.lice = .pravno → c.nazivISjediste = true) ∧ c.datum = true ∧ c.vrstaPoslova = true

/-- Čl. 58 st. 1 and čl. 70 st. 1, the case "i oduzeto": the register the Ministry keeps covers the persons whose
authorisation was withdrawn, with the data of st. 2 or 3. -/
def obuhvata : Norm Situation Upis :=
  { source := src "čl. 58 st. 1, čl. 70 st. 1"
    enacted := 20220408
    scope := fun s => s.oduzeto = true
    deontic := .duty Upisano }

/-- Čl. 74 st. 8. Condition: the authorisation was withdrawn. The Ministry deletes it from the register; the name of a
legal person may stay, which is the reading most favourable to compliance. -/
def brise : Norm Situation Upis :=
  { source := src "čl. 74 st. 8"
    enacted := 20220408
    scope := fun s => s.oduzeto = true
    deontic := .duty fun _ c => c.datum = false ∧ c.vrstaPoslova = false }

theorem collide_of_withdrawn {s : Situation} (h : s.oduzeto = true) : Collide obuhvata brise s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun _ hc => Bool.noConfusion (hc.1.2.1.symm.trans hc.2.1)⟩

/-- Witness: a natural person authorised to design, whose authorisation the Ministry withdrew because the data it was
issued on were untrue (čl. 74 st. 4 tač. b). Čl. 58 st. 1 and 3 keep the person in the register with the date and kind of
the authorisation; čl. 74 st. 8 has the Ministry delete it. One act, the same condition, no clause on priority. -/
theorem conflict : GenuineConflict obuhvata brise :=
  ⟨⟨.projektanata, .fizicko, true⟩, collide_of_withdrawn rfl,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- An authorisation in force: nothing to delete, no collision. -/
theorem no_collision_in_force {s : Situation} (h : s.oduzeto = false) : ¬ Collide obuhvata brise s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- The other division: the whole list of st. 1 as one class, every authorisation issued, withdrawn or not. -/
def obuhvataSve : Norm Situation Upis :=
  { obuhvata with scope := fun _ => True }

/-- On that division čl. 74 st. 8 would be the special rule and prevail (see "Readings" for why it is not taken). -/
theorem settled_if_one_class : Settled brise obuhvataSve :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.projektanata, .fizicko, false⟩, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Were the register of legal persons to need only the name, deleting the authorisation would leave it standing. The
data of st. 2 tač. b and c are what makes the two duties incompatible. -/
theorem joint_if_name_only : ∃ c : Upis, c.nazivISjediste = true ∧ c.datum = false ∧ c.vrstaPoslova = false :=
  ⟨⟨true, false, false⟩, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih1747CrossCheck
