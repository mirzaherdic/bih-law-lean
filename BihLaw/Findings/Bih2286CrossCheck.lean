import BihLaw.Defeasible

/-!
# BIH-2286, cross-check (MH-1717)

Second formalization, written without reading `BihLaw.Findings.Bih2286` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1717 and the text in `corpus/`.

**The federal law** (Zakon o krivičnom postupku FBiH). Čl. 153 st. 1: "Policijski organ može osobi oduzeti slobodu ako
postoje osnovi sumnje da je ta osoba počinila krivično djelo i ako postoji bilo koji razlog predviđen u članu 146. ovog
Zakona, ali je policijski organ dužan takvu osobu bez odlaganja, a najkasnije u roku od 24 sata sprovesti tužitelju."
Čl. 146 st. 1: "Ako postoji osnovana sumnja da je određena osoba učinila krivično djelo pritvor joj se može odrediti: …";
čl. 148 st. 1: "Pritvor se određuje rješenjem suda, a na prijedlog tužitelja." Čl. 145 st. 1: only under the conditions of
the law and only if no other measure reaches the aim; st. 2: after the court has heard the person, except in case a).
No condition asks for an assembly's approval.

**The cantonal constitution**. Ustav Županije Zapadnohercegovačke čl. 25 st. 2: "Nijedan zastupnik neće biti
pritvoren ili uhićen od strane bilo kojeg tijela federalne ili županijske vlasti bez odobrenja Skupštine."
Paragraph 1 of the article frees deputies from prosecution for acts in office; paragraph 2 has no such limit, so it covers
any criminal offence. It sets no exception for a deputy caught in the act.

**Zakon o imunitetu FBiH.** Čl. 1 and 3 st. 1 name the members of cantonal legislatures; they are not criminally liable for
acts in office (an `Exception` below). Čl. 5: "Osim ako nije drugačije predviđeno ovim zakonom, krivični i parnični postupak
protiv osoba navedenih u članu 3. ovog zakona vodi se prema važećem Zakonu o krivičnom i Zakonu o parničnom postupku."
So the detention rules reach deputies; its proviso yields to that law only, not to a cantonal constitution.

**Other rules looked at.** Čl. 223 of the Zakon o krivičnom postupku stops the prosecutor's investigation and indictment
where an act requires approval 'za krivično gonjenje'. Paragraph 2 of the constitution's article requires approval for
detention, not for prosecution, and čl. 223 says nothing of arrest or detention: it is no clause giving way here. Čl. 8 of
the Zakon o imunitetu puts out of force 'prethodne proceduralne zabrane krivičnog gonjenja'. Read widely this could be aimed
at the approval too; but it speaks of prosecution, a federal law does not amend a canton's constitution, which still has the
paragraph, and which of the two gives way is then the conflict itself. The Constitution of FBiH frees members of the
federal and the cantonal legislatures from liability for acts in office (čl. IV.A.13, čl. V.7 st. 8) and has no rule on their
detention; čl. V.4 requires cantonal constitutions to agree with it, not with federal laws.
-/

namespace BihLaw.Findings.Bih2286CrossCheck

open BihLaw

/-- The body that acts. -/
inductive Organ where
  /-- police of a cantonal ministry of the interior (Zakon o krivičnom postupku čl. 21 tač. g) -/
  | kantonalnaPolicija
  /-- police of the Federation (the same item) -/
  | federalnaPolicija
  /-- police bodies of Bosnia and Herzegovina (the same item) -/
  | policijaBiH
  /-- the cantonal or municipal court with jurisdiction in the canton -/
  | sud
  deriving DecidableEq, Repr

/-- A person suspected of an offence, and the body before which the question of their liberty is. -/
structure Situation where
  organ : Organ
  /-- the person is, at the time, a deputy of the Assembly of the canton -/
  deputy : Bool
  /-- the act was done within the duties of a deputy (Zakon o imunitetu čl. 3 st. 1, čl. 4 st. 2) -/
  actInOffice : Bool
  /-- the Assembly has approved the detention -/
  assemblyApproval : Bool
  /-- 'ako se krije' (čl. 146 st. 1 a, first case) -/
  inHiding : Bool
  /-- the heaviest prison sentence for the offence, in years (čl. 146 st. 1 c, d) -/
  maxSentence : Nat
  /-- the offence is one of terrorism (čl. 153 st. 2) -/
  terrorism : Bool
  /-- the prosecutor has proposed detention (čl. 148 st. 1) -/
  prosecutorProposes : Bool
  /-- the court has heard the person on the grounds (čl. 145 st. 2) -/
  heard : Bool
  /-- the day, `YYYYMMDD` -/
  day : Nat
  deriving DecidableEq, Repr

