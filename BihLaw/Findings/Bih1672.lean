import BihLaw.Defeasible

/-!
# BIH-1672: the public health institute's opinion on founding a pharmacy (health care institution): owed by every founder (FBiH Zakon o zdravstvenoj zaštiti čl. 56 st. 1–2) vs asked for 'samo' when the pharmacy is founded as a public institution (FBiH pharmacy rulebook 44/12 čl. 41 st. 2 alineja 17)

Formalized in MH-1244.

Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13).
* Čl. 56 st. 1: 'Prilikom osnivanja zdravstvene ustanove obaveza je osnivača zdravstvene ustanove da priloži mišljenje o
  opravdanosti osnivanja zdravstvene ustanove.'
* St. 2: 'Mišljenje o opravdanosti osnivanja zdravstvene ustanove u djelatnosti primarne zdravstvene djelatnosti,
  specijalističko-konsultativne zdravstvene djelatnosti, odnosno u djelatnosti bolničke zdravstvene djelatnosti, daje zavod
  za javno zdravstvo kantona, odnosno Federacije i nadležna komora.'
* St. 3: the institute gives it 'na osnovu stručnih principa o organizaciji i ekonomici zdravstva', the chamber 's aspekta
  zaštite i očuvanja profesije koju zastupa'.
* Čl. 33 st. 1: health care on the primary level includes 'apotekarsku djelatnost'. Čl. 92: 'Apoteka je zdravstvena ustanova'.
* Čl. 53 st. 4–6: a pharmacy may be founded by a canton, a municipality, or natural and legal persons in all forms of ownership.

Zakon o apotekarskoj djelatnosti (Službene novine Federacije BiH 40/10) čl. 13: the health care regulations apply to the
founding and verification of a pharmacy institution 'ako drugačije nije uređeno ovim zakonom'. That law says nothing on the
opinions for an institution, so čl. 56 applies.

Rulebook (Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19) čl. 41 st. 2, among the documents enclosed with the
founder's request: 'pozitivno mišljenje nadležne farmaceutske komore izdato u smislu člana 56. Zakona o zdravstvenoj zaštiti'
and 'pozitivno mišljenje zavoda za javno zdravstvo kantona izdato u smislu člana 56. Zakona o zdravstvenoj zaštiti, samo u
slučaju osnivanja apoteke kao javno-zdravstvene ustanove'.

**The readings.**
* St. 2 asks for both opinions. It joins the givers with 'i', and st. 3 gives each its own ground, so the chamber's opinion
  does not answer the institute's question. ('odnosno' joins only the institute of the canton and that of the Federation.)
  The singular 'mišljenje' in st. 1 is the kind of document, which st. 2 says who gives.
* 'Samo' frees the other founders of the institute's opinion: a permission to file without it. The rulebook cites čl. 56 and
  so carries out that very duty; the request of čl. 41 is the step of founding at which documents are enclosed (the ruling on
  it precedes the entry in the court register, law čl. 57 st. 5).

Modelling choices.
* Situation: the founding of a pharmacy as a health care institution (not private practice, which has its own rules): whether
  it is founded as a public institution, and whether the request was filed before the rulebook (čl. 52).
* Conduct: which opinions the founder encloses. What the opinions say is BIH-1673's question and is left out.
-/

namespace BihLaw.Findings.Bih1672

/-- The founding of a pharmacy as a health care institution. -/
structure Founding where
  /-- It is founded as a public health institution (rulebook čl. 41 st. 2 alineja 17). -/
  publicInstitution : Bool
  /-- The request was filed before the rulebook entered into force (rulebook čl. 52). -/
  requestBeforeRulebook : Bool
  deriving Repr

/-- The opinions the founder encloses. -/
structure Enclosed where
  /-- The opinion of the competent chamber. -/
  chamber : Bool
  /-- The opinion of the public health institute. -/
  institute : Bool
  deriving DecidableEq, Repr

def pharmacyLaw : String := "Zakon o apotekarskoj djelatnosti"

def healthLawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje apotekarske djelatnosti u svim organizacionim oblicima, kao i načinu i postupku njihove verifikacije",
    gazette := "Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19", article }

/-- Rulebook čl. 52: requests started before it entered into force 'nastavit će se prema ranijim propisima'. -/
def earlierRequest : Exception Founding :=
  { source := rulebookSrc "čl. 52", holds := fun f => f.requestBeforeRulebook = true }

/-- Law čl. 56 st. 1–2 (quoted above). Conditions encoded: none beyond the situation type; the founding of any health care
institution on the primary level, whoever founds it. Yields to the pharmacy law, which čl. 13 of that law lets depart from the
health care regulations; not to its bylaws. Compliant: the founder encloses the opinions of both givers. -/
def bothOpinions : Norm Founding Enclosed :=
  { source := healthLawSrc "čl. 56 st. 1–2"
    enacted := 20100810
    scope := fun _ => True
    yields := fun src => src.act = pharmacyLaw
    deontic := .duty fun _ c => c.chamber = true ∧ c.institute = true }

/-- Rulebook čl. 41 st. 2 alineja 17 (quoted above). Conditions encoded: the pharmacy is not founded as a public institution.
Exception: čl. 52. Allows: a request with the chamber's opinion and without the institute's. -/
def withoutInstitute : Norm Founding Enclosed :=
  { source := rulebookSrc "čl. 41 st. 2"
    enacted := 20120531
    scope := fun f => f.publicInstitution = false
    exceptions := [earlierRequest]
    deontic := .permission fun _ c => c.chamber = true ∧ c.institute = false }

/-- Witness: a company founds a pharmacy as a health care institution in private ownership, after the rulebook. -/
def witness : Founding := { publicInstitution := false, requestBeforeRulebook := false }

theorem rulebook_applies : withoutInstitute.applies witness :=
  ⟨rfl, by simp [withoutInstitute, earlierRequest, witness]⟩

/-- In the witness the company files its request with the chamber's opinion alone. The rulebook allows it, since the
institute's opinion is asked 'samo' of public institutions; the law obliges every founder to enclose the opinion the institute
and the chamber give. A bylaw against a law, and the law gives way only to the pharmacy law: genuine. -/
theorem conflict : GenuineConflict withoutInstitute bothOpinions :=
  ⟨witness,
    ⟨rulebook_applies, Norm.applies_of_no_exceptions rfl trivial, ⟨true, false⟩, ⟨rfl, rfl⟩,
      fun h => Bool.noConfusion h.2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h)
      (by simp [bothOpinions, withoutInstitute, rulebookSrc, pharmacyLaw])⟩

/-- Control: for a public pharmacy the rulebook asks for the institute's opinion too; nothing collides. -/
theorem no_collision_public (f : Founding) (h : f.publicInstitution = true) :
    ¬ Collide withoutInstitute bothOpinions f := by
  intro ⟨⟨hs, _⟩, _⟩
  have hs' : f.publicInstitution = false := hs
  rw [h] at hs'
  exact Bool.noConfusion hs'

/-- Control: a request filed before the rulebook goes on under the earlier rules. -/
theorem no_collision_earlier (f : Founding) (h : f.requestBeforeRulebook = true) :
    ¬ Collide withoutInstitute bothOpinions f :=
  not_collide_of_defeated_left ⟨earlierRequest, by simp [withoutInstitute], h⟩

end BihLaw.Findings.Bih1672
