import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1214 (rejected): who adopts the programme of a non-formal adult course run by a secondary vocational school in Kanton Sarajevo: the school as organiser (Zakon o obrazovanju odraslih čl. 31 st. 1) vs the competent minister (state Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 21 st. 1)

Formalized in MH-962 with the encoding of its twins BIH-1039 (Bosansko-podrinjski kanton Goražde) and BIH-1152
(Hercegovačko-neretvanski kanton).

* Cantonal law (Službene novine Kantona Sarajevo 40/15, 40/20) čl. 31 st. 1: the Ministry consents to a programme 'ako je riječ o formalnom
  obrazovanju, dok programe neformalnog obrazovanja donosi Organizator obrazovanja odraslih'. Čl. 13 st. 2 tač. a: organisers include
  'obrazovne ustanove u sistemu redovnog - formalnog obrazovanja'. Čl. 37 tač. b: non-formal programmes include 'programe osposobljavanja'.
* Cantonal law čl. 2 st. 2: 'Obrazovanje odraslih realizira se na način i pod uvjetima utvrđenim ovim Zakonom, **ukoliko drugačije nije
  regulisano posebnim zakonima**.'
* Framework law (Službeni glasnik BiH 63/08) čl. 21 ('Organiziranje obuke odraslih') st. 1: 'Škole mogu organizirati obuku odraslih u
  okviru svojih registriranih djelatnosti, uz saglasnost nadležnih obrazovnih vlasti. Nadležni ministar donosi nastavni plan i program za
  obrazovanje i obuku odraslih.' 'Škole' are the secondary vocational schools of čl. 2 tač. b.

**Why the finding is rejected.** On the reading of the framework article its twins rest on (any training a vocational school runs for
adults) the two rules do name different bodies (`collide`). But the cantonal law says in čl. 2 st. 2 that it gives way where special laws
regulate otherwise. Framework čl. 21 is a special rule for this case: it governs the adult training of one kind of organiser, under a
heading of its own. So the canton's own law lets the minister's competence stand and the pair is settled (`settled`). For all other
organisers čl. 31 st. 1 keeps its full effect (`apart_for_other_organisers`).

**The twins stay as they are.** The laws of Bosansko-podrinjski and Hercegovačko-neretvanski kanton have no such clause. The nearest,
čl. 3 st. 3 of the Hercegovačko-neretvanski law, sends to other education laws only for 'pitanja koja nisu regulisana ovim Zakonom', and who
adopts a non-formal programme is regulated there. Without čl. 2 st. 2 this pair would be a genuine conflict too (`conflict_without_clause`).

**What the rejection rests on.** 'Posebni zakoni' names no legal order, and nothing in the act limits it to laws of the canton. Read so
narrowly, the clause would not reach the framework law and the finding would have to be reopened. On the narrow reach of framework
čl. 21 st. 1 (programmes that lead to a qualification) the settlement is the same and a course without one is no case of it
(`apart_on_narrow_reach`).
-/

namespace BihLaw.Findings.Bih1214

/-- A programme of an adult course in the canton that has to be adopted. -/
structure Course where
  /-- The organiser is a secondary vocational school (framework čl. 2 tač. b), acting within its registered activity and with the
  authorities' consent (framework čl. 21 st. 1). -/
  byVocationalSchool : Bool
  /-- Formal education (cantonal čl. 9, 35), not non-formal (čl. 10, 37). -/
  formal : Bool
  /-- It leads to a qualification. Čl. 4: non-formal education 'obično ne vodi sticanju službenih potvrda (diploma i kvalifikacija)'. -/
  givesQualification : Bool

/-- The body that adopts the programme. -/
inductive Adopter where
  | organiser
  | minister
  deriving DecidableEq, Repr

/-- Two readings of 'obrazovanje i obuku odraslih' in framework čl. 21 st. 1. -/
inductive Reach where
  | allTraining
  | qualificationsOnly
  deriving DecidableEq, Repr

def Reach.covers : Reach → Course → Prop
  | .allTraining, _ => True
  | .qualificationsOnly, c => c.givesQualification = true

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article := "čl. 31 st. 1" }

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article := "čl. 21 st. 1" }

/-- Čl. 31 st. 1, last clause, without the clause of čl. 2 st. 2. Condition: a non-formal programme, whoever organises it. -/
def organiserAdoptsBare : Norm Course Adopter :=
  (fixes cantonalSource (fun c => c.formal = false) Adopter.organiser).toNorm

/-- Čl. 31 st. 1 as the act has it. `yields`: čl. 2 st. 2, 'ukoliko drugačije nije regulisano posebnim zakonima'. The special law here is
the framework law on secondary vocational education, whose čl. 21 regulates adult training by vocational schools. -/
def organiserAdopts : Norm Course Adopter :=
  { organiserAdoptsBare with yields := fun src => src = frameworkSource }

/-- Framework čl. 21 st. 1, second sentence. Conditions: training a vocational school organises for adults, within the reach `r`. -/
def ministerAdopts (r : Reach) : Norm Course Adopter :=
  (fixes frameworkSource (fun c => c.byVocationalSchool = true ∧ r.covers c) Adopter.minister).toNorm

/-- A secondary vocational school in Sarajevo runs a non-formal welding course for adults. -/
def weldingCourse : Course := { byVocationalSchool := true, formal := false, givesQualification := false }

/-- Both rules govern the welding course and name different bodies. -/
theorem collide : Collide organiserAdopts (ministerAdopts .allTraining) weldingCourse :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩,
    fun _ ⟨h1, h2⟩ => Adopter.noConfusion (h1.symm.trans h2)⟩

/-- The cantonal law gives way by its čl. 2 st. 2, and nothing points the other way. -/
theorem settled (r : Reach) : Settled (ministerAdopts r) organiserAdopts := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- The rejection of BIH-1214. -/
theorem not_genuine (r : Reach) : ∀ c, ¬ GenuineConflictAt organiserAdopts (ministerAdopts r) c :=
  fun _ => not_genuine_of_settled (Or.inr (settled r))

/-- Without čl. 2 st. 2 the pair would be a genuine conflict, as in the twins BIH-1039 and BIH-1152. -/
theorem conflict_without_clause : GenuineConflict organiserAdoptsBare (ministerAdopts .allTraining) :=
  ⟨weldingCourse, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩,
    fun _ ⟨h1, h2⟩ => Adopter.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the narrow reach a course without a qualification is under the cantonal rule alone. -/
theorem apart_on_narrow_reach (c : Course) (h : c.givesQualification = false) :
    ¬ Collide organiserAdopts (ministerAdopts .qualificationsOnly) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

/-- Other organisers are not addressees of the framework law. -/
theorem apart_for_other_organisers (r : Reach) (c : Course) (h : c.byVocationalSchool = false) :
    ¬ Collide organiserAdopts (ministerAdopts r) c :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.1)

end BihLaw.Findings.Bih1214
