import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1188: Appeal against an education inspector's decision in Zapadnohercegovački kanton that applies a federal or state law: to the cantonal Ministry (Zakon o prosvjetnoj inspekciji čl. 28 st. 1) vs decided by the director of the Federal Inspection Administration (FBiH Zakon o inspekcijama čl. 137 st. 2)

Formalized in MH-944; the twin of BIH-1149 (Hercegovačko-neretvanski kanton, MH-931). Cantonal law ("INS"): Narodne novine Županije
Zapadnohercegovačke 7/14. Federal law ("ZI"): 73/14 with the judgment U-1/15 (19/17), which did not touch čl. 137.

INS čl. 28 st. 1: 'Protiv rješenja inspektora može se izjaviti žalba Ministarstvu.' ZI čl. 137 st. 2: 'O žalbi na rješenje i zaključak
kantonalnog inspektora koje je doneseno po federalnim ili propisima BiH rješava direktor Federalne uprave.'

**Which federal or state law an education inspector applies.** INS čl. 4 st. 1 has the inspection supervise 'primjenu zakona i drugih
propisa kojima se uređuje ustroj i način rada ustanova predškolskog i školskog sustava', without limiting them to cantonal laws. The
witness is a decision under the state Okvirni zakon o srednjem stručnom obrazovanju i obuci (63/08) čl. 9 st. 2: 'Dio nastavnog plana i
programa koji se izrađuje u školama ne sadrži više od 30% sveukupnog nastavnog plana i programa.' Its čl. 23 st. 2 leaves supervision
to the competent education authorities, and it has no rule on appeals. The canton's vocational law čl. 21 st. 2 repeats the limit; a
decision that rests on the state provision, alone or beside the cantonal one, is still made under a state law. **Not** used:
* the Zakon o radu, the candidate's example. INS čl. 4 st. 1 does name 'zasnivanje i prestanak radnoga odnosa', but Zakon o radu
  čl. 159 st. 1 gives supervision of that law to the labour inspector, and INS čl. 23 has the education inspector report breaches of a law
  'nad primjenom koje nadzor obavlja druga inspekcija' to that inspection;
* the state Okvirni zakon o osnovnom i srednjem obrazovanju: for reports of breaches of its principles its čl. 57 st. 2 itself sends the
  dissatisfied party to the 'nadležnom ministarstvu'. It is an exception to the federal norm here (`no_collision_principles`).

**The reading the result rests on** (`Reading`). ZI čl. 6 st. 1: 'Inspekcijski nadzor, prema ovom zakonu, vrše organi nadležni za
obavljanje inspekcijskih poslova, osim inspekcija koje su na drugi način organizirane u skladu sa posebnim zakonima radi vršenja
inspekcijskog nadzora.' čl. 168 st. 3: where supervision is organised inside another body of administration, the ZI applies to the
manner of supervision 'ukoliko posebnim zakonom nije drugačije propisano'. INS čl. 1 and 3 organise the education inspection inside
the cantonal Ministry.
* `everyCantonalInspector`: čl. 137 st. 2 governs all the same. It names the cantonal inspector without a proviso, while st. 1 and 3
  have one ('ako ovim ili posebnim … zakonom nije drugačije …'); čl. 1 puts the relations between the Federal Administration and the
  cantonal inspection bodies in the law's subject; čl. 6 st. 1 says who inspects and čl. 168 st. 3 how, not who hears appeals.
  `conflict` is proved on this reading.
* `speciallyOrganisedOut`: the cantonal law is such a special law, and čl. 137 st. 2 does not reach its inspectors. Then nothing
  collides (`no_collision_speciallyOrganised`).
The text does not settle which is right.

**Other laws read.** The canton's general Zakon o inspekcijama (4/09, 12/25) does not organise the education inspection (čl. 50) and
sends appeals to the cantonal ministry as well (čl. 152 st. 2; BIH-1502): it changes nothing here. ZUP čl. 224 st. 4 (appeals against
decisions of cantonal bodies under federal laws go to the federal body) covers federal, not state, laws and does not carry the witness.

An appeal has one second-instance body, so both provisions are duties on who decides it. Two legal orders, and neither provision
gives way in its own words: `unsettled_of_order_ne`. Whether a cantonal law contrary to a federal one is void is not decided.
-/

namespace BihLaw.Findings.Bih1188

/-- Does ZI čl. 137 st. 2 reach an inspection that a cantonal law organises inside a ministry? -/
inductive Reading where
  | everyCantonalInspector
  | speciallyOrganisedOut
  deriving DecidableEq, Repr