/-- What the body does. -/
inductive Conduct where
  /-- the police deprive the person of liberty and bring them to the prosecutor after so many hours -/
  | arrest (hours : Nat)
  /-- the court orders detention by a decision -/
  | detention
  | leaveAtLiberty
  deriving DecidableEq, Repr

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article }

/-! ### Open terms of the federal law -/

def osnoviSumnje : OpenTerm Situation where
  term := "osnovi sumnje"
  source := zkpSource "čl. 153 st. 1"
  decidedBy := "the police body, then the prosecutor"
  why := "whether the known facts give grounds to suspect the person is a judgment on evidence"

def osnovanaSumnja : OpenTerm Situation where
  term := "osnovana sumnja"
  source := zkpSource "čl. 146 st. 1"
  decidedBy := "the court"
  why := "a higher degree of suspicion based on collected evidence (čl. 21 tač. m), which the court weighs"

def drugaMjera : OpenTerm Situation where
  term := "samo ako se isti cilj ne može ostvariti drugom mjerom"
  source := zkpSource "čl. 145 st. 1"
  decidedBy := "the court"
  why := "whether a milder measure is enough is a forecast in the single case"

def opasnostOdBjekstva : OpenTerm Situation where
  term := "druge okolnosti koje ukazuju na opasnost od bjekstva"
  source := zkpSource "čl. 146 st. 1 a)"
  decidedBy := "the police body or the court"
  why := "a forecast from circumstances the law does not list"

def ometanje : OpenTerm Situation where
  term := "osnovana bojazan da će uništiti, sakriti, izmijeniti ili krivotvoriti dokaze ili tragove važne za krivični postupak ili ako naročite okolnosti ukazuju da će ometati krivični postupak"
  source := zkpSource "čl. 146 st. 1 b)"
  decidedBy := "the police body or the court"
  why := "a forecast of the person's conduct"

def ponavljanje : OpenTerm Situation where
  term := "naročite okolnosti opravdavaju bojazan da će ponoviti krivično djelo"
  source := zkpSource "čl. 146 st. 1 c)"
  decidedBy := "the police body or the court"
  why := "a forecast of the person's conduct"

def javniRed : OpenTerm Situation where
  term := "u vanrednim okolnostima … stvarnom prijetnjom narušavanja javnog reda"
  source := zkpSource "čl. 146 st. 1 d)"
  decidedBy := "the police body or the court"
  why := "exceptional circumstances, special gravity and a real threat to public order are judgments"

/-- Any ground of čl. 146 st. 1 a) to d). -/
def ground (s : Situation) : Prop :=
  (s.inHiding = true ∨ opasnostOdBjekstva.Holds s) ∨ ometanje.Holds s ∨
    (ponavljanje.Holds s ∧ 3 ≤ s.maxSentence) ∨ (javniRed.Holds s ∧ 10 ≤ s.maxSentence)

/-- Zakon o imunitetu čl. 3 st. 1: no criminal liability of members of cantonal legislatures for acts in office. -/
def officeImmunity : Exception Situation where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o imunitetu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 19/03"
      article := "čl. 3 st. 1" }
  holds s := s.deputy = true ∧ s.actInOffice = true

/-- Čl. 153 st. 1 with čl. 146 st. 1: a police body, 'osnovi sumnje' and any ground of čl. 146. It may then take the
person's liberty, and must bring them to the prosecutor within 24 hours (72 for terrorism, st. 2). In force from 1. 8. 2003. -/
def policeArrest : Norm Situation Conduct where
  source := zkpSource "čl. 153 st. 1"
  enacted := 20030801
  scope s := s.organ ≠ .sud ∧ osnoviSumnje.Holds s ∧ ground s ∧ 20030801 ≤ s.day
  exceptions := [officeImmunity]
  deontic := .permission fun s c => ∃ h, c = .arrest h ∧ h ≤ (if s.terrorism then 72 else 24)

/-- Čl. 146 st. 1 and 148 st. 1 with čl. 145 st. 1 and 2: the court, on the prosecutor's proposal, 'osnovana sumnja', a
ground of čl. 146, no other measure enough, the person heard (except in case a). It may then order detention. -/
def courtDetention : Norm Situation Conduct where
  source := zkpSource "čl. 146 st. 1; čl. 148 st. 1"
  enacted := 20030801
  scope s := s.organ = .sud ∧ s.prosecutorProposes = true ∧ osnovanaSumnja.Holds s ∧ ground s ∧ drugaMjera.Holds s ∧
    (s.heard = true ∨ s.inHiding = true ∨ opasnostOdBjekstva.Holds s) ∧ 20030801 ≤ s.day
  exceptions := [officeImmunity]
  deontic := .permission fun _ c => c = .detention

