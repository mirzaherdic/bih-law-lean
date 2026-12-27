import BihLaw.Defeasible

/-!
# BIH-3611, cross-check: a judge in Republika Srpska whose bar examination was passed in another state

Second formalization (MH-2532), written from the articles before the first module was opened.

* RS Zakon o sudovima (37/12, in force 5. 5. 2012; čl. 36 not amended) čl. 36: 'Za sudiju može da bude imenovano lice koje ispunjava sljedeće opšte uslove: a) da je
  državljanin Bosne i Hercegovoine, b) da ispunjava opšte zdravstvene uslove da obavlja poslove sudije, v) da ima diplomu pravnog fakulteta iz Bosne i Hercegovine ili
  bivše SFRJ do 6. aprila 1992. godine, ili nekog drugog pravnog fakulteta, pod uslovom da je diploma koju je izdao taj fakultet nostrifikovana u skladu sa zakonom i
  g) da ima položen pravosudni ispit u Bosni i Hercegovini ili u bivšoj SFRJ do 6. aprila 1992. godine ili u nekoj drugoj državi, pod uslovom da je uvjerenje o
  položenom pravosudnom ispitu nostrifikovano u skladu sa zakonom.'
* The same law čl. 37, 39, 41, 43, 45: 'osim uslova iz člana 36.' three years of legal work (basic court), five (district and district commercial court), six (Higher
  Commercial Court), eight (Supreme Court), after the examination.
* State Zakon o Visokom sudskom i tužilačkom vijeću (25/04, in force 1. 6. 2004; čl. 21 not amended) čl. 21: 'Osoba mora zadovoljiti sljedeće uslove kako bi mogla biti
  imenovana na dužnost sudije ili tužioca: … (d) da ima položen pravosudni ispit u Bosni i Hercegovini ili Socijalističkoj Federativnoj Republici Jugoslaviji; (e) ili,
  izuzetno od odredbe alineje (d), da ima položen pravosudni ispit u periodu između 6.4.1992. i 31.3.2004. u nekoj od država koja je ranije bila dio Socijalističke
  Federativne Republike Jugoslavije i da je vršila dužnost sudije ili tužioca u Bosni i Hercegovini u periodu između 6.4.1992. i 31.3.2004. godine.'
* The same law čl. 17 tač. 1: the Council appoints the judges of all courts, the entities' district and basic courts named, except the entities' constitutional courts.
  Both laws thus speak to one appointing body about one appointment.

Modelling choices.
* Situation: a candidate for a post at a court that the RS law on courts governs (čl. 1, 17). The constitutional court (state čl. 24) is none of them, and the exception of
  state čl. 23 st. 3 is for the Court of BiH. Conduct: the Council appoints the candidate or not.
* **'Može da bude imenovano'** is a permission to appoint, not a claim to be appointed.
* **Recognition does not turn a foreign examination into one passed in BiH.** State čl. 21 writes the way of recognition for the diploma (c) and not for the examination (d),
  and (e) would be nearly empty if recognition were enough. An inference; on the other reading nothing collides (`no_collision_if_recognition_equates`).
* **State čl. 93**: 'Zakoni ili zakonske odredbe sadržane u zakonima koji su na snazi u Republici Srpskoj … moraju se uskladiti s ovim zakonom, a one odredbe koje nisu u
  skladu s ovim zakonom prestaju da važe.' It speaks of the laws in force in 2004; čl. 36 is of 2012. If it ended later provisions too, nothing would collide
  (`no_collision_if_ended`).
* Two legal orders, and neither text gives way to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih3611CrossCheck

/-- Where the bar examination was passed. -/
inductive ExamPlace where
  | bih
  /-- The former SFRJ, while it existed. -/
  | sfrj
  /-- A state that was earlier part of the SFRJ, other than BiH. -/
  | successorState
  | elsewhere
  deriving DecidableEq, Repr

/-- The courts of the RS law on courts (čl. 17). -/
inductive Court where
  | basic
  | district
  | districtCommercial
  | higherCommercial
  | supreme
  deriving DecidableEq, Repr

/-- Years of work asked for after the examination (RS čl. 37, 39, 41, 43, 45). -/
def Court.years : Court → Nat
  | .basic => 3
  | .district => 5
  | .districtCommercial => 5
  | .higherCommercial => 6
  | .supreme => 8

structure Candidate where
  court : Court
  citizen : Bool
  healthy : Bool
  /-- Law degree of BiH or of the SFRJ until 6 April 1992, or of another faculty and recognised. -/
  degree : Bool
  examPlace : ExamPlace
  /-- `YYYYMMDD`. -/
  examDate : Nat
  /-- The certificate of the examination is recognised under the law ('nostrifikovano'). -/
  examRecognised : Bool
  /-- Years of the kind of work the court asks for, after the examination. -/
  yearsAfterExam : Nat
  /-- Held the office of judge or prosecutor in BiH between 6. 4. 1992 and 31. 3. 2004. -/
  servedInBih9204 : Bool
  deriving Repr

