import BihLaw.Defeasible

/-!
# BIH-1840: first of several entries of one person, made by a body without competence: must be annulled (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 68 st. 2) vs the first entry stays valid and the later ones are annulled (FBiH Zakon o matičnim knjigama čl. 51 st. 1)

Formalized in MH-1344. The instruction (51/13, in force 4. 7. 2013; tač. 68 as published) is a bylaw under čl. 79 st. 1 tač. 1) of the law (37/12,
in force 11. 5. 2012; čl. 51 as published).

* Instruction tač. 68 st. 2: 'Ako se utvrdi da je višestruki upis izvršio nenadležni organ, u tom slučaju taj upis mora se poništiti, nezavisno
  od toga da li je prvi ili kasniji, i podaci o tom upisu moraju se dostaviti nadležnom matičaru radi upisa u odgovarajuću matičnu knjigu.' St. 1
  (the ordinary case): the later entries are annulled, the first stays.
* Law čl. 51 st. 1: 'Ako se utvrdi da je određeno lice u istoj općini ili gradu upisano u matičnu knjigu dva ili više puta u tom slučaju organ
  uprave općine i grada nadležan za matične knjige po službenoj dužnosti donosi rješenje kojim će poništiti sve posljednje upise, a ostaviti
  važeći samo prvi upis koji se može ažurirati podacima iz poništenih upisa.'

**The law has no condition of competence.** It asks only whether one person was entered twice or more in the same municipality or city, and which
entry was first. That the first entry must have been lawful is not said. Read into it, nothing collides (`apart_if_first_lawful`); but the
instruction itself calls the entry of the body without competence 'prvi'.

**The case can happen in one municipality.** Both entries are then usually made by the same body, and both without competence: a child whose
mother resides elsewhere (law čl. 13 st. 1) is entered twice in the municipality of birth. The instruction annuls both; the law leaves the first
valid. A first entry by a body without competence and a second by the competent one is the same (`collide`).

**Not modelled.** Law čl. 51 st. 2 (entries in several municipalities: the first 'jedini ostaje važeći') points the same way, but tač. 67 and 68
are about entries in one municipality, and tač. 69 st. 3 refers to tač. 68 st. 2 by mistake for st. 3. That an inspector may annul an entry by a
body without competence (tač. 44) is again the instruction's rule; law čl. 72 gives inspectors powers and no rule on several entries.
-/

namespace BihLaw.Findings.Bih1840

open BihLaw

/-- One person's entries in the register of one kind. -/
structure Entries where
  /-- two or more entries -/
  several : Bool
  /-- all in the same municipality or city -/
  sameMunicipality : Bool
  /-- the first entry was made by a body with competence -/
  firstCompetent : Bool
  /-- the later entries were made by a body with competence -/
  laterCompetent : Bool
  deriving DecidableEq, Repr

/-- What the decision on the entries does. -/
structure Decision where
  annulsFirst : Bool
  annulsLater : Bool
  deriving DecidableEq, Repr

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Instruction tač. 68 st. 2 (quoted above). Conditions encoded: several entries of one person in one municipality (tač. 67); one of them made by
a body without competence. Compliant: each such entry is annulled, the first too. -/
def annulIncompetent : Norm Entries Decision :=
  { source := instruction "čl. 68 st. 2"
    enacted := 20130704
    scope := fun e => e.several = true ∧ e.sameMunicipality = true ∧ (e.firstCompetent = false ∨ e.laterCompetent = false)
    deontic := .duty fun e d =>
      (e.firstCompetent = false → d.annulsFirst = true) ∧ (e.laterCompetent = false → d.annulsLater = true) }

/-- Law čl. 51 st. 1 (quoted above). Conditions encoded: several entries of one person in one municipality or city. Compliant: the later ones are
annulled and the first is left valid. -/
def keepFirst : Norm Entries Decision :=
  { source := law "čl. 51 st. 1"
    enacted := 20120511
    scope := fun e => e.several = true ∧ e.sameMunicipality = true
    deontic := .duty fun _ d => d.annulsLater = true ∧ d.annulsFirst = false }

/-- Whenever the first of several entries in one municipality was made without competence, the two collide. -/
theorem collide (e : Entries) (hs : e.several = true) (hm : e.sameMunicipality = true) (hf : e.firstCompetent = false) :
    Collide annulIncompetent keepFirst e :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hs, hm, Or.inl hf⟩, Norm.applies_of_no_exceptions rfl ⟨hs, hm⟩,
    fun _ ⟨ha, hb⟩ => Bool.noConfusion ((ha.1 hf).symm.trans hb.2)⟩

/-- A child entered twice in the municipality of birth, though the mother resides in another. -/
def enteredTwice : Entries :=
  { several := true, sameMunicipality := true, firstCompetent := false, laterCompetent := false }

/-- The witness in words: a child is entered twice in the register of births of the municipality where it was born, but its mother resides in
another, whose registrar was competent. The instruction has the first entry annulled because the body was not competent; the law has the first
entry left valid. A bylaw against its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict annulIncompetent keepFirst :=
  ⟨enteredTwice, collide enteredTwice rfl rfl rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is to be applied. -/
theorem law_prevails : Prevails keepFirst annulIncompetent enteredTwice :=
  (superior_beats_posterior (a := keepFirst) (b := annulIncompetent) (s := enteredTwice) rfl (by unfold Rank.Above; decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩)).2

/-- Control: where only the later entries were made without competence, annulling them meets both. -/
theorem apart_if_first_competent (e : Entries) (h : e.firstCompetent = true) : ¬ Collide annulIncompetent keepFirst e :=
  fun ⟨_, _, hc⟩ => hc ⟨false, true⟩ ⟨⟨fun h' => Bool.noConfusion (h'.symm.trans h), fun _ => rfl⟩, rfl, rfl⟩

/-- Law čl. 51 st. 1 under a reading **not** taken: only a first entry by a competent body is left valid. -/
def keepLawfulFirst : Norm Entries Decision :=
  { keepFirst with scope := fun e => e.several = true ∧ e.sameMunicipality = true ∧ e.firstCompetent = true }

theorem apart_if_first_lawful (e : Entries) : ¬ Collide annulIncompetent keepLawfulFirst e :=
  fun ⟨_, hb, hc⟩ =>
    hc ⟨false, true⟩ ⟨⟨fun h' => Bool.noConfusion (h'.symm.trans hb.1.2.2), fun _ => rfl⟩, rfl, rfl⟩

end BihLaw.Findings.Bih1840