/-- Čl. 25 st. 2: a deputy of the Assembly, and 'bilo koje tijelo federalne ili županijske vlasti': the police of the canton
and of the Federation, and the courts, which the constitution treats as the canton's judicial power (chapter IV.C). Police
bodies of the state are outside these words. Without the Assembly's approval the deputy may be neither detained ('pritvoren')
nor arrested ('uhićen'). In force on adoption, 26. 3. 1996 (čl. 78 st. 2, čl. 86). -/
def deputyLiberty : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution
      act := "Ustav Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
      article := "čl. 25 st. 2" }
  enacted := 19960326
  scope s := s.deputy = true ∧ s.organ ≠ .policijaBiH ∧ 19960326 ≤ s.day
  deontic := .duty fun s c => c ≠ .leaveAtLiberty → s.assemblyApproval = true

/-- On 1. 3. 2022 the canton's police find a deputy who is hiding, suspected of an offence unrelated to the office, for which
up to five years may be imposed. The Assembly has approved nothing. -/
def arrestWitness : Situation := ⟨.kantonalnaPolicija, true, false, false, true, 5, false, false, false, 20220301⟩

/-- The same deputy the next day before the court, heard, on the prosecutor's proposal for detention. -/
def courtWitness : Situation := ⟨.sud, true, false, false, true, 5, false, true, true, 20220302⟩

theorem no_office_immunity {s : Situation} (h : s.actInOffice = false) :
    ∀ e ∈ [officeImmunity], ¬ e.holds s := by
  intro e he hs
  cases he with
  | head => have := hs.2; rw [h] at this; cases this
  | tail _ h' => cases h'

/-- If the police have grounds to suspect the deputy of `arrestWitness`, čl. 153 st. 1 lets them arrest the deputy, who is
hiding, and bring them to the prosecutor within 24 hours. The constitution forbids that arrest, since the Assembly has not
approved it. The norms are of two legal orders and neither gives way. -/
theorem conflict (h : Determined [osnoviSumnje] arrestWitness) : GenuineConflict policeArrest deputyLiberty :=
  ⟨arrestWitness,
    ⟨⟨⟨by decide, h _ (List.Mem.head _), Or.inl (Or.inl rfl), by decide⟩, no_office_immunity rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      .arrest 24, ⟨24, rfl, by decide⟩, fun hc => by have := hc (by decide); cases this⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If the court finds the well-founded suspicion and no milder measure enough, čl. 146 and 148 let it order the detention
of the deputy of `courtWitness`; the constitution forbids it without the Assembly's approval. -/
theorem conflict_court (h : Determined [osnovanaSumnja, drugaMjera] courtWitness) :
    GenuineConflict courtDetention deputyLiberty :=
  ⟨courtWitness,
    ⟨⟨⟨rfl, rfl, h _ (List.Mem.head _), Or.inl (Or.inl rfl), h _ (List.Mem.tail _ (List.Mem.head _)), Or.inl rfl,
        by decide⟩, no_office_immunity rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      .detention, rfl, fun hc => by have := hc (by decide); cases this⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Once the Assembly has approved, the constitution forbids nothing the law allows: the clash is only the approval. -/
theorem no_collision_with_approval {s : Situation} (h : s.assemblyApproval = true) :
    ¬ Collide policeArrest deputyLiberty s ∧ ¬ Collide courtDetention deputyLiberty s :=
  ⟨fun ⟨_, _, _, _, hn⟩ => hn (fun _ => h), fun ⟨_, _, _, _, hn⟩ => hn (fun _ => h)⟩

/-- An act in office is not at issue: the Zakon o imunitetu already takes it out of the federal permissions. -/
theorem no_conflict_for_acts_in_office {s : Situation} (hd : s.deputy = true) (ho : s.actInOffice = true) :
    ¬ GenuineConflictAt policeArrest deputyLiberty s ∧ ¬ GenuineConflictAt courtDetention deputyLiberty s :=
  ⟨not_genuine_of_defeated (Or.inl ⟨officeImmunity, List.Mem.head _, hd, ho⟩),
    not_genuine_of_defeated (Or.inl ⟨officeImmunity, List.Mem.head _, hd, ho⟩)⟩

end BihLaw.Findings.Bih2286CrossCheck
