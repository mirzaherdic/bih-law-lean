import BihLaw.Defeasible

/-!
# BIH-4091: no engagement in teaching for a person with a mental illness (Brčko Zakon o visokom obrazovanju čl. 138 st. 2) vs no exclusion from work for disability or another personal circumstance (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-3554, decided together with BIH-4092 (schools) and BIH-4093 (preschool institutions), which use the state side written here. The result rests on the open terms of čl. 2 and čl. 5 of the state law.

**Does ZZD čl. 24 st. 1 settle it? Only in proceedings under that law.** 'U slučaju neusaglašenosti drugih zakona s ovim zakonom u postupcima po ovom zakonu, primjenjivat će se ovaj zakon.' A court that hears the suit of čl. 12 applies
the state law (`settled_in_proceedings`). The employer that must take the person off the work acts before any such proceeding, so for it nothing orders the two laws (`docs/method/conflicts.md`, "The priority clause of the state
discrimination law"). Statut čl. 1 st. 4 ('Zakoni … Distrikta moraju biti u skladu s važećim zakonima … Bosne i Hercegovine') makes the District's rule unlawful where it collides; it does not say that the rule gives way.

**The open terms.**
* Čl. 2 st. 1: the ground is 'invaliditet' or 'svaka druga okolnost'. The law defines neither. The Convention on the rights of persons with disabilities čl. 1 counts long-term mental impairments; not every mental illness is one.
  Either term is enough.
* Čl. 5, first sentence: an objective and reasonable justification. That the District's ban is itself a law proves nothing: 'zakonske mjere' are excepted only 'ako su zasnovane' on such a justification.
* Čl. 5, second sentence: legitimate aim and proportion for the measures listed. Tač. b (a real and determining requirement of the occupation) is the one that could reach this ban; `proportionate` supposes that it does.

**Modelling choices.** Who acts: the institution, on a person who works or is to work there. Infectious diseases and addictions are outside the situation. Whether the illness limits the work is a fact of the case that the District's
rule does not ask about and that a court would weigh under čl. 5. `keptButForIllness`: the person meets every other condition and a healthy colleague would be kept.
-/

namespace BihLaw.Findings.Bih4091

open BihLaw

/-- A person who works, or is to work, at an institution of education. -/
structure Worker where
  /-- 'boluje od … duševne bolesti' -/
  mentalIllness : Bool
  /-- 'odgovarajućom medicinskom procedurom utvrdi' -/
  medicallyEstablished : Bool
  /-- the work is an 'angažman u nastavnom procesu' -/
  inTeaching : Bool
  /-- the illness 'bitno smanjuje … radnu sposobnost' (the words of the school law čl. 97 st. 4 and the preschool law čl. 31 st. 4) -/
  limitsWork : Bool
  /-- Nothing but the illness stands against the person; a healthy colleague in the same position is kept. -/
  keptButForIllness : Bool
  deriving Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- ZZD čl. 2 st. 1. `Holds`: this person's mental illness is a disability in the sense of the law. -/
def disability : OpenTerm Worker :=
  { term := "invaliditet"
    source := stateSource "čl. 2 st. 1"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law does not define disability, nor say from what duration or weight a mental illness is one" }

/-- ZZD čl. 2 st. 1. `Holds`: this person's mental illness is such a circumstance. -/
def otherCircumstance : OpenTerm Worker :=
  { term := "svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući ili ugrožava"
    source := stateSource "čl. 2 st. 1"
    decidedBy := "the court in the suit of čl. 12"
    why := "the list of grounds is open and the law does not say which circumstances, an illness among them, belong to it" }

/-- ZZD čl. 5, first sentence. `Holds`: the exclusion rests on an objective and reasonable justification. -/
def justified : OpenTerm Worker :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable, and the education laws state no reason for the ban" }

/-- ZZD čl. 5, second sentence, supposing that the ban falls under the list (tač. b). `Holds`: it serves a legitimate aim in a reasonable proportion. -/
def proportionate : OpenTerm Worker :=
  { term := "razuman odnos proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "a weighing of the protection of pupils, students and children against the exclusion" }

/-- A ban of the District on the work of those in `scope`: the institution does not keep them at it. -/
def ban (src : Source) (scope : Worker → Prop) : Norm Worker Bool :=
  { source := src, scope := scope, deontic := .duty fun _ kept => kept = false }

/-- Čl. 138 st. 2: 'ne može se dozvoliti bilo kakav angažman u nastavnom procesu licu za koje se odgovarajućom medicinskom procedurom utvrdi da … boluje od … duševne bolesti'; st. 4: an employee 'odmah po utvrđivanju datih činjenica
se udaljava iz procesa rada'. Conditions encoded: teaching, the illness, its finding by a medical procedure. St. 3 lets the statute define only the infectious diseases; st. 5 leaves to it the later status of the employee, not the removal. -/
def teachingBan : Norm Worker Bool :=
  ban { jurisdiction := .brcko, rank := .law, act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
        gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article := "čl. 138 st. 2 i 4" }
    fun s => s.inTeaching = true ∧ s.mentalIllness = true ∧ s.medicallyEstablished = true

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje …'; st. 2: 'na sve javne organe kao i na sva fizička ili pravna lica … zaposlenja'; čl. 3 st. 1; čl. 6 tač. a: 'pristup zaposlenju, … otpuštanja s
posla'. Conditions encoded: the person would be kept but for the illness, and the illness is a ground of čl. 2 (open terms). Exceptions: čl. 5, both sentences. Then the person may not be kept from the work. -/
def equalTreatment : Norm Worker Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 3 st. 1, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.mentalIllness = true ∧ s.keptButForIllness = true ∧ (disability.Holds s ∨ otherCircumstance.Holds s)
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => proportionate.Holds s }]
    deontic := .duty fun _ kept => kept = true }