/-- RS čl. 36 tač. g. -/
def rsExam (c : Candidate) : Prop :=
  c.examPlace = .bih ∨ (c.examPlace = .sfrj ∧ c.examDate ≤ 19920406) ∨
    ((c.examPlace = .successorState ∨ c.examPlace = .elsewhere) ∧ c.examRecognised = true)

/-- State čl. 21 tač. d. -/
def stateExam (c : Candidate) : Prop := c.examPlace = .bih ∨ c.examPlace = .sfrj

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- RS čl. 36 (all four conditions) with the years of work of the court's own article. Allowed: to appoint. -/
def mayAppoint : Norm Candidate Bool :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o sudovima Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17", article := "čl. 36 tač. g" }
    enacted := 20120505
    scope := fun c => c.citizen = true ∧ c.healthy = true ∧ c.degree = true ∧ rsExam c ∧ c.court.years ≤ c.yearsAfterExam
    deontic := .permission fun _ appointed => appointed = true }

/-- State čl. 21 tač. e: 'izuzetno od odredbe alineje (d)'. Both halves are needed. -/
def alineaE : Exception Candidate :=
  { source := stateSource "čl. 21 tač. e"
    holds := fun c => c.examPlace = .successorState ∧ 19920406 ≤ c.examDate ∧ c.examDate ≤ 20040331 ∧ c.servedInBih9204 = true }

/-- State čl. 21 with tač. d: a person without an examination passed in BiH or the SFRJ may not be appointed. -/
def mustNotAppoint : Norm Candidate Bool :=
  { source := stateSource "čl. 21 tač. d"
    enacted := 20040601
    scope := fun c => ¬ stateExam c
    exceptions := [alineaE]
    deontic := .duty fun _ appointed => appointed = false }

/-- Every candidate with a recognised examination of another state who meets the other conditions of the RS law, and is not a case of alinea (e), falls under both. -/
theorem collides (c : Candidate) (hs : mayAppoint.scope c) (hp : c.examPlace = .successorState ∨ c.examPlace = .elsewhere)
    (he : ¬ alineaE.holds c) : Collide mayAppoint mustNotAppoint c := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ⟨?_, ?_⟩, true, rfl, Bool.noConfusion⟩
  · intro h
    rcases h with h | h <;> rcases hp with hp | hp <;> rw [h] at hp <;> cases hp
  · intro e hmem
    rw [List.mem_singleton.1 hmem]
    exact he

theorem unsettled : ¬ Settled mayAppoint mustNotAppoint ∧ ¬ Settled mustNotAppoint mayAppoint :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- A citizen of BiH with a law degree of BiH passed the bar examination in Croatia on 15. 6. 2015, had the certificate recognised, has worked in law for five years since and
applies for a post at a basic court. -/
def witness : Candidate :=
  { court := .basic, citizen := true, healthy := true, degree := true, examPlace := .successorState, examDate := 20150615,
    examRecognised := true, yearsAfterExam := 5, servedInBih9204 := false }

/-- Witness: the candidate above. Čl. 36 tač. g of the RS law admits an examination passed 'u nekoj drugoj državi' once recognised, and the other conditions of čl. 36 and 37 are
met, so the candidate may be appointed. The examination was passed neither in BiH nor in the SFRJ, and not between 1992 and 2004, so under čl. 21 tač. d and e of the
state law the candidate may not. -/
theorem conflict : GenuineConflict mayAppoint mustNotAppoint :=
  ⟨witness, collides witness ⟨rfl, rfl, rfl, Or.inr (Or.inr ⟨Or.inl rfl, rfl⟩), by decide⟩ (Or.inl rfl) (fun h => Bool.noConfusion h.2.2.2),
    unsettled.1, unsettled.2⟩

/-- Control: a candidate within alinea (e) meets no ban, so nothing collides. -/
theorem no_collision_in_e (c : Candidate) (h : alineaE.holds c) : ¬ Collide mayAppoint mustNotAppoint c :=
  not_collide_of_defeated_right ⟨alineaE, List.mem_singleton_self _, h⟩

/-- Control: if a recognised examination counted as one passed in BiH, nothing would collide. -/
theorem no_collision_if_recognition_equates (c : Candidate) :
    ¬ Collide mayAppoint { mustNotAppoint with scope := fun c => ¬ (stateExam c ∨ c.examRecognised = true) } c := by
  intro ⟨ha, hb, _⟩
  apply hb.1
  rcases ha.1.2.2.2.1 with h | h | h
  · exact Or.inl (Or.inl h)
  · exact Or.inl (Or.inr h.1)
  · exact Or.inr h.2

/-- State čl. 93 read as ending also later provisions of an entity's law, so far as they allow what čl. 21 forbids. -/
def endedByArt93 : Exception Candidate :=
  { source := stateSource "čl. 93", holds := mustNotAppoint.applies }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_ended (c : Candidate) : ¬ Collide { mayAppoint with exceptions := [endedByArt93] } mustNotAppoint c :=
  fun h => not_collide_of_defeated_left ⟨endedByArt93, List.mem_singleton_self _, h.2.1⟩ h

end BihLaw.Findings.Bih3611CrossCheck
