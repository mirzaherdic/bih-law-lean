import BihLaw.Defeasible

/-!
# BIH-3611: appointment as a judge in Republika Srpska with a bar examination passed in another state after 1992: possible once recognised (courts law čl. 36 tač. g) vs not possible (state law on the High Judicial and Prosecutorial Council čl. 21 tač. d, e)

Formalized in MH-2440. "ZS": Zakon o sudovima Republike Srpske (37/12, 44/15, 100/17; čl. 36 and 37 as in 37/12). "ZVSTV": Zakon o Visokom sudskom i
tužilačkom vijeću Bosne i Hercegovine (25/04 to 50/24; čl. 21 as in 25/04).

* ZS čl. 36: 'Za sudiju može da bude imenovano lice koje ispunjava sljedeće opšte uslove: a) da je državljanin …, b) da ispunjava opšte zdravstvene
  uslove …, v) da ima diplomu pravnog fakulteta … i g) da ima položen pravosudni ispit u Bosni i Hercegovini ili u bivšoj SFRJ do 6. aprila 1992. godine
  ili u nekoj drugoj državi, pod uslovom da je uvjerenje o položenom pravosudnom ispitu nostrifikovano u skladu sa zakonom.'
* ZS čl. 37: 'Za sudiju osnovnog suda može biti imenovano lice koje, osim uslova iz člana 36. ovog zakona, ima najmanje tri godine iskustva u radu na
  pravnim poslovima, nakon položenog pravosudnog ispita.'
* ZVSTV čl. 21: 'Osoba mora zadovoljiti sljedeće uslove kako bi mogla biti imenovana na dužnost sudije ili tužioca: … (d) da ima položen pravosudni ispit
  u Bosni i Hercegovini ili Socijalističkoj Federativnoj Republici Jugoslaviji; (e) ili, izuzetno od odredbe alineje (d), da ima položen pravosudni ispit
  u periodu između 6.4.1992. i 31.3.2004. u nekoj od država koja je ranije bila dio Socijalističke Federativne Republike Jugoslavije i da je vršila
  dužnost sudije ili tužioca u Bosni i Hercegovini u periodu između 6.4.1992. i 31.3.2004. godine.'
* ZVSTV čl. 28 st. 1 asks for the same three years of experience for a basic court.

**Whom they bind.** The Council, which appoints the judges of every court of Republika Srpska but its Constitutional Court (ZVSTV čl. 17 tač. 1). The
conduct is whether it appoints the candidate. The situations are candidates for a basic court whom the Council would choose after the competition.

**Reading of the ZS.** 'Može da bude imenovano' with the alternative 'ili u nekoj drugoj državi' opens the office to these candidates: a permission, as
the entity rules on directors are in BIH-0345. If the list gave general conditions only, to which the state law adds its own, nothing would collide
(`no_collision_if_state_conditions_added`).

**Čl. 93 of the ZVSTV.** 'Zakoni ili zakonske odredbe sadržane u zakonima koji su na snazi u Republici Srpskoj … moraju se uskladiti s ovim zakonom, a one
odredbe koje nisu u skladu s ovim zakonom prestaju da važe.' It speaks of laws in force on 1. 6. 2004; the ZS is of 2012, and is not read as ended by it.
The other reading: `no_collision_if_ended`.
-/

namespace BihLaw.Findings.Bih3611

/-- Where the bar examination was passed. -/
inductive ExamPlace where
  | bih
  /-- the Socialist Federal Republic of Yugoslavia, while it existed -/
  | sfry
  /-- a state that was once part of the SFRY, other than BiH -/
  | successorState
  | elsewhere
  deriving DecidableEq, Repr

/-- A candidate for judge of a basic court in Republika Srpska whom the Council would choose. Dates as `YYYYMMDD`. -/
structure Candidate where
  citizen : Bool
  /-- Meets the general health conditions (ZS čl. 36 tač. b) and is able in mind and body (ZVSTV čl. 21 tač. b). -/
  fit : Bool
  /-- A law degree of BiH or of the SFRY before 6. 4. 1992, or another one, recognised (ZS čl. 36 tač. v, ZVSTV čl. 21 tač. c). -/
  lawDegree : Bool
  examPlace : ExamPlace
  examDate : Nat
  /-- The certificate of the examination was recognised under the law (ZS čl. 36 tač. g). -/
  examRecognised : Bool
  /-- Was a judge or prosecutor in BiH between 6. 4. 1992 and 31. 3. 2004 (ZVSTV čl. 21 tač. e). -/
  servedInBiH : Bool
  /-- Years of legal work after the examination (ZS čl. 37, ZVSTV čl. 28 st. 1). -/
  yearsAfterExam : Nat
  deriving Repr

inductive Decision where
  | appoint
  | refuse
  deriving DecidableEq, Repr

/-- ZS čl. 36 tač. g. -/
def Candidate.examUnderZS (s : Candidate) : Prop :=
  s.examPlace = .bih ∨ (s.examPlace = .sfry ∧ s.examDate ≤ 19920406) ∨
    ((s.examPlace = .successorState ∨ s.examPlace = .elsewhere) ∧ s.examRecognised = true)