/-- The illness is established, treated and does not limit the work. -/
def witness : Worker :=
  { mentalIllness := true, medicallyEstablished := true, inTeaching := true, limitsWork := false, keptButForIllness := true }

/-- Any ban of the District that covers the witness collides with the state law, and no rule settles it. -/
theorem genuine_of_ban (src : Source) (scope : Worker → Prop) (hj : src.jurisdiction = .brcko) (hs : scope witness)
    (hg : disability.Holds witness ∨ otherCircumstance.Holds witness) (h1 : ¬ justified.Holds witness) (h2 : ¬ proportionate.Holds witness) :
    GenuineConflict (ban src scope) equalTreatment := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl hs, ⟨⟨rfl, rfl, hg⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (by simp [ban, equalTreatment, stateSource, hj]) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h1 hh
  · exact h2 hh

/-- The witness in words: the yearly check finds that a professor has a mental illness; it is treated, and the doctors see no limit on the ability to teach. Čl. 138 has the institution take the professor off teaching at once, for the
illness alone. The state law forbids to exclude a person from work on that ground, if a court counts the illness as a disability or another circumstance of čl. 2 and finds neither a justification nor a proportionate measure under čl. 5.
The institution either keeps the professor or does not, and breaks one of the two laws. -/
theorem conflict (hg : disability.Holds witness ∨ otherCircumstance.Holds witness) (h1 : ¬ justified.Holds witness) (h2 : ¬ proportionate.Holds witness) :
    GenuineConflict teachingBan equalTreatment :=
  genuine_of_ban _ _ rfl ⟨rfl, rfl, rfl⟩ hg h1 h2

/-! ## Controls (for every such ban, so also for BIH-4092 and BIH-4093) -/

/-- If a court finds the exclusion justified, nothing collides. -/
theorem no_collision_if_justified (b : Norm Worker Bool) (s : Worker) (h : justified.Holds s) : ¬ Collide b equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the ban falls under the list of čl. 5 and is proportionate, nothing collides. -/
theorem no_collision_if_proportionate (b : Norm Worker Bool) (s : Worker) (h : proportionate.Holds s) : ¬ Collide b equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- If the illness is no ground of čl. 2, the state law does not apply. -/
theorem no_collision_if_no_ground (b : Norm Worker Bool) (s : Worker) (hd : ¬ disability.Holds s) (ho : ¬ otherCircumstance.Holds s) :
    ¬ Collide b equalTreatment s :=
  fun hc => hc.2.1.1.2.2.elim hd ho

/-- In proceedings under the state law its čl. 24 st. 1 puts it first: there the District's ban gives way and the pair is settled. -/
theorem settled_in_proceedings (src : Source) (scope : Worker → Prop) (hj : src.jurisdiction = .brcko) :
    Settled equalTreatment { ban src scope with yields := fun x => x.act = "Zakon o zabrani diskriminacije" } := by
  have hne : ¬ (src.jurisdiction = Jurisdiction.state) := by rw [hj]; exact fun h => Jurisdiction.noConfusion h
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact hne h
    · exact hne h
    · exact h

end BihLaw.Findings.Bih4091
