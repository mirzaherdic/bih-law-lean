import BihLaw.Defeasible

/-!
# BIH-3056: family reunification of a child under six with foreigners whose residence is shorter than a year: refused (state Zakon o strancima čl. 50 st. 1 tač. b, 84 st. 1 tač. a) vs may be approved (rulebook on foreigners čl. 28 st. 10)

Formalized in MH-2120.

**The law.** Čl. 50 st. 1: residence for family reunification 'može se odobriti članovima uže porodice: a) državljanina BiH koji ima prebivalište u BiH; b) stranca s odobrenim stalnim boravkom u BiH, stranca kojem je odobren privremeni boravak u BiH kao nosiocu plave karte, stranca kojem je odobren
privremeni boravak u BiH godinu dana ili duže i koji ima osnovane izglede za odobrenje stalnog boravka u BiH ili stranca s priznatim izbjegličkim statusom.' St. 2 makes one exception, for the family of a researcher with residence under a year. Čl. 84 st. 1 tač. a: the application 'odbija se ako: a) ne ispunjava
opće uslove … i posebne uslove propisane ovim zakonom za svaki osnov privremenog boravka'.

**The rulebook**, čl. 28 st. 10: 'Izuzetno od člana 50. stava (1) tačka b) Zakona, djetetu stranca koje nije navršilo šest godina života kada stiče pravo na obrazovanje, a čiji roditelji stranci borave u BiH po osnovu odobrenog privremenog boravka u trajanju kraćem od jedne godine, može se odobriti privremeni
boravak po osnovu spajanja porodice, a u skladu sa Konvencijom o pravima djeteta i ako osnov po kojem roditelji imaju odobren privremeni boravak ne ulazi u osnov za odobrenje stalnog boravka u BiH.' It calls itself an exception to the law.

**The doubts.**
* *The Convention on the Rights of the Child.* The law itself orders the authorities to treat minor foreigners 'u skladu s Konvencijom o pravima djeteta' (čl. 123 st. 2). The Convention has the child's interests 'od primarnog značaja' (čl. 3 st. 1) and applications for reunification handled 'na pozitivan, human i ekspeditivan
  način' (čl. 10 st. 1). It states no right to residence in every case, but in a single case a refusal may breach it. That is an `OpenTerm`, written as an exception of the duty to refuse, and the theorem takes as a hypothesis that it does not hold for the witness: `no_collision_if_convention_requires`. The
  rulebook opens residence to the whole class, also where the Convention does not ask for it.
* *The rulebook's own words 'a u skladu sa Konvencijom'.* Read as the ground for the exception, not as a limit to the cases where the Convention forbids refusal (an inference). On the narrow reading the rulebook adds nothing to čl. 123 st. 2: `no_collision_if_limited_to_convention`.
* *Čl. 81* gives the child of foreigners with residence one for the same period, on an application within 180 days of birth or, at the latest, until the first birthday: an exception, not the witness's case.

**Priority.** A bylaw against its law: *specialis* and *posterior* do not reach across ranks, so dates are not given.
-/

namespace BihLaw.Findings.Bih3056

open BihLaw

/-- An application of a foreign child for residence to live with parents who are foreigners. -/
structure Application where
  /-- the child's age in completed years -/
  age : Nat
  /-- the days for which the parents' temporary residence was approved -/
  parentsDays : Nat
  /-- a parent has permanent residence, a blue card or recognised refugee status -/
  otherSponsor : Bool
  /-- a parent's residence is for scientific research (čl. 50 st. 2) -/
  researcher : Bool
  /-- the ground of the parents' residence counts towards permanent residence (čl. 80) -/
  countsTowardsPermanent : Bool
  /-- within the times of čl. 81 st. 2, 3 (180 days, or the first birthday with the fine paid) -/
  withinArticle81 : Bool
  /-- the Council of Ministers approves in the interest of BiH (čl. 84 st. 9) -/
  councilApproves : Bool
  /-- every other condition of the law is met and no other ground of refusal exists -/
  othersMet : Bool
  deriving Repr