/-- ZVSTV čl. 21 tač. d, or by way of exception tač. e. -/
def Candidate.examUnderZVSTV (s : Candidate) : Prop :=
  (s.examPlace = .bih ∨ s.examPlace = .sfry) ∨
    (s.examPlace = .successorState ∧ 19920406 ≤ s.examDate ∧ s.examDate ≤ 20040331 ∧ s.servedInBiH = true)

/-- All conditions of the ZVSTV for a basic court (čl. 21, čl. 28 st. 1). -/
def Candidate.meetsZVSTV (s : Candidate) : Prop :=
  s.citizen = true ∧ s.fit = true ∧ s.lawDegree = true ∧ s.examUnderZVSTV ∧ 3 ≤ s.yearsAfterExam

/-- ZS čl. 36 with čl. 37 (quoted above). Conditions: citizenship, health, law degree, the examination of tač. g, three years of experience. Allows: the
appointment. -/
def mayBeAppointed : Norm Candidate Decision :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o sudovima Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17", article := "čl. 36 tač. g" }
    enacted := 20120505
    scope := fun s => s.citizen = true ∧ s.fit = true ∧ s.lawDegree = true ∧ s.examUnderZS ∧ 3 ≤ s.yearsAfterExam
    deontic := .permission fun _ c => c = .appoint }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- ZVSTV čl. 21 with čl. 28 st. 1 (quoted above). It governs every candidate ('Osoba mora zadovoljiti …'). Compliant: no appointment of one who does not
meet all the conditions. -/
def onlyIfConditionsMet : Norm Candidate Decision :=
  { source := stateLaw "čl. 21"
    enacted := 20040601
    scope := fun _ => True
    deontic := .duty fun s c => c = .appoint → s.meetsZVSTV }

/-- A citizen of BiH with a law degree from Banja Luka who passed the bar examination in Serbia in 2015, had the certificate recognised and has worked as
a lawyer for eight years since. -/
def witness : Candidate :=
  { citizen := true, fit := true, lawDegree := true, examPlace := .successorState, examDate := 20150615, examRecognised := true,
    servedInBiH := false, yearsAfterExam := 8 }

theorem unsettled : ¬ Settled mayBeAppointed onlyIfConditionsMet ∧ ¬ Settled onlyIfConditionsMet mayBeAppointed :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide for every candidate who meets the ZS and whose examination the ZVSTV does not accept. -/
theorem collide_of {s : Candidate} (h : mayBeAppointed.scope s) (hn : ¬ s.examUnderZVSTV) : Collide mayBeAppointed onlyIfConditionsMet s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, .appoint, rfl, fun hc => hn (hc rfl).2.2.2.1⟩

/-- The witness in words: the examination was passed in another state and its certificate recognised, so the ZS allows the appointment; it was passed
neither in BiH nor in the SFRY, and in 2015, after the period of tač. e, so the ZVSTV forbids it. -/
theorem conflict : GenuineConflict mayBeAppointed onlyIfConditionsMet := by
  refine ⟨witness, collide_of ⟨rfl, rfl, rfl, Or.inr (Or.inr ⟨Or.inl rfl, rfl⟩), by decide⟩ ?_, unsettled⟩
  intro h
  rcases h with (h | h) | h
  · exact ExamPlace.noConfusion h
  · exact ExamPlace.noConfusion h
  · exact absurd h.2.2.1 (show ¬ (20150615 : Nat) ≤ 20040331 by decide)

/-! ## Controls and other readings -/

/-- Nothing collides where the ZVSTV accepts the examination: passed in BiH or the SFRY, or under tač. e. -/
theorem no_collision_if_exam_accepted {s : Candidate} (h : s.examUnderZVSTV) : ¬ Collide mayBeAppointed onlyIfConditionsMet s := by
  intro ⟨ha, _, c, _, hn⟩
  exact hn fun _ => ⟨ha.1.1, ha.1.2.1, ha.1.2.2.1, h, ha.1.2.2.2.2⟩

/-- ZS čl. 36 read as general conditions only, to which the ZVSTV adds its own. -/
def generalConditionsOnly : Norm Candidate Decision :=
  { mayBeAppointed with scope := fun s => mayBeAppointed.scope s ∧ s.meetsZVSTV }

theorem no_collision_if_state_conditions_added (s : Candidate) : ¬ Collide generalConditionsOnly onlyIfConditionsMet s := by
  intro ⟨ha, _, c, _, hn⟩
  exact hn fun _ => ha.1.2

/-- Čl. 93 of the ZVSTV read as ending later provisions too, so far as they differ from it. -/
def endedByArt93 : Exception Candidate :=
  { source := stateLaw "čl. 93", holds := fun s => ¬ s.examUnderZVSTV }

theorem no_collision_if_ended (s : Candidate) :
    ¬ Collide { mayBeAppointed with exceptions := [endedByArt93] } onlyIfConditionsMet s := by
  intro ⟨ha, _, c, _, hn⟩
  have h : s.examUnderZVSTV := Classical.byContradiction (ha.2 endedByArt93 (List.Mem.head _))
  exact hn fun _ => ⟨ha.1.1, ha.1.2.1, ha.1.2.2.1, h, ha.1.2.2.2.2⟩

end BihLaw.Findings.Bih3611
