import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0284: class size in a secondary school not founded by the Canton: the school board may not exceed the maximum of the standards (Zakon o srednjem obrazovanju čl. 62 st. 2) vs the minister may consent to a class larger than prescribed (Pedagoški standardi i normativi za srednje obrazovanje čl. 10 st. 2 tač. a)

Formalized in MH-641.

Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25), čl. 62 st. 1: 'Broj učenika u odjeljenju
određuje se standardima i normativima za srednje obrazovanje.' st. 2: 'U školama čiji osnivač nije Kanton broj učenika u
odjeljenju utvrđuje školski odbor, s tim što broj učenika ne može biti veći od maksimalnog broja predviđenog standardima i
normativima.' čl. 197 st. 2: 'Do donošenja pedagoških standarda iz ovog propisa primjenjivat će se postojeći Pedagoški
standardi za srednje obrazovanje („Službeni glasnik Unsko-sanskog kantona“, broj: 2/23, 23/23 i 28/24).'

Pedagoški standardi i normativi za srednje obrazovanje (Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24; čl. 10
not amended), čl. 1 st. 1: the standards hold 'u svim srednjim školama Unsko-sanskog kantona'. čl. 10 st. 2 tač. a
('Gimnazija, tehnička i srodna stručna i mješovita škola'): a regular class ('Redovna, općeobrazovna, stručna, izborna i
fakultativna nastava – odjeljenje') has 20 pupils at the minimum, 28 at the optimum and 35 at the maximum; and 'Ministar
može, u izuzetnim okolnostima, dati saglasnost za formiranje odjeljenja sa manjim ili većim brojem učenika od propisanog
za školsku godinu.'

Modelling choices.
* Situation: a class to be formed for a school year in a secondary school of the kind of tač. a (gymnasium, technical
  or mixed school; the art schools of tač. b have the same maximum of 35 for general classes and are not modelled):
  whether the Canton founded the school, whether the minister has consented to a class of another size, and the size
  consented to.
* Conduct: the number of pupils in the class (`Nat`), set by the school board (law čl. 62 st. 2).
* **The reading of 'maksimalnog broja predviđenog standardima i normativima'.** The standards' table gives the maximum
  as a number (35); the minister's consent is a departure 'od propisanog', not a further maximum. So the law caps the
  class of a school not founded by the Canton at 35, while for the Canton's own schools st. 1 refers to the standards
  as a whole, the consent clause included. The other reading (the maximum as the minister may raise it) would make
  st. 2's proviso say no more than st. 1; it is not taken.
* Open term: 'u izuzetnim okolnostima', decided by the minister when consenting. The theorem takes its determination as
  a hypothesis (`Determined`).
* The standards' consent is read as allowing the class of the size consented to (the clause's purpose: 'za formiranje
  odjeljenja … sa … većim brojem učenika'), whoever founded the school (čl. 1 st. 1: 'u svim srednjim školama').
* Priority: the law against a bylaw kept in application by it: `superior` names the law as the norm to apply, but
  specialis and posterior do not reach across ranks and nothing settles the collision (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0284

/-- A class to be formed for a school year in a gymnasium, technical or mixed secondary school in the canton. -/
structure ClassFormation where
  /-- The Canton founded the school ('škole čiji osnivač nije Kanton', law čl. 62 st. 2, is the negation). -/
  cantonFounder : Bool
  /-- The minister has consented to forming the class with another number of pupils than prescribed (standards čl. 10
  st. 2 tač. a). -/
  ministerConsent : Bool
  /-- The number of pupils the minister consented to. -/
  consentedSize : Nat
  deriving Repr

/-- The maximum of a regular class in a school of tač. a (standards čl. 10 st. 2 tač. a). -/
def maximum : Nat := 35

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25",
    article := article }

def standardsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za srednje obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24",
    article := article }

/-- Law čl. 62 st. 2: 'U školama čiji osnivač nije Kanton broj učenika u odjeljenju utvrđuje školski odbor, s tim što broj
učenika ne može biti veći od maksimalnog broja predviđenog standardima i normativima.'

Conditions encoded: a class in a school the Canton did not found. Compliant: at most the standards' maximum (35). -/
def lawCap : Norm ClassFormation Nat :=
  { source := lawSource "čl. 62 st. 2"
    scope := fun s => s.cantonFounder = false
    deontic := .duty fun _ pupils => pupils ≤ maximum }

/-- The minister's determination of exceptional circumstances (standards čl. 10 st. 2 tač. a). -/
def exceptional : OpenTerm ClassFormation :=
  { term := "u izuzetnim okolnostima",
    source := standardsSource "čl. 10 st. 2 tač. a"
    decidedBy := "the minister of education, when deciding on the consent"
    why := "the standards give no criteria for exceptional circumstances" }

/-- Standards čl. 10 st. 2 tač. a: 'Ministar može, u izuzetnim okolnostima, dati saglasnost za formiranje odjeljenja sa
manjim ili većim brojem učenika od propisanog za školsku godinu.'

Conditions encoded: the minister has consented, in circumstances he determines exceptional, to a class of another
size. Allowed: forming the class with the number of pupils consented to. -/
def consent : Norm ClassFormation Nat :=
  { source := standardsSource "čl. 10 st. 2 tač. a"
    scope := fun s => s.ministerConsent = true ∧ exceptional.Holds s
    deontic := .permission fun s pupils => pupils = s.consentedSize }

/-- Witness: a private gymnasium in the canton (founded by a company) has 38 applicants for its first grade; the
minister, finding exceptional circumstances (no other gymnasium in the municipality), consents to one class of 38. -/
def witness : ClassFormation := { cantonFounder := false, ministerConsent := true, consentedSize := 38 }

/-- In the witness, once the minister has determined the circumstances exceptional, both norms govern: the standards
allow the board to form the class of 38 the minister consented to; the law forbids a class above the standards' maximum
of 35 in a school the Canton did not found. A law against a bylaw: genuine (the law is the one to apply, and the
consent is unlawful where it exceeds 35). -/
theorem conflict (h : Determined [exceptional] witness) : GenuineConflict lawCap consent :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, h exceptional (List.Mem.head _)⟩,
      ⟨38, rfl, by decide⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: in a school the Canton founded, law čl. 62 st. 2 does not apply (st. 1 refers to the standards as a whole,
the consent included). -/
theorem no_collision_canton_school : ¬ Collide lawCap consent { witness with cantonFounder := true } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: a consent to a smaller class (18) collides with nothing. -/
theorem no_collision_smaller :
    ¬ Collide lawCap consent { witness with consentedSize := 18 } := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn (by simp only at hc; subst hc; decide)

end BihLaw.Findings.Bih0284