/-- What the Service for Foreigners' Affairs decides on the application. -/
inductive Decision where
  | approve
  | refuse
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- 'osnovane izglede za odobrenje stalnog boravka': not defined. The result does not depend on it (the parents' residence is too short in any case). -/
def prospects : OpenTerm Application :=
  { term := "osnovane izglede za odobrenje stalnog boravka", source := lawSource "čl. 50 st. 1 tač. b"
    decidedBy := "the Service for Foreigners' Affairs, on appeal the Ministry of Security, then the Court of BiH"
    why := "the law does not say when the prospects are founded" }

/-- `Holds`: refusing this child would not be treatment in accordance with the Convention. -/
def conventionRequires : OpenTerm Application :=
  { term := "u skladu s Konvencijom o pravima djeteta", source := lawSource "čl. 123 st. 2"
    decidedBy := "the Service for Foreigners' Affairs, on appeal the Ministry of Security, then the Court of BiH"
    why := "the Convention makes the child's interests a primary consideration (čl. 3 st. 1) and leaves their weight in a single case to whoever decides" }

/-- The sponsors of čl. 50 st. 1 tač. b (quoted above); 'godinu dana' as 365 days. -/
def Sponsor (s : Application) : Prop :=
  s.otherSponsor = true ∨ (365 ≤ s.parentsDays ∧ prospects.Holds s)

/-- Čl. 50 st. 2: 'Izuzetno od stava (1) tačka b)', the family of a foreigner with residence for scientific research, also under a year and without prospects. -/
def researcherCase : Exception Application :=
  { source := lawSource "čl. 50 st. 2", holds := fun s => s.researcher = true }

/-- Čl. 81 (above). -/
def article81 : Exception Application :=
  { source := lawSource "čl. 81", holds := fun s => s.withinArticle81 = true }

/-- Čl. 84 st. 9: 'Izuzetno od stava (1) ovog člana, Vijeće ministara može …, ako je to u interesu BiH, odobriti strancu privremeni boravak u BiH.' -/
def councilCase : Exception Application :=
  { source := lawSource "čl. 84 st. 9", holds := fun s => s.councilApproves = true }

/-- Čl. 123 st. 2: the authorities 'dužni su da … s njima postupaju u skladu s Konvencijom o pravima djeteta'. That this stops a refusal under čl. 84 is an inference. -/
def conventionCase : Exception Application :=
  { source := lawSource "čl. 123 st. 2", holds := conventionRequires.Holds }

def lawExceptions : List (Exception Application) := [conventionCase, researcherCase, article81, councilCase]

/-- Čl. 50 st. 1 tač. b with čl. 84 st. 1 tač. a (quoted above). Conditions: no parent is a sponsor the law names. Compliant: refusing. -/
def refuse : Norm Application Decision :=
  { source := lawSource "čl. 50 st. 1 tač. b, čl. 84 st. 1 tač. a"
    scope := fun s => ¬ Sponsor s
    exceptions := lawExceptions
    deontic := .duty fun _ c => c = .refuse }

/-- Rulebook čl. 28 st. 10 (quoted above). Conditions: a child under six, parents with residence under a year on a ground that does not count towards permanent residence, everything else met. Allowed: approving. -/
def mayApprove : Norm Application Decision :=
  { source := rulebookSource "čl. 28 st. 10"
    scope := fun s => s.age < 6 ∧ s.parentsDays < 365 ∧ s.countsTowardsPermanent = false ∧ s.othersMet = true
    deontic := .permission fun _ c => c = .approve }

/-- Witness: a four-year-old who lives with the grandparents in the state of origin applies to join the parents, both seasonal workers here with residence of six months (čl. 69, 80 st. 1 tač. d), three of which are left. -/
def witness : Application :=
  { age := 4, parentsDays := 180, otherSponsor := false, researcher := false, countsTowardsPermanent := false,
    withinArticle81 := false, councilApproves := false, othersMet := true }

theorem not_sponsor : ¬ Sponsor witness := by
  rintro (h | ⟨h, _⟩)
  · exact Bool.noConfusion h
  · exact absurd h (by decide)

theorem collide (hc : ¬ conventionRequires.Holds witness) : Collide mayApprove refuse witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩, ⟨not_sponsor, ?_⟩,
    .approve, rfl, fun h => Decision.noConfusion h⟩
  intro e he h
  simp only [refuse, lawExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact hc h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h

/-- A four-year-old asks to join parents who have residence for six months on a ground that does not lead to permanent residence. The law lists the foreigners whose family may join them, the parents are not among them, and it orders refusal; the rulebook, 'izuzetno' from that very provision of the law, lets the residence
be approved. Hypothesis: in this child's case the Convention does not itself forbid the refusal. -/
theorem conflict (hc : ¬ conventionRequires.Holds witness) : GenuineConflict mayApprove refuse :=
  ⟨witness, collide hc, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails (hc : ¬ conventionRequires.Holds witness) : Prevails refuse mayApprove witness :=
  (superior_beats_posterior (a := refuse) (b := mayApprove) rfl (by decide) (fun h => h) (fun h => h) (collide hc).2.1 (collide hc).1).2

/-- Control: where the Convention forbids refusing the child, the law orders no refusal and nothing collides. -/
theorem no_collision_if_convention_requires (s : Application) (h : conventionRequires.Holds s) : ¬ Collide mayApprove refuse s :=
  fun hc => hc.2.1.2 conventionCase (List.mem_cons_self _ _) h

/-- The reading not taken: the rulebook allows approval only where the Convention forbids the refusal. -/
def mayApproveIfLimited : Norm Application Decision :=
  { mayApprove with scope := fun s => mayApprove.scope s ∧ conventionRequires.Holds s }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_limited_to_convention : ¬ GenuineConflict mayApproveIfLimited refuse :=
  fun ⟨_, h⟩ => h.1.2.1.2 conventionCase (List.mem_cons_self _ _) h.1.1.1.2

end BihLaw.Findings.Bih3056
