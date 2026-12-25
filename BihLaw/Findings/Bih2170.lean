import BihLaw.Defeasible

/-!
# BIH-2170 (rejected): proceedings against a company under the state criminal procedure law (FBiH Krivični zakon čl. 126 st. 4) or under that of the Federation (Zakon o krivičnom postupku FBiH čl. 1, 2 st. 3, 408)

Formalized in MH-1605. "KZ": Krivični zakon Federacije Bosne i Hercegovine, 36/03 to 58/25. "ZKP": Zakon o krivičnom postupku Federacije Bosne i
Hercegovine, 35/03 to 74/20.

* KZ čl. 126 st. 4: 'Krivični postupak protiv privrednih društava vodi se po odredbama Zakona o krivičnom postupku Bosne i Hercegovine.'
* ZKP čl. 1: the rules 'po kojima su dužni postupati općinski sudovi, kantonalni sudovi i Vrhovni sud Federacije … kada postupaju u krivičnim stvarima'.
* ZKP čl. 2 st. 3: a sanction only 'u postupku koji je pokrenut i proveden po ovom zakonu'.
* ZKP čl. 408: 'Ako drugačije nije određeno, u krivičnom postupku protiv pravne osobe shodno se primjenjuju odgovarajuće odredbe ovog zakona …'

**They collide, and the narrower rule prevails.** KZ čl. 2 st. 18 and 19: a company ('privredno društvo') is one kind of legal person; institutions
('ustanova') are another. So čl. 126 st. 4 covers strictly fewer proceedings than ZKP čl. 1 and čl. 2 st. 3 (every criminal case) and than čl. 408 and
the chapter it closes (every legal person; ZKP čl. 21 item i names associations beside corporations and enterprises). Naming companies among the legal
persons does not make the chapter a rule for companies: it still has the other legal persons.

**Nothing points back.** Both laws entered into force on 1 August 2003 (KZ čl. 421, ZKP čl. 459), and no amending act changed the wording of these
provisions (9/09 changed the heading of ZKP čl. 1 only). ZKP has no clause that it applies notwithstanding another law. Čl. 408 moreover gives way
'ako drugačije nije određeno'; the result does not need that clause, so whether it means other laws or only the chapter can stay open
(`settled_general_clause` takes both).

What remains is a questionable rule, perhaps taken over from the state code, but not a contradiction of the kind recorded here. The state procedure law
is not in the corpus and was not read; nothing here says what it provides.
-/

namespace BihLaw.Findings.Bih2170

open BihLaw

/-- Against whom criminal proceedings run before a court of the Federation. -/
inductive Defendant where
  | naturalPerson
  /-- 'privredno društvo' (KZ čl. 2 st. 19) -/
  | company
  /-- another legal person: an institution, an association (KZ čl. 2 st. 18, ZKP čl. 21 item i) -/
  | otherLegalPerson
  deriving DecidableEq, Repr

/-- The law the proceedings are conducted under. -/
inductive Procedure where
  | ofFederation
  | ofState
  deriving DecidableEq, Repr

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- KZ čl. 126 st. 4 (quoted above). Condition: the proceedings are against a company. -/
def companies : Norm Defendant Procedure :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
                article := "čl. 126 st. 4" }
    enacted := 20030801
    scope := fun d => d = .company
    deontic := .duty fun _ p => p = .ofState }

/-- ZKP čl. 1 and čl. 2 st. 3 (quoted above). Condition: a criminal case before a court of the Federation, which every situation here is. -/
def allCases : Norm Defendant Procedure :=
  { source := zkp "čl. 1, čl. 2 st. 3"
    enacted := 20030801
    scope := fun _ => True
    deontic := .duty fun _ p => p = .ofFederation }

/-- ZKP čl. 408 (quoted above). Condition: the proceedings are against a legal person. `y`: the provisions its 'ako drugačije nije određeno' gives
way to. -/
def legalPersons (y : Source → Prop) : Norm Defendant Procedure :=
  { source := zkp "čl. 408"
    enacted := 20030801
    scope := fun d => d ≠ .naturalPerson
    yields := y
    deontic := .duty fun _ p => p = .ofFederation }

/-- One trial of a company cannot be conducted under both laws. -/
theorem collide_general : Collide companies allCases .company :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => Procedure.noConfusion (h.1.symm.trans h.2)⟩

theorem collide_chapter (y : Source → Prop) : Collide companies (legalPersons y) .company :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => Defendant.noConfusion h),
    fun _ h => Procedure.noConfusion (h.1.symm.trans h.2)⟩

theorem special_general : MoreSpecific companies allCases :=
  ⟨fun _ _ => trivial, .naturalPerson, trivial, fun h => Defendant.noConfusion h⟩

theorem special_chapter (y : Source → Prop) : MoreSpecific companies (legalPersons y) :=
  ⟨fun _ h hn => Defendant.noConfusion (h.symm.trans hn), .otherLegalPerson, (fun h => Defendant.noConfusion h),
    fun h => Defendant.noConfusion h⟩

/-- Čl. 126 st. 4 prevails over the general rules. -/
theorem settled : Settled companies allCases := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, special_general⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun t ht => ht.2 trivial
  | posterior => exact Nat.lt_irrefl 20030801 h.2.2.2.2
  | superior =>
    rcases h.1 with ⟨_, h⟩ | h | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact h.elim id (fun h => h.1)

/-- And over čl. 408 and its chapter, whatever 'ako drugačije nije određeno' refers to. -/
theorem settled_general_clause (y : Source → Prop) : Settled companies (legalPersons y) := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, special_chapter y⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun t ht => ht.2 ((special_chapter y).1 t ht.1)
  | posterior => exact Nat.lt_irrefl 20030801 h.2.2.2.2
  | superior =>
    rcases h.1 with ⟨_, h⟩ | h | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact h.elim id (fun h => h.1)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict companies allCases :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

theorem not_genuine_chapter (y : Source → Prop) : ¬ GenuineConflict companies (legalPersons y) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled_general_clause y)) h

end BihLaw.Findings.Bih2170