/-- A decision ('rješenje') of an inspector in Zapadnohercegovački kanton. -/
structure Decision where
  /-- Made by an education inspector of the cantonal Ministry (INS čl. 1, 3), who is a cantonal inspector. -/
  educationInspector : Bool
  /-- Made under a federal or state law ('po federalnim ili propisima BiH'). -/
  underFederalOrStateLaw : Bool
  /-- Made on a report of a breach of the principles of the state framework law 18/03 (its čl. 57 st. 1). -/
  onReportOfPrinciples : Bool
  appealed : Bool
  deriving Repr

/-- The body that decides the appeal. -/
inductive Body where
  | cantonalMinistry
  | federalDirector
  | other
  deriving DecidableEq, Repr

def insSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/14", article := "čl. 28 st. 1" }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- INS čl. 28 st. 1 (quoted above). Conditions: an appeal against an education inspector's decision, whatever law it applies.
Compliant: the cantonal Ministry decides it. -/
def ministryDecides : Norm Decision Body :=
  { source := insSource
    scope := fun d => d.educationInspector = true ∧ d.appealed = true
    deontic := .duty fun _ b => b = .cantonalMinistry }

/-- ZI čl. 6 st. 1 with čl. 168 st. 3, on the reading that a cantonal law is a 'posebni zakon' that takes its inspectors out of
čl. 137 st. 2. -/
def speciallyOrganised (r : Reading) : Exception Decision :=
  { source := ziSource "čl. 6 st. 1, čl. 168 st. 3"
    holds := fun d => r = .speciallyOrganisedOut ∧ d.educationInspector = true }

/-- State framework law 18/03 čl. 57 st. 2: '… ili ako stranka ne bude zadovoljna rješenjem, ona može podnijeti pritužbu
nadležnom ministarstvu, koje je obavezno pritužbu riješiti u roku od 30 dana.' -/
def complaintToMinistry : Exception Decision :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 18/03", article := "čl. 57 st. 2" }
    holds := fun d => d.onReportOfPrinciples = true }

/-- ZI čl. 137 st. 2 (quoted above). Conditions: an appeal against a cantonal inspector's decision made under federal or state law
(the only cantonal inspectors in this model are the education inspectors). Compliant: the director of the Federal Administration
decides it. -/
def directorDecides (r : Reading) : Norm Decision Body :=
  { source := ziSource "čl. 137 st. 2"
    scope := fun d => d.educationInspector = true ∧ d.underFederalOrStateLaw = true ∧ d.appealed = true
    exceptions := [speciallyOrganised r, complaintToMinistry]
    deontic := .duty fun _ b => b = .federalDirector }

/-- Every appealed decision under federal or state law, other than on a report under framework čl. 57. -/
theorem collide_of (d : Decision) (hi : d.educationInspector = true) (hf : d.underFederalOrStateLaw = true)
    (hp : d.onReportOfPrinciples = false) (ha : d.appealed = true) :
    Collide ministryDecides (directorDecides .everyCantonalInspector) d := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hi, ha⟩, ⟨⟨hi, hf, ha⟩, ?_⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩
  intro e he
  simp only [directorDecides, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun h => Reading.noConfusion h.1
  · exact fun h => Bool.noConfusion (hp.symm.trans h)

/-- An education inspector finds, on a regular inspection, that a secondary vocational school in Grude wrote 40 % of a curriculum
itself and, under the state framework law on vocational education čl. 9 st. 2, orders it to bring that part down to 30 %. The school's
head appeals (INS čl. 28 st. 2). -/
def witness : Decision :=
  { educationInspector := true, underFederalOrStateLaw := true, onReportOfPrinciples := false, appealed := true }

/-- Under INS čl. 28 st. 1 the cantonal Ministry decides the witness's appeal; under ZI čl. 137 st. 2 the director of the Federal
Administration decides it, because the inspector applied a state law. One appeal cannot be decided by both. -/
theorem conflict : GenuineConflict ministryDecides (directorDecides .everyCantonalInspector) :=
  ⟨witness, collide_of witness rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other reading: the education inspection is outside čl. 137 st. 2, and nothing collides. -/
theorem no_collision_speciallyOrganised (d : Decision) :
    ¬ Collide ministryDecides (directorDecides .speciallyOrganisedOut) d := fun h =>
  not_collide_of_defeated_right ⟨speciallyOrganised .speciallyOrganisedOut, List.mem_cons_self .., rfl, h.1.1.1⟩ h

/-- Control: a decision under cantonal law alone. -/
theorem no_collision_cantonal_law (r : Reading) (d : Decision) (h : d.underFederalOrStateLaw = false) :
    ¬ Collide ministryDecides (directorDecides r) d :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

/-- Control: a decision on a report under framework čl. 57, whose own st. 2 names the ministry. -/
theorem no_collision_principles (r : Reading) (d : Decision) (h : d.onReportOfPrinciples = true) :
    ¬ Collide ministryDecides (directorDecides r) d :=
  not_collide_of_defeated_right ⟨complaintToMinistry, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

end BihLaw.Findings.Bih1188
